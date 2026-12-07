extends SceneTree
## Resolve the paths registered by the shipped game itself; a resolved file is not a playthrough.
func _initialize() -> void:
	call_deferred(&"inspect_pack")
func inspect_pack() -> void:
	var script := load("res://game/flow/flow_parts.gd") as Script
	var constants := script.get_script_constant_map()
	var registered := {}
	for key in constants:
		var path: Variant = constants[key]
		if typeof(path) == TYPE_STRING and path.ends_with(".tscn"):
			registered[str(key)] = {"path":path, "packed_scene":load(path) is PackedScene}
	var chapters: Dictionary = {}
	for number in range(1,7):
		var chapter: Resource = load("res://data/levels/chapter_%d.tres" % number)
		var levels: Array = []
		for index in chapter.level_count():
			var level: Resource = chapter.get_level(index)
			levels.append({"id":str(level.id),"source":level.resource_path})
		chapters[str(number)] = levels
	var activities: Dictionary = {}
	for key: String in ["scroll","fish","wake"]:
		var path := "res://game/minigames/%s/%s_minigame.tscn" % [key,key]
		activities[key] = {"path":path,"packed_scene":load(path) is PackedScene}
	var data := {
		"main":ProjectSettings.get_setting("application/run/main_scene"),
		"registered":registered,"chapters":chapters,"camp_games":activities
	}
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_line(JSON.stringify(data,"  "))
	f.close()
	print("REGISTERED ",registered.size(), " CHAPTERS ",chapters.size(), " CAMP GAMES ",activities.size())
	quit()
