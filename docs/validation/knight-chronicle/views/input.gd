extends SceneTree
## Identical ordinary-input capture against both exported packs. Fixtures seed existing saves.
var output: String
var problems: Array[String] = []
var cases: Array[Dictionary] = []

func _initialize() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await process_frame

func key_event(code: Key, down: bool, shift := false) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	e.shift_pressed = shift
	root.push_input(e, true)

func stroke(code: Key, shift := false) -> void:
	key_event(code, true, shift)
	await frames(2)
	key_event(code, false, shift)
	await frames(2)

func pad(button: JoyButton) -> void:
	for down in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = button
		e.pressed = down
		root.push_input(e, true)
		await frames(2)

func point(e_at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	e.pressed = down
	e.position = e_at
	e.global_position = e_at
	root.push_input(e, true)

func click(control: Control) -> void:
	if not is_instance_valid(control) or not control.is_visible_in_tree():
		problems.append("Attempted to click an absent control")
		return
	var pos := control.get_global_transform_with_canvas() * (control.size * 0.5)
	var m := InputEventMouseMotion.new()
	m.position = pos
	m.global_position = pos
	root.push_input(m, true)
	for down in [true, false]:
		point(pos, down)
		await frames(2)

func capture(id: String) -> Dictionary:
	RenderingServer.force_draw(false)
	var pixels := root.get_texture().get_image()
	var name := "%d-%s.png" % [root.size.x, id]
	var path := output.path_join(name)
	if pixels == null or pixels.get_size() != root.size or pixels.save_png(path) != OK:
		problems.append("Image " + name)
		return {}
	return {"name": name, "sha256": FileAccess.get_sha256(path)}

func make_flow(id: String, data: Dictionary) -> Node:
	var path := "user://%s-%d.json" % [id, root.size.x]
	var disk: RefCounted = load("res://game/flow/save_store.gd").new(path)
	if not disk.write_data(data):
		problems.append("Save fixture " + id)
	var flow: Node = load("res://game/flow/main.tscn").instantiate()
	flow.save_path = path
	flow.rng_seed = 47
	root.add_child(flow)
	await frames(70)
	return flow

func qrect(rect: Rect2) -> Array:
	return [snappedf(rect.position.x, 0.001), snappedf(rect.position.y, 0.001),
		snappedf(rect.size.x, 0.001), snappedf(rect.size.y, 0.001)]

func focus_name() -> String:
	var current := root.gui_get_focus_owner()
	return str(current.name) if current else ""

func visible_text(surface: Control) -> Array:
	var labels: Array = []
	for n: Node in surface.find_children("*", "Label", true, false):
		var t := n as Label
		if t.is_visible_in_tree() and not t.text.is_empty():
			labels.append([t.text, t.get_theme_font_size("font_size"), qrect(t.get_global_rect())])
	return labels

func hint(pause: Control) -> String:
	var caption := pause.find_child("ControlHint", true, false) as Label
	return caption.text if caption else ""

func pose_images(guide: Control) -> Array:
	var plate := guide.find_child("CuePlates", true, false)
	var poses: Array = []
	if plate:
		for part: Node in plate.get_children():
			var tex := (part as TextureRect).texture
			if tex is AtlasTexture:
				var atlas := tex as AtlasTexture
				poses.append([atlas.atlas.resource_path.get_file(), qrect(atlas.region)])
			else:
				poses.append(tex.resource_path if tex else "")
	return poses

func button_data(button: Button) -> Dictionary:
	var result := {"text": button.text, "name": str(button.name), "rect": qrect(button.get_global_rect()),
		"font": button.get_theme_font_size("font_size"), "accessible": button.accessibility_name}
	var art := button.icon
	if art:
		var image := art.get_image()
		if image:
			var hash := HashingContext.new()
			hash.start(HashingContext.HASH_SHA256)
			hash.update(image.get_data())
			result["icon_rgba_sha256"] = hash.finish().hex_encode()
		result["icon_width"] = button.get_theme_constant("icon_max_width")
	return result

func battle_state(game: Node) -> Dictionary:
	var session: Node = game.get_session()
	var player: Node2D = session.get_player()
	return {"time_sec": snappedf(session.time_sec, 0.000001), "waves_cleared": session.waves_cleared,
		"kills": session.kills, "damage_taken": session.damage_taken, "position": [player.position.x, player.position.y]}

func pause_view() -> Dictionary:
	var game := await make_flow("settings", {"level_index": 1, "chapter": 1, "hero_class": "archer",
		"story_seen": {"prologue": true, "l2_before": true}, "sound_on": true, "music_on": true,
		"haptics_on": true, "tutorial_seen": true})
	var title: Control = game.get_screen()
	await click(title.get("continue_button"))
	for i in 260:
		var box: Node = game.get_dialogue_box()
		if game.state == 7 and box.is_active() and box._skip.is_visible_in_tree():
			await click(box._skip)
		if game.state == 2 and game.get_session() != null and game.get_session().state == 1:
			break
		await process_frame
	await frames(105)
	if game.state != 2:
		problems.append("Continue into 1-2, actual state " + str(game.state))
		game.free()
		return {}
	var pause: Control = game.get_pause_screen()
	var state := root.get_node("GameState")
	var music := root.get_node("Music")
	var actions: Array = [pause.resume_button, pause.sound_button, pause.music_button,
		pause.haptics_button, pause._guide_button, pause.title_button]
	var rects: Array = []
	key_event(KEY_ESCAPE, true)
	if not pause.is_visible_in_tree():
		problems.append("Esc did not open campaign pause")
	for i in 24:
		var snap: Array = []
		for button: Button in actions:
			snap.append(qrect(button.get_global_rect()))
		rects.append(snap)
		if i == 1:
			key_event(KEY_ESCAPE, false)
		await process_frame
	var result := {"level": str(game.get_session().level.id), "role": str(state.hero_class),
		"first_24_button_rects": rects, "initial_focus": focus_name(), "ducked": music.is_ducked(),
		"pause": capture("pause"), "labels": visible_text(pause._menu), "on": [], "off": [],
		"guide_replays": [], "guide_back": {}, "muted": {}}
	result["input_hints"] = {"keyboard": hint(pause)}
	await pad(JOY_BUTTON_DPAD_DOWN)
	result.input_hints["pad"] = hint(pause)
	result["pad_down_focus"] = focus_name()
	var contact := InputEventScreenTouch.new()
	contact.index = 0
	contact.device = 5
	contact.position = Vector2(1, 1)
	for down in [true, false]:
		contact.pressed = down
		root.push_input(contact, true)
		await frames(2)
	result.input_hints["touch"] = hint(pause)
	await stroke(KEY_TAB)
	result.input_hints["keyboard_again"] = hint(pause)
	var outside := 0
	for i in 12:
		await stroke(KEY_TAB, i >= 6)
		var owner := root.gui_get_focus_owner()
		if owner == null or not pause._menu.is_ancestor_of(owner):
			outside += 1
	result["tab_outside"] = outside
	var toggles: Array = [pause.sound_button, pause.music_button, pause.haptics_button]
	for b: Button in toggles:
		result.on.append(button_data(b))
		await click(b)
	await frames(30)
	for b: Button in toggles:
		result.off.append(button_data(b))
	result["all_off"] = [state.sound_on, state.music_on, state.haptics_on]
	result["music_off_playing"] = music.is_playing()
	result["paused_off"] = capture("settings-off")
	await click(pause._guide_button)
	await frames(15)
	var guide: Control = pause._guide
	result.muted = {"visible": guide.is_visible_in_tree(), "focus": focus_name(),
		"disabled": [guide._buttons[0].disabled, guide._buttons[1].disabled],
		"labels": visible_text(guide)}
	result.muted["cards"] = []
	for b: Button in guide._buttons:
		await click(b)
		result.muted.cards.append({"labels": visible_text(guide), "poses": pose_images(guide), "playing": guide._preview.playing})
	await click(guide._back)
	for b: Button in toggles:
		await click(b)
	await frames(15)
	await click(pause._guide_button)
	await frames(4)
	for b: Button in guide._buttons:
		await click(b)
		var player: AudioStreamPlayer = guide._preview
		var stream := player.stream
		var sound: String = stream.resource_path.get_file() if stream else ""
		result.guide_replays.append({"cue": str(b.name), "resource": sound, "playing": player.playing,
			"gain_db": player.volume_db, "poses": pose_images(guide), "labels": visible_text(guide)})
	result["guide"] = capture("sound-guide")
	result["before_guide_back"] = battle_state(game)
	await stroke(KEY_ESCAPE)
	await frames(10)
	result["after_guide_back"] = battle_state(game)
	result.guide_back = {"pause_visible": pause.visible, "guide_visible": guide.is_visible_in_tree(),
		"focus": focus_name(), "ducked": music.is_ducked(), "guide_audio_playing": guide._preview.playing}
	if not pause.visible:
		await stroke(KEY_ESCAPE)
		await frames(15)
	await click(pause._guide_button)
	await frames(3)
	await pad(JOY_BUTTON_B)
	result["pad_back"] = {"pause": pause.visible, "guide": guide.is_visible_in_tree(), "focus": focus_name()}
	if guide.is_visible_in_tree():
		await click(guide._back)
	if pause.visible:
		await stroke(KEY_ESCAPE)
		await frames(10)
	result["resumed"] = game.state == 2 and not pause.visible
	result["all_on"] = [state.sound_on, state.music_on, state.haptics_on]
	await stroke(KEY_ESCAPE)
	await frames(15)
	for b: Button in toggles:
		await click(b)
	await click(pause.resume_button)
	await frames(12)
	var store: RefCounted = load("res://game/flow/save_store.gd").new(game.save_path)
	var saved: Dictionary = store.read()
	result["disk_off"] = [saved.get("sound_on"), saved.get("music_on"), saved.get("haptics_on")]
	result["saved_chapter_level_role"] = [saved.get("chapter"), saved.get("level_index"), saved.get("hero_class")]
	game.free()
	await frames(4)
	return result

func difficulty_view() -> Dictionary:
	var game := await make_flow("modes", {"chapter": 1, "level_index": 1, "chapter_cleared": true,
		"chapters_cleared": 1, "best_stars": {"2-1": 3, "2-2": 2, "2-1:hard": 1, "1-1": 3}})
	var title: Control = game.get_screen()
	await click(title.new_game_button)
	var picker: Control = title.get_class_select()
	await click(picker.choices[1])
	await click(picker.confirm_button)
	var rects: Array = []
	for i in 20:
		rects.append([qrect(title.normal_button.get_global_rect()), qrect(title.hard_button.get_global_rect())])
		await process_frame
	var box: Control = title.difficulty_panel
	var result := {"open": box.visible, "initial_focus": focus_name(), "chapter": title.chosen_chapter(),
		"opening_rects": rects, "labels": visible_text(box), "sheet": capture("difficulty"),
		"logo_over_briefing": title.get_node("Logo").is_visible_in_tree(),
		"normal": button_data(title.normal_button), "hard": button_data(title.hard_button), "outside": 0}
	for i in 9:
		await stroke(KEY_TAB)
		var focused := root.gui_get_focus_owner()
		if focused == null or not box.is_ancestor_of(focused):
			result.outside += 1
	await stroke(KEY_ESCAPE)
	await frames(15)
	result["back_closed"] = not box.visible
	result["back_focus"] = focus_name()
	result["class_reopened"] = title.get_class_select() != null
	if box.visible:
		await click(title.back_button)
		await frames(12)
	result["after_dismiss_focus"] = focus_name()
	result["logo_after_dismiss"] = title.get_node("Logo").is_visible_in_tree()
	game.free()
	await frames(4)
	return result

func credit_view() -> Dictionary:
	var data := {"chapter": 6, "chapters_cleared": 6, "chapter_cleared": true, "chapter_departure": 6,
		"story_seen": {"c6_teaser": true, "c6l6_after": true}}
	var game := await make_flow("ending", data)
	await click(game.get_screen().continue_button)
	var credits: Control
	for i in 160:
		await process_frame
		credits = game.get_credits()
		if credits != null:
			break
	if credits == null:
		problems.append("Credits unreachable via continue completed campaign")
		game.free()
		return {}
	await frames(20)
	var scroll: ScrollContainer = credits.scroll
	var result := {"entry_focus": focus_name(), "sheet": capture("credits"), "close": button_data(credits.close_button),
		"visible_controls": [], "level": game.get_reached_level(), "first_view": [], "hold": []}
	for item: Node in credits.find_children("*", "BaseButton", true, false):
		var b := item as Button
		if b and b.is_visible_in_tree():
			result.visible_controls.append(button_data(b))
	var view_rect := scroll.get_global_rect()
	var all_text: String = credits.get_all_text()
	result["license_checks"] = [all_text.contains("SIL OPEN FONT LICENSE"), all_text.contains("Godot Engine"),
		all_text.contains("Noto Serif CJK TC"), all_text.contains("OpenAI GPT Image")]
	for item: Node in credits.content.find_children("*", "Label", true, false):
		var l := item as Label
		if l.is_visible_in_tree() and l.get_global_rect().intersects(view_rect):
			result.first_view.append(l.text)
	result["page_down_before"] = scroll.scroll_vertical
	await stroke(KEY_PAGEDOWN)
	result["page_down_after"] = scroll.scroll_vertical
	await stroke(KEY_HOME)
	result["pad_page_before"] = scroll.scroll_vertical
	await pad(JOY_BUTTON_RIGHT_SHOULDER)
	result["pad_page_after"] = scroll.scroll_vertical
	await pad(JOY_BUTTON_LEFT_SHOULDER)
	result["pad_page_return"] = scroll.scroll_vertical
	await stroke(KEY_HOME)
	var hold_point := scroll.get_global_transform_with_canvas() * (scroll.size * Vector2(0.4, 0.5))
	point(hold_point, true)
	for i in 242:
		if i in [0, 180, 241]:
			result.hold.append(scroll.scroll_vertical)
		await process_frame
	point(hold_point, false)
	await frames(4)
	result["after_release"] = scroll.scroll_vertical
	var roll := credits.find_child("RollButton", true, false) as Button
	if roll:
		await click(roll)
		result["roll_clicked"] = [roll.text, scroll.scroll_vertical]
		await frames(250)
		result["roll_after_wait"] = [roll.text, scroll.scroll_vertical]
	var index := credits.find_child("IndexButton", true, false) as Button
	if index:
		await click(index)
		await frames(8)
		result["index_to_licenses"] = [index.text, scroll.scroll_vertical]
		await click(index)
		await frames(8)
		result["index_to_team"] = [index.text, scroll.scroll_vertical]
	await click(credits.close_button)
	await frames(60)
	result["returned_to_title"] = game.get_credits() == null and game.get_screen() != null and game.state == 1
	game.free()
	await frames(4)
	return result

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path() or not OS.get_user_data_dir().begins_with(OS.get_environment("XDG_DATA_HOME") + "/"):
		quit(2)
		return
	output = args[0]
	TranslationServer.set_locale("zh_TW")
	var safe: Script = load("res://core/safe_area.gd")
	for dims: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]:
		root.size = dims
		safe.simulate_notch = dims.x == 390
		await frames(5)
		var pause := await pause_view()
		var diff := await difficulty_view()
		var credits := await credit_view()
		cases.append({"window": [dims.x, dims.y], "safe": qrect(safe.get_safe_rect()), "pause": pause, "difficulty": diff, "credits": credits})
		print("CHRONICLE_VIEW ", dims, " errors ", problems)
	safe.simulate_notch = false
	var file := FileAccess.open(output.path_join("metrics.json"), FileAccess.WRITE)
	file.store_line(JSON.stringify({"engine": Engine.get_version_info().string, "display": DisplayServer.get_name(),
		"renderer": RenderingServer.get_video_adapter_name(), "cases": cases, "errors": problems}, "  "))
	file.close()
	quit(0 if problems.is_empty() else 1)
