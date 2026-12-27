extends "res://tests/line_a/fast_combat_test_base.gd"

func conjurer() -> MorganaBoss:
	make_fast_arena()
	var boss := spawn(&"morgana", Vector2(80, 160)) as MorganaBoss
	boss.set_physics_process(false)
	boss.target = player
	player.global_position = Vector2(123, 164)
	boss.rng.seed = 751
	return boss

func test_moon_seal_is_the_departure_circle_at_landing() -> void:
	var boss := conjurer()
	boss._start_teleport()
	var ring := boss.get_node("CounterSign") as BossCounterSign
	assert_eq(ring.point, boss.global_position)
	player.global_position = ring.point
	boss._arrive()
	assert_true(ring.confirmed)
	assert_true(boss.is_priority_target())
	assert_almost_eq(boss._phase_left, boss.rest(boss.teleport_recover) + boss.rest(boss.seal_recovery_bonus))
	assert_eq(ring.point, boss.global_position)
	boss._go_idle()
	assert_false(ring.visible)

func test_moon_seal_cannot_be_claimed_at_the_dangerous_destination_or_on_an_interrupted_cast() -> void:
	var boss := conjurer()
	boss._start_teleport()
	player.global_position = boss._teleport_to
	boss._arrive()
	assert_almost_eq(boss._phase_left, boss.rest(boss.teleport_recover))
	assert_false(boss.is_priority_target())
	assert_true(GameState.vigor < GameState.player_stats.max_vigor)
	boss._start_teleport()
	boss._cancel_attack()
	assert_false(boss.get_node("CounterSign").visible)
	assert_eq(boss.phase, MorganaBoss.Phase.IDLE)

func test_overlapping_teleport_circles_never_ask_the_player_to_stand_in_danger() -> void:
	var boss := conjurer()
	boss.teleport_min = 0.0
	boss.teleport_max = 0.0
	player.global_position = boss.global_position
	boss._start_teleport()
	assert_eq(boss._teleport_to, player.global_position)
	assert_false(boss.get_node("CounterSign").visible)
	boss._arrive()
	assert_almost_eq(boss._phase_left, boss.rest(boss.teleport_recover))

func kraken_cast(at: Vector2) -> KrakenBoss:
	make_fast_arena()
	player.global_position = at
	var boss := spawn(&"kraken", Vector2(76, 121)) as KrakenBoss
	boss.set_physics_process(false)
	boss.target = player
	boss.boss_phase = 2
	boss._start_tentacles()
	return boss

func test_mooring_catches_the_landed_arm_and_spares_the_second_strike() -> void:
	var boss := kraken_cast(Layout.ARENA_RECT.get_center())
	var arm := boss._slams[0]
	player.global_position += arm.direction.orthogonal() * 35.0
	assert_eq(boss.phase, KrakenBoss.Phase.TENTACLE)
	arm._slap()
	assert_eq(arm.hits, 0)
	assert_eq(boss._tentacles_left, 0)
	assert_true(boss.is_priority_target())
	assert_eq(boss.phase, KrakenBoss.Phase.RECOVER)
	assert_almost_eq(boss._phase_left, boss.rest(boss.tentacle_recover + boss.snag_recovery_bonus))

func test_an_off_post_lane_and_an_interrupted_arm_give_no_opening() -> void:
	var boss := kraken_cast(Vector2(41, 242))
	var arm := boss._slams[0]
	player.global_position += arm.direction.orthogonal() * 35.0
	arm._slap()
	assert_eq(boss._tentacles_left, 1)
	assert_false(boss.is_priority_target())
	assert_eq(boss.phase, KrakenBoss.Phase.TENTACLE)
	player.global_position = Layout.ARENA_RECT.get_center()
	boss._start_tentacles()
	arm = boss._slams.back()
	player.global_position += arm.direction.orthogonal() * 35.0
	boss._cancel_attack()
	arm._slap()
	assert_eq(boss.phase, KrakenBoss.Phase.IDLE)
	assert_false(boss.get_node("CounterSign").confirmed)

func pair_dragons() -> DragonBoss:
	make_fast_arena()
	var caster := spawn(&"white_dragon", Vector2(44, 168)) as DragonBoss
	var other := spawn(&"red_dragon", Vector2(92, 168)) as DragonBoss
	caster.set_physics_process(false)
	other.set_physics_process(false)
	caster.target = player
	player.global_position = Vector2(72, 168)
	return caster

func test_ice_breath_can_hit_its_fire_twin_only_once_with_the_same_sector() -> void:
	var caster := pair_dragons()
	var twin := caster.partner
	caster._start_breath_tell()
	player.global_position.y += 42
	twin.global_position.y += 80
	caster._start_breath()
	assert_eq(twin.hp, twin.max_hp)
	assert_false(twin.is_priority_target())
	twin.global_position.y -= 80
	caster._breathe_hits()
	caster._breathe_hits()
	assert_eq(twin.max_hp - twin.hp, caster.scaled_damage(caster.breath_damage))
	assert_true(caster.get_node("CounterSign").confirmed)
	assert_true(twin.is_priority_target())
	assert_false(caster.is_priority_target())

func test_staying_in_breath_or_starting_out_of_range_cannot_turn_it_against_the_twin() -> void:
	var caster := pair_dragons()
	var twin := caster.partner
	caster._start_breath_tell()
	caster._start_breath()
	player.global_position.y += 45
	caster._breathe_hits()
	assert_eq(twin.hp, twin.max_hp)
	assert_false(twin.is_priority_target())
	player.global_position = Vector2(158, 168)
	caster._start_breath_tell()
	caster._start_breath()
	assert_eq(twin.hp, twin.max_hp)
	assert_false(twin.is_priority_target())

func test_flanking_only_amplifies_ally_hits_on_the_raised_final_shield() -> void:
	make_fast_arena()
	var boss := spawn(&"mordred", Vector2(90, 165)) as MordredBoss
	boss.raise_shield()
	boss._go_idle()
	var at := boss.global_position
	var impact := at - Vector2(20, 0)
	player.global_position = impact
	boss.hit(5, impact, 0, DamageNumber.Style.ALLY)
	assert_eq(boss.shield_left, boss.shield_hp - 5)
	player.global_position = at + Vector2(25, 0)
	boss.hit(5, impact, 0)
	assert_eq(boss.shield_left, boss.shield_hp - 5)
	boss.hit(5, impact, 0, DamageNumber.Style.ALLY)
	assert_eq(boss.shield_left, boss.shield_hp - 15)
	player.global_position = at + Vector2(70, 0)
	boss.hit(5, impact, 0, DamageNumber.Style.ALLY)
	assert_eq(boss.shield_left, boss.shield_hp - 20)
	boss._drop_shield(false)
	player.global_position = at + Vector2(25, 0)
	boss.hit(5, impact, 0, DamageNumber.Style.ALLY)
	assert_eq(boss.hp, boss.max_hp - 5)

func test_downed_player_and_chapter_six_duel_keep_the_regular_shield_cost() -> void:
	make_fast_arena()
	var boss := spawn(&"mordred_duel", Vector2(90, 165)) as MordredBoss
	boss.raise_shield()
	boss._go_idle()
	var at := boss.global_position
	player.global_position = at + Vector2(25, 0)
	boss.hit(5, at - Vector2(20, 0), 0, DamageNumber.Style.ALLY)
	assert_eq(boss.shield_left, boss.shield_hp - 5)
	boss.duel = false
	player.take_damage(9999)
	assert_true(player.is_downed())
	boss.hit(5, at - Vector2(20, 0), 0, DamageNumber.Style.ALLY)
	assert_eq(boss.shield_left, boss.shield_hp - 10)
