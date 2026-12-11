extends Node
## Identical rc8 / rc9 samples. On rc8 the new preference has no effect.
var out := OS.get_environment("CAPTURE_DIR")
var width := OS.get_environment("SCREEN_WIDTH")
func _ready() -> void:
	run.call_deferred()

func snap(tag: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img.save_png(out.path_join(width + "-" + tag + ".png")) != OK:
		get_tree().quit(2)

func run() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("controls", "reduce_flashes", true)
	cfg.save(ControlsConfig.CONFIG_PATH)
	ControlsConfig.reset_cache()
	seed(233)
	TranslationServer.set_locale("zh_TW")
	SafeArea.simulate_notch = width == "390"
	get_window().size = Vector2i(390,844) if SafeArea.simulate_notch else Vector2i(360,640)
	GameState.select_character(&"forest_ranger")
	GameState.reset_run()
	var arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(arena)
	arena.spawn_telegraph_time = 0.0
	arena.set_background(preload("res://assets/backgrounds/green_chapel.tscn"))
	var hero := arena.player as GoldiePlayer
	hero.set_physics_process(false)
	hero.global_position = Vector2(119,186)
	hero.facing = Vector2.LEFT
	var boss := arena.spawn_enemy(&"green_knight", Vector2(57,175)) as GreenKnightBoss
	boss.set_physics_process(false)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(preload("res://ui/hud/hud.tscn").instantiate())
	for i in 160:
		await get_tree().process_frame
	hero.add_loyalty(hero.tuning.loyalty_max)
	hero.use_ultimate()
	for i in 10:
		await get_tree().process_frame
	await snap("aim")
	hero._tick_ultimate(1.0)
	for i in 100:
		await get_tree().process_frame
	boss.die()
	await snap("boss")
	var pause := preload("res://ui/pause/pause.tscn").instantiate()
	layer.add_child(pause)
	EventBus.game_paused.emit(true)
	pause._on_guard_state(&"ready", 0, 0)
	for i in 15:
		await get_tree().process_frame
	await snap("pause")
	layer.free()
	arena.free()
	var main := preload("res://game/flow/main.tscn").instantiate() as FlowMain
	add_child(main)
	for i in 60:
		await get_tree().process_frame
	main._open_purchase_settings()
	var panel := main._commerce_panel as PurchaseSettings
	if panel == null:
		get_tree().quit(3)
		return
	for language: String in ["zh_TW", "en", "ja"]:
		TranslationServer.set_locale(language)
		panel._rebuild_contents()
		var focus := panel.find_child("ReduceFlashes", true, false) as Button
		if focus == null:
			focus = panel.double_tap_button
		focus.grab_focus()
		for i in 8:
			await get_tree().process_frame
		await snap("settings-" + language)
	get_tree().quit()
