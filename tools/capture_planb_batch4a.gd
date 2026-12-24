extends Node
## Captures live OpenGL 540x960 BEFORE/AFTER frames for Plan B Batch 4A (12 Ch.1-Ch.2 2K Storybook Panels).

const OUT_ARG_PREFIX := "--out="


func _ready() -> void:
	_run.call_deferred()


func _frames(count: int) -> void:
	for _i in count:
		await get_tree().process_frame


func _snap(path: String) -> void:
	await _frames(4)
	var img := get_tree().root.get_texture().get_image()
	img.save_png(path)


func _snap_story_line(script_path: String, target_idx: int, out_path: String) -> void:
	var script_res: Resource = load(script_path)
	var dialogue: Node = load("res://ui/dialogue/dialogue_box.tscn").instantiate()
	add_child(dialogue)
	dialogue.call("play", script_res)
	await _frames(4)
	var guard := 0
	while int(dialogue.get("_index")) < target_idx and guard < 40:
		dialogue.call("advance")
		await _frames(3)
		guard += 1
	await _frames(50)
	await _snap(out_path)
	dialogue.call("skip")
	dialogue.queue_free()
	await _frames(4)


func _run() -> void:
	var out_dir := "/tmp/planb_b4a"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(OUT_ARG_PREFIX):
			out_dir = arg.trim_prefix(OUT_ARG_PREFIX)
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_tree().root.size = Vector2i(540, 960)
	LocaleService.apply_locale("zh_TW", false)
	GameState.profile = ProfileState.defaults()
	GameState.chapters_cleared = 6
	await _frames(3)

	# 1. Interactive Excalibur Pull Overlay (powered by prologue_2!)
	var pull := ExcaliburPullOverlay.new()
	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 20
	add_child(ui_layer)
	ui_layer.add_child(pull)
	pull.progress = 0.45
	await _frames(10)
	await _snap(out_dir + "/01_excalibur_pull_prologue2.png")
	ui_layer.queue_free()
	await _frames(4)

	# 2. Ch.1 Prologue — Goldie Chasing Stick Toward Excalibur (prologue_4 @ index 0)
	GameState.chapter = 1
	await _snap_story_line("res://data/story/prologue.tres", 0, out_dir + "/02_ch1_prologue4_goldie.png")

	# 3. Ch.1 Teaser — Empty Round Table with Excalibur (teaser_1 @ index 0)
	await _snap_story_line("res://data/story/teaser.tres", 0, out_dir + "/03_ch1_teaser1_round_table.png")

	# 4. Ch.2 Ending — Round Table Reunited & Awake (c2_ending_2 @ index 2)
	GameState.chapter = 2
	await _snap_story_line("res://data/story/c2l6_after.tres", 2, out_dir + "/04_ch2_ending2_reunited.png")

	print("PLANB_B4A_CAPTURE_DONE ", out_dir)
	get_tree().quit(0)
