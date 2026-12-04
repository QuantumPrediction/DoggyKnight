extends TestCase
## Verifies ArenaProp (PR #55 arena_props_sheet.webp) placement safety across all 36 rooms,
## enemy spawn avoidance, EnemyProjectile cover blocking, and healing fountain behavior.

const ARENA_SCENE: PackedScene = preload("res://game/combat/arena.tscn")
const ARROW_DATA: ProjectileData = preload("res://data/enemies/projectiles/arrow.tres")


func test_all_36_rooms_have_safe_corridor_and_clear_player_start() -> void:
	var safe_bounds := Layout.ARENA_RECT.grow(-20.0)
	for chapter in range(1, GameState.CHAPTER_COUNT + 1):
		for level_index in 6:
			var specs := ArenaProp.layout_for(chapter, level_index)
			assert_eq(specs.size(), 2, "Ch.%d-%d should place 2 tactical props" % [chapter, level_index + 1])
			var p0: Vector2 = specs[0].position
			var p1: Vector2 = specs[1].position
			assert_true(safe_bounds.has_point(p0), "Prop 0 inside safe bounds for %d-%d" % [chapter, level_index + 1])
			assert_true(safe_bounds.has_point(p1), "Prop 1 inside safe bounds for %d-%d" % [chapter, level_index + 1])
			assert_true(p0.distance_to(Layout.PLAYER_START) >= 40.0, "Prop 0 clear of player start")
			assert_true(p1.distance_to(Layout.PLAYER_START) >= 40.0, "Prop 1 clear of player start")
			assert_true(p0.distance_to(p1) >= 60.0, "Wide navigable gap between props")


func test_props_survive_clear_and_block_enemy_projectiles() -> void:
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	await wait_frames(1)
	arena.setup_stage_props(1, 0)
	await wait_frames(1)
	assert_eq(arena.get_props().size(), 2)
	var prop := arena.get_props()[0] as ArenaProp
	# Spawn avoidance check
	var spot := arena._free_spot(prop.global_position, 6.0)
	assert_true(spot.distance_to(prop.global_position) >= ArenaProp.BODY_RADIUS + 6.0, "Enemy spawn avoids prop")
	# Arena clear preserves stage props
	arena.clear()
	await wait_frames(1)
	assert_eq(arena.get_props().size(), 2, "clear() preserves stage props")
	# Arrow fired directly at prop stops on cover
	var from := prop.global_position + Vector2(-32.0, 0.0)
	var arrow := EnemyProjectile.launch(arena, ARROW_DATA, from, Vector2.RIGHT, 80.0, 5)
	assert_not_null(arrow)
	for _i in 30:
		await get_tree().physics_frame
		if not is_instance_valid(arrow) or not arrow.is_flying():
			break
	assert_true(not is_instance_valid(arrow) or not arrow.is_flying(), "Non-piercing arrow stopped by cover prop")
	if is_instance_valid(arrow):
		assert_true(arrow.traveled < 45.0, "Arrow stopped at prop rather than flying full 80px")
	arena.queue_free()
	await wait_frames(1)


func test_room_3_healing_fountain_restores_vigor() -> void:
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	await wait_frames(1)
	arena.setup_stage_props(3, 2)
	await wait_frames(1)
	var fountain: ArenaProp = null
	for node in arena.get_props():
		var p := node as ArenaProp
		if p.prop_id == &"healing_fountain":
			fountain = p
			break
	assert_not_null(fountain, "Room 3 spawns a healing_fountain")
	GameState.reset_run()
	GameState.vigor = 50
	arena.player.global_position = fountain.global_position + Vector2(0.0, 12.0)
	fountain._heal_timer = 0.01
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert_true(GameState.vigor > 50, "Healing fountain restored nearby hero vigor")
	arena.queue_free()
	await wait_frames(1)
