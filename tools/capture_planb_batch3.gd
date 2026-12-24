extends Node
## Captures live OpenGL 540x960 BEFORE/AFTER frames for Plan B Batch 3 (Final 12 Arenas -> 36/36 100% 2K).

const OUT_ARG_PREFIX := "--out="


func _ready() -> void:
	_run.call_deferred()


func _snap(path: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_tree().root.get_texture().get_image()
	img.save_png(path)


func _freeze_node(n: Node) -> void:
	if n != null:
		n.set_physics_process(false)


func _run() -> void:
	var out_dir := "/tmp/planb_b3"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(OUT_ARG_PREFIX):
			out_dir = arg.trim_prefix(OUT_ARG_PREFIX)
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_tree().root.size = Vector2i(540, 960)
	LocaleService.apply_locale("zh_TW", false)
	GameState.profile = ProfileState.defaults()
	GameState.chapters_cleared = 6
	await get_tree().process_frame
	await get_tree().process_frame

	# 1. Ch.4-6 Sunken Palace (Kraken Boss Chamber)
	GameState.reset_run()
	GameState.select_character(&"golden_knight")
	var a1 := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	a1.spawn_telegraph_time = 0.0
	add_child(a1)
	a1.set_background(load("res://assets/backgrounds/sunken_palace.tscn") as PackedScene)
	a1.setup_stage_props(4, 6)
	a1.spawn_companion(&"tristan")
	_freeze_node(a1.spawn_enemy(&"kraken", Vector2(90, 118)))
	await _snap(out_dir + "/01_ch4_sunken_palace.png")
	a1.queue_free()
	await get_tree().process_frame

	# 2. Ch.5-6 Dragon Nest (Red & White Twin Dragons Boss Arena)
	GameState.reset_run()
	GameState.select_character(&"storm_weaver")
	var a2 := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	a2.spawn_telegraph_time = 0.0
	add_child(a2)
	a2.set_background(load("res://assets/backgrounds/dragon_nest.tscn") as PackedScene)
	a2.setup_stage_props(5, 6)
	a2.spawn_companion(&"lancelot")
	_freeze_node(a2.spawn_enemy(&"red_dragon", Vector2(68, 122)))
	_freeze_node(a2.spawn_enemy(&"white_dragon", Vector2(114, 122)))
	await _snap(out_dir + "/02_ch5_dragon_nest.png")
	a2.queue_free()
	await get_tree().process_frame

	# 3. Ch.6-5 Avalon Gate (Shadow Knights Before the Sacred Gate)
	GameState.reset_run()
	GameState.select_character(&"dawn_knight")
	var a3 := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	a3.spawn_telegraph_time = 0.0
	add_child(a3)
	a3.set_background(load("res://assets/backgrounds/avalon_gate.tscn") as PackedScene)
	a3.setup_stage_props(6, 5)
	a3.spawn_companion(&"bulldog")
	_freeze_node(a3.spawn_enemy(&"shadow_knight", Vector2(66, 134)))
	_freeze_node(a3.spawn_enemy(&"shadow_knight", Vector2(114, 138)))
	await _snap(out_dir + "/03_ch6_avalon_gate.png")
	a3.queue_free()
	await get_tree().process_frame

	# 4. Ch.6-6 Avalon Hill (Final Mordred Boss Arena)
	GameState.reset_run()
	GameState.select_character(&"golden_knight")
	var a4 := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	a4.spawn_telegraph_time = 0.0
	add_child(a4)
	a4.set_background(load("res://assets/backgrounds/avalon_hill.tscn") as PackedScene)
	a4.setup_stage_props(6, 6)
	a4.spawn_companion(&"bulldog")
	a4.spawn_companion(&"lancelot")
	a4.spawn_companion(&"gawain")
	_freeze_node(a4.spawn_enemy(&"mordred", Vector2(90, 120)))
	await _snap(out_dir + "/04_ch6_avalon_hill.png")
	a4.queue_free()
	await get_tree().process_frame

	print("PLANB_B3_CAPTURE_DONE ", out_dir)
	get_tree().quit(0)
