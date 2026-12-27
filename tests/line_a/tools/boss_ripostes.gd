extends Node
## Staged combat readability check. Same scene, locations and attack inputs on both builds.
## CAPTURE_DIR must already exist, and can be omitted for a headless check.
## godot --fixed-fps 60 --resolution 360x640 res://tests/line_a/tools/boss_ripostes.tscn
const BOSSES: Array[StringName] = [&"black_knight", &"green_knight", &"morgana", &"kraken", &"white_dragon", &"mordred"]
var folder := OS.get_environment("CAPTURE_DIR")
var baseline := "--baseline" in OS.get_cmdline_user_args()
var failed := false


func _ready() -> void:
	SafeArea.simulate_notch = get_window().size.x == 390
	TranslationServer.set_locale("zh_TW")
	_run.call_deferred()


func _run() -> void:
	var only := 0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--chapter="):
			only = arg.get_slice("=", 1).to_int()
	for index in BOSSES.size():
		if only == 0 or index + 1 == only:
			await _duel(index + 1, BOSSES[index])
	AppLifecycle.request_quit(2 if failed else 0)


func _duel(chapter: int, id: StringName) -> void:
	seed(751)
	GameState.select_character(&"golden_knight")
	GameState.reset_run()
	GameState.chapter = chapter
	var arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(arena)
	arena.spawn_telegraph_time = 0.0
	arena.set_background((load("res://data/levels/level_%d_6.tres" % chapter) as LevelData).background)
	arena.setup_stage_props(chapter, 5)
	var hud := CanvasLayer.new()
	add_child(hud)
	hud.add_child(preload("res://ui/hud/hud.tscn").instantiate())
	var hero := arena.get_player() as GoldiePlayer
	hero.set_physics_process(false)
	var boss := arena.spawn_enemy(id, Vector2(76, 158)) as BossBase
	boss.set_physics_process(false)
	var exposed := boss
	if chapter == 5:
		exposed = arena.spawn_enemy(&"red_dragon", Vector2(104, 170)) as BossBase
		exposed.set_physics_process(false)
	boss.target = hero
	boss.rng.seed = 751
	for frame in 45:
		await get_tree().physics_frame
	hero.global_position = boss.global_position + Vector2(28, 4)
	match chapter:
		1:
			var knight := boss as BlackKnightBoss
			knight.boss_phase = 2
			knight._start_slam()
			hero.global_position = knight.global_position + Vector2(42, 24)
			knight._slam()
		2:
			var green := boss as GreenKnightBoss
			green._start_whip(1, true)
			hero.global_position.y += 34.0
			green._lash()
			green._ai(green.whip_travel_time + 0.01)
		3:
			var mage := boss as MorganaBoss
			mage._start_teleport()
			hero.global_position = mage.global_position
			mage._arrive()
		4:
			var king := boss as KrakenBoss
			king.global_position = Vector2(65, 115)
			hero.global_position = Layout.ARENA_RECT.get_center()
			king.boss_phase = 2
			king._start_tentacles()
			var arm := king._slams[0]
			hero.global_position += arm.direction.orthogonal() * 37.0
			arm._slap()
		5:
			var caster := boss as DragonBoss
			caster.global_position = Vector2(45, 170)
			exposed.global_position = Vector2(104, 170)
			hero.global_position = Vector2(75, 170)
			caster._start_breath_tell()
			hero.global_position.y += 48
			caster._start_breath()
		6:
			var dark := boss as MordredBoss
			var dog := arena.spawn_companion(&"bulldog") as BulldogCompanion
			dog.set_physics_process(false)
			dog.global_position = boss.global_position - Vector2(21, 0)
			dark.boss_phase = 2
			dark.raise_shield()
			dark._go_idle()
			dark.hit(dark.shield_left, dog.global_position, 0.0, DamageNumber.Style.ALLY)
	var ready := exposed.is_priority_target()
	# The pose stays fixed, but the countdown and the confirmation advance on
	# the boss's normal timer. An opening that blinked out cannot pass.
	for frame in 9:
		await get_tree().physics_frame
		exposed._tick_custom(1.0 / 60.0)
	await _snap(chapter, "opening")
	var before := exposed.hp
	exposed.hit(10, hero.global_position, 0.0)
	var damage := before - exposed.hp
	for frame in 4:
		await get_tree().physics_frame
		exposed._tick_custom(1.0 / 60.0)
	await _snap(chapter, "strike")
	print("BOSS_RIPOSTE ", id, " open=", ready, " damage=", damage, " spent=", not exposed.is_priority_target())
	if not baseline and (not ready or damage <= 10 or exposed.is_priority_target()):
		failed = true
	arena.queue_free()
	hud.queue_free()
	await get_tree().process_frame


func _snap(chapter: int, step: String) -> void:
	if folder.is_empty():
		return
	await RenderingServer.frame_post_draw
	var filename := "%d-%d-%s.png" % [get_window().size.x, chapter, step]
	if get_viewport().get_texture().get_image().save_png(folder.path_join(filename)) != OK:
		failed = true
