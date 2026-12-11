extends Node
## Uses real hits, live HUD and an isolated profile. Both revisions use this file.
const STEP := 1.0 / 60.0

func _ready() -> void:
	run.call_deferred()

func run() -> void:
	var notched := OS.get_environment("SCREEN_WIDTH") == "390"
	SafeArea.simulate_notch = notched
	get_window().size = Vector2i(390, 844) if notched else Vector2i(360, 640)
	TranslationServer.set_locale("zh_TW")
	for id: StringName in Characters.IDS + RoundTableHeroes.HERO_IDS:
		for reduced in [false, true]:
			if not await cast(id, reduced):
				get_tree().quit(2)
				return
	get_tree().quit(0)

func frame(tag: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var dest := OS.get_environment("CAPTURE_DIR").path_join(OS.get_environment("SCREEN_WIDTH") + "-" + tag + ".png")
	if image.save_png(dest) != OK:
		get_tree().quit(3)

func cast(id: StringName, reduced: bool) -> bool:
	seed(415)
	RoundTableHeroes.clear_active()
	GameState.select_character(RoundTableHeroes.archetype(id) if RoundTableHeroes.known(id) else id)
	if RoundTableHeroes.known(id) and not RoundTableHeroes.set_active_hero(id, 6).ok:
		return false
	GameState.reset_run()
	ControlsConfig.set_reduce_flashes(reduced)
	var arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	arena.spawn_telegraph_time = 0
	add_child(arena)
	var hero := arena.player as GoldiePlayer
	hero.global_position = Vector2(72, 165)
	hero.facing = Vector2.RIGHT
	hero.set_physics_process(false)
	var foe := arena.spawn_enemy(&"scarecrow", hero.global_position + Vector2(30, 0)) as EnemyBase
	foe.set_physics_process(false)
	foe.state = EnemyBase.State.ACTIVE
	foe.max_hp = 1000
	foe.hp = 1000
	var layer := CanvasLayer.new()
	add_child(layer)
	var hud := preload("res://ui/hud/hud.tscn").instantiate() as Control
	layer.add_child(hud)
	for i in 30:
		await get_tree().process_frame
	hero.add_loyalty(hero.tuning.loyalty_max)
	GameState.vigor -= 20
	var vigor_before := GameState.vigor
	var tag := "%s-%s" % [id, "quiet" if reduced else "full"]
	if not hero.use_ultimate():
		return false
	var ticks := 0
	while hero.is_ultimate_charging() and ticks < 60:
		hero._tick_ultimate(STEP)
		ticks += 1
		if ticks == 9:
			await frame(tag + "-charge")
		await get_tree().process_frame
	var arrows := get_tree().get_nodes_in_group(&"hero_projectile").size()
	for i in 3:
		await get_tree().process_frame
	await frame(tag + "-release")
	for i in 12:
		await get_tree().process_frame
	await frame(tag + "-recover")
	for i in 32:
		await get_tree().process_frame
	var loss := 1000 - foe.hp
	print("CAST ", JSON.stringify([str(id), reduced, ticks, arrows, loss, hero.ultimate_count, GameState.vigor - vigor_before]))
	layer.free()
	arena.free()
	await get_tree().process_frame
	return ticks < 60 and loss > 0
