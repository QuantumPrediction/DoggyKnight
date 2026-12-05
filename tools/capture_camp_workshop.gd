extends Node
## The external CI launcher uses this identical driver against both versions.
## A fixed chart and player inputs let the reviewer compare matching moments.
var game: MinigameBase
var frames := OS.get_environment("CAMP_WORKSHOP_FRAMES")
var prefix := ""
var captures := 0
var failed := false

func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	TranslationServer.set_locale("zh_TW")
	# This silent visual run has no audio-device clock in CI.
	GameState.sound_on = false
	Sfx.stop_all()
	for sz: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]:
		get_tree().root.size = sz
		SafeArea.simulate_notch = sz.y == 844
		prefix = "%dx%d-" % [sz.x, sz.y]
		for i in 3:
			await get_tree().process_frame
		await _scroll()
		await _wake()
		await _fish()
	game.free()
	game = null
	for i in 4:
		await get_tree().process_frame
	print("Workshop capture moments: ", captures)
	get_tree().quit(1 if failed else 0)

func _open(id: String, chapter: int) -> void:
	if is_instance_valid(game):
		game.free()
	GameState.chapter = chapter
	var scene := load("res://game/minigames/%s/%s_minigame.tscn" % [id, id]) as PackedScene
	game = scene.instantiate()
	game.config = game.config.duplicate()
	game.config.set("rng_seed", 77)
	game.auto_start = false
	add_child(game)
	game.set_process(false)
	game.controls.mode = "touch"
	game.start()

func _advance(duration: float, use_bot := false) -> void:
	while duration > 0.00001:
		var dt := minf(1.0 / 120.0, duration)
		if use_bot:
			game.bot_step(dt)
		game.step(dt)
		duration -= dt

func _snap(id: String) -> void:
	await get_tree().process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var frame := get_viewport().get_texture().get_image()
		if frame == null or frame.save_png(frames.path_join(prefix + id + ".png")) != OK:
			push_error("Capture failed: " + prefix + id)
			failed = true
	captures += 1

func _play() -> void:
	game.step(game.countdown_left)
	_advance(0.72)

func _scroll() -> void:
	_open("scroll", 2)
	_advance(0.33)
	await _snap("scroll-countdown")
	_play()
	var scroll := game as ScrollMinigame
	await _snap("scroll-page")
	while scroll.ink_state == ScrollMinigame.Ink.NONE:
		scroll.simulate_swipe(25.0, 5)
	_advance(scroll.config.get("ink_still_sec") * 0.46)
	await _snap("scroll-stop")
	scroll.simulate_swipe(42.0, 5)
	_advance(0.10)
	await _snap("scroll-ink")
	_advance(0.70)
	game.pause_game()
	await _snap("scroll-pause")
	game.resume_game()
	_advance(game.time_left + 0.22, true)
	await _snap("scroll-wrap")
	_advance(2.8)
	await _snap("scroll-result")

func _wake() -> void:
	_open("wake", 3)
	_advance(0.36)
	await _snap("wake-hall")
	game.step(game.countdown_left)
	var wake := game as WakeMinigame
	var first: Dictionary = wake.notes[0]
	var lane := int(first["lane"])
	_advance(float(first["time"]) - 0.22)
	await _snap("wake-approach")
	_advance(0.22)
	wake.tap_lane(lane)
	_advance(0.09)
	await _snap("wake-stir")
	_advance(0.14)
	await _snap("wake-awake")
	_advance(game.time_left + 2.3, true)
	await _snap("wake-result")

func _fish() -> void:
	for ch in [4, 5, 6]:
		_open("fish", ch)
		game.step(game.countdown_left)
		_advance(1.18, true)
		await _snap("fish-shore-" + str(ch))
		if ch != 6:
			continue
		_advance(4.55, true)
		await _snap("fish-bowl")
		game.pause_game()
		await _snap("fish-pause")
		game.resume_game()
		_advance(game.time_left + 2.6, true)
		await _snap("fish-result")
