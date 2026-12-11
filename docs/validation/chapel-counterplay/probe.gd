extends Node
## Controlled positions on the real chapel floor, same simulation steps on both builds.
var out := OS.get_environment("CAPTURE_DIR")
const STEP := 1.0 / 60.0

func _ready() -> void:
	run.call_deferred()

func snap(name_: String) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var path := out.path_join(OS.get_environment("SCREEN_WIDTH") + "-" + name_ + ".png")
	if get_viewport().get_texture().get_image().save_png(path) != OK:
		get_tree().quit(2)

func run() -> void:
	seed(824)
	var wide := OS.get_environment("SCREEN_WIDTH") == "390"
	get_window().size = Vector2i(390, 844) if wide else Vector2i(360, 640)
	SafeArea.simulate_notch = wide
	TranslationServer.set_locale("zh_TW")
	GameState.reset_run()
	if OS.has_environment("ROOM_REPORT"):
		var run_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("ROOM_REPORT")))
		var report: Dictionary = run_data.last_result
		if report.level_id != "1-3" or not report.victory:
			get_tree().quit(2)
			return
		var report_layer := CanvasLayer.new()
		add_child(report_layer)
		var results := preload("res://ui/screens/results.tscn").instantiate()
		report_layer.add_child(results)
		results.setup(report)
		for frame in 110:
			await get_tree().process_frame
		await snap("report")
		get_tree().quit()
		return
	var arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(arena)
	arena.spawn_telegraph_time = 0.0
	arena.set_background(preload("res://assets/backgrounds/green_chapel.tscn"))
	var lead := arena.get_player() as GoldiePlayer
	lead.set_physics_process(false)
	lead.global_position = Vector2(135,182)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(preload("res://ui/hud/hud.tscn").instantiate())
	var boss := arena.spawn_enemy(&"green_knight",Vector2(38,177)) as GreenKnightBoss
	boss.set_physics_process(false)
	boss.global_position = Vector2(38,177)
	boss.target = lead
	# Sample the move after the spawn announcement has finished.
	for frame in 210:
		await get_tree().physics_frame
	boss.boss_phase = 2
	boss.hat_on = false
	boss._start_whip(1,true)
	var elapsed := 0
	while boss.phase == GreenKnightBoss.Phase.WHIP_TELL and elapsed < 100:
		elapsed += 1
		await get_tree().physics_frame
		boss._ai(STEP)
		if elapsed == 18:
			await snap("tell")
	var at_release := GameState.vigor
	await snap("release")
	var contacts := PackedInt32Array()
	for tick in range(1,16):
		var before := GameState.vigor
		await get_tree().physics_frame
		boss._ai(STEP)
		if GameState.vigor < before:
			contacts.append(tick)
	print("CHAPEL release_vigor=", at_release, " subsequent_hit_ticks=", contacts, " end_vigor=", GameState.vigor)
	# Start the same return lash a second time. Move sideways before the warning ends.
	for tick in 45:
		await get_tree().physics_frame
	lead.global_position = Vector2(135, 182)
	lead.invuln_left = 0.0
	boss._start_whip(1, true)
	for tick in 60:
		await get_tree().physics_frame
		boss._ai(STEP)
		if tick == 17:
			lead.global_position += Vector2(0, 28)
		if tick == 48:
			await snap("opening")
	get_tree().quit()
