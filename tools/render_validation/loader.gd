extends SceneTree
## External launcher: the same Node script is used with either source or a PCK.
## A renderer receipt is not a visual sign-off. Never accept dummy/headless frames.

func _initialize() -> void:
	_start.call_deferred()

func _write_receipt(receipt: Dictionary) -> void:
	var folder := OS.get_environment("CAMP_WORKSHOP_AUDIT_DIR")
	if folder.is_empty() or DirAccess.make_dir_recursive_absolute(folder) != OK:
		push_error("CAMP_WORKSHOP_AUDIT_DIR must be writable")
		quit(2)
		return
	var file := FileAccess.open(folder.path_join("renderer.json"), FileAccess.WRITE)
	if file == null:
		push_error("Cannot write renderer receipt")
		quit(2)
		return
	file.store_string(JSON.stringify(receipt, "\t") + "\n")

func _start() -> void:
	var receipt := {
		"engine": Engine.get_version_info().get("string", ""),
		"display_server": DisplayServer.get_name(),
		"rendering_driver": RenderingServer.get_current_rendering_driver_name(),
		"rendering_method": RenderingServer.get_current_rendering_method(),
		"adapter": RenderingServer.get_video_adapter_name(),
		"adapter_api": RenderingServer.get_video_adapter_api_version(),
		"status": "BLOCKED",
		"visual_review": "NOT_RUN"
	}
	if DisplayServer.get_name() == "headless" or String(receipt.adapter).is_empty():
		receipt["reason"] = "No real render surface; headless/dummy output is not a game screenshot"
		_write_receipt(receipt)
		print("RENDER_BLOCKED: ", receipt.reason)
		quit(2)
		return
	if receipt.rendering_method != "gl_compatibility" or receipt.rendering_driver not in ["opengl3", "opengl3_es", "opengl3_angle"]:
		receipt["reason"] = "This review requires the project's OpenGL Compatibility renderer"
		_write_receipt(receipt)
		quit(2)
		return
	var path := OS.get_environment("CAMP_WORKSHOP_CAPTURE_SCRIPT")
	if path.is_empty() or not FileAccess.file_exists(path):
		receipt["reason"] = "Missing external capture script"
		_write_receipt(receipt)
		quit(2)
		return
	var script := load(path) as Script
	if script == null or not script.can_instantiate():
		receipt["reason"] = "Capture script cannot be loaded against this exact source/pack"
		_write_receipt(receipt)
		quit(2)
		return
	var capture: Object = script.new()
	if not capture is Node:
		receipt["reason"] = "Capture script must extend Node"
		_write_receipt(receipt)
		quit(2)
		return
	receipt["status"] = "RENDERER_READY"
	receipt["capture_script"] = path
	receipt["capture_script_sha256"] = FileAccess.get_sha256(path)
	_write_receipt(receipt)
	root.add_child(capture as Node)
