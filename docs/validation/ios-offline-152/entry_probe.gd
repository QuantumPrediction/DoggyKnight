extends SceneTree
# Diagnostic only. Headless mode intentionally skips the interactive sword.
var started: Array[String] = []
var flow: Node

func _initialize() -> void:
	_check.call_deferred()


func _sample(phase: String) -> void:
	print("ENTRY_SAMPLE ", JSON.stringify({
		"phase": phase, "bytes": OS.get_static_memory_usage(),
		"peak": OS.get_static_memory_peak_usage(),
		"resources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
	}))


func _frames(n: int) -> void:
	for tick in n:
		await process_frame


func _press(control: BaseButton) -> void:
	var point := root.get_final_transform() * (control.get_global_transform_with_canvas() * (control.size * 0.5))
	for down: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = point
		event.pressed = down
		Input.parse_input_event(event)
		await _frames(3)


func _check() -> void:
	if FileAccess.file_exists("user://save.json") or not OS.has_feature("offline_ios") or DisplayServer.get_name() != "headless":
		quit(2)
		return
	root.get_node("EventBus").connect("level_started", func(id: StringName) -> void: started.append(String(id)))
	flow = load("res://game/flow/main.tscn").instantiate()
	root.add_child(flow)
	await _frames(100)
	var title: Node = flow.call("get_screen")
	_sample("title")
	await _press(title.get("new_game_button"))
	await _frames(25)
	var chooser: Node = title.call("get_class_select")
	_sample("chooser")
	await _press(chooser.get("confirm_button"))
	await _frames(80)
	for stage in ["prologue", "l1_before"]:
		if String(flow.call("get_story_id")) != stage:
			push_error("Missing " + stage)
			root.get_node("AppLifecycle").call("request_quit", 3)
			return
		_sample(stage)
		await _press(get_first_node_in_group(&"dialogue_box").find_child("SkipButton", true, false))
		await _frames(60)
	await _frames(60)
	var player := get_first_node_in_group(&"player")
	var actor := player.find_child("IllustratedActor", true, false) as CanvasItem if is_instance_valid(player) else null
	var visible := is_instance_valid(actor) and actor.is_visible_in_tree()
	_sample("first_wave")
	print("ENTRY_RESULT ", started, " illustrated player visible ", visible)
	root.get_node("AppLifecycle").call("request_quit", 0 if started == ["1-1"] and visible else 4)
