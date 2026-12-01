extends SceneTree
## Read-only probe run against the shipped PCK. An isolated fresh knight enters through
## the real title/class buttons. Like test_real_flow.gd, fast-defeat targetable enemies.
## All currency awards, result presentation and bank saves run in production code.

var flow: Node
var state: Node
var notes: Array[String] = []
var observations: Array[Dictionary] = []
var kills_forced := 0

func _initialize() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await process_frame

func click(button: Button) -> void:
	var at := button.get_global_rect().get_center()
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.pressed = pressed
		ev.position = at
		ev.global_position = at
		root.push_input(ev, true)
		await frames(2)

func wheel(point: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_WHEEL_DOWN
		event.position = point
		event.global_position = point
		event.pressed = pressed
		root.push_input(event, true)
		await frames(2)

func clear_room(id: String) -> bool:
	for tick in 14000:
		await process_frame
		var s := flow.get_screen() as Control
		if is_instance_valid(s) and s.scene_file_path == "res://ui/screens/results.tscn" and str(flow.get_last_result().get("level_id","")) == id:
			return true
		var skipped := false
		for dialogue in get_nodes_in_group(&"dialogue_box"):
			if dialogue.has_method(&"is_active") and dialogue.call(&"is_active"):
				dialogue.call(&"skip")
				skipped = true
				break
		if skipped:
			continue
		if flow.is_choice_open():
			var picker: Node = flow.get_trick_choice()
			if is_instance_valid(picker) and picker.visible:
				picker.call(&"choose", 0)
			continue
		for enemy in get_nodes_in_group(&"enemy"):
			if enemy.has_method(&"is_targetable") and enemy.call(&"is_targetable"):
				enemy.call(&"take_damage", 9999)
				kills_forced += 1
	notes.append("Did not reach report " + id + " at flow state " + str(flow.state))
	return false

func texts(screen: Node) -> Array[String]:
	var lines: Array[String] = []
	for child in screen.find_children("*","",true,false):
		if (child is Label or child is Button or child is RichTextLabel) and child.is_visible_in_tree() and not child.text.is_empty():
			lines.append(child.text)
	return lines

func box(r: Rect2) -> Array:
	return [snappedf(r.position.x,.01),snappedf(r.position.y,.01),snappedf(r.size.x,.01),snappedf(r.size.y,.01)]

func read_room(id: String, initial_bank: int) -> void:
	var screen := flow.get_screen() as Control
	var raw: Dictionary = flow.get_last_result()
	var hud: Node = flow.get_hud()
	var scroll := screen.find_child("ReportScroll",true,false) as ScrollContainer
	var camp_footer := screen.get("footer_label") as Label
	var lines := texts(screen)
	var annotated: Array[String] = []
	for line in lines:
		if "零食" in line or "餅乾" in line:
			annotated.append(line)
	var icons: Array[String] = []
	for image in screen.find_children("*","TextureRect",true,false):
		if image.is_visible_in_tree() and image.texture != null and "snack" in image.texture.resource_path:
			icons.append(image.texture.resource_path)
	var readback: Dictionary = flow.save_store.read()
	var check := {
		"level": id, "stars": raw.stars, "kills": raw.kills,
		"entry_balance": initial_bank, "gross_earned": raw.snacks_earned, "clear_bonus_included": raw.snack_bonus,
		"result_balance": raw.snacks, "bank": state.snacks, "save": readback.get("snacks",-1),
		"equipment": raw.equipment_reward, "results_text": lines, "snack_lines": annotated, "snack_icon_resources": icons,
		"separate_hud": {"instanced":is_instance_valid(hud)}, "report_scroll_offset":scroll.scroll_vertical,
		"first_report_view":box(scroll.get_global_rect()), "footer":box(camp_footer.get_global_rect()),
		"footer_first_view_contained":scroll.get_global_rect().encloses(camp_footer.get_global_rect()),
		"continue_text":screen.continue_button.text, "continue_rect":box(screen.continue_button.get_global_rect())
	}
	if is_instance_valid(hud):
		check.separate_hud["snack_label"] = hud.snack_label.text
		check.separate_hud["visible_in_tree"] = hud.snack_label.is_visible_in_tree()
		check.separate_hud["balance_rect"] = box(hud.snack_label.get_global_rect())
	for i in 5:
		await wheel(scroll.get_global_rect().get_center())
	check["after_five_wheels"] = {"offset":scroll.scroll_vertical, "footer_fully_in_view":scroll.get_global_rect().encloses(camp_footer.get_global_rect()), "continue_rect":box(screen.continue_button.get_global_rect())}
	if initial_bank + int(raw.snacks_earned) != state.snacks or int(readback.get("snacks",-1)) != state.snacks or raw.snacks != state.snacks:
		notes.append("Unbalanced result " + id)
	observations.append(check)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2: quit(2); return
	var profile := OS.get_environment("XDG_DATA_HOME")
	if not profile.is_absolute_path() or not OS.get_user_data_dir().begins_with(profile + "/"): quit(2); return
	var width := int(args[0])
	if width not in [360,390]: quit(2); return
	seed(47)
	TranslationServer.set_locale("zh_TW")
	root.size = Vector2i(360,640) if width == 360 else Vector2i(390,844)
	var safe = load("res://core/safe_area.gd")
	safe.simulate_notch = width == 390
	await frames(3)
	state = root.get_node("GameState")
	state.sound_on = false
	state.music_on = false
	state.haptics_on = false
	flow = load("res://game/flow/main.tscn").instantiate()
	flow.rng_seed = 47
	flow.save_path = "user://opening-rewards.json"
	if FileAccess.file_exists(flow.save_path): quit(2); return
	root.add_child(flow)
	await frames(80)
	var title := flow.get_screen() as Control
	await click(title.new_game_button)
	await frames(40)
	var classes: Node = title.get("_class_select")
	if not is_instance_valid(classes):
		push_error("Real class button did not open")
		quit(2)
		return
	await click(classes.confirm_button)
	var bank_before: int = state.snacks
	for id: String in ["1-1","1-2"]:
		if not await clear_room(id): break
		await frames(180)
		await read_room(id,bank_before)
		bank_before = state.snacks
		await click(flow.get_screen().continue_button)
	await frames(130)
	var camp: Node = flow.get_camp()
	var camp_open := is_instance_valid(camp) and camp.scene_file_path == "res://game/camp/camp.tscn"
	if not camp_open: notes.append("Camp not reached through room 1-2 button")
	var report := {
		"engine":Engine.get_version_info().string, "locale":TranslationServer.get_locale(),
		"physical":[root.size.x,root.size.y], "logical_safe":box(safe.get_safe_rect()), "notch":safe.simulate_notch,
		"seed":47,"entry":"real title and knight confirm mouse button events", "rooms":observations,
		"policy":"skip production dialogue; first offer; instant 9999 damage to targetable enemies as in test_real_flow.gd",
		"forced_damage_calls":kills_forced, "camp_reached_via_continue":camp_open, "notes":notes
	}
	var f := FileAccess.open(args[1],FileAccess.WRITE)
	f.store_line(JSON.stringify(report,"  "))
	f.close()
	flow.queue_free()
	await frames(8)
	print("OPENING_REWARDS ",width," ",observations.size()," rooms, ",notes)
	quit(0 if notes.is_empty() else 2)
