extends Node
## Staged OpenGL comparison. Run with an isolated user profile, CAPTURE_DIR
## and --resolution 360x640 or 390x844. The live HUD attaches the paint layer.

var size_string: String
var output := OS.get_environment("CAPTURE_DIR")
var arena: CombatArena
var hero: GoldiePlayer
var primary: EnemyBase
var results := []


func _ready() -> void:
	run.call_deferred()


func world() -> void:
	if is_instance_valid(arena):
		remove_child(arena)
		arena.queue_free()
		await get_tree().process_frame
	GameState.select_character(&"golden_knight")
	GameState.reset_run()
	arena = preload("res://game/combat/arena.tscn").instantiate()
	arena.spawn_telegraph_time = 0.0
	add_child(arena)
	arena.set_background(load("res://assets/backgrounds/farm_fence.tscn"))
	hero = arena.get_player() as GoldiePlayer
	hero.set_physics_process(false)
	hero.global_position = Vector2(37, 147)
	hero.facing = Vector2.RIGHT
	for xy in [Vector2(64, 147), Vector2(98, 147), Vector2(128, 144)]:
		var foe := arena.spawn_enemy(&"scarecrow_elite", xy) as EnemyBase
		foe.set_physics_process(false)
		foe.hp = 1000
		if xy.x == 64:
			primary = foe
	var warning := AttackTelegraph.make_circle(12)
	arena.add_child(warning)
	warning.global_position = Vector2(86, 173)
	warning.progress = 0.60
	for i in 3:
		await get_tree().process_frame


func shot(label: String, ranks: Vector3i, elapsed: float) -> void:
	await world()
	var v := TechniqueVolley.launch(hero, primary.global_position, primary.get_instance_id(), Vector2.RIGHT, ranks)
	v.set_physics_process(false)
	v._physics_process(elapsed)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var filename := size_string + "-" + label + ".png"
	var picture := get_viewport().get_texture().get_image()
	picture.save_png(output.path_join(filename))
	var result := {"name": filename, "frame_size": str(picture.get_size()), "technique_ranks": str(ranks),
		"time_seconds": elapsed, "hops": v.arcs.size(), "pending_or_landed_stars": v.stars.size(),
		"disc_hits": v.blade_hits, "paint_layers": v.get_child_count(), "pairs": hero.abilities.landed_pairs,
		"primary_hp": primary.hp, "reduced_flashes": ControlsConfig.reduce_flashes()}
	results.append(result)
	print("CAPTURE ", result)


func run() -> void:
	if DisplayServer.get_name() == "headless" or output.is_empty():
		AppLifecycle.request_quit(2)
		return
	DirAccess.make_dir_recursive_absolute(output)
	seed(831)
	var wh := get_window().size
	size_string = "%dx%d" % [wh.x, wh.y]
	SafeArea.simulate_notch = wh.y == 844
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var hud := preload("res://ui/hud/hud.tscn").instantiate()
	layer.add_child(hud)
	var old_flashes := ControlsConfig.reduce_flashes()
	ControlsConfig.set_reduce_flashes(false)
	await shot("opening", Vector3i(1, 0, 0), 0.052)
	await shot("arc_gale", Vector3i(2, 0, 1), 0.070)
	await shot("gale_star", Vector3i(0, 1, 2), 0.220)
	await shot("star_arc", Vector3i(1, 2, 0), 0.396)
	await shot("all", Vector3i(3, 3, 3), 0.100)
	ControlsConfig.set_reduce_flashes(true)
	await shot("reduced", Vector3i(3, 3, 3), 0.100)
	var file := FileAccess.open(output.path_join(size_string + ".json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(results, "\t"))
	file.close()
	SafeArea.simulate_notch = false
	ControlsConfig.set_reduce_flashes(old_flashes)
	arena.queue_free()
	layer.queue_free()
	await get_tree().process_frame
	AppLifecycle.request_quit()
