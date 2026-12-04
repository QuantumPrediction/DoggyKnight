extends SceneTree
## Paired 60 Hz fixture. Combat events use engine physics ticks; frame observations
## sample just before the next physics update, after the preceding tick's actors.
const TELEGRAPH = preload("res://game/combat/attack_telegraph.gd")
var safe := load("res://core/safe_area.gd")
var output := OS.get_environment("MORGANA_OUT")
var route := OS.get_environment("MORGANA_CASE")
var width := OS.get_environment("MORGANA_WIDTH").to_int()
var edition := OS.get_environment("MORGANA_EDITION")
var ui_selections: Array = []
var obstructed_ticks: Array = []
var game: Node
var hud: Node
var boss: Node2D
var player: Node2D
var serial := 0
var first_tick := -1
var formal: FileAccess
var events: Array = []
var interventions: Array = []
var transitions: Array = []
var cue_timeline: Array = []
var samples: Dictionary = {}
var screenshots: Dictionary = {}
var faults: Array = []
var max_warning_count := 0
var last_state := -1
var last_ui: Array = []
var known_labels: Array[Label] = []
var placed := false
var known_damage := 0
var sign_changes: Array = []
var last_sign := "<unset>"
var clips := {"mirrors": [], "moon": []}
var clip_finished := {"mirrors": false, "moon": false}
var clip_start := {"mirrors": 5, "moon": 179}
var clone_first_tick := -1
var half_beam_tick := -1
var clip_root := OS.get_environment("MORGANA_CLIP_DIR")
const FIRST_HIT := 20
const SECOND_HIT := 194

func _initialize() -> void:
	run.call_deferred()

func frame() -> int:
	return Engine.get_physics_frames() - first_tick if first_tick >= 0 else -1

func watch_added(node: Node) -> void:
	if "rng_seed_override" in node:
		serial += 1
		node.set("rng_seed_override", 10019 + serial * 97)
	elif node.has_method("set_move_override") and "rng" in node:
		node.get("rng").seed = 120

func note(op: String, value: Variant) -> void:
	events.append([frame(), op, value])

func damage(amount: int) -> void:
	known_damage += amount
	var from := ""
	for f in get_stack():
		var path := str(f.source)
		if path.contains("/enemies/") and not path.ends_with("/enemy_base.gd"):
			from = path.get_file() + ":" + str(f.function)
			break
	note("damage", [amount, from])

func require(ok: bool, what: String) -> void:
	if not ok:
		faults.append(what)

func target_boss(id: String) -> Node2D:
	for n in get_nodes_in_group(&"enemy"):
		if "boss_phase" in n and n.get("data") != null and str(n.data.id) == id:
			return n as Node2D
	return null

func points(v: Vector2) -> Array:
	return [v.x, v.y]

func rect(c: Control) -> Array:
	var b := c.get_global_rect()
	return points(b.position) + points(b.size)

func warning_rows() -> Array:
	var list: Array = []
	for n in get_nodes_in_group(&"attack_warnings"):
		if n is TELEGRAPH and n.is_visible_damage_warning():
			list.append([n.shape,points(n.global_position),points(n.direction),n.radius,n.half_angle,n.length,n.width,n.progress,n.aim_locked,n.overlaps_body(player.global_position,player.tuning.body_radius)])
	return list

func own_marks() -> Array:
	var rows: Array = []
	if not "_marks" in boss:
		return rows
	for m in boss.get("_marks"):
		if is_instance_valid(m) and m is TELEGRAPH and m.is_visible_in_tree() and not m.is_queued_for_deletion():
			rows.append([m.shape, m.damage_warning, points(m.global_position), points(m.direction), m.radius,m.half_angle,m.length,m.width,m.progress])
	return rows

func actor_frame() -> Dictionary:
	var marks := warning_rows()
	max_warning_count = maxi(max_warning_count, marks.size())
	var overlap: Vector2i = TELEGRAPH.warning_counts(self,player.global_position,player.tuning.body_radius)
	var foes := []
	for n in get_nodes_in_group(&"enemy"):
		if n.get("data") != null and not n.is_queued_for_deletion():
			foes.append([str(n.data.id), n.rng_seed_override, n.hp,points(n.global_position), n.state, n.get("phase") if "phase" in n else -1])
	return {"t":frame(), "boss":boss.boss_phase, "move":boss.phase, "hp":boss.hp,"max_hp":boss.max_hp,"immune":boss.call("is_invulnerable"),"next":str(boss.get("_after_shift")) if "_after_shift" in boss else "", "boss_left":boss.get("_phase_left"),"beam":[boss.beam_angle,boss._beam_sign,boss._beam_turned,boss.call("is_beaming")] if "beam_angle" in boss else [],"moves":boss.get("moves_started") if "moves_started" in boss else {},"summons":boss.call("alive_summons"), "boss_xy":points(boss.global_position),"player_xy":points(player.global_position),"vigor":root.get_node("GameState").vigor,"foes":foes,"warnings":marks,"boss_marks":own_marks(),"overlap":[overlap.x,overlap.y],"damage":known_damage,"paused":paused}

func visible_texts() -> Array:
	var visible := []
	for label in known_labels:
		if not is_instance_valid(label) or not label.is_visible_in_tree() or label.text.is_empty():
			continue
		var alpha := label.self_modulate.a
		var n: Node = label
		while n is CanvasItem:
			alpha *= (n as CanvasItem).modulate.a
			n = n.get_parent()
		if alpha >= 0.1:
			visible.append(label.text)
	return visible

func phase_sign() -> Dictionary:
	var bar: Control = hud.get("boss_bar")
	var sign := bar.get_node_or_null("SpellSign") as Control
	if sign == null:
		return {"text":"", "visible":false, "ready":false}
	var words := sign.get_node_or_null("Words") as Label
	if words == null:
		return {"text":"", "visible":false, "ready":false}
	var drawn := words.is_visible_in_tree()
	var n: Node = words
	var alpha := words.self_modulate.a
	while n is CanvasItem:
		alpha *= (n as CanvasItem).modulate.a
		n = n.get_parent()
	var b := sign.get_global_rect()
	var glyph := sign.get_node_or_null("Seal") as TextureRect
	var cell := glyph.texture as AtlasTexture if glyph != null else null
	var seal := [cell.region.position.x,cell.region.position.y,cell.region.size.x,cell.region.size.y] if cell != null else []
	var name_rect: Rect2 = bar.get("name_label").get_global_rect()
	var physical: Rect2 = root.get_stretch_transform() * b
	return {"text":words.text,"visible":drawn and alpha>=0.1,"alpha":snappedf(alpha,0.001),"ready":true,"seal":seal,"rect":rect(sign),"physical":points(physical.position)+points(physical.size),"words":rect(words),"within_safe":safe.get_safe_rect().grow(0.01).encloses(b),"words_within_sign":b.grow(0.1).encloses(words.get_global_rect()),"name_overlap":b.intersects(name_rect),"hp_bar_overlap":b.intersects(bar.get("bar").get_global_rect()),"words_hp_overlap":words.get_global_rect().intersects(bar.get("bar").get_global_rect()),"words_text_width":words.get_theme_font(&"font").get_string_size(words.text,HORIZONTAL_ALIGNMENT_LEFT,-1,words.get_theme_font_size(&"font_size")).x}

func hud_sample() -> Dictionary:
	var banner: Control = hud.get("banner")
	var label: Label = hud.get("banner_label")
	var bar: Control = hud.get("boss_bar")
	return {"t":frame(),"phase":boss.boss_phase,"hp":boss.hp,"next":str(boss.get("_after_shift")) if "_after_shift" in boss else "", "sign":phase_sign(),"bar_phase":bar.get("phase"),"boss_id":str(bar.get("boss_id")),"name":bar.get("name_label").text,"banner":label.text,"shown":banner.is_visible_in_tree(),"alpha":snappedf(banner.modulate.a,0.001),"rect":rect(banner),"within_safe":safe.get_safe_rect().grow(0.01).encloses(banner.get_global_rect()),"queue":Array(hud.call("banner_texts")),"visible":visible_texts()}

func save_frame(id: String, tick: int) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if img == null or img.get_size() != root.size:
		faults.append("Invalid physical capture " + id)
		return
	var path := output.path_join(id + ".png")
	require(img.save_png(path) == OK, "Cannot write capture " + id)
	screenshots[id] = {"sample_tick":tick,"sha256":FileAccess.get_sha256(path),"size":[img.get_width(),img.get_height()]}

func save_clip_image(segment: String, tick: int, index: int) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if img == null or img.get_size() != Vector2i(360,640):
		faults.append("Invalid clip image " + segment + str(tick))
		return
	var path := clip_root.path_join(segment).path_join("%05d.png" % index)
	require(img.save_png(path) == OK, "Clip image write failure")
	clips[segment].append({"index":index,"sample_tick":tick,"draw_tick":frame(),"sha256":FileAccess.get_sha256(path)})

func clip_tick(row: Dictionary) -> void:
	if route!="staged" or width!=360 or DisplayServer.get_name()=="headless" or clip_root.is_empty():
		return
	var t: int = row.t
	if clone_first_tick < 0 and int(row.summons)>0:
		clone_first_tick = t
	if half_beam_tick<0 and int(row.boss)==3 and int(row.move)==8 and float(boss.get("_beam_turned"))>=deg_to_rad(float(boss.get("beam_sweep_deg")))*0.5:
		half_beam_tick = t
	for segment: String in ["mirrors","moon"]:
		var origin: int = clip_start[segment]
		if clip_finished[segment] or t<origin or (t-origin)%5 != 0:
			continue
		save_clip_image(segment, t, int((t-origin)/5.0))
		if (segment=="mirrors" and clone_first_tick>=0 and t>=clone_first_tick+20) or (segment=="moon" and half_beam_tick>=0 and t>=half_beam_tick):
			clip_finished[segment]=true

func sample(label: String, shot := false) -> void:
	samples[label] = hud_sample()
	if shot:
		save_frame("%d-%s-%s" % [width,route,label], frame())

func hit_to(hp: int) -> void:
	var before: int = boss.hp
	boss.call("take_damage", before-hp)
	interventions.append([frame(), before, hp, boss.hp, boss.boss_phase, str(boss.get("_after_shift")) if "_after_shift" in boss else ""])
	require(boss.hp == hp, "Requested real damage did not reach " + str(hp))

func choice_covers_battle() -> bool:
	for key in [&"get_event_ui", &"get_trick_choice_ui", &"get_pause_screen"]:
		var screen := game.call(key) as Control
		if screen != null and screen.is_visible_in_tree():
			return true
	return false

func observe() -> void:
	if choice_covers_battle() or game.call("is_choice_open") or game.call("is_pause_open"):
		obstructed_ticks.append(frame())
	var row := actor_frame()
	formal.store_line(JSON.stringify(row,"",true,true))
	clip_tick(row)
	var sign := phase_sign()
	var cue := str(sign.text) if sign.visible else ""
	if last_sign!=cue:
		last_sign=cue
		sign_changes.append([frame(),row.boss,row.move,row.summons,sign])
	if last_state != int(row.move):
		last_state = row.move
		transitions.append([frame(),row.boss,row.move,row.next,row.summons])
	var view := visible_texts()
	if view != last_ui:
		cue_timeline.append([frame(),view])
		last_ui = view

func run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME")
	if not profile.is_absolute_path() or not OS.get_user_data_dir().begins_with(profile + "/") or not output.is_absolute_path() or route not in ["staged", "direct", "knight", "cancel"] or width not in [360,390]:
		push_error("Expected fresh isolated profile, output, size and fixture")
		quit(2)
		return
	seed(19)
	node_added.connect(watch_added)
	var bus := root.get_node("EventBus")
	bus.boss_appeared.connect(func(id): note("appeared",str(id)))
	bus.boss_phase_changed.connect(func(p): note("phase",p))
	bus.boss_hp_changed.connect(func(h,m): note("hp",[h,m]))
	bus.player_damaged.connect(damage)
	TranslationServer.set_locale("zh_TW")
	root.size = Vector2i(360,640) if width == 360 else Vector2i(390,844)
	safe.simulate_notch = width == 390
	await process_frame
	var chapter := 1 if route == "knight" else 3
	var id := "black_knight" if chapter == 1 else "morgana"
	var path := "user://fixture.json"
	if FileAccess.file_exists(path):
		push_error("Fixture already exists")
		quit(2)
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_line(JSON.stringify({"version":11,"chapter":chapter,"chapters_cleared":2,"chapter_cleared":true,"level_index":5,"difficulty":"normal","hero_class":"knight","tutorial_done":true,"guard_lesson_done":true,"sound_on":false,"music_on":false,"haptics_on":false}))
	file.close()
	game = load("res://game/flow/main.tscn").instantiate()
	game.set("rng_seed", 19)
	game.set("save_path", path)
	root.add_child(game)
	var title: Node = game.call("get_screen")
	require(title.get("continue_button").visible, "Saved chapter was unavailable")
	title.get("continue_button").pressed.emit()
	for i in 720:
		await physics_frame
		for box_node in get_nodes_in_group(&"dialogue_box"):
			if box_node.has_method("is_active") and box_node.call("is_active"):
				box_node.call("skip")
		if game.call("is_choice_open"):
			# Use the same card selection method as a player press, including dismissing the UI.
			var choice: Control = game.call("get_trick_choice")
			if choice != null and choice.is_visible_in_tree():
				var event := str(game.call("get_open_event_id"))
				choice.call("choose",0)
				ui_selections.append([event, 0, not choice.is_visible_in_tree()])
		boss = target_boss(id)
		if boss != null and not boss.call("is_invulnerable") and not game.call("is_switching") and not game.call("is_dialogue_showing"):
			break
	if boss == null or boss.call("is_invulnerable") or paused or choice_covers_battle():
		push_error("Real active campaign boss unavailable; paused=%s pause=%s choice=%s event=%s story=%s" % [paused,game.call("is_pause_open"),game.call("is_trick_choice_open"),game.call("is_event_open"),game.call("is_story_playing")])
		quit(2)
		return
	var session: Node = game.call("get_session")
	player = session.call("get_player")
	hud = game.call("get_hud")
	for n in hud.find_children("*","Label",true,false):
		known_labels.append(n as Label)
	player.call("set_move_override",Vector2.ZERO)
	var level_id := str(session.level.id)
	require(level_id == "%d-6" % chapter and id == str(boss.data.id) and hud != null, "Wrong arena or HUD")
	# Leave time for the normal encounter announcement to leave the generic banner.
	# No pausing, suppressed ally attacks, damage multipliers or forced boss AI states.
	for i in 175:
		await physics_frame
	first_tick = Engine.get_physics_frames()
	var stem := "%d-%s" % [width,route]
	var trace_path := output.path_join(stem+".frames.jsonl")
	formal = FileAccess.open(trace_path, FileAccess.WRITE)
	sample("start")
	var lifetime := {"staged":540,"direct":1100,"cancel":145,"knight":257}
	for i in range(lifetime[route]):
		var t := frame()
		if t == FIRST_HIT:
			hit_to(650 if route=="staged" else (380 if route=="knight" else 320))
			sample("trigger")
		if route=="cancel" and t==120:
			hit_to(0)
			sample("cancelled")
		if route=="staged" and t==SECOND_HIT:
			hit_to(320)
			sample("trigger_three")
		if t==FIRST_HIT+24:
			sample("first_cue", route=="staged" or route=="direct" and width==390)
		if route=="staged" and t==SECOND_HIT+24:
			sample("second_cue",true)
		# In the direct-hit fixture only, place the player inside the committed beam
		# once. The real warning, victim test, invulnerability and damage are untouched.
		if route=="direct" and not placed and int(boss.phase)==7:
			var intended: Vector2 = boss.global_position + Vector2.from_angle(boss.beam_angle)*27.0
			var bounds: Rect2 = load("res://game/combat/combat_math.gd").arena_bounds(player._arena_margin)
			player.global_position = intended.clamp(bounds.position,bounds.end)
			placed = true
			interventions.append([t,"stand_on_locked_beam",points(player.global_position)])
		observe()
		# The long direct case ends after its first naturally repeated beam tell,
		# or if the real combat is about to destroy this arena.
		if route=="direct" and t>320 and (int(boss.get("moves_started").get(&"beam",0))>=2 and int(boss.phase)==7 or player.call("is_downed") or boss.get("defeated")):
			break
		await physics_frame
	formal.close()
	require(obstructed_ticks.is_empty(), "Card or pause screen covering active battle")
	sample("end")
	if not clip_root.is_empty() and route=="staged" and width==360 and DisplayServer.get_name()!="headless":
		require(clip_finished.mirrors and clip_finished.moon,"Incomplete clip action window")
		var meta := FileAccess.open(clip_root.path_join("frames.json"),FileAccess.WRITE)
		meta.store_line(JSON.stringify({"physics_hz":60,"fps":12,"stride":5,"first_summons_tick":clone_first_tick,"half_beam_tick":half_beam_tick,"segments":clips,"complete":clip_finished}))
		meta.close()
	var raw := {"ui_selections":ui_selections,"covered_ticks":obstructed_ticks,"engine":Engine.get_version_info().string,"driver":DisplayServer.get_name(),"edition":edition,"case":route,"width":width,"notch":safe.simulate_notch,"seed":19,"level":level_id,"enemy":id,"path":str(boss.scene_file_path),"interventions":interventions,"events":events,"states":transitions,"sign_changes":sign_changes,"max_warning_count":max_warning_count,"total_player_damage":known_damage,"samples":samples,"visible_changes":cue_timeline,"screens":screenshots,"formal_sha256":FileAccess.get_sha256(trace_path),"faults":faults}
	var result := FileAccess.open(output.path_join(stem+".json"),FileAccess.WRITE)
	result.store_line(JSON.stringify(raw))
	result.close()
	print("BOSS_CUE ",stem," ",interventions," damage=",known_damage," warnings=",max_warning_count," faults=",faults)
	game.queue_free()
	for i in 4:
		await process_frame
	quit(0 if faults.is_empty() else 2)
