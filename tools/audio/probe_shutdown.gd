extends SceneTree
## One process per shutdown. Can also run against a release PCK as an external script.
## The Python driver checks diagnostics printed after this SceneTree is destroyed.

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var app := root.get_node("AppLifecycle")
	var state := root.get_node("GameState")
	var music := root.get_node("Music")
	var sfx := root.get_node("Sfx")
	if "--title" in OS.get_cmdline_user_args():
		_check_title(app, state)
		return
	state.sound_on = true
	state.music_on = true
	music.play(&"field_2", 0.0)
	music.play(&"title", 0.8)
	sfx.play(&"perfect")
	sfx.play(&"snack")
	sfx.play(&"bark")
	sfx.play(&"whoosh")
	sfx.play_attack_cue(&"bow_lock", null)
	# An independent child, like the attack preview on the pause page.
	var preview := AudioStreamPlayer.new()
	root.add_child(preview)
	preview.stream = load("res://assets/sfx/ink.wav")
	preview.play()
	app.simulate_background()
	app.simulate_foreground()
	if app.is_quitting() or not music.is_playing() or not preview.has_stream_playback():
		_fail("Resumable backgrounding must not start shutdown")
		return
	var playing := 0
	for voice: AudioStreamPlayer in root.find_children("*", "AudioStreamPlayer", true, false):
		if voice.has_stream_playback():
			playing += 1
	if playing != 9:
		_fail("Expected two score layers, title and six effects, got %d" % playing)
		return

	var window_close := "--window" in OS.get_cmdline_user_args()
	if window_close:
		paused = true
		root.close_requested.emit()
	else:
		app.request_quit(23)
	if not app.is_quitting():
		_fail("Close request was ignored")
		return
	app.request_quit(99)  # A duplicate request must not overwrite the exit status.
	sfx.play(&"countdown")
	sfx.play_attack_cue(&"straw_windup", null)
	music.play(&"boss", 0.0)
	await process_frame
	for voice: AudioStreamPlayer in root.find_children("*", "AudioStreamPlayer", true, false):
		if voice.has_stream_playback() or voice.stream != null:
			_fail("Still attached during shutdown: %s" % voice.get_path())
			return
	print("SHUTDOWN_OK: %d playbacks detached, window=%s" % [playing, window_close])


func _check_title(app: Node, state: Node) -> void:
	# Exercise FlowMain's default callback. Flow unit tests inject their own.
	var main := (load("res://game/flow/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://audio_shutdown_probe.json"
	main.platform_name = "Android"
	root.add_child(main)
	current_scene = main
	state.haptics_on = false
	app.simulate_background()
	if app.is_quitting() or main.save_store.read().haptics_on:
		_fail("Background save was not synchronous")
		return
	app.simulate_foreground()
	state.haptics_on = true
	app.simulate_back()
	var dialog: Node = main.get_quit_dialog()
	if not is_instance_valid(dialog) or app.is_quitting():
		_fail("Back must ask before closing")
		return
	dialog.emit_signal(&"confirmed")
	if not app.is_quitting() or not main.save_store.read().haptics_on:
		_fail("Title confirmation must save and request audio shutdown")
		return
	print("SHUTDOWN_OK: title confirmation and background saves")


func _fail(reason: String) -> void:
	push_error(reason)
	quit(1)
