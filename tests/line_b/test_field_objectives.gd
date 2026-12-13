extends TestCase

var session: LevelSession
var hero: GoldiePlayer

func after_each() -> void:
	if is_instance_valid(session):
		session.free()
	GameState.select_character(&"golden_knight")
	GameState.reset_run()

func enter(room: String) -> FieldObjective:
	GameState.select_character(&"golden_knight")
	GameState.reset_run()
	session = LevelSession.new()
	add_child(session)
	var data := load("res://data/levels/level_%s.tres" % room) as LevelData
	session.setup(data, 1, preload("res://game/progression/difficulty.tres"),
			FlowParts.arena_for(data), RandomNumberGenerator.new())
	session.start(null)
	hero = session.get_player()
	session._on_wave_began(1)
	return FieldObjective.in_session(session)

func test_escort_requires_a_guide_and_rewards_once_even_if_the_hero_waits_at_the_gate() -> void:
	var task := enter("3_2")
	hero.global_position = Vector2(20, 250)
	task.advance(1)
	assert_eq(task.lantern, task.START)
	hero.global_position = task.GATE
	var guard := session.arena.spawn_enemy(&"shadow_wolf", task.START.lerp(task.GATE, 0.5)) as EnemyBase
	guard.state = EnemyBase.State.ACTIVE
	task.advance(1)
	assert_true(task.blocked)
	assert_eq(task.lantern, task.START)
	guard.state = EnemyBase.State.DYING
	for i in 7:
		task.advance(1)
	assert_eq(task.outcome, &"FIELD_CALL_DONE")
	assert_almost_eq(hero.loyalty, 25)
	task.advance(3)
	assert_almost_eq(hero.loyalty, 25)

func test_walking_the_lantern_works_through_a_contested_path() -> void:
	var task := enter("3_2")
	var guard := session.arena.spawn_enemy(&"shadow_wolf", task.START.lerp(task.GATE, 0.5)) as EnemyBase
	guard.state = EnemyBase.State.ACTIVE
	for tick in 300:
		hero.global_position = task.lantern
		task._physics_process(1.0 / 60)
	assert_eq(task.outcome, &"FIELD_WALK_DONE")
	assert_almost_eq(hero.loyalty, 25)

func test_stone_expires_and_a_retry_starts_unlit() -> void:
	var task := enter("4_2")
	hero.global_position = task.PADS[0]
	task.advance(0.7)
	hero.global_position = task.PADS[1]
	task.advance(2.4)
	assert_eq(task.outcome, &"")
	assert_eq(task.charge[0], 0.0)
	hero.global_position = task.PADS[0]
	task.advance(0.7)
	assert_eq(task.outcome, &"FIELD_RELAY_DONE")
	session.teardown()
	session.free()
	task = enter("4_2")
	assert_eq(task.charge, [0.0, 0.0])
	assert_eq(task.outcome, &"")

func test_weight_needs_a_live_foe_and_the_hero_on_separate_stones() -> void:
	var task := enter("4_2")
	var crab := session.arena.spawn_enemy(&"crab", task.PADS[0]) as EnemyBase
	crab.global_position = task.PADS[0]
	hero.global_position = task.PADS[1]
	crab.state = EnemyBase.State.SPAWNING
	task.advance(1)
	assert_eq(task.outcome, &"")
	crab.state = EnemyBase.State.ACTIVE
	hero.global_position = Vector2(90, 240)
	task.advance(3)
	assert_eq(task.outcome, &"")
	session._on_player_downed()
	hero.global_position = task.PADS[1]
	task._physics_process(1)
	assert_eq(task.outcome, &"")
	assert_true(session.revive())
	task._physics_process(1)
	assert_eq(task.outcome, &"FIELD_WEIGHT_DONE")

func test_other_campaign_room_keeps_ordinary_wave_clear() -> void:
	assert_null(enter("3_1"))
	session._on_all_waves_cleared()
	assert_eq(session.state, LevelSession.State.WON)

func test_an_unfinished_objective_never_blocks_clear_or_awards_loyalty_afterwards() -> void:
	var task := enter("4_2")
	session._on_all_waves_cleared()
	hero.global_position = task.PADS[0]
	task._physics_process(1)
	assert_eq(task.charge[0], 0.0)
	assert_almost_eq(hero.loyalty, 0)
