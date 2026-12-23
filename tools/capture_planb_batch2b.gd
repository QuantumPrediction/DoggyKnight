extends Node
## Captures live OpenGL 540x960 BEFORE/AFTER frames for Plan B Batch 2B (7 Heroes + Ch.4 Sunken Realm Arenas).

const OUT_ARG_PREFIX := "--out="


func _ready() -> void:
	_run.call_deferred()


func _snap(path: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_tree().root.get_texture().get_image()
	img.save_png(path)


func _run() -> void:
	var out_dir := "/tmp/planb_b2b"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(OUT_ARG_PREFIX):
			out_dir = arg.trim_prefix(OUT_ARG_PREFIX)
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_tree().root.size = Vector2i(540, 960)
	LocaleService.apply_locale("zh_TW", false)
	GameState.profile = ProfileState.defaults()
	GameState.profile.store.all_heroes = true
	GameState.profile.store.verified = true
	GameState.chapters_cleared = 6
	await get_tree().process_frame
	await get_tree().process_frame

	# 1. Hero Class Select: Storm Weaver (showing all 6 2K hero tabs + Storm Weaver 2K banner + Arc 2 lore!)
	RoundTableHeroes.clear_active()
	var picker := HeroClassSelect.new()
	add_child(picker)
	await get_tree().process_frame
	picker.select(&"storm_weaver")
	await _snap(out_dir + "/01_hero_storm_weaver.png")

	# 2. Hero Class Select: Sir Lancelot Shiba (showing 2K Lancelot Shiba banner)
	RoundTableHeroes.set_active_hero(&"lancelot_shiba", 6)
	picker.select(&"lancelot_shiba")
	await _snap(out_dir + "/02_hero_lancelot_shiba.png")
	picker.queue_free()
	RoundTableHeroes.clear_active()
	await get_tree().process_frame

	# 3. Ch.4-3 Pirate Ship Arena
	GameState.reset_run()
	GameState.select_character(&"forest_ranger")
	var a1 := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	a1.spawn_telegraph_time = 0.0
	add_child(a1)
	a1.set_background(load("res://assets/backgrounds/pirate_ship.tscn") as PackedScene)
	a1.setup_stage_props(4, 3)
	a1.spawn_enemy(&"crab", Vector2(72, 148))
	a1.spawn_enemy(&"crab", Vector2(114, 152))
	await _snap(out_dir + "/03_ch4_pirate_ship.png")
	a1.queue_free()
	await get_tree().process_frame

	# 4. Ch.4-5 / Arc 2 Ch.9 Sunken City Arena (with Jellyfish Queen Living Boss!)
	GameState.reset_run()
	GameState.select_character(&"golden_knight")
	var a2 := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	a2.spawn_telegraph_time = 0.0
	add_child(a2)
	a2.set_background(load("res://assets/backgrounds/sunken_city.tscn") as PackedScene)
	a2.setup_stage_props(4, 5)
	a2.spawn_companion(&"tristan")
	a2.spawn_companion(&"gawain")
	var jq := a2.spawn_enemy(&"jellyfish_queen", Vector2(90, 128)) as Node2D
	if jq != null:
		jq.set_physics_process(false)
	await _snap(out_dir + "/04_ch4_sunken_city_arc2_ch9.png")
	a2.queue_free()
	await get_tree().process_frame

	print("PLANB_B2B_CAPTURE_DONE ", out_dir)
	get_tree().quit(0)
