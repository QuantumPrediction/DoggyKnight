extends Node
## Run with tools/render_validation/loader.gd against the baseline and the new build.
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
	GameState.music_on = false
	Sfx.stop_all()
	for sz: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]:
		get_tree().root.size = sz
		SafeArea.simulate_notch = sz.y == 844
		prefix = "%dx%d-" % [sz.x, sz.y]
		for i in 3:
			await get_tree().process_frame
		await _fish()
		game.free()
		game = null
		if sz.x == 360:
			await _portraits()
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
	# step() drives the chart. Let independent one-shot particles settle after fast-forwarding.
	if id in ["catch", "cheer", "result"]:
		await get_tree().create_timer(1.2).timeout
	await get_tree().process_frame
	await _save_drawn_frame(id)

func _save_drawn_frame(id: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var frame := get_viewport().get_texture().get_image()
		if frame == null or frame.save_png(frames.path_join(prefix + id + ".png")) != OK:
			push_error("Capture failed: " + prefix + id)
			failed = true
	captures += 1

func _settle_results() -> void:
	if game.state == MinigameBase.State.ENDING:
		_advance(game.config.results_delay_sec + 0.05)
	var reveal := game.config.results_star_interval_sec * game.grade + 0.45
	_advance(maxf(game.config.results_min_sec, reveal) + 0.1)

func _fish() -> void:
	for ch in [4, 5, 6]:
		_open("fish", ch)
		_advance(0.32)
		if ch == 4:
			await _snap("countdown")
		game.step(game.countdown_left)
		_advance(1.18, true)
		await _snap("shore-" + str(ch))
		if ch != 6:
			continue
		_advance(0.56, true)
		await _snap("ready")
		_advance(0.18, true)
		await _snap("landing")
		_advance(3.81, true)
		await _snap("catch")
		game.pause_game()
		await _snap("pause")
		game.resume_game()
		_advance(game.time_left + 0.34, true)
		await _snap("cheer")
		_settle_results()
		await _snap("result")

func _portraits() -> void:
	var bosses := ["crow_king", "moon_wolf", "jellyfish_queen", "azure_salamander"]
	for ch in range(7, 11):
		GameState.chapter = ch
		var script := load("res://data/story/arc2/c%d_before.tres" % ch) as DialogueScript
		var box := (load("res://ui/dialogue/dialogue_box.tscn") as PackedScene).instantiate()
		add_child(box)
		box.play(script)
		await get_tree().create_timer(0.40).timeout
		var found := false
		for line in script.lines:
			if String(line.speaker) == bosses[ch - 7]:
				box.get("_text").visible_characters = -1
				await get_tree().create_timer(0.55).timeout
				await _snap("chapter-" + str(ch))
				found = true
				break
			box.advance()
		if not found:
			failed = true
		box.free()
