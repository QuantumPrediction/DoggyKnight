extends SceneTree

func _initialize() -> void:
	_start.call_deferred()

func _start() -> void:
	root.add_child(load(get_script().resource_path.get_base_dir().path_join("check_marks.gd")).new())
