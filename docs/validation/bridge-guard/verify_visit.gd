extends SceneTree
## Use with an isolated user-data directory and pass the web link's two game arguments.
func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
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
			if enemy.get_script().resource_path != "res://game/actors/enemies/black_knight.gd":
				continue
			var saved: bool = adventure.save_now() and adventure.save_store.read().level_index == 5
			var after := FileAccess.get_sha256(save) if FileAccess.file_exists(save) else ""
			if saved and original == after:
				print("BRIDGE_VISIT_OK room 1-6, Black Knight and companion, main save intact")
				quit()
				return
	push_error("Bridge link did not open the playable encounter with an isolated checkpoint")
	quit(1)
