extends "res://tests/line_b/flow_test_base.gd"

const OPENING := preload("res://data/levels/level_1_1.tres")
const SECOND := preload("res://data/levels/level_1_2.tres")
const REUNION := preload("res://data/levels/level_1_3.tres")


func _roster(wave: WaveData, reinforced: bool, borrow_shield: bool) -> Dictionary:
	var roster := {}
	for entry in wave.entries_for(reinforced, borrow_shield):
		roster[entry.enemy_id] = int(roster.get(entry.enemy_id, 0)) + entry.count
	return roster


func test_optional_shot_replaces_one_foe_and_keeps_all_other_rooms() -> void:
	for reinforced: bool in [false, true]:
		var crowd := 40 if reinforced else 38
		assert_eq(_roster(OPENING.waves[0], reinforced, false), _roster(OPENING.waves[0], reinforced, true))
		assert_eq(_roster(OPENING.waves[1], reinforced, false), {&"scarecrow": crowd})
		assert_eq(_roster(OPENING.waves[1], reinforced, true), {&"scarecrow": crowd - 1, &"scarecrow_archer": 1})
		for room: LevelData in [SECOND, REUNION]:
			for wave in room.waves:
				if room == SECOND and wave == SECOND.waves[1]:
					assert_eq(_roster(wave, reinforced, false), {&"crow": 6, &"scarecrow": 14})
					assert_eq(_roster(wave, reinforced, true), {&"crow": 6, &"scarecrow": 13, &"scarecrow_archer": 1})
					continue
				assert_eq(_roster(wave, reinforced, false), _roster(wave, reinforced, true))
	assert_true(OPENING.companions.is_empty() and SECOND.companions.is_empty())
	assert_eq(REUNION.companions, [&"bulldog"])


func test_checked_trial_stays_in_one_session_and_retry_opens_without_it() -> void:
	make_flow(false, 1234, false, true)
	# Use the production fork with the existing fast lifecycle fixture.
	var middle := flow.chapter.levels[1].waves[1]
	for entry in SECOND.waves[1].shield_echo_spawns:
		var fast := entry.duplicate() as SpawnEntry
		fast.delay = 0.0
		middle.shield_echo_spawns.append(fast)
	await wait_frames(1)
	assert_true(await start_new_game())
	assert_false(flow._can_offer_echo())
	assert_true(await play_until_level_ends())
	assert_eq(GameState.run_route, &"")
	# The stand-in report has no UI. Exercise the same one-shot order returned
	# by the real report and leave time to inspect the pre-wave contract.
	flow.difficulty.first_wave_delay = 0.2
	flow._next_plan = {"level": &"1-2", "event": &"chapter1_supply", "choice": -1, "shield": true}
	flow.get_screen().emit_signal(&"continue_pressed")
	assert_true(await wait_until(in_level))
	assert_false(flow.is_event_open())
	assert_false(get_tree().paused)
	var first := flow.get_session()
	assert_eq(first.level.id, &"1-2")
	assert_true(flow._can_offer_echo())
	for mode: StringName in [FlowMain.HARD, FlowMain.NORMAL, FlowMain.REINFORCED]:
		first.difficulty_mode = mode
		assert_eq(flow._can_offer_echo(), mode != FlowMain.HARD)
	first.endless = true
	assert_false(flow._can_offer_echo())
	first.endless = false
	first.difficulty_mode = FlowMain.NORMAL
	assert_true(first.spawner.borrow_shield)
	assert_true(await wait_until(func() -> bool:
		if first.spawner.current_wave() < 2:
			_auto_step()
		return first.spawner.current_wave() == 2))
	assert_false(flow._can_offer_echo())
	flow.get_arena().call(&"debug_down_player")
	assert_true(await wait_until(func() -> bool: return flow.state == FlowMain.State.FAILURE))
	flow.get_screen().emit_signal(&"retry_pressed")
	assert_true(await wait_until(in_level))
	assert_false(flow.get_session().spawner.borrow_shield)
	assert_true(flow.get_session().level.companions.is_empty())


func test_the_archer_starts_behind_distinct_front_guards_within_the_arena() -> void:
	var spawner := WaveSpawner.new()
	spawner.setup(OPENING, null, fast_difficulty())
	var bounds := spawner.pattern_rect()
	for from: Vector2 in [bounds.get_center(), bounds.position, bounds.end, Layout.PLAYER_START]:
		var front := spawner.shield_line_positions(2, from, 54.0)
		var rear := spawner.shield_line_positions(1, from, 144.0)[0]
		assert_true(bounds.grow(0.01).has_point(rear))
		assert_true(rear.distance_to(from) <= 145.0)
		assert_true(front[0].distance_to(front[1]) >= 14.0)
		for guard in front:
			assert_true(bounds.grow(0.01).has_point(guard))
			assert_true(from.distance_to(guard) + 50.0 < from.distance_to(rear))
	spawner.free()
