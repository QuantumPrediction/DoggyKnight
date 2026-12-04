extends "res://tests/line_a/combat_test_base.gd"

func before_each() -> void:
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.difficulty = &"normal"
	GameState.meta_upgrades = {}

func after_each() -> void:
	GameState.select_character(&"golden_knight")
	GameState.profile = ProfileState.defaults()
	await super()

func choose(id: StringName) -> CharacterBehavior:
	GameState.select_character(id)
	GameState.reset_run()
	make_arena()
	player.set_physics_process(false)
	player.global_position = Vector2(60, 160)
	player.facing = Vector2.RIGHT
	return player.character_behavior

func target(at: Vector2) -> EnemyBase:
	var enemy := spawn(&"scarecrow", at)
	enemy.set_physics_process(false)
	return enemy

func test_warden_front_guard_rejects_rear_and_unknown_origin_and_counters_once() -> void:
	var skill := choose(&"shield_warden")
	skill.tick(.1, true)
	skill.tick(.1, false)
	assert_eq(skill.incoming(20, Vector2.INF), 20)
	assert_eq(skill.incoming(20, player.global_position + Vector2.LEFT * 10), 20)
	assert_eq(skill.incoming(20, player.global_position + Vector2.RIGHT * 10), 9)
	assert_eq(skill.incoming(20, player.global_position + Vector2.RIGHT * 10), 20)
	assert_almost_eq(skill.attack_multiplier(), 1.7)
	assert_almost_eq(skill.attack_multiplier(), 1.0)
	skill.tick(.1, true)
	skill.tick(.1, false)
	assert_eq(skill.incoming(20, player.global_position + Vector2.RIGHT * 10), 20, "cooldown cannot be reset by tapping movement")

func test_storm_charges_only_on_movement_and_chains_unique_nearby_targets() -> void:
	var skill := choose(&"storm_weaver")
	var primary := target(Vector2(80, 160))
	var near := target(Vector2(100, 160))
	var far := target(Vector2(150, 230))
	var hp := near.hp
	skill.tick(3, false)
	skill.on_contact(primary.global_position, primary.get_instance_id())
	assert_eq(near.hp, hp)
	skill.tick(2, true)
	assert_almost_eq(skill.status().fraction, 1.0)
	skill.on_contact(primary.global_position, primary.get_instance_id())
	assert_true(near.hp < hp)
	assert_eq(far.hp, far.data.max_hp)
	var after := near.hp
	skill.on_contact(primary.global_position, primary.get_instance_id())
	assert_eq(near.hp, after)
	assert_almost_eq(skill.status().fraction, 0.0)

func test_dawn_needs_six_hits_and_ultimate_before_ranged_window() -> void:
	var skill := choose(&"dawn_knight")
	var base := GameState.player_stats.attack_range
	skill.on_ultimate()
	assert_eq(skill.reach(base), base)
	for i in 6:
		skill.on_contact(Vector2.ZERO, 0)
	assert_almost_eq(skill.status().fraction, 1.0)
	skill.on_ultimate()
	assert_eq(skill.reach(base), 92.0)
	var victim := target(Vector2(120, 160))
	var hp := victim.hp
	assert_true(skill.try_attack())
	assert_true(victim.hp < hp)
	skill.tick(5.1, false)
	assert_eq(skill.reach(base), base)
	assert_false(skill.try_attack())

func test_character_meter_updates_without_hiding_threat_priority() -> void:
	var skill := choose(&"storm_weaver")
	var hud := CombatReadout.new()
	add_child(hud)
	skill.tick(2, true)
	var snapshot := player.tactics_status()
	snapshot.warning_count = 2
	hud._on_status(snapshot)
	assert_eq(hud.action.text, tr("UI_TACTIC_WARNING_OVERLAP"))
	assert_eq(hud.detail.text, tr("UI_CHAR_STORM_READY"))
	assert_almost_eq(hud.meter, 1.0)

func test_each_new_character_has_complete_art_and_data_driven_tactic() -> void:
	for id in [&"shield_warden", &"storm_weaver", &"dawn_knight"]:
		assert_not_null(StoryArt.texture("characters/%s_portrait" % id))
		for pose in 16:
			assert_not_null(StoryArt.character_pose(id, pose))
		assert_false(Characters.tactic(id).contains("{"))
		assert_ne(Characters.tactic(id), Characters.get_data(id).tactic_key)
