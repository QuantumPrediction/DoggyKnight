extends SceneTree
## Run with --main-pack from outside the checkout and a fresh profile per case.
## Press actual controls using viewport input. Never edit a save or unlock a hero.

var started: Array[String] = []
var output: String
var flow: Node
var area: Script
var mode: String
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _fail(reason: String) -> void:
	failed = true
	push_error("FIRST_PLAY_FAILED " + reason)
	root.get_node("AppLifecycle").call("request_quit", 1)


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _capture(tag: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	if frame == null or frame.get_size() != root.size or frame.save_png(output.path_join(mode + "-" + tag + ".png")) != OK:
		_fail("capture " + tag)


func _press(button: BaseButton, duration := 2) -> void:
	if button == null or button.disabled or not button.is_visible_in_tree():
		_fail("missing active button")
		return
	var safe: Rect2 = area.get_safe_rect()
	var bounds := button.get_global_rect()
	if not bounds.has_area() or not safe.encloses(bounds):
		_fail("%s outside safe area %s / %s" % [button.name, bounds, safe])
		return
	var at := root.get_final_transform() * (button.get_global_transform_with_canvas() * (button.size * 0.5))
	for down: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = at
		event.index = 0
		event.pressed = down
		Input.parse_input_event(event)
		await _frames(duration if down else 3)


func _run() -> void:
	mode = OS.get_environment("FIRST_PLAY_MODE")
	output = OS.get_environment("FIRST_PLAY_FRAMES")
	if mode not in ["hold", "tap", "skip", "reference"] or FileAccess.file_exists("user://save.json"):
		_fail("use a supported input mode and a fresh profile")
		return
	if output.is_empty() or DisplayServer.get_name() == "headless" or not OS.has_feature("offline_ios"):
		_fail("use a display and the offline iOS pack")
		return
	var view := OS.get_environment("FIRST_PLAY_VIEW")
	root.size = Vector2i(390, 844) if view == "390x844" else Vector2i(360, 640)
	await _frames(3)
	area = load("res://core/safe_area.gd")
	area.simulate_notch = root.size.x == 390
	var locale := OS.get_environment("FIRST_PLAY_LOCALE")
	root.get_node("EventBus").connect("level_started", func(id: StringName) -> void: started.append(String(id)))
	TranslationServer.set_locale(locale)
	flow = load("res://game/flow/main.tscn").instantiate()
	root.add_child(flow)
	await _frames(100)
	var title: Node = flow.call("get_screen")
	if not is_instance_valid(title) or title.get("new_game_button") == null:
		_fail("no title")
		return
	await _capture("title")
	await _press(title.get("new_game_button"))
	await _frames(22)
	var chooser: Node = title.call("get_class_select")
	if not is_instance_valid(chooser):
		_fail("hero selection did not open")
		return
	await _press(chooser.get("confirm_button"))
	await _frames(75)
	for stage in ["prologue", "l1_before"]:
		if String(flow.call("get_story_id")) != stage:
			_fail("expected " + stage + ", got " + String(flow.call("get_story_id")))
			return
		var box := get_first_node_in_group(&"dialogue_box")
		await _press(box.find_child("SkipButton", true, false))
		await _frames(35)
		if stage == "l1_before":
			break
		var pull := flow.find_child("ExcaliburPullOverlay", true, false) as Control
		if not is_instance_valid(pull):
			_fail("missing sword prompt")
			return
		# Independent negative control. Reproduce the old drawing order only in
		# this disposable profile, never in any of the input acceptance runs.
		if mode == "reference":
			pull.reparent(flow.get_node("OverlayLayer"), false)
			await _frames(4)
			await _capture("occluded")
			if not failed:
				print("REFERENCE_CAPTURED")
				root.get_node("AppLifecycle").call("request_quit", 0)
			return
		await _capture("sword")
		var backdrop: Control = flow.call("get_screen")
		var fill := backdrop.get_node("Fill") as ColorRect
		if not pull.is_visible_in_tree() or not backdrop.is_ancestor_of(pull) or not pull.is_greater_than(fill):
			_fail("sword drawn behind story, pull layer %d, story layer %d" % [pull.get_canvas_layer_node().layer, fill.get_canvas_layer_node().layer])
			return
		var target := pull.find_child("SkipPullButton" if mode == "skip" else "PullExcaliburButton", true, false) as Button
		for i in (6 if mode == "tap" else 1):
			if not is_instance_valid(pull) or pull.get("completed"):
				break
			await _press(target, 110 if mode == "hold" else 2)
			if failed:
				return
		await _frames(142)
		if is_instance_valid(pull):
			_fail("sword prompt did not close")
			return
	await _frames(110)
	var trophies: Script = load("res://platform/game_center_service.gd")
	if started != ["1-1"] or not root.get_node("GameState").get("story_seen").get(&"excalibur_pull", false):
		_fail("invalid first level or missing sword decision")
		return
	if trophies.is_unlocked("excalibur_drawn") != (mode != "skip"):
		_fail("incorrect local achievement")
		return
	await _capture("level")
	if not failed:
		print("FIRST_PLAY_OK ", mode, " ", TranslationServer.get_locale(), " ", root.size, " ", started)
		root.get_node("AppLifecycle").call("request_quit", 0)
