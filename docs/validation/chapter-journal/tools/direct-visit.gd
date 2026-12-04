extends SceneTree
## A fresh test profile is required. The test may create two synthetic checkpoint files.
const FILES := ["user://save.json", "user://save.json.bak", "user://save.json.tmp"]

func _initialize() -> void:
	run.call_deferred()

func hashes() -> Dictionary:
	var result := {}
	for path: String in FILES:
		result[path.get_file()] = FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""
	return result

func run() -> void:
	var output := OS.get_environment("JOURNAL_VISIT_OUT")
	var profile := OS.get_environment("JOURNAL_VISIT_PROFILE")
	if output.is_empty() or not profile in ["fresh", "existing"]:
		quit(2)
		return
	for path: String in FILES:
		if FileAccess.file_exists(path):
			quit(2)
			return
		if profile == "existing" and not path.ends_with(".tmp"):
			var fixture := FileAccess.open(path, FileAccess.WRITE)
			fixture.store_line(JSON.stringify({"version":11,"chapter":3,"snacks":37,"fixture":path.get_file()}))
			fixture.close()
	var before := hashes()
	if change_scene_to_file("res://ui/illustrated/chapter_journal.tscn") != OK:
		quit(1)
		return
	await scene_changed
	var book = current_scene
	book.select_chapter(5)
	book.select_level(5)
	var words: String = book._enemy_names.text
	if words != tr("ENEMY_RED_DRAGON") + "\n" + tr("ENEMY_WHITE_DRAGON"):
		quit(1)
		return
	book.closed.connect(func() -> void:
		var result := FileAccess.open(output, FileAccess.WRITE)
		result.store_string(JSON.stringify({"profile":profile,"before":before,"after":hashes(),"foes":words}, "  ") + "\n")
		result.close())
	root.get_node("AppLifecycle").call("simulate_back")
