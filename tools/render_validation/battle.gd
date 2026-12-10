extends Node
## The same driver runs against both commits. Use real player targeting,
## windup and collision. Only enemy movement and camera shake are frozen.
const ROOMS := [
	[&"golden_knight", "meadow", &"scarecrow_elite", 26.0],
	[&"moon_sage", "crystal_cave", &"shadow_wolf", 62.0],
	[&"forest_ranger", "castle_courtyard", &"armored_husk", -69.0],
]
var prefix: String
var failed := false

func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	GameState.sound_on = false
	GameState.music_on = false
	TranslationServer.set_locale("zh_TW")
	for size in [Vector2i(360, 640), Vector2i(390, 844)]:
		get_tree().root.size = size
		SafeArea.simulate_notch = size.y == 844
		await get_tree().process_frame
		for room in ROOMS:
			prefix = "%dx%d-%s-" % [size.x, size.y, room[0]]
			await _fight(room)
	get_tree().quit(1 if failed else 0)

func _fight(room: Array) -> void:
	seed(125)
	GameState.select_character(room[0])
	GameState.chapter = StoryArt.world_id(room[1]).x
	GameState.reset_run()
	var arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	arena.spawn_telegraph_time = 0.0
	add_child(arena)
	arena.set_process(false)
	arena.set_background(load("res://assets/backgrounds/%s.tscn" % room[1]))
	var hud := CanvasLayer.new()
	add_child(hud)
	hud.add_child(preload("res://ui/hud/hud.tscn").instantiate())
	var player := arena.get_player() as GoldiePlayer
	player.rng.seed = 19
	player.set_move_override(Vector2.ZERO)
	player.joystick.hide()
	player.position = Vector2(90 - room[3] * 0.5, 166)
	player.set_physics_process(false)
	var target := arena.spawn_enemy(room[2], player.position + Vector2(room[3], 0)) as EnemyBase
	target.set_physics_process(false)
	var original_hp := target.hp
	for pos in [Vector2(39, 86), Vector2(147, 85), Vector2(120, 257)]:
		var extra := arena.spawn_enemy(&"scarecrow_archer" if pos.x < 50 else room[2], pos)
		extra.set_physics_process(false)
	for tick in 4:
		await get_tree().process_frame
	await _snap("ready")
	var charged := false
	var released := false
	var hit := false
	var release_tick := -1
	for tick in 100:
		player._physics_process(1.0 / 60.0)
		await get_tree().process_frame
		if not charged and player.sprite.animation == &"attack" and not player.sprite.is_playing():
			await _snap("charge")
			charged = true
		if not released and player.swing_count > 0:
			await _snap("release")
			released = true
			release_tick = tick
		if released and tick == release_tick + 11 and room[0] != &"golden_knight":
			await _snap("flight")
		if player.last_swing_hits > 0 and target.hp < original_hp:
			for i in 3:
				await get_tree().process_frame
			await _snap("contact")
			hit = true
			break
	print(prefix, " charged=", charged, " released=", released, " hit=", hit, " hp=", target.hp)
	if not (charged and released and hit):
		failed = true
	arena.free()
	hud.free()
	await get_tree().process_frame

func _snap(phase: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var path := OS.get_environment("CAMP_WORKSHOP_FRAMES").path_join(prefix + phase + ".png")
	if image == null or image.save_png(path) != OK:
		push_error("Could not save " + path)
		failed = true
