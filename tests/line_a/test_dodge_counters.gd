extends "res://tests/line_a/combat_test_base.gd"
## One formation per class. Only the dodge contact or finisher input changes between runs.
const STEP := 1.0 / 60.0
const ORIGIN := Vector2(60, 160)
const FORMATIONS := {
	&"knight": [Vector2(22, 0), Vector2(-25, 0), Vector2(0, 64)],
	&"mage": [Vector2(58, 0), Vector2(-34, 54), Vector2(58, 39)],
	&"archer": [Vector2(34, 0), Vector2(35, 30), Vector2(90, 0), Vector2(90, -25)],
}

var previous_hero: StringName

func before_each() -> void:
	previous_hero = RoundTableHeroes.active_hero()
	RoundTableHeroes.clear_active()

func after_each() -> void:
	await super()
	RoundTableHeroes.set_active_hero(previous_hero, 6)

func begin_fight(id: StringName) -> void:
	GameState.select_character(id)
	GameState.reset_run()
	make_arena()
	player.set_physics_process(false)
	player.global_position = ORIGIN

func foe(offset: Vector2) -> EnemyBase:
	var enemy := spawn(&"scarecrow", ORIGIN + offset)
	enemy.set_physics_process(false)
	enemy.state = EnemyBase.State.ACTIVE
	enemy.max_hp = 1000
	enemy.hp = 1000
	return enemy

func evade(hit: bool) -> void:
	assert_true(player.request_dash())
	if hit:
		var before := GameState.vigor
		for i in 2:
			var arrow := EnemyProjectile.launch(arena, preload("res://data/enemies/projectiles/arrow.tres"),
					ORIGIN - Vector2(10, 0), Vector2.RIGHT, 24.0, 10)
			arrow._physics_process(0.1)
			assert_eq(arrow.hits, 1, "enemy arrow crossed the hero")
		assert_eq(GameState.vigor, before)
	for i in 17:
		player._physics_process(STEP)
	assert_eq(player.perfect_dodge_count, 1 if hit else 0)
	# Match post-dash positions for the three actions in this fixture.
	player.global_position = ORIGIN

func exercise(role: StringName, action: String) -> Array:
	begin_fight(role)
	evade(action == "counter")
	var targets: Array[EnemyBase] = []
	for offset: Vector2 in FORMATIONS[role]:
		targets.append(foe(offset))
	if action == "ultimate":
		player.add_loyalty(player.tuning.loyalty_max)
		assert_true(player.use_ultimate())
		for tick in 60:
			if not player.is_ultimate_charging():
				break
			player._tick_ultimate(STEP)
		assert_eq(player.ultimate_count, 1)
	else:
		for i in 40:
			player._update_attack(STEP, false)
			if player.swing_count == 1:
				break
		assert_eq(player.swing_count, 1)
		assert_almost_eq(player._dodge_counter_left, 0.0)
	# A pursuer reaches the cast origin after the spell has left. All three
	# mage cases use the same timeline, including the instant ground finisher.
	if role == &"mage":
		targets[1].global_position = ORIGIN + Vector2(-14, 0)
	for shot: HeroProjectile in get_tree().get_nodes_in_group(&"hero_projectile"):
		for tick in 80:
			if shot.is_queued_for_deletion():
				break
			shot._physics_process(STEP)
	var losses := targets.map(func(enemy: EnemyBase) -> int: return 1000 - enemy.hp)
	arena.free()
	arena = null
	player = null
	return losses

func check_moves(role: StringName, expected: Array) -> void:
	for index in 3:
		var mode: String = ["basic", "counter", "ultimate"][index]
		var losses := exercise(role, mode)
		print("COUNTER_MATRIX ", role, " ", mode, " ", losses)
		assert_eq(losses.map(func(loss: int) -> bool: return loss > 0), expected[index], mode)

func test_knight_cut_reaches_behind_only_after_dodge() -> void:
	check_moves(&"knight", [[true, false, false], [true, true, false], [true, true, true]])

func test_mage_seal_catches_pursuer_at_cast_origin() -> void:
	check_moves(&"mage", [[true, false, false], [true, true, false], [true, false, true]])

func test_archer_banks_once_instead_of_following_the_rear_lane() -> void:
	check_moves(&"archer", [[true, false, true, false], [true, true, false, false], [true, false, true, true]])

func test_empty_dodge_and_companion_charge_cannot_arm_a_special_cut() -> void:
	begin_fight(&"knight")
	evade(false)
	player._on_companion_counter(0.7)
	assert_almost_eq(player._dodge_counter_left, 0.0)
	assert_true(player.equipment_combat.charge_bonus > 0.0)

func test_stopping_late_or_falling_cancels_the_technique() -> void:
	begin_fight(&"mage")
	evade(true)
	player._on_companion_counter(0.8)
	player._physics_process(player.equipment_combat.rules.synergy_window + STEP)
	assert_almost_eq(player._dodge_counter_left, 0.0)
	assert_true(player.request_dash())
	player.take_damage(1)
	assert_true(player._dodge_counter_left > 0.0)
	player._go_down()
	player.revive()
	assert_almost_eq(player._dodge_counter_left, 0.0)

func test_veteran_heroes_keep_their_existing_dodge_bonus() -> void:
	for id: StringName in [&"shield_warden", &"storm_weaver", &"dawn_knight", &"lancelot_shiba", &"tristan_corgi"]:
		if RoundTableHeroes.known(id):
			assert_true(RoundTableHeroes.set_active_hero(id, 6).ok)
		begin_fight(id if not RoundTableHeroes.known(id) else &"knight")
		evade(true)
		assert_almost_eq(player._dodge_counter_left, 0.0)
		assert_almost_eq(player.equipment_combat.charge_bonus, GoldiePlayer.PERFECT_DODGE_COUNTER_BONUS)
		arena.free()
		arena = null

func test_mage_overlapping_seals_do_not_hit_twice() -> void:
	begin_fight(&"mage")
	evade(true)
	var primary := foe(Vector2(24, 0))
	var middle := foe(Vector2(12, 12))
	player._attack_target = primary
	player._fire_projectile()
	var shot := get_tree().get_first_node_in_group(&"hero_projectile") as HeroProjectile
	player.global_position += Vector2(0, 60)
	var follower := foe(Vector2(0, 55))
	shot._physics_process(0.25)
	assert_eq(shot.hits, 2)
	assert_eq(shot.hit_ids.count(middle.get_instance_id()), 1)
	assert_eq(follower.hp, 1000, "seal stays where the spell was cast")
