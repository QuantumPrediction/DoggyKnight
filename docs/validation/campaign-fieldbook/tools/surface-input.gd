extends SceneTree
## Exercise ordinary title, class picker and prologue using actual input and isolated disk saves.
var output: String
var traces: Array[Dictionary] = []
var notes: Array[String] = []

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await process_frame

func key(code: Key, pressed: bool, backwards := false, echo := false) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	ev.shift_pressed = backwards
	ev.echo = echo
	root.push_input(ev, true)

func stroke(code: Key, backwards := false) -> void:
	for down in [true, false]:
		key(code, down, backwards)
		await frames(2)

func pad(button: JoyButton) -> void:
	for down in [true, false]:
		var ev := InputEventJoypadButton.new()
		ev.button_index = button
		ev.pressed = down
		root.push_input(ev, true)
		await frames(2)

func mouse(control: Control) -> void:
	var at := control.get_global_transform_with_canvas() * (control.size * 0.5)
	var move := InputEventMouseMotion.new()
	move.position = at
	move.global_position = at
	root.push_input(move, true)
	await frames(2)
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		ev.pressed = down
		ev.position = at
		ev.global_position = at
		root.push_input(ev, true)
		await frames(2)

func touch(control: Control) -> void:
	var at := root.get_final_transform() * (control.get_global_transform_with_canvas() * (control.size * 0.5))
	for down in [true, false]:
		var ev := InputEventScreenTouch.new()
		ev.pressed = down
		ev.position = at
		Input.parse_input_event(ev)
		Input.flush_buffered_events()
		await frames(2)

func capture(name: String) -> String:
	RenderingServer.force_draw(false)
	var texture := root.get_texture().get_image()
	var path := output.path_join(name + ".png")
	if texture == null or texture.get_size() != root.size or texture.save_png(path) != OK:
		notes.append("capture " + name)
		return ""
	return FileAccess.get_sha256(path)

func flow_for(suffix: String, cleared := false) -> Node:
	var game: Node = load("res://game/flow/main.tscn").instantiate()
	var path := "user://" + suffix + ".json"
	var disk: RefCounted = load("res://game/flow/save_store.gd").new(path)
	disk.write_data({"chapter": 1, "chapter_cleared": cleared, "chapters_cleared": int(cleared), "story_seen": {}})
	game.set("save_path", path)
	root.add_child(game)
	await frames(90)
	return game

func classes(size: Vector2i, endless: bool) -> Dictionary:
	var game := await flow_for("class-%s-%s" % [size.x, endless], endless)
	var title: Control = game.get_screen()
	var entry: Button = title.get("endless_button" if endless else "new_game_button")
	await mouse(entry)
	var sheet: Control = title.get_class_select()
	var row := {"entry": entry.text, "role_facts": [], "forward_outside": [], "reverse_outside": 0,
		"journal_over_picker": false}
	if sheet == null:
		notes.append("class launch " + str(size.x))
		game.free()
		return row
	for tab: Button in sheet.get("choices"):
		await mouse(tab)
		var paint: Texture2D = sheet.get("_portrait").texture
		row.role_facts.append([sheet.get("selected"), sheet.get("_vigor").text, sheet.get("_range").text,
			sheet.get("_ultimate").text, paint.resource_path.get_file()])
	var tabs: Array = sheet.get("choices")
	await mouse(tabs[0])
	if not endless:
		for i in 12:
			await stroke(KEY_TAB, true)
			var owner := root.gui_get_focus_owner()
			if owner == null or not sheet.is_ancestor_of(owner):
				row.reverse_outside += 1
		await mouse(tabs[0])
		var journal: Button = title.find_child("ArtGalleryButton", true, false)
		for i in range(1, 25):
			await stroke(KEY_TAB)
			var owner := root.gui_get_focus_owner()
			if owner == null or not sheet.is_ancestor_of(owner):
				row.forward_outside.append(i)
			if owner == journal:
				await stroke(KEY_ENTER)
				var book: CanvasLayer = title.get("_journal")
				row.journal_over_picker = is_instance_valid(book) and book.visible and sheet.is_visible_in_tree()
				break
		row["frame"] = capture("class-%d" % size.x)
		if row.journal_over_picker:
			await stroke(KEY_ESCAPE)
		await mouse(tabs[0])
	await stroke(KEY_RIGHT)
	await stroke(KEY_ENTER)
	row["key_choice"] = sheet.get("selected")
	await pad(JOY_BUTTON_DPAD_RIGHT)
	await pad(JOY_BUTTON_A)
	row["pad_choice"] = sheet.get("selected")
	if endless:
		await pad(JOY_BUTTON_B)
	else:
		await stroke(KEY_ESCAPE)
	row["cancelled"] = title.get_class_select() == null
	row["focus_restored"] = root.gui_get_focus_owner() == entry
	row["quit_dialog"] = game.get_quit_dialog() != null
	game.free()
	await frames(3)
	return row

func settle(box: Node) -> void:
	for i in 320:
		if not box.is_active() or (not box.is_typing() and box.get("_since_line") > 0.2):
			return
		await process_frame

func story(size: Vector2i) -> Dictionary:
	var game := await flow_for("story-%d" % size.x)
	var title: Control = game.get_screen()
	await mouse(title.get("new_game_button"))
	var chooser: Control = title.get_class_select()
	await mouse(chooser.get("confirm_button"))
	var box: Node = game.get_dialogue_box()
	for i in 240:
		await process_frame
		if box.is_active() and not box.is_typing():
			break
	var row := {"story": str(game.get_story_id()), "page": box.get("_index"), "frame": capture("story-%d" % size.x)}
	if not box.is_active() or box.is_typing():
		notes.append("first complete prologue line " + str(size.x))
	else:
		key(KEY_ENTER, false)
		row["orphan_release"] = box.get("_index")
		key(KEY_ENTER, true)
		for i in 3:
			await frames(12)
			key(KEY_ENTER, true, false, true)
		row["hold"] = box.get("_index")
		key(KEY_ENTER, false)
		await frames(14)
		row["enter"] = box.get("_index")
		row["typing_before_confirm"] = box.is_typing()
		await stroke(KEY_SPACE)
		row["reveal"] = box.get("_index")
		row["typing_after_confirm"] = box.is_typing()
		await settle(box)
		await stroke(KEY_SPACE)
		row["space"] = box.get("_index")
		await settle(box)
		await pad(JOY_BUTTON_A)
		row["pad_a"] = box.get("_index")
		await settle(box)
		await mouse(box.get("_panel"))
		row["pointer"] = box.get("_index")
		await settle(box)
		var eligible := Time.get_ticks_msec() + 125
		while Time.get_ticks_msec() < eligible:
			await process_frame
		await touch(box.get("_panel"))
		row["touch"] = box.get("_index")
		await settle(box)
		await stroke(KEY_TAB)
		row["focus_skip"] = root.gui_get_focus_owner() == box.get("_skip")
		await stroke(KEY_ENTER)
		row["prologue_completed"] = root.get_node("GameState").story_seen.has(&"prologue")
	game.free()
	await frames(3)
	return row

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path() or not OS.get_user_data_dir().begins_with(OS.get_environment("XDG_DATA_HOME") + "/"):
		quit(2)
		return
	output = args[0]
	TranslationServer.set_locale("zh_TW")
	var safe: Script = load("res://core/safe_area.gd")
	for size: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]:
		root.size = size
		safe.simulate_notch = size.x == 390
		await frames(3)
		var ordinary := await classes(size, false)
		var endless := await classes(size, true)
		var narrative := await story(size)
		traces.append({"size": [size.x, size.y], "notch": safe.simulate_notch, "selection": ordinary,
			"endless_selection": endless, "prologue": narrative})
	safe.simulate_notch = false
	var f := FileAccess.open(output.path_join("inputs.json"), FileAccess.WRITE)
	f.store_line(JSON.stringify({"engine": Engine.get_version_info().string, "display": DisplayServer.get_name(), "cases": traces, "errors": notes}, "  "))
	f.close()
	print("SURFACE_INPUT ",traces.size()," errors ",notes)
	quit(0 if notes.is_empty() else 1)

