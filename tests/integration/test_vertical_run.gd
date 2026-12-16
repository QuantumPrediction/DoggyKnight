extends TestCase

const ARENA := preload("res://game/combat/arena.tscn")
var arena: Node
var role_before: StringName
var character_before: StringName

func before_each() -> void:
	role_before = GameState.hero_class
	character_before = GameState.character_id
	# 這份測試核對的是原本手繪的姿勢(哪一張圖、哪一格)。v1.4 起平常跑步改用補了中間畫格的
	# 順暢動作圖(tests/mobile/test_v140_motion_flow.gd);原本的姿勢是「減少動態」時的畫法。
	ControlsConfig.set_reduce_motion(true)

func after_each() -> void:
	ControlsConfig.set_reduce_motion(false)
	if is_instance_valid(arena):
		arena.free()
	GameState.character_id = character_before
	GameState.hero_class = role_before
	GameState.reset_run()

func start_role(role: StringName) -> GoldiePlayer:
	GameState.hero_class = role
	GameState.reset_run()
	arena = ARENA.instantiate()
	add_child(arena)
	await wait_frames(2)
	return arena.call("get_player") as GoldiePlayer

func paint(player: GoldiePlayer, direction: Vector2, phase: float) -> AtlasTexture:
	var sprite := player.sprite
	player.facing = direction.normalized()
	sprite.play(&"run")
	var clock := phase * sprite.sprite_frames.get_frame_count(&"run")
	sprite.set_frame_and_progress(floori(clock), fmod(clock, 1.0))
	var skin := sprite.get_node("IllustratedActor")
	skin.call("_update")
	return skin.get("_tex") as AtlasTexture

func check_role(role: StringName) -> void:
	var player := await start_role(role)
	var skin := player.sprite.get_node("IllustratedActor") as Node2D
	var vertical_path := "res://assets/illustrated/motion/vertical_%s.png" % role
	var side_path := "res://assets/illustrated/motion/stride_%s.png" % role
	for row in 2:
		var direction := Vector2.DOWN if row == 0 else Vector2.UP
		for phase in 4:
			var cycle := float(phase) / 4.0
			var drawing := paint(player, direction, cycle)
			assert_not_null(drawing)
			if drawing == null:
				return
			assert_eq(drawing.atlas.resource_path, vertical_path)
			assert_eq(drawing.region, Rect2(256 * phase, 192 * row, 256, 192))
			for noise: float in [-0.08, 0.08]:
				player.sprite.flip_h = noise < 0.0
				assert_eq(paint(player, Vector2(noise, direction.y), cycle), drawing)
				assert_true(skin.transform.x.x > 0.0, "small changes in X cannot swap the painted weapon hand")
	var diagonal_path := "res://assets/illustrated/motion/diagonal_%s.webp" % Characters.valid_id(role)
	for direction: Vector2 in [Vector2(1, 1), Vector2(-1, -1)]:
		var tile := paint(player, direction, 0.64)
		assert_eq(tile.atlas.resource_path, diagonal_path)
		assert_eq(tile.region.position.x, (5 if direction.y < 0.0 else 2) * StoryArt.HERO_TILE.x)
		assert_eq(skin.scale.x < 0.0, direction.x < 0.0)
		assert_false(WornGear.SOCKETS.locate(String(role), tile).is_empty(), "斜向奔跑時保留裝備插槽")
	assert_eq(paint(player, Vector2.RIGHT, 0.64).atlas.resource_path, side_path)
	assert_eq(StoryArt.stride_phase(player.sprite, player.sprite.sprite_frames.get_frame_count(&"run"), 8), 5)

func test_knight_front_rear_and_diagonal() -> void:
	await check_role(&"knight")

func test_mage_front_rear_and_diagonal() -> void:
	await check_role(&"mage")

func test_archer_front_rear_and_diagonal() -> void:
	await check_role(&"archer")

func test_turn_margin_and_animation_transition() -> void:
	var player := await start_role(&"knight")
	var side := paint(player, Vector2.RIGHT, 0.0)
	var down := paint(player, Vector2.DOWN, 0.0)
	assert_ne(side, down)
	for angle: float in [68.0, 66.0, 69.0]:
		assert_eq(paint(player, Vector2.RIGHT.rotated(deg_to_rad(angle)), 0.0), down)
	var diagonal := paint(player, Vector2.ONE, 0.0)
	assert_ne(diagonal, side)
	assert_ne(diagonal, down)
	assert_eq(paint(player, Vector2.RIGHT.rotated(deg_to_rad(68.0)), 0.0), diagonal)
	assert_eq(paint(player, Vector2.RIGHT.rotated(deg_to_rad(72.0)), 0.0), down)
	player.sprite.play(&"idle")
	var skin := player.sprite.get_node("IllustratedActor")
	skin.call("_update")
	assert_eq(skin.get("_tex"), StoryArt.cell("motion/settle_knight", 1, 0, 2, 2), "idle keeps the last facing after the run clock resets")
	assert_eq(paint(player, Vector2.ONE, 0.0), diagonal)

func test_normal_input_moves_the_actor_in_the_painted_direction() -> void:
	var player := await start_role(&"archer")
	var skin := player.sprite.get_node("IllustratedActor")
	player.global_position = Vector2(90, 180)
	for direction: Vector2 in [Vector2.UP, Vector2.DOWN]:
		var start := player.global_position
		player.set_move_override(direction)
		for tick in 30:
			await get_tree().physics_frame
		assert_true((player.global_position - start).dot(direction) > 5.0)
		assert_eq(player.sprite.animation, &"run")
		skin.call("_update")
		var tex := skin.get("_tex") as AtlasTexture
		assert_eq(tex.atlas.resource_path, "res://assets/illustrated/motion/vertical_archer.png")
		assert_eq(tex.region.position.y, 192.0 if direction.y < 0.0 else 0.0)

func test_all_painted_feet_and_weapons_fit_the_registered_gutters() -> void:
	var signatures := {}
	for role: String in ["knight", "mage", "archer"]:
		var sheet := load("res://assets/illustrated/motion/vertical_%s.png" % role) as Texture2D
		assert_not_null(sheet)
		if sheet == null:
			return
		var image := sheet.get_image()
		assert_eq(image.get_size(), Vector2i(1024, 384))
		for index in 8:
			var tile := image.get_region(Rect2i(256 * (index % 4), 192 * (index / 4), 256, 192))
			signatures[hash(tile.get_data())] = true
			var top_left := Vector2i(256, 192)
			var bottom_right := Vector2i(-1, -1)
			for y in 192:
				for x in 256:
					if tile.get_pixel(x, y).a >= 32.0 / 255.0:
						top_left = top_left.min(Vector2i(x, y))
						bottom_right = bottom_right.max(Vector2i(x, y))
			assert_true(top_left.x >= 5 and top_left.y >= 5)
			assert_true(bottom_right.x <= 250)
			assert_true(absi(bottom_right.y - 176) <= 2, "foot contact shares the existing ground line")
			assert_true(bottom_right.y - top_left.y > 130, "the figure has a full painted body")
	assert_eq(signatures.size(), 24)


func test_all_six_identities_keep_their_paint_in_diagonal_run_and_rest() -> void:
	var prior := GameState.current_character()
	for id in Characters.IDS:
		GameState.select_character(id)
		var player := await start_role(Characters.archetype(id))
		var sheet := "res://assets/illustrated/motion/diagonal_%s.webp" % id
		for direction: Vector2 in [Vector2(1, 1), Vector2(-1, -1)]:
			var tile := paint(player, direction, 0.0)
			assert_eq(tile.atlas.resource_path, sheet)
			player.stride_direction = direction.normalized()
			player.stride_moving = false
			player.sprite.play(&"idle")
			var skin := player.sprite.get_node("IllustratedActor")
			skin.call("_update")
			var planted: AtlasTexture = skin.get("_tex")
			assert_eq(planted.atlas.resource_path, sheet)
			assert_eq(planted.region.position.x, (1 if direction.y > 0 else 4) * StoryArt.HERO_TILE.x)
			player.stride_direction = Vector2.ZERO
		arena.free()
		arena = null
	GameState.select_character(prior)


func _assert_settled_facing(player: GoldiePlayer, id: StringName, direction: Vector2) -> void:
	var skin := player.sprite.get_node("IllustratedActor") as Node2D
	skin.call("_update")
	var tex := skin.get("_tex") as AtlasTexture
	assert_eq(player.sprite.animation, &"idle")
	assert_eq(player.stride_direction, Vector2.ZERO, "an action must still clear the travelled direction")
	assert_false(player.stride_moving)
	assert_true(player.facing.is_equal_approx(direction.normalized()))
	if not is_zero_approx(direction.x):
		assert_eq(tex.atlas.resource_path, "res://assets/illustrated/motion/diagonal_%s.webp" % id)
		assert_eq(tex.region.position.x, (1 if direction.y > 0.0 else 4) * StoryArt.HERO_TILE.x)
		assert_eq(skin.scale.x < 0.0, direction.x < 0.0)
	elif Characters.IDS.find(id) >= 3:
		assert_eq(tex, StoryArt.character_pose(id, 8 if direction.y > 0.0 else 12))
		assert_true(skin.scale.x > 0.0, "front/rear paint keeps its authored handedness")
	else:
		assert_eq(tex, StoryArt.cell("motion/settle_" + String(Characters.archetype(id)), 1, 0 if direction.y > 0.0 else 1, 2, 2))
		assert_true(skin.scale.x > 0.0)
		assert_false(WornGear.SOCKETS.locate(String(Characters.archetype(id)), tex).is_empty())
	var worn: WornGear = skin.get("_worn")
	assert_eq(worn.character_id, id, "facing never substitutes an equipment identity")


func test_all_six_attack_and_hurt_recoveries_return_to_the_last_valid_facing() -> void:
	for id in Characters.IDS:
		GameState.select_character(id)
		var player := await start_role(Characters.archetype(id))
		player.set_physics_process(false)
		player.global_position = Vector2(90, 180)
		arena.set("spawn_telegraph_time", 0.0)
		var skin := player.sprite.get_node("IllustratedActor")
		for direction: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2(1, 1), Vector2(-1, -1)]:
			var enemy := arena.call("spawn_enemy", &"scarecrow_elite", player.global_position + direction.normalized() * 18.0) as EnemyBase
			enemy.set_physics_process(false)
			# A real target chooses facing during windup; it differs from the previous stride.
			player.stride_direction = Vector2.RIGHT
			player.stride_moving = true
			player._start_windup()
			player._update_visuals(0.0, Vector2.ZERO)
			skin.call("_update")
			assert_eq(player.sprite.animation, &"attack")
			assert_eq(player.stride_direction, Vector2.ZERO)
			var action: AtlasTexture = skin.get("_tex")
			assert_false(action.atlas.resource_path.contains("diagonal_") or action.atlas.resource_path.contains("settle_"), "facing cannot replace the attack painting")
			player._update_attack(maxf(player.tuning.attack_windup, player.loadout.windup) + 0.001, false)
			player._update_visuals(player.tuning.attack_anim_time + 0.001, Vector2.ZERO)
			_assert_settled_facing(player, id, direction)
			enemy.free()
			# Damage also resets the stride. Its reaction must finish before directional idle returns.
			player.stride_direction = Vector2.LEFT
			player.invuln_left = 0.0
			player.take_damage(1)
			player._update_visuals(0.0, Vector2.ZERO)
			skin.call("_update")
			assert_eq(player.sprite.animation, &"hurt")
			assert_eq(player.stride_direction, Vector2.ZERO)
			var reaction: AtlasTexture = skin.get("_tex")
			assert_false(reaction.atlas.resource_path.contains("diagonal_") or reaction.atlas.resource_path.contains("settle_"), "facing cannot replace the hurt painting")
			player._update_visuals(player.tuning.hurt_anim_time + 0.001, Vector2.ZERO)
			_assert_settled_facing(player, id, direction)
		arena.free()
		arena = null
