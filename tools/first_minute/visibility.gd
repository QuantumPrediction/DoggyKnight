extends "res://tools/first_minute/visual.gd"
## Observe rendered bounds, including camera zoom, skin flips and transparency.
var ink := {}
var tactic_frames := 0
var tactic_max := 0
var tactic_clip := 0
var _cue: StringName
var _tick := 0
var _events := []
var _checked := 0
var _conflicts := 0
var _overflow := 0


func _intent(enemy: StringName, intent: StringName, _left: float) -> void:
	if enemy in [&"scarecrow_captain", &"green_knight"] and intent != _cue:
		_cue = intent
		_events.append([_tick, enemy, intent])


func _observe_commands(hud: Control, hero: GoldiePlayer) -> void:
	var panel: CombatReadout = hud.combat_readout
	var incoming := _cue in [&"throw", &"returning", &"chase", &"sweep", &"windup", &"return"]
	if hero == null or panel.status.get("phase", &"unavailable") == &"unavailable":
		return
	# Compare the live geometry with the display. A check using only the HUD's
	# last snapshot misses an attack committed later in this physics tick.
	var body := AttackTelegraph.warning_counts(get_tree(), hero.global_position, hero.tuning.body_radius)
	var reported := Vector2i(panel.status.warning_count, panel.status.locked_warning_count)
	var marked := body.x > 0
	if not (marked or incoming) and body == reported:
		return
	_checked += 1
	var stale := body != reported or not panel.is_visible_in_tree() or not panel.warning_active or panel.counter_active
	for label: Label in [panel.action, panel.detail, panel.dodge]:
		if label.text in [tr("UI_TACTIC_STOP_KNIGHT"), tr("UI_TACTIC_STOP_MAGE"), tr("UI_TACTIC_ROLL_STOP"),
				tr("UI_TACTIC_OUT_OF_RANGE"), tr("UI_COUNTER_APPROACH"), tr("UI_COUNTER_STOP"),
				tr("UI_CHAR_GUARD_STEP"), tr("UI_CHAR_DAWN_CHARGE")]:
			stale = true
		if label.get_rect().end.x > CombatReadout.WIDTH - 3 or label.get_minimum_size().x > label.size.x:
			_overflow += 1
	if marked and _cue in [&"opening", &"rally"] and hud.boss_tactic.visible and hud.boss_tactic.text != tr("UI_COACH_DANGER"):
		stale = true
	if stale:
		if _conflicts == 0:
			print("CONFLICT ", JSON.stringify([_tick, hud.boss_tactic.text, panel.action.text, panel.detail.text, panel.dodge.text]))
		_conflicts += 1


func observe_tactic(hud: Control, safe: Rect2) -> void:
	var t := widget(hud.boss_tactic)
	if not t.has_area():
		return
	var c: Label = hud.boss_tactic
	var width := c.get_theme_font("font").get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x
	if not safe.encloses(c.get_global_rect()) or c.size.x < width or c.size.y < c.get_minimum_size().y:
		tactic_clip += 1
	var overlap := 0
	for label in [hud.snack_icon, hud.snack_label, hud.character_label, hud.vigor_bar, hud.exp_bar,
			hud.loyalty_bar, hud.boss_bar.name_label, hud.boss_bar.bar, hud.boss_bar.icon] + hud._bar_icons:
		overlap += int(t.intersection(widget(label)).get_area())
	tactic_max = maxi(tactic_max, overlap)
	tactic_frames += 1
	if tactic_frames == 3:
		snap("tactic")


func box(r: Rect2) -> Array:
	return [r.position.x, r.position.y, r.size.x, r.size.y]

func pixels(node: CanvasItem, rect: Rect2) -> Rect2:
	var r := get_viewport().get_final_transform() * node.get_global_transform_with_canvas() * rect
	return Rect2(r.position.floor(), r.end.ceil() - r.position.floor())

func actor(root: Node) -> Rect2:
	var result := Rect2()
	for skin in root.find_children("*", "Node2D", true, false):
		if not ("actor_code" in skin and skin.is_visible_in_tree() and skin._tex != null):
			continue
		if String(skin.actor_code).begins_with("fx:"):
			continue
		var tex: Texture2D = skin._tex
		if not ink.has(tex):
			ink[tex] = Rect2(tex.get_image().get_used_rect())
		var used: Rect2 = ink[tex]
		var rect: Rect2 = skin._rect
		var scale_ := rect.size / tex.get_size()
		var bounds := pixels(skin, Rect2(rect.position + used.position * scale_, used.size * scale_))
		result = result.merge(bounds) if result.has_area() else bounds
	return result

func widget(c: Control) -> Rect2:
	return pixels(c, Rect2(Vector2.ZERO, c.size)) if c.is_visible_in_tree() and c.modulate.a > 0 else Rect2()

func warnings(hud: Node, marks: Array) -> void:
	# Freeze one frame and remove only the lower controls, then only the warning ink.
	snap("warning")
	var hidden := []
	for c in [hud.ultimate_button, hud.ultimate_label, hud.guard_coach, hud.combat_readout,
			hud.companion_guard, hud.dash_control]:
		if c != null and c.is_visible_in_tree():
			hidden.append(c)
			c.hide()
	snap("uncovered")
	for mark in marks:
		mark.hide()
	snap("unmarked")
	for c in hidden + marks:
		c.show()

func run() -> void:
	RenderingServer.render_loop_enabled = false
	SafeArea.simulate_notch = get_window().size.x == 390
	TranslationServer.set_locale(OS.get_environment("FIRST_LANG"))
	var clock := preload("res://tools/first_minute/capture_clock.gd").new()
	clock.start(get_tree())
	EventBus.boss_intent_changed.connect(_intent)
	EventBus.player_damaged.connect(func(amount: int) -> void: _events.append([_tick, "damage", amount]))
	var flow := load("res://game/flow/main.tscn").instantiate() as FlowMain
	flow.rng_seed = 7
	flow.use_stand_ins = false
	add_child(flow)
	for i in 8:
		await get_tree().process_frame
	var stage := OS.get_cmdline_user_args()[0]
	var chapter := int(stage.left(1))
	GameState.chapters_cleared = chapter - 1
	flow._use_chapter(chapter)
	var mid := stage == "1-4"
	flow._start_level(3 if mid else 5, false)
	if mid:
		flow.get_session().spawner.start(1.6, 2)
	var hud := flow.get_hud()
	var expected := [tr("UI_MIDBOSS"), tr("UI_BOSS")]
	var began := false
	var done := false
	var full := 0
	var seen := 0
	var shot := false
	var warning := false
	var safe := SafeArea.get_safe_rect()
	for i in 1200:
		await get_tree().process_frame
		if flow.is_choice_open():
			flow.get_trick_choice().call("choose", 0)
		_tick = i
		_observe_commands(hud, flow.get_arena().get_player() as GoldiePlayer)
		observe_tactic(hud, safe)
		var active: bool = hud.banner.visible and hud.banner_label.text in expected
		if active:
			began = true
			if hud.banner.modulate.a >= 0.999:
				full += 1
			var readable: bool = safe.encloses(hud.banner.get_global_rect()) and hud.banner.get_global_rect().encloses(hud.banner_label.get_global_rect()) and hud.banner_label.size.x >= hud.banner_label.get_minimum_size().x
			if hud.boss_tactic.visible:
				readable = readable and safe.encloses(hud.boss_tactic.get_global_rect()) and hud.boss_tactic.size.x >= hud.boss_tactic.get_minimum_size().x
			if not readable and hud.banner.modulate.a > 0:
				print("CLIP ", i, " ", hud.banner.get_global_rect(), " ", hud.banner_label.get_global_rect(), " ", hud.boss_tactic.get_global_rect())
		elif began:
			done = true
		var bosses := []
		for enemy in get_tree().get_nodes_in_group("enemy"):
			var b := actor(enemy)
			if b.has_area():
				bosses.append(b)
		if bosses.is_empty():
			continue
		seen += 1
		if not done:
			var hero := actor(flow.get_arena().get_player())
			var banner := widget(hud.banner)
			var tactic := widget(hud.boss_tactic)
			var overlap := [0, 0, 0, 0]
			for b in bosses:
				overlap[0] = maxi(overlap[0], int(banner.intersection(b).get_area()))
				overlap[1] = maxi(overlap[1], int(tactic.intersection(b).get_area()))
			overlap[2] = int(banner.intersection(hero).get_area())
			overlap[3] = int(tactic.intersection(hero).get_area())
			print("FRAME ", JSON.stringify([i, box(banner), box(tactic), bosses.map(box), box(hero), overlap]))
			if not shot and active and full >= 30 and seen >= 15:
				snap("entrance")
				if "--poses" in OS.get_cmdline_user_args():
					await capture_poses()
				shot = true
		if not warning and seen >= 75:
			var marks := []
			for mark in flow.get_arena().find_children("*", "Node2D", true, false):
				if mark is AttackTelegraph and mark.is_visible_in_tree():
					marks.append(mark)
			if not marks.is_empty():
				warnings(hud, marks)
				warning = true
		if done and (warning or seen >= 420) and stage not in ["1-4", "2-6", "5-6"]:
			break
	print("COMMANDS ", JSON.stringify([_checked, _conflicts, _overflow, _events]))
	print("TACTIC ", JSON.stringify([tactic_frames, tactic_max, tactic_clip]))
	print("VIS ", JSON.stringify([full, seen, shot, done, warning]))
	await clock.finish(get_tree(), flow)
	get_tree().quit()

# Freeze the real entrance and draw the four production poses without advancing
# the fight. Restore the live registration before the next frame.
func capture_poses() -> void:
	for enemy in get_tree().get_nodes_in_group("enemy"):
		for skin in enemy.find_children("*", "Node2D", true, false):
			if not ("actor_code" in skin and skin.actor_code in ["scarecrow_captain", "black_knight", "kraken"]):
				continue
			var sprite: AnimatedSprite2D = skin.sprite
			var original := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
			var size := original.get_size()
			var at := sprite.offset - (size * 0.5 if sprite.centered else Vector2.ZERO)
			size.y -= float(sprite.sprite_frames.get_meta(&"foot_lift", 0))
			var texture: Texture2D = skin._tex
			var rect: Rect2 = skin._rect
			var running := skin.is_processing()
			skin.set_process(false)
			var previous := get_tree().paused
			get_tree().paused = true
			for pose in 4:
				skin._tex = StoryArt.actor(skin.actor_code, pose)
				skin._rect = skin._paint_rect(skin._tex, at, size, -1, false)
				skin.queue_redraw()
				# CanvasItem flushes queued drawing commands at the end of the idle frame.
				await get_tree().process_frame
				snap("pose-%d" % pose)
			skin._tex = texture
			skin._rect = rect
			skin.queue_redraw()
			await get_tree().process_frame
			get_tree().paused = previous
			skin.set_process(running)
			return
	push_error("No illustrated boss ready for pose capture")
