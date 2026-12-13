extends SceneTree
## Use with an isolated user-data directory and pass the web link's two game arguments.
func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var args := OS.get_cmdline_user_args()
	var chapel := args.size() > 1 and args[1] == "chapel"
	var chapter := 2 if chapel else 1
	var boss := "green_knight" if chapel else "black_knight"
	var save := "user://save.json"
	var original := FileAccess.get_sha256(save) if FileAccess.file_exists(save) else ""
	var visit: Node = load("res://game/flow/field_visit.tscn").instantiate()
	root.add_child(visit)
	var adventure = visit.get_node("Main")
	for frame in 480:
		await physics_frame
		for box in get_nodes_in_group(&"dialogue_box"):
			if box.is_active():
				box.skip()
		if adventure.get_level_index() != 5 or get_first_node_in_group(&"companion") == null:
			continue
		for enemy in get_nodes_in_group(&"enemy"):
			if enemy.get_script().resource_path != "res://game/actors/enemies/%s.gd" % boss:
				continue
			var saved: bool = adventure.save_now()
			var checkpoint: Dictionary = adventure.save_store.read()
			saved = saved and checkpoint.level_index == 5 and checkpoint.chapter == chapter
			saved = saved and str(checkpoint.hero_class) == str(args[0])
			var after := FileAccess.get_sha256(save) if FileAccess.file_exists(save) else ""
			if saved and original == after:
				print("VISIT_OK room %d-6, %s, %s, companion, main save intact" % [chapter, boss, checkpoint.hero_class])
				quit()
				return
	push_error("Boss link did not open the expected encounter with an isolated checkpoint")
	quit(1)
