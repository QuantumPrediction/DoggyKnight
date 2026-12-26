extends SceneTree
# Run with --main-pack and a fresh profile in a directory outside the repository.
func _initialize() -> void:
	_read_title.call_deferred()

func _read_title() -> void:
	var game: Node = load("res://game/flow/main.tscn").instantiate()
	root.add_child(game)
	for frame in 91:
		await process_frame
	var title: Node = game.call("get_screen")
	var button := title.get("new_game_button") as Button
	if button == null or not button.is_visible_in_tree():
		root.get_node("AppLifecycle").call("request_quit", 1)
		return
	var hidden := 0
	for role: String in ["Goldie", "Bulldog", "Merlin"]:
		var sprite := title.get_node_or_null(role + "/Sprite") as AnimatedSprite2D
		if sprite != null and not sprite.is_visible_in_tree() and sprite.has_node("IllustratedActor"):
			hidden += 1
	print("TITLE_SAMPLE ", JSON.stringify({
		"hidden_skins": hidden, "bytes": OS.get_static_memory_usage(),
		"resources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"menu_visible": true, "frames": 91
	}))
	root.get_node("AppLifecycle").call("request_quit", 0)
