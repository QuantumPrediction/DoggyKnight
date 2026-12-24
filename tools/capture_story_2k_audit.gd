extends Node
## Spec-driven live OpenGL 540x960 BEFORE/AFTER storybook audit harness for Art Order 05.
## Reads res://docs/collab/art_order_05_spec.json directly (Single Source of Truth).
##
## Usage:
##   xvfb-run -a -s "-screen 0 1200x2000x24 -ac +extension GLX +render" \
##     godot --path . --rendering-driver opengl3 --audio-driver Dummy \
##     res://tools/capture_story_2k_audit.tscn -- --wave=wave1 --out=/tmp/ao05_before
##   Add --all-panels to capture every panel in the wave instead of the curated sample set.

const SPEC_PATH := "res://docs/collab/art_order_05_spec.json"


func _ready() -> void:
	_run.call_deferred()


func _frames(count: int) -> void:
	for _i in count:
		await get_tree().process_frame


func _snap(path: String) -> void:
	await _frames(4)
	var img := get_tree().root.get_texture().get_image()
	img.save_png(path)


func _snap_excalibur_pull(out_path: String) -> void:
	var pull := ExcaliburPullOverlay.new()
	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 20
	add_child(ui_layer)
	ui_layer.add_child(pull)
	pull.progress = 0.45
	await _frames(10)
	await _snap(out_path)
	ui_layer.queue_free()
	await _frames(4)


func _snap_story_line(script_path: String, target_idx: int, chapter: int, out_path: String) -> void:
	GameState.chapter = chapter
	var script_res: Resource = load(script_path)
	var dialogue: Node = load("res://ui/dialogue/dialogue_box.tscn").instantiate()
	add_child(dialogue)
	dialogue.call("play", script_res)
	await _frames(4)
	var guard := 0
	while int(dialogue.get("_index")) < target_idx and guard < 60:
		dialogue.call("advance")
		await _frames(3)
		guard += 1
	await _frames(50)
	await _snap(out_path)
	dialogue.call("skip")
	dialogue.queue_free()
	await _frames(4)


func _run() -> void:
	var out_dir := "/tmp/ao05_capture"
	var wave := "wave1"
	var all_panels := false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--wave="):
			wave = arg.trim_prefix("--wave=")
		elif arg == "--all-panels":
			all_panels = true

	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SPEC_PATH))
	if not (parsed is Dictionary):
		push_error("Failed to parse %s" % SPEC_PATH)
		get_tree().quit(1)
		return

	DirAccess.make_dir_recursive_absolute(out_dir)
	get_tree().root.size = Vector2i(540, 960)
	LocaleService.apply_locale("zh_TW", false)
	GameState.profile = ProfileState.defaults()
	GameState.chapters_cleared = 6
	await _frames(3)

	var panels: Array = (parsed as Dictionary).get("panels", [])
	var snapped := 0
	for item in panels:
		if not (item is Dictionary):
			continue
		var p: Dictionary = item
		if String(p.get("status", "")) != "pending":
			continue
		if wave != "all" and String(p.get("wave", "")) != wave:
			continue
		if not all_panels and not bool(p.get("sample_in_wave", false)):
			continue
		var pid := String(p.get("id", ""))
		var script_path := String(p.get("dialogue_script", ""))
		var line_idx := int(p.get("line_index", 0))
		var ch := int(p.get("chapter", 1))
		snapped += 1
		var out_file := "%s/%02d_%s.png" % [out_dir, snapped, pid]
		if script_path == "EXCALIBUR_PULL_OVERLAY":
			await _snap_excalibur_pull(out_file)
		else:
			await _snap_story_line(script_path, line_idx, ch, out_file)

	print("AO05_STORY_CAPTURE_DONE wave=%s count=%d out=%s" % [wave, snapped, out_dir])
	get_tree().quit(0)
