extends SceneTree
var started := []
var dialogs := []
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var bus := root.get_node("EventBus")
	bus.connect("level_started", func(id) -> void: started.append(str(id)))
	bus.connect("dialogue_started", func(id) -> void: dialogs.append(str(id)))
	var scene: Node = load("res://game/flow/main.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	for i in 90: await process_frame
	var button: Button = scene.call("get_screen").get("continue_button")
	if not button.is_visible_in_tree() or button.disabled or not scene.call("has_save"):
		push_error("Continue not available")
		quit(1)
		return
	var point := root.get_final_transform() * (button.get_global_transform_with_canvas() * (button.size * 0.5))
	for down in [true,false]:
		var ev := InputEventScreenTouch.new()
		ev.position = point
		ev.pressed = down
		Input.parse_input_event(ev)
		await process_frame
	for i in 200:
		await process_frame
		if scene.call("get_story_id") == &"l1_before": get_first_node_in_group("dialogue_box").call("skip")
	var ok: bool = started == ["1-1"] and not "prologue" in dialogs and root.get_node("GameState").story_seen.get(&"excalibur_pull",false)
	print("REOPEN ", ok, " started=",started," dialogs=",dialogs, " trophy=",load("res://platform/game_center_service.gd").is_unlocked("excalibur_drawn"))
	root.get_node("AppLifecycle").call("request_quit",0 if ok else 1)
