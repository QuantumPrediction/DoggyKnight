extends SceneTree
## Run with a fresh XDG_DATA_HOME; fixtures must never overwrite an existing save.
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var out := OS.get_environment("CAMP_SAVE_CHECK")
	var mode := OS.get_environment("CAMP_SAVE_MODE")
	if out.is_empty() or not mode in ["fresh", "existing"]:
		quit(2)
		return
	var paths := ["user://save.json", "user://save.json.bak", "user://save.json.tmp"]
	var before := {}
	for target: String in paths:
		if FileAccess.file_exists(target):
			push_error("Use a new temporary test profile")
			quit(2)
			return
		if mode == "existing" and not target.ends_with(".tmp"):
			var file := FileAccess.open(target, FileAccess.WRITE)
			file.store_line(JSON.stringify({"chapter": 2, "snacks": 37, "fixture": target.get_file()}))
			file.close()
		before[target] = FileAccess.get_sha256(target) if FileAccess.file_exists(target) else ""
	if change_scene_to_file("res://game/camp/fireside_visit.tscn") != OK:
		quit(1)
		return
	await scene_changed
	await process_frame
	var camp := current_scene.get_node("Camp")
	var book := camp.find_child("CampCompany", true, false)
	if book == null or PackedStringArray(book.members) != PackedStringArray(["merlin", "bulldog", "tristan"]):
		quit(1)
		return
	(book.find_child("tristan", true, false) as Button).pressed.emit()
	var correct: bool = book.selected == &"tristan" and camp.get_friend(&"tristan").is_poking()
	var bus := root.get_node("EventBus")
	bus.app_backgrounded.emit()
	bus.app_foregrounded.emit()
	book.back()
	book.back()
	var after := {}
	for target: String in paths:
		after[target] = FileAccess.get_sha256(target) if FileAccess.file_exists(target) else ""
	var log_file := FileAccess.open(out, FileAccess.WRITE)
	log_file.store_string(JSON.stringify({"profile": mode, "before": before, "after": after, "tristan_reacted": correct, "closed": camp.is_menu_visible()}, "  ")+"\n")
	log_file.close()
	quit(0 if before == after and correct and camp.is_menu_visible() else 1)
