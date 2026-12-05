extends "res://tests/line_a/combat_test_base.gd"
## A2、A3:傷害公式(含 next_level_bonus 與 damage_taken_mult)、活力、無敵時間、player_downed。


func test_player_damage_formula() -> void:
	var stats := StatBlock.new()
	assert_eq(CombatMath.player_damage(stats, 0.0), 10, "基準攻擊力")
	assert_eq(CombatMath.player_damage(stats, 0.1), 11, "下一關加成 +10%")
	assert_eq(CombatMath.player_damage(stats, 0.15), 12, "11.5 四捨五入")
	assert_eq(CombatMath.player_damage(stats, 0.0, 2.0), 20, "握手雙倍")
	assert_eq(CombatMath.player_damage(stats, 0.05, 2.0), 21)
	stats.attack_damage = 1
	assert_eq(CombatMath.player_damage(stats, 0.0, 0.1), 1, "最少 1")


func test_damage_taken_formula() -> void:
	var stats := StatBlock.new()
	assert_eq(CombatMath.damage_taken(8, stats), 8)
	stats.damage_taken_mult = 0.8
	assert_eq(CombatMath.damage_taken(8, stats), 6, "坐下:8 × 0.8 = 6.4")
	assert_eq(CombatMath.damage_taken(22, stats), 18, "22 × 0.8 = 17.6")
	assert_eq(CombatMath.damage_taken(1, stats), 1, "最少 1")
	assert_eq(CombatMath.damage_taken(0, stats), 0)


func test_player_announces_vigor_and_loyalty_on_enter() -> void:
	var vigor := watch_signal(EventBus.vigor_changed)
	var loyalty := watch_signal(EventBus.loyalty_changed)
	GameState.vigor = 70
	make_arena()
	assert_eq(vigor.count, 1, "進場時發一次 vigor_changed")
	assert_eq(vigor.last_args(), [70, 100])
	assert_eq(loyalty.count, 1)
	assert_eq(loyalty.last_args(), [0.0, 100.0])


func test_take_damage_applies_mult_writes_vigor_and_emits() -> void:
	make_arena()
	var vigor := watch_signal(EventBus.vigor_changed)
	var damaged := watch_signal(EventBus.player_damaged)
	GameState.player_stats.damage_taken_mult = 0.8
	player.take_damage(10)
	assert_eq(GameState.vigor, 92)
	assert_eq(damaged.last_args(), [8])
	assert_eq(vigor.last_args(), [92, 100])
	player.take_damage(10)
	assert_eq(GameState.vigor, 92, "無敵時間內不再受傷")
	assert_true(player.invuln_left > 0.0)
	player.invuln_left = 0.0
	player.take_damage(10)
	assert_eq(GameState.vigor, 84)
	assert_eq(vigor.count, 2)


func test_invulnerability_wears_off_and_player_blinks() -> void:
	make_arena()
	player.take_damage(5)
	await wait_physics(6)
	var blinked := false
	for i in 20:
		if not player.sprite.visible:
			blinked = true
		await get_tree().physics_frame
	assert_true(blinked, "受擊後閃爍")
	await wait_physics(40)
	assert_eq(player.invuln_left, 0.0, "無敵時間結束")
	assert_true(player.sprite.visible)


func test_heal_caps_at_max_vigor() -> void:
	make_arena()
	GameState.vigor = 50
	var vigor := watch_signal(EventBus.vigor_changed)
	player.heal(30)
	assert_eq(GameState.vigor, 80)
	player.heal(100)
	assert_eq(GameState.vigor, 100)
	assert_eq(vigor.last_args(), [100, 100])


func test_player_downed_once_and_falls_asleep() -> void:
	make_arena()
	var downed := watch_signal(EventBus.player_downed)
	GameState.vigor = 5
	player.take_damage(50)
	assert_eq(GameState.vigor, 0)
	assert_eq(downed.count, 1)
	assert_true(player.is_downed())
	player.invuln_left = 0.0
	player.take_damage(10)
	player.take_damage(10)
	assert_eq(downed.count, 1, "player_downed 只發一次")
	player.heal(10)
	assert_eq(GameState.vigor, 0, "睡著後不回復(重試由 B 線重設活力)")
	await wait_physics(3)
	assert_eq(player.sprite.animation, &"sleep")
	assert_eq(player.velocity, Vector2.ZERO)
	assert_false(player.joystick.enabled, "睡著後不能操作")


func test_swing_damage_uses_live_stats_and_next_level_bonus() -> void:
	make_arena()
	GameState.next_level_bonus = 0.5
	var enemy := spawn(&"scarecrow_elite", player.global_position + Vector2(18, 0))
	enemy.set_physics_process(false)
	var landed := await wait_until(func() -> bool: return enemy.hp < 75, 60)
	assert_true(landed, "停下時自動攻擊附近的敵人")
	assert_eq(enemy.hp, 75 - 15, "10 × (1 + 0.5) = 15")
	assert_eq(player.last_swing_damage, 15)
	GameState.player_stats.attack_damage = 20
	var hp_before := enemy.hp
	landed = await wait_until(func() -> bool: return enemy.hp < hp_before, 60)
	assert_true(landed)
	assert_eq(hp_before - enemy.hp, 30, "把戲在關卡中改變數值,下一下立刻生效")


func test_swings_build_loyalty() -> void:
	make_arena()
	var loyalty := watch_signal(EventBus.loyalty_changed)
	var enemy := spawn(&"scarecrow_elite", player.global_position + Vector2(-18, 0))
	enemy.set_physics_process(false)
	await wait_until(func() -> bool: return loyalty.count > 0, 60)
	assert_almost_eq(player.loyalty, player.tuning.loyalty_per_hit, 0.001)
	assert_eq(loyalty.last_args(), [player.tuning.loyalty_per_hit, player.tuning.loyalty_max])


func test_revive_wakes_the_player_up() -> void:
	make_arena()
	GameState.vigor = 1
	player.take_damage(5)
	assert_true(player.is_downed())
	var vigor := watch_signal(EventBus.vigor_changed)
	player.revive()
	assert_false(player.is_downed())
	assert_eq(GameState.vigor, 100)
	assert_eq(vigor.last_args(), [100, 100])
	assert_true(player.joystick.enabled)


func test_all_six_real_revives_keep_the_combat_endpoints_outfit_and_foot_line() -> void:
	for id in Characters.IDS:
		GameState.select_character(id)
		GameState.reset_run()
		make_arena()
		player.set_physics_process(false)
		await wait_frames(2)
		player.global_position = Vector2(90, 180)
		player.facing = Vector2.UP
		player.stride_direction = Vector2.UP
		player.stride_moving = true
		player.stride_moving = false
		var skin := player.sprite.get_node("IllustratedActor") as Node2D
		skin.call("_update")
		var standing: Texture2D = skin.get("_tex")
		var standing_rect: Rect2 = skin.get("_rect")
		var ground_y := _painted_foot_y(skin, standing, standing_rect, id)
		player.take_damage(100000)
		assert_true(player.is_downed())
		assert_eq(player.illustrated_revive_phase(), -1.0, "sleeping alone does not start a revive")
		assert_eq(player.stride_direction, Vector2.ZERO)
		skin.call("_update")
		var downed: Texture2D = skin.get("_tex")
		var downed_rect: Rect2 = skin.get("_rect")
		var worn: WornGear = skin.get("_worn")
		var equipment_before := GameState.run_equipment.duplicate(true)
		player.revive()
		player.set_move_override(Vector2.RIGHT)
		var at := player.global_position
		var protection := player.invuln_left
		var swings := player.swing_count
		var duration := player.tuning.revive_wake_time
		var sheet := "res://assets/illustrated/motion/revive_%s.webp" % id
		var elapsed := 0.0
		var fractions: Array[float] = [0.0, 0.22, 0.42, 0.62, 0.84]
		for stage in fractions.size():
			var at_time := duration * fractions[stage]
			player._physics_process(at_time - elapsed)
			elapsed = at_time
			var phase := player.illustrated_revive_phase()
			skin.call("_update")
			var tex := skin.get("_tex") as AtlasTexture
			var rect: Rect2 = skin.get("_rect")
			if stage == 0:
				assert_eq(tex, downed, "the first frame is the actual equipped downed painting")
				assert_eq(rect, downed_rect, "premium downed registration must not be stretched into a common atlas")
			elif stage == 4:
				assert_eq(tex, standing, "the last frame is the actual directional standing painting")
				assert_eq(rect, standing_rect)
			else:
				assert_eq(tex.atlas.resource_path, sheet)
				assert_eq(tex.region, Rect2(256 * (stage - 1), 0, 256, 192))
			assert_false(tex.atlas.resource_path.contains("/wake_"), "camp clothes must never replace a combat identity")
			assert_almost_eq(_painted_foot_y(skin, tex, rect, id), ground_y, 0.001)
			assert_eq(player.sprite.scale, Vector2.ONE, "authored rise must not add a second squash or jump")
			assert_eq(player.sprite.position, Vector2.ZERO)
			assert_almost_eq(phase, fractions[stage], 0.001)
			assert_true(player.is_waking())
			assert_eq(player.global_position, at, "held input cannot move during the existing revive lock")
			assert_eq(player.velocity, Vector2.ZERO)
			assert_eq(player.swing_count, swings)
			assert_eq(player.sprite.animation, &"idle", "paint must not replace the original animation clock")
			assert_almost_eq(player.invuln_left, protection - elapsed, 0.001)
			skin.call("_update")
			assert_eq(player.illustrated_revive_phase(), phase, "drawing is a read-only observer of the revive")
		# Stay locked up to the original endpoint, then inspect the real post-revive stand.
		player.set_move_override(Vector2.ZERO)
		player._physics_process(duration - elapsed - 0.001)
		assert_true(player.is_waking())
		player._physics_process(0.031)
		assert_false(player.is_waking())
		assert_eq(player.illustrated_revive_phase(), -1.0)
		skin.call("_update")
		var recovered: AtlasTexture = skin.get("_tex")
		assert_eq(recovered, standing)
		assert_eq(skin.get("_rect"), standing_rect)
		assert_eq(skin.get("_revive_blend"), 0.0, "a completed revive leaves no blended sleep image")
		assert_null(skin.get("_revive_next"))
		assert_almost_eq(_painted_foot_y(skin, recovered, standing_rect, id), ground_y, 0.001)
		assert_eq(player.sprite.scale, Vector2.ONE)
		assert_eq(player.sprite.position, Vector2.ZERO)
		assert_eq(skin.get("_worn"), worn)
		assert_eq(worn.character_id, id)
		assert_eq(GameState.current_character(), id)
		assert_eq(GameState.run_equipment, equipment_before)
		arena.free()
		arena = null
		player = null


func _painted_foot_y(skin: Node2D, texture: Texture2D, rect: Rect2, id: StringName) -> float:
	var fraction := StoryArt.HERO_SOLE_Y / StoryArt.HERO_TILE.y
	var atlas := texture as AtlasTexture
	if atlas.atlas.resource_path.contains("/characters/"):
		var cell := atlas.atlas.get_size() / 4.0
		var index := int(atlas.region.position.y / cell.y) * 4 + int(atlas.region.position.x / cell.x)
		fraction = Characters.get_data(id).motion_soles[index]
	return skin.to_global(Vector2(0, rect.position.y + rect.size.y * fraction)).y


func test_zero_duration_revive_releases_the_paint_immediately() -> void:
	make_arena()
	player.set_physics_process(false)
	await wait_frames(2)
	player.tuning = player.tuning.duplicate()
	player.tuning.revive_wake_time = 0.0
	player.take_damage(100000)
	player.revive()
	assert_false(player.is_waking())
	assert_eq(player.illustrated_revive_phase(), -1.0)
	var skin := player.sprite.get_node("IllustratedActor")
	skin.call("_update")
	var tex := skin.get("_tex") as AtlasTexture
	assert_false(tex.atlas.resource_path.contains("wake_"))
