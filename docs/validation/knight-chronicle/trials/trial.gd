extends SceneTree
## Genuine wave lifecycle. Targetable enemies are dispatched early and the player
## is downed at specified boundaries. No writing spawner progress or waving signals.

var flow: Node
var game: Node
var timings: Array[Dictionary] = []
var rows: Array[Dictionary] = []
var downs: Array[Dictionary] = []
var checks: Array[String] = []
var selected: Array = []
var out: String
var scenario: String
var prior: int
var current := 0
var kills := 0
var epoch := 0
var picture_due := -1
var pictures: Array[Dictionary] = []
var test_seed := 7391


func _initialize() -> void:
	run.call_deferred()


func frames(count: int) -> void:
	for i in count:
		await process_frame


func require(value: bool, detail: String) -> void:
	if not value:
		checks.append(detail)


func read_hud(kind: String, index: int) -> void:
	if not is_instance_valid(flow) or not is_instance_valid(flow.get_hud()):
		return
	var hud: Control = flow.get_hud()
	var session: Node = flow.get_session()
	rows.append({
		"event": kind, "index": index, "attempt": epoch,
		"current": current, "cleared": int(session.waves_cleared),
		"hud_wave": str(hud.wave_label.text), "hud_best": str(hud.best_label.text),
		"counters_visible": hud.best_label.is_visible_in_tree() and hud.wave_label.is_visible_in_tree(),
		"banners": Array(hud.banner_texts()), "announced_record": bool(hud.get("_endless_record_shown")),
		"disk_best": flow.save_store.read().get("endless_best", -1),
	})
	require(int(session.waves_cleared) == (index if kind == "clear" else index - 1) or kind == "revive",
		"Wrong credited wave at %s %s" % [kind, index])
	if scenario != "story":
		require(rows.back().disk_best == maxi(prior, int(session.waves_cleared)), "Save disagrees at %s %s" % [kind,index])


func wave_start(index: int, total: int) -> void:
	current = index
	timings.append({"event": "start", "index": index, "total": total, "tick": Engine.get_physics_frames(), "attempt": epoch})
	read_hud.call_deferred("start", index)


func wave_clear(index: int) -> void:
	timings.append({"event": "clear", "index": index, "tick": Engine.get_physics_frames(), "attempt": epoch})
	read_hud.call_deferred("clear", index)
	if scenario == "tie" and index == 4:
		picture_due = Engine.get_physics_frames() + 66


func drive_waves(target: int) -> bool:
	for tick in 6500:
		await process_frame
		if picture_due >= 0 and Engine.get_physics_frames() >= picture_due:
			picture_due = -1
			snap("cleared-four")
		if current >= target:
			# A single idle frame lets deferred observers read the completed signal chain.
			await frames(1)
			return true
		for dialog in get_nodes_in_group(&"dialogue_box"):
			if dialog.is_active():
				dialog.skip()
		if flow.is_choice_open():
			if flow.is_event_open():
				selected.append(["event", str(flow.get_open_event_id())])
				flow.choose_event(0)
			elif is_instance_valid(flow.get_trick_choice()) and flow.get_trick_choice().visible:
				var picker: Node = flow.get_trick_choice()
				if not picker.get("_ids").is_empty():
					selected.append(["trick", str(picker.get("_ids")[0])])
					picker.choose(0)
			continue
		for who in get_nodes_in_group(&"enemy"):
			if who.has_method(&"is_targetable") and who.is_targetable():
				who.take_damage(9999)
				kills += 1
	checks.append("Timed out waiting for wave %d" % target)
	return false


func snap(name: String) -> void:
	var hud: Control = flow.get_hud()
	var panel: Control = hud.banner
	var rect: Rect2 = root.get_final_transform() * hud.best_label.get_global_rect()
	var damage_values: Array[int] = []
	for number in get_nodes_in_group(&"damage_number"):
		if number.is_visible_in_tree() and not number.is_queued_for_deletion():
			damage_values.append(int(number.value))
	pictures.append({"id": name, "damage_values": damage_values, "current": current, "cleared": flow.get_session().waves_cleared,
		"best_rect_px": [rect.position.x, rect.position.y, rect.size.x, rect.size.y],
		"best": hud.best_label.text, "banner_visible": panel.is_visible_in_tree(),
		"banner_text": hud.banner_label.text, "banner_opacity": snappedf(panel.modulate.a, .001),
		"choice": flow.is_choice_open(), "pause": flow.get_pause_screen().is_visible_in_tree()})
	if DisplayServer.get_name() == "headless":
		return
	RenderingServer.force_draw(false)
	var picture := root.get_texture().get_image()
	require(picture != null and picture.get_size() == root.size, "Invalid native image")
	if picture != null:
		require(picture.save_png(out.path_join(name + ".png")) == OK, "Failed to save image")


func click(button: Button) -> void:
	require(button != null and button.is_visible_in_tree() and not button.disabled, "Invisible action")
	if not is_instance_valid(button):
		return
	var at := button.get_global_rect().get_center()
	for down in [true, false]:
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		press.position = at
		press.global_position = at
		press.pressed = down
		root.push_input(press, true)
	await frames(2)


func down(at_clear: int, action: String, want_revival: bool) -> bool:
	var who: Node = flow.get_session().get_player()
	# The second down waits for production revive invulnerability to wear off.
	for frame in 300:
		if who.invuln_left <= 0 and not who.abilities.is_invulnerable():
			break
		await process_frame
	who.take_damage(99999)
	var screen: Control
	for frame in 220:
		await process_frame
		screen = flow.get_screen()
		if is_instance_valid(screen) and screen.scene_file_path == "res://ui/screens/failure.tscn":
			break
	if not is_instance_valid(screen) or screen.scene_file_path != "res://ui/screens/failure.tscn":
		checks.append("No failure scene at wave %d" % current)
		return false
	await frames(20)
	var result: Dictionary = flow.get_last_result().duplicate(true)
	var saved: Dictionary = flow.save_store.read()
	var row := {
		"result": result, "wallet": game.snacks, "disk_best": saved.endless_best,
		"save_sha256": FileAccess.get_sha256(flow.save_path),
		"action": action, "counter_before_action": flow.get_session().waves_cleared,
	}
	downs.append(row)
	require(result.endless_wave == at_clear, "Incorrect final waves")
	require(result.endless_best == maxi(prior, at_clear), "Incorrect settled personal best")
	require(result.endless_previous_best == prior, "Previous personal best changed during run")
	require(result.endless_new_best == (at_clear > prior), "Incorrect new record flag")
	require(result.can_revive == want_revival and saved.endless_best == result.endless_best, "Unexpected revive or saved value")
	if action == "revive_button" or action == "retry_button":
		if action == "retry_button":
			epoch += 1
			current = 0
		var hud_before: Node = flow.get_hud()
		var cost := int(result.revive_cost)
		var wallet := int(game.snacks)
		await click(screen.get(action) as Button)
		for frame in 220:
			if not flow.is_switching() and flow.get_screen() == null and is_instance_valid(flow.get_session()) and flow.get_session().state == flow.get_session().State.PLAYING:
				break
			await process_frame
		if action == "revive_button":
			row["same_hud"] = is_instance_valid(hud_before) and flow.get_hud() == hud_before
			row["wallet_after"] = game.snacks
			require(row.same_hud and game.snacks == wallet - cost, "Revive did not resume the same trial at its cost")
			read_hud("revive", current)
		else:
			prior = int(result.endless_best)
			require(await drive_waves(1), "Retry did not start")
	return true


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 3:
		quit(2)
		return
	scenario = args[0]
	var width := int(args[1])
	out = args[2]
	var profile := OS.get_environment("XDG_DATA_HOME")
	if scenario not in ["first", "tie", "record", "story"] or width not in [360,390] or not out.is_absolute_path() or not profile.is_absolute_path() or not OS.get_user_data_dir().begins_with(profile + "/"):
		quit(2)
		return
	seed(test_seed)
	load("res://game/combat/loot.gd").seed_rng(test_seed + 1)
	root.size = Vector2i(360,640) if width == 360 else Vector2i(390,844)
	load("res://core/safe_area.gd").simulate_notch = width == 390
	TranslationServer.set_locale("zh_TW")
	await frames(3)
	game = root.get_node("GameState")
	flow = load("res://game/flow/main.tscn").instantiate()
	flow.rng_seed = test_seed
	flow.save_path = "user://trial-%s.json" % scenario
	if FileAccess.file_exists(flow.save_path):
		quit(2)
		return
	root.add_child(flow)
	await frames(5)
	prior = 0 if scenario == "first" else 3
	var original_prior := prior
	game.endless_best = prior
	game.snacks = 250
	game.sound_on = false
	game.music_on = false
	game.haptics_on = false
	game.tutorial_done = true
	game.guard_lesson_done = true
	game.chapter_cleared = true
	game.chapters_cleared = 1
	var bus := root.get_node("EventBus")
	bus.wave_started.connect(wave_start)
	bus.wave_cleared.connect(wave_clear)
	if scenario == "story":
		game.mode = &"story"
		flow.call("_start_level", 0, false)
		await drive_waves(2)
		require(rows.size() >= 3 and not rows.back().counters_visible, "Story must hide trial counters")
	else:
		flow.start_endless()
		match scenario:
			"first":
				if await drive_waves(1) and await down(0, "revive_button", true):
					if await drive_waves(2):
						await down(1, "retry_button", false)
			"tie":
				if await drive_waves(4):
					# Hold the actual opening for some frames so the battle banner is opaque.
					await frames(29)
					snap("entered-four")
					if await down(3, "revive_button", true) and await drive_waves(5):
						await down(4, "retry_button", false)
			"record":
				if await drive_waves(5) and await down(4, "revive_button", true):
					if await drive_waves(6):
						await down(5, "retry_button", false)
	await frames(2)
	var summary := {
		"case": scenario, "prior": original_prior, "seed": test_seed, "size":[root.size.x,root.size.y],
		"engine": Engine.get_version_info().string, "display": DisplayServer.get_name(),
		"renderer": RenderingServer.get_video_adapter_name(), "forced_enemy_dispatches": kills,
		"wave_events": timings, "observations": rows, "choices": selected, "downs": downs, "pictures": pictures, "errors": checks,
	}
	var file := FileAccess.open(out.path_join("replay.json"), FileAccess.WRITE)
	file.store_line(JSON.stringify(summary))
	file.close()
	bus.wave_started.disconnect(wave_start)
	bus.wave_cleared.disconnect(wave_clear)
	flow.queue_free()
	await frames(8)
	print("TRIAL_REPLAY ", scenario, " ", rows.size(), " ", downs.size(), " ", checks)
	quit(0 if checks.is_empty() else 1)
