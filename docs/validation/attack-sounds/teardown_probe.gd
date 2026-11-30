extends SceneTree
## Can the native mixer release a WAV when the process quits during its transient?
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var sfx := root.get_node("Sfx")
	var marker := Node2D.new()
	root.add_child(marker)
	if OS.get_cmdline_user_args().has("--legacy"):
		sfx.call(&"play", &"swing")
		sfx.call(&"play", &"arrow_shot")
	elif sfx.has_method(&"play_attack_cue"):
		sfx.call(&"play_attack_cue", &"straw_windup", marker)
		sfx.call(&"play_attack_cue", &"bow_lock", marker)
	await create_timer(0.03).timeout
	if OS.get_cmdline_user_args().has("--hook"):
		sfx.tree_exiting.connect(sfx.stop_all)
	if OS.get_cmdline_user_args().has("--early"):
		sfx.call(&"stop_all")
	if OS.get_cmdline_user_args().has("--unload"):
		sfx.call(&"stop_all")
		for node in sfx.get_children():
			if node is AudioStreamPlayer:
				(node as AudioStreamPlayer).stream = null
	if OS.get_cmdline_user_args().has("--stop"):
		sfx.call(&"stop_all")
		await create_timer(0.05).timeout
	quit()
