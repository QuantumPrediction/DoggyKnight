extends "res://tests/line_a/fast_combat_test_base.gd"
## The gold counter is only earned by a successful dodge or a chapter mechanic.
## These checks use the real enemy and player hit routes, even for interrupted moves.


func _knight(id: StringName = &"black_knight") -> BlackKnightBoss:
	make_fast_arena()
	var boss := spawn(id, Vector2(80, 160)) as BlackKnightBoss
	boss.set_physics_process(false)
	boss.target = player
	player.global_position = boss.global_position + Vector2(25, 0)
	return boss


func _sidestep(boss: BlackKnightBoss) -> void:
	boss._start_slam()
	player.global_position = boss.global_position + Vector2(boss.slam_radius + 1.0, 0)
	boss._slam()


func test_sidestep_outside_the_red_circle_and_strike_once_to_cancel_the_wave() -> void:
	var boss := _knight()
	boss.boss_phase = 2
	var vigor := GameState.vigor
	_sidestep(boss)
	assert_eq(GameState.vigor, vigor)
	assert_true(boss.is_priority_target())
	assert_true(boss._wave_pending)
	assert_true(boss._phase_left >= boss.rest(boss.slam_recover))
	player.global_position = boss.global_position + Vector2(29, 0)
	var decoy := spawn(&"scarecrow", player.global_position + Vector2(9, 0))
	assert_eq(player._nearest_enemy(34.0), boss)
	var changed := watch_signal(EventBus.boss_hp_changed)
	player._strike(boss, 10, 0.0)
	assert_eq(boss.hp, boss.max_hp - 20)
	assert_eq(changed.count, 1)
	assert_false(boss._wave_pending)
	assert_false(boss.is_priority_target())
	assert_eq(player._nearest_enemy(34.0), decoy)
	player._strike(boss, 10, 0.0)
	assert_eq(boss.hp, boss.max_hp - 30)
	boss._ai(boss._phase_left + 0.01)
	assert_eq(boss.phase, BlackKnightBoss.Phase.IDLE)


func test_waiting_outside_or_standing_on_the_edge_never_earns_a_counter() -> void:
	var boss := _knight()
	player.global_position = boss.global_position + Vector2(boss.slam_radius + 1.0, 0)
	_sidestep(boss)
	assert_false(boss.is_priority_target())
	var vigor := GameState.vigor
	player.global_position = boss.global_position + Vector2(boss.slam_radius, 0)
	boss._start_slam()
	boss._slam()
	assert_true(GameState.vigor < vigor)
	assert_false(boss.is_priority_target())


func test_dashing_through_impact_earns_a_counter_and_oversized_hits_are_capped() -> void:
	var boss := _knight()
	boss._start_slam()
	var vigor := GameState.vigor
	assert_true(player.request_dash())
	boss._slam()
	assert_eq(GameState.vigor, vigor)
	assert_true(boss.is_priority_target())
	boss.hit(140, player.global_position, 0.0, DamageNumber.Style.CRIT)
	assert_eq(boss.hp, boss.max_hp - 140 - roundi(boss.max_hp * 0.035))


func test_ally_damage_hazards_and_empty_hits_leave_the_choice_to_the_hero() -> void:
	var boss := _knight()
	boss.boss_phase = 2
	_sidestep(boss)
	boss.hit(5, player.global_position, 0.0, DamageNumber.Style.ALLY)
	boss.take_damage(3)
	boss.hit(0, player.global_position, 0.0)
	assert_eq(boss.max_hp - boss.hp, 8)
	assert_true(boss.is_priority_target())
	assert_true(boss._wave_pending)
	var elapsed := boss._phase_left + 0.01
	boss._tick_custom(elapsed)
	boss._ai(elapsed)
	assert_false(boss.is_priority_target())
	assert_false(boss.get_node("Riposte").visible)
	assert_eq(boss.phase, BlackKnightBoss.Phase.WAVE_TELL)
	assert_eq(boss._telegraph.shape, AttackTelegraph.Shape.LINE)
	boss.hit(10, player.global_position, 0.0)
	assert_eq(boss.max_hp - boss.hp, 18)


func test_ally_hammer_stun_preserves_the_earned_counter_but_not_across_a_roar() -> void:
	var boss := _knight()
	_sidestep(boss)
	boss.hit(8, player.global_position, 0.0, DamageNumber.Style.ALLY)
	boss.stun(0.3)
	assert_true(boss.is_stunned())
	assert_true(boss.is_priority_target())
	boss.take_damage(boss.max_hp / 2)
	assert_false(boss.is_priority_target())
	assert_false(boss.get_node("Riposte").visible)


func test_roar_and_defeat_clear_openings_and_never_award_a_second_hit() -> void:
	var boss := _knight()
	_sidestep(boss)
	boss.take_damage(boss.max_hp / 2)
	assert_false(boss.is_priority_target())
	assert_false(boss.get_node("Riposte").visible)
	boss.offer_riposte(1.0)
	assert_false(boss.is_priority_target())
	boss._go_idle()
	boss.hp = 15
	boss.offer_riposte(1.0)
	var changed := watch_signal(EventBus.boss_hp_changed)
	boss.hit(10, player.global_position, 0.0)
	assert_eq(changed.count, 1)
	assert_true(boss.defeated)
	assert_false(boss.is_priority_target())
	assert_false(boss.get_node("Riposte").visible)


func test_charge_only_rewards_the_unhurt_hero_and_respects_the_line_width() -> void:
	var boss := _knight()
	boss._start_charge()
	boss._begin_charge()
	var vigor := GameState.vigor
	player.global_position = boss.global_position + Vector2(0, boss.charge_width * 0.5 + 1.0)
	boss._ai(0.01)
	boss._bonk()
	assert_eq(GameState.vigor, vigor)
	assert_true(boss.is_priority_target())
	boss._cancel_attack()
	boss._start_charge()
	boss._begin_charge()
	player.global_position = boss.global_position + Vector2(0, 8)
	boss._ai(0.01)
	boss._bonk()
	assert_true(GameState.vigor < vigor)
	assert_false(boss.is_priority_target())


func test_phantom_has_no_real_knight_opening() -> void:
	var boss := _knight(&"phantom_knight")
	_sidestep(boss)
	assert_false(boss.is_priority_target())
	boss._bonk()
	assert_false(boss.is_priority_target())


func test_only_a_flanking_shield_break_offers_a_counter() -> void:
	make_fast_arena()
	var boss := spawn(&"mordred", Vector2(80, 160)) as MordredBoss
	boss.boss_phase = 2
	player.global_position = boss.global_position + Vector2(25, 0)
	boss.raise_shield()
	boss._go_idle()
	boss.hit(boss.shield_hp, player.global_position, 0.0, DamageNumber.Style.ALLY)
	assert_true(boss.is_break_stunned())
	assert_false(boss.is_priority_target())
	boss._end_break_stun()
	boss.raise_shield()
	boss._go_idle()
	var ally := boss.global_position - Vector2(20, 0)
	boss.hit(boss.shield_hp, ally, 0.0, DamageNumber.Style.ALLY)
	assert_true(boss.is_break_stunned())
	assert_true(boss.is_priority_target())
	boss.hit(10, ally, 0.0, DamageNumber.Style.ALLY)
	assert_true(boss.is_priority_target())
	boss.hit(10, player.global_position, 0.0)
	assert_false(boss.is_priority_target())
	assert_eq(boss.max_hp - boss.hp, 30)


func test_shield_banter_takes_turns_and_yields_to_a_flank() -> void:
	make_fast_arena()
	var dog := arena.spawn_companion(&"bulldog") as BulldogCompanion
	var boss := spawn(&"mordred", Vector2(80, 160)) as MordredBoss
	boss.target = player
	boss.boss_phase = 2
	player.global_position = boss.global_position + Vector2(25, 0)
	dog.global_position = boss.global_position - Vector2(20, 0)
	boss.raise_shield()
	var first := boss._shield_call
	assert_eq(first.get_parent(), boss)
	boss._ai(boss.shield_raise_time + 0.01)
	assert_false(first.visible)
	var answer := boss._shield_call
	assert_eq(answer.get_parent(), dog)
	boss.hit(5, dog.global_position, 0.0, DamageNumber.Style.ALLY)
	assert_false(answer.visible)
	assert_true(boss.get_node("CounterSign").confirmed)
	assert_false(boss.is_priority_target())


func test_real_pounce_waits_out_the_slam_then_interrupts_the_follow_up() -> void:
	GameState.active_tricks.assign([&"pounce"])
	var boss := _knight()
	boss.boss_phase = 2
	boss._start_slam()
	player.global_position = boss.global_position + Vector2(62, 0)
	player.set_move_override(Vector2.ZERO)
	var vigor := GameState.vigor
	player.set_physics_process(true)
	boss.set_physics_process(true)
	await wait_physics(3)
	assert_eq(boss.phase, BlackKnightBoss.Phase.SLAM_TELL)
	assert_false(player.is_pouncing())
	assert_true(player.abilities.active_pounce().is_ready())
	assert_true(await wait_until(func() -> bool: return boss.is_priority_target(), 35))
	assert_true(await wait_until(func() -> bool: return boss.hp < boss.max_hp, 25))
	assert_eq(player.abilities.triggers(&"pounce"), 1)
	assert_false(boss.is_priority_target())
	assert_false(boss._wave_pending)
	assert_eq(GameState.vigor, vigor)


func test_kraken_damage_numbers_keep_clear_of_the_boss_bar() -> void:
	make_fast_arena()
	var boss := spawn(&"kraken", Vector2(65, 115)) as KrakenBoss
	boss.global_position = Vector2(65, 115)
	var jump := feel.number_jump_speed * 1.2
	var rise := jump * jump / (2.0 * feel.number_gravity)
	assert_true(boss.number_anchor().y - rise - 10.0 >= Layout.HUD_RECT.end.y)
	assert_eq(boss.number_anchor().x, boss.global_position.x)
