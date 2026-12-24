extends Node
## The external CI launcher uses this identical driver against both versions.
## A fixed chart and player inputs let the reviewer compare matching moments.
var game: MinigameBase
var frames := OS.get_environment("CAMP_WORKSHOP_FRAMES")
var prefix := ""
var captures := 0
var failed := false

func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	TranslationServer.set_locale("zh_TW")
	# This silent visual run has no audio-device clock in CI.
	GameState.sound_on = false
	GameState.music_on = false
	Sfx.stop_all()
	for sz: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]:
		get_tree().root.size = sz
		SafeArea.simulate_notch = sz.y == 844
		prefix = "%dx%d-" % [sz.x, sz.y]
		for i in 3:
			await get_tree().process_frame
		await _scroll()
		await _wake()
		await _fish()
		await _combat_recovery()
		await _combat_film()
		game.free()
		game = null
		await _title_language()
	for i in 4:
		await get_tree().process_frame
	print("Workshop capture moments: ", captures)
	get_tree().quit(1 if failed else 0)

func _open(id: String, chapter: int) -> void:
	if is_instance_valid(game):
		game.free()
	GameState.chapter = chapter
	var scene := load("res://game/minigames/%s/%s_minigame.tscn" % [id, id]) as PackedScene
	game = scene.instantiate()
	game.config = game.config.duplicate()
	game.config.set("rng_seed", 77)
	game.auto_start = false
	add_child(game)
	game.set_process(false)
	game.controls.mode = "touch"
	game.start()

func _advance(duration: float, use_bot := false) -> void:
	while duration > 0.00001:
		var dt := minf(1.0 / 120.0, duration)
		if use_bot:
			game.bot_step(dt)
		game.step(dt)
		duration -= dt

func _snap(id: String) -> void:
	await get_tree().process_frame
	await _save_drawn_frame(id)

func _save_drawn_frame(id: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var frame := get_viewport().get_texture().get_image()
		if frame == null or frame.save_png(frames.path_join(prefix + id + ".png")) != OK:
			push_error("Capture failed: " + prefix + id)
			failed = true
	captures += 1

func _play() -> void:
	game.step(game.countdown_left)
	_advance(0.72)

func _settle_results() -> void:
	if game.state == MinigameBase.State.ENDING:
		_advance(game.config.results_delay_sec + 0.05)
	var reveal := game.config.results_star_interval_sec * game.grade + 0.45
	_advance(maxf(game.config.results_min_sec, reveal) + 0.1)

func _scroll() -> void:
	_open("scroll", 2)
	_advance(0.33)
	await _snap("scroll-countdown")
	_play()
	var scroll := game as ScrollMinigame
	await _snap("scroll-page")
	while scroll.ink_state == ScrollMinigame.Ink.NONE:
		scroll.simulate_swipe(25.0, 5)
	_advance(scroll.config.get("ink_still_sec") * 0.46)
	await _snap("scroll-stop")
	scroll.simulate_swipe(42.0, 5)
	_advance(0.10)
	await _snap("scroll-ink")
	_advance(0.70)
	game.pause_game()
	await _snap("scroll-pause")
	game.resume_game()
	_advance(game.time_left + 0.22, true)
	await _snap("scroll-wrap")
	_advance(0.76)
	await _snap("scroll-merlin")
	_settle_results()
	await _snap("scroll-result")

func _wake() -> void:
	_open("wake", 3)
	_advance(0.36)
	await _snap("wake-hall")
	game.step(game.countdown_left)
	var wake := game as WakeMinigame
	var first: Dictionary = wake.notes[0]
	var lane := int(first["lane"])
	_advance(float(first["time"]) - 0.22)
	await _snap("wake-approach")
	_advance(0.22)
	wake.tap_lane(lane)
	_advance(0.09)
	await _snap("wake-stir")
	_advance(0.14)
	await _snap("wake-awake")
	_advance(game.time_left + 2.3, true)
	_settle_results()
	await _snap("wake-result")

func _fish() -> void:
	for ch in [4, 5, 6]:
		_open("fish", ch)
		game.step(game.countdown_left)
		_advance(1.18, true)
		await _snap("fish-shore-" + str(ch))
		if ch != 6:
			continue
		_advance(4.55, true)
		await _snap("fish-catch")
		game.pause_game()
		await _snap("fish-pause")
		game.resume_game()
		_advance(game.time_left + 2.6, true)
		_settle_results()
		await _snap("fish-result")

func _title_language() -> void:
	LocaleService.apply_locale("zh_TW", true)
	var flow := (load("res://game/flow/main.tscn") as PackedScene).instantiate() as FlowMain
	flow.save_path = "user://workshop_visual_slot.json"
	add_child(flow)
	for i in 4:
		await get_tree().process_frame
	var title := flow.get_screen() as Control
	var settings := title.find_child("SettingsButton", true, false) as Button
	settings.grab_focus(true)
	settings.pressed.emit()
	var panel := flow._commerce_panel as PurchaseSettings
	await panel._restore()
	var switcher := panel.find_child("LanguageToggle", true, false) as Button
	switcher.pressed.emit()
	for i in 3:
		await get_tree().process_frame
	await _snap("title-english-settings")
	panel.back()
	await get_tree().create_timer(0.9).timeout
	await _snap("title-english-return")
	settings.pressed.emit()
	panel = flow._commerce_panel as PurchaseSettings
	var japanese_switch := panel.find_child("LanguageToggle", true, false) as Button
	japanese_switch.pressed.emit()
	for i in 3:
		await get_tree().process_frame
	await _snap("title-japanese-settings")
	panel.back()
	await get_tree().create_timer(0.9).timeout
	await _snap("title-japanese-return")
	flow.free()
	_open("scroll", 2)
	_play()
	var jp_scroll := game as ScrollMinigame
	while jp_scroll.ink_state == ScrollMinigame.Ink.NONE:
		jp_scroll.simulate_swipe(25.0, 5)
	_advance(float(jp_scroll.config.get("ink_still_sec")) * 0.46)
	await _snap("scroll-japanese")
	game.free()
	game = null
	LocaleService.apply_locale("zh_TW", true)
	for i in 3:
		await get_tree().process_frame


func _combat_recovery() -> void:
	var session := await _combat_open(&"golden_knight", true)
	var stage: CombatArena = session.stage
	var actor: GoldiePlayer = session.actor
	var before: Dictionary = session.before
	var old_canvas: Transform2D = session.old_canvas
	var old_visible: bool = session.old_visible
	await _combat_frame(actor, "combat-before-down")

	# Go through the live damage -> downed -> revive path, not a painted pose override.
	actor.take_damage(100000)
	if not _combat_expect(actor.is_downed(), "real damage must down the actor"):
		_combat_restore(stage, before, old_canvas, old_visible)
		return
	await _combat_advance(actor, 0.30)
	await _combat_frame(actor, "combat-downed")
	actor.revive()
	if not _combat_expect(actor.is_waking() and not actor.is_downed(), "revive must enter its existing wake lock"):
		_combat_restore(stage, before, old_canvas, old_visible)
		return
	var origin := actor.global_position
	var duration := actor.tuning.revive_wake_time
	var elapsed := 0.0
	var ids := ["combat-revive-sleep", "combat-revive-stir", "combat-revive-rise", "combat-revive-standing"]
	# 0/.11/.22/.33 seconds: actual downed art followed by the three equipped rise drawings.
	var fractions: Array[float] = [0.0, 0.22, 0.44, 0.66]
	for index in fractions.size():
		var target := duration * fractions[index]
		await _combat_advance(actor, target - elapsed)
		elapsed = target
		_combat_expect(actor.is_waking(), "revive inspection must remain inside the original lock")
		_combat_expect(actor.global_position.is_equal_approx(origin), "revive must keep the same world position")
		await _combat_frame(actor, ids[index])

	await _combat_advance(actor, duration + 0.03 - elapsed)
	_combat_expect(not actor.is_waking() and actor.sprite.visible, "the .53s frame must show the released standing actor")
	await _combat_frame(actor, "combat-revive-complete")

	# Let the original protection and blink expire before inspecting later actions.
	await _combat_advance(actor, actor.invuln_left + 0.25)
	_combat_expect(not actor.is_waking() and actor.sprite.visible, "revive must release without a residual hidden actor")
	if not await _combat_attack_toward(stage, actor, Vector2.UP):
		_combat_restore(stage, before, old_canvas, old_visible)
		return
	await _combat_frame(actor, "combat-north-attack-recovery")

	actor.take_damage(1)
	_combat_expect(float(actor.get("_hurt_anim_left")) > 0.0, "the hurt recovery must follow a real accepted hit")
	await _combat_advance(actor, actor.tuning.invuln_time + 0.05)
	_combat_expect(actor.sprite.animation == &"idle" and actor.sprite.visible, "hurt must finish its original reaction and blink")
	_combat_expect(actor.facing.dot(Vector2.UP) > 0.999 and actor.stride_direction == Vector2.ZERO,
		"north-facing hurt recovery must retain facing while still clearing stride")
	await _combat_frame(actor, "combat-north-hurt-recovery")

	if not await _combat_attack_toward(stage, actor, Vector2(-1, -1).normalized()):
		_combat_restore(stage, before, old_canvas, old_visible)
		return
	await _combat_frame(actor, "combat-diagonal-attack-recovery")
	_combat_restore(stage, before, old_canvas, old_visible)
	for id: StringName in Characters.IDS.slice(1):
		await _combat_identity(id)


func _combat_open(id: StringName, fitted := false) -> Dictionary:
	var before: Dictionary = {}
	for key: String in ["hero_class", "character_id", "chapter", "run_equipment", "player_stats", "vigor",
			"active_tricks", "hero_level", "level_index", "satisfaction", "next_level_bonus", "run_route", "guard_lesson_skipped"]:
		var value: Variant = GameState.get(key)
		before[key] = value.duplicate(true) if value is Array or value is Dictionary else value
	var old_canvas := get_viewport().canvas_transform
	var old_visible := game.visible if is_instance_valid(game) else false
	if is_instance_valid(game):
		game.hide()
	GameState.select_character(id)
	GameState.chapter = 1
	GameState.reset_run()
	if fitted:
		# A legitimate staged run snapshot proves fittings remain attached during the rise.
		var gear := EquipmentInventory.defaults()
		gear.owned["mistcloak"] = 6
		gear.owned["sunblade"] = 6
		gear.loadouts["knight"] = {"armor": "mistcloak", "weapon": "sunblade"}
		GameState.run_equipment = EquipmentInventory.loadout(gear, "knight")
	var scene := load("res://game/combat/arena.tscn") as PackedScene
	var stage := scene.instantiate() as CombatArena
	stage.spawn_telegraph_time = 0.0
	add_child(stage)
	# Freeze only the inspection camera's shake; actor and FX code remain the real code.
	stage.set_process(false)
	var actor := stage.get_player() as GoldiePlayer
	actor.set_physics_process(false)
	actor.set_move_override(Vector2.ZERO)
	actor.global_position = SafeArea.GAME_CENTER
	actor.joystick.hide()
	stage.camera.position = actor.global_position
	stage.camera.zoom = Vector2(2.0, 2.0)
	stage.camera.offset = Vector2.ZERO
	stage.camera.force_update_scroll()
	for tick in 3:
		await get_tree().process_frame

	return {"stage": stage, "actor": actor, "before": before, "old_canvas": old_canvas, "old_visible": old_visible}


func _combat_identity(id: StringName) -> void:
	var session := await _combat_open(id)
	var actor: GoldiePlayer = session.actor
	actor.take_damage(100000)
	if not _combat_expect(actor.is_downed(), "identity capture must follow an actual down"):
		_combat_restore(session.stage, session.before, session.old_canvas, session.old_visible)
		return
	await _combat_advance(actor, 0.30)
	actor.revive()
	await _combat_advance(actor, actor.tuning.revive_wake_time * 0.44)
	_combat_expect(actor.is_waking(), "identity middle frame must stay inside the real revive")
	await _combat_frame(actor, "combat-revive-" + String(id) + "-rise")
	await _combat_advance(actor, actor.tuning.revive_wake_time * 0.56 + 0.03)
	_combat_expect(not actor.is_waking() and actor.sprite.visible, "identity end must show the unlocked standing actor")
	await _combat_frame(actor, "combat-revive-" + String(id) + "-complete")
	_combat_restore(session.stage, session.before, session.old_canvas, session.old_visible)


func _combat_advance(actor: GoldiePlayer, duration: float) -> void:
	# The actor is advanced once per rendered frame; native CI already runs --fixed-fps 60.
	# Waiting here also lets the scene's ordinary SpriteFrames and FX run normally.
	while duration > 0.00001:
		var dt := minf(1.0 / 60.0, duration)
		actor._physics_process(dt)
		duration -= dt
		await get_tree().process_frame

func _combat_film() -> void:
	var session := await _combat_open(&"golden_knight", true)
	var actor: GoldiePlayer = session.actor
	actor.take_damage(100000)
	await _combat_advance(actor, 0.30)
	actor.revive()
	# Capture the live animation every two simulation frames. Saving a frame must
	# not add a simulation tick; the same clock drives both source versions.
	for tick in 33:
		if tick > 0:
			actor._physics_process(1.0 / 60.0)
		await get_tree().process_frame
		if tick % 2 == 0:
			actor.sprite.get_node("IllustratedActor").call("_update")
			await _save_drawn_frame("motion-revive-%02d" % tick)
	_combat_expect(not actor.is_waking(), "revival film must include the first playable standing frames")
	_combat_restore(session.stage, session.before, session.old_canvas, session.old_visible)


func _combat_attack_toward(stage: CombatArena, actor: GoldiePlayer, direction: Vector2) -> bool:
	var target := stage.spawn_enemy(&"scarecrow_elite", actor.global_position + direction * 18.0) as EnemyBase
	target.set_physics_process(false)
	var swings := actor.swing_count
	# Let normal stopped-player targeting/windup/release choose the direction.
	for tick in 120:
		await _combat_advance(actor, 1.0 / 60.0)
		if actor.swing_count > swings:
			break
	var landed := _combat_expect(actor.swing_count > swings and actor.last_swing_hits > 0, "the recovery must follow an actual attack contact")
	target.free()
	if not landed:
		return false
	await _combat_advance(actor, actor.tuning.attack_anim_time + 0.25)
	var ready := actor.sprite.animation == &"idle" and actor.stride_direction == Vector2.ZERO
	ready = ready and actor.facing.dot(direction) > 0.999 and actor.sprite.visible
	return _combat_expect(ready, "attack recovery must retain target facing with an idle animation and reset stride")


func _combat_frame(actor: GoldiePlayer, id: String) -> void:
	var skin := actor.sprite.get_node("IllustratedActor")
	skin.call("_update")
	var texture := skin.get("_tex") as AtlasTexture
	var worn: WornGear = skin.get("_worn")
	var bounds: Rect2 = skin.get("_rect")
	# The receipt is observational: old and new paint are both valid comparison inputs.
	print("COMBAT_CAPTURE_STATE ", JSON.stringify({
		"file": prefix + id + ".png", "animation": String(actor.sprite.animation),
		"character": String(GameState.current_character()), "armor_grade": worn.armor_grade, "weapon_grade": worn.weapon_grade,
		"body_rect": [bounds.position.x, bounds.position.y, bounds.size.x, bounds.size.y],
		"sprite_scale": [actor.sprite.scale.x, actor.sprite.scale.y], "sprite_offset": [actor.sprite.position.x, actor.sprite.position.y],
		"wake_left": actor.get("_wake_left"), "facing": [actor.facing.x, actor.facing.y],
		"stride": [actor.stride_direction.x, actor.stride_direction.y],
		"paint": texture.atlas.resource_path if texture != null else "",
		"region": [texture.region.position.x, texture.region.position.y, texture.region.size.x, texture.region.size.y] if texture != null else []
	}))
	await _snap(id)


func _combat_expect(condition: bool, reason: String) -> bool:
	if not condition:
		failed = true
		push_error("Combat capture: " + reason)
	return condition


func _combat_restore(stage: CombatArena, before: Dictionary, old_canvas: Transform2D, old_visible: bool) -> void:
	stage.free()
	for key: String in before:
		GameState.set(key, before[key])
	get_viewport().canvas_transform = old_canvas
	if is_instance_valid(game):
		game.visible = old_visible
