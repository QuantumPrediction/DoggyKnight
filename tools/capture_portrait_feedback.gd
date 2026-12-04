extends Node
## Replay the five reported moments through the real portrait viewport.
## PORTRAIT_FRAMES must name an output directory outside the shipped game.

var output := OS.get_environment("PORTRAIT_FRAMES")
var failed := false
var film := false

func _ready() -> void:
	if output.is_empty() or DisplayServer.get_name() == "headless":
		printerr("Set PORTRAIT_FRAMES and use an OpenGL display.")
		get_tree().quit(2)
		return
	run.call_deferred()

func frame(label: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var window_size := get_window().size
	if image == null or image.get_size() != window_size:
		failed = true
		return
	var file := "%dx%d-%s.png" % [window_size.x, window_size.y, label]
	if image.save_png(output.path_join(file)) != OK:
		failed = true

func run() -> void:
	DirAccess.make_dir_recursive_absolute(output)
	TranslationServer.set_locale("zh_TW")
	GameState.select_character(&"forest_ranger")
	for resolution: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]:
		get_window().size = resolution
		SafeArea.simulate_notch = resolution.y == 844
		film = OS.get_environment("PORTRAIT_FILM") == "1" and resolution.x == 360
		await get_tree().process_frame
		await get_tree().process_frame
		GameState.reset_run()
		var arena: Node = preload("res://game/combat/arena.tscn").instantiate()
		add_child(arena)
		var hero: GoldiePlayer = arena.get_player()
		hero.global_position = Vector2(86, 161)
		hero.set_move_override(Vector2(1, -1))
		var layer := CanvasLayer.new()
		add_child(layer)
		var hud = preload("res://ui/hud/hud.tscn").instantiate()
		layer.add_child(hud)
		hud.set_snacks(111, false)
		for tick in 12:
			await get_tree().physics_frame
			if film and tick % 2 == 0:
				await frame("run-rear-%02d" % tick)
		hud.set_snacks(112, true)
		for tick in 4:
			await get_tree().physics_frame
		await frame("hud112-rear")
		hero.set_move_override(Vector2(-1, 1))
		for tick in 14:
			await get_tree().physics_frame
			if film and tick % 2 == 0:
				await frame("run-front-%02d" % tick)
		await frame("front")
		hero.set_move_override(Vector2.ZERO)
		var target := arena.call("spawn_enemy", &"scarecrow", Vector2(132, 142)) as Node2D
		for tick in 36:
			await get_tree().physics_frame
		target.call("stun", 1.0)
		var effect := TechniqueVolley.launch(hero, target.global_position, target.get_instance_id(), Vector2.RIGHT, Vector3i(0, 1, 0))
		for tick in 28:
			await get_tree().physics_frame
			if (tick in [3, 11, 18, 21, 25] or (film and tick % 2 == 0)) and is_instance_valid(effect):
				await frame("star-%02d" % tick)
		arena.spawn_companion(&"bulldog")
		EventBus.level_completed.emit(&"1-1")
		for tick in 33:
			await get_tree().physics_frame
			if tick in [4, 12, 32] or (film and tick % 2 == 0):
				await frame("victory-%02d" % tick)
		layer.free()
		arena.free()
		await get_tree().process_frame
		var camp: Node = preload("res://game/camp/camp.tscn").instantiate()
		add_child(camp)
		await get_tree().process_frame
		await get_tree().process_frame
		var dog: CampGoldie = camp.get_goldie()
		for tick in 30:
			await get_tree().physics_frame
		await frame("camp-00")
		dog.pet()
		for tick in 115:
			await get_tree().physics_frame
			if tick in [5, 12, 20, 32, 52, 75, 89, 114] or (film and tick % 3 == 0):
				await frame("camp-%02d" % tick)
		camp.free()
		await get_tree().process_frame
	print("PORTRAIT FRAMES ", "FAILED" if failed else "OK")
	get_tree().quit(1 if failed else 0)
