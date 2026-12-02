extends SceneTree
## Run in a throwaway XDG_DATA_HOME. A real pre-existing campaign verifies short-visit isolation.

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var file := "user://save.json"
	if not FileAccess.file_exists(file):
		push_error("Supply an existing isolated main save to exercise retention")
		quit(1)
		return
	var before := FileAccess.get_sha256(file)
	var records: Array[Dictionary] = []
	for role: String in ["knight", "mage", "archer"]:
		var scene: Node = load("res://game/flow/field_visit.tscn").instantiate()
		scene.set("profession", role)
		root.add_child(scene)
		await process_frame
		var adventure = scene.get_node("Main")
		var actual: String = str(root.get_node("GameState").get("hero_class"))
		var room: int = adventure.get_level_index()
		var saved: bool = adventure.save_now()
		var short_data: Dictionary = adventure.save_store.read()
		if room != 1 or actual != role or not saved or short_data.get("hero_class") != role:
			push_error("Practice did not start the requested real adventure")
			quit(1)
			return
		scene.free()
		await process_frame
		records.append({"class": actual, "level": "1-2", "main_save_unchanged": before == FileAccess.get_sha256(file)})
	var after := FileAccess.get_sha256(file)
	var report := {"before_sha256": before, "after_sha256": after, "visits": records}
	print("FIELD_SAVE ", JSON.stringify(report))
	quit(0 if before == after else 1)
