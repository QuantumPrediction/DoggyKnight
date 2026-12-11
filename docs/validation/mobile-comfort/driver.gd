extends SceneTree

func _initialize() -> void:
	_start.call_deferred()

func _start() -> void:
	var probe := "gestures.gd" if OS.get_cmdline_user_args().has("--gestures") else "probe.gd"
	root.add_child(load(get_script().resource_path.get_base_dir().path_join(probe)).new())
