extends "res://tests/line_b/flow_test_base.gd"
## B4 經驗與升級：檢查經驗門檻、倍率小數及多級獎勵即時到帳。

var progression: RunProgression


func before_each() -> void:
	GameState.reset_run()
	if progression != null:
		remove_child(progression)
		progression.queue_free()
	progression = RunProgression.new()
	progression.setup(load(DIFFICULTY) as DifficultyData, 99)
	add_child(progression)
	progression.reset_run()
	progression.begin_level()


func test_thresholds_follow_the_curve() -> void:
	var curve := load(DIFFICULTY) as DifficultyData
	# 第一級 5 點,之後每級多 exp_step_per_level(v2.4 由 3 調為 4,配合新把戲與寶箱)。
	var step := curve.exp_step_per_level
	assert_eq(curve.exp_to_next(1), 5, "第 1 → 2 級")
	assert_eq(curve.exp_to_next(2), 5 + step, "第 2 → 3 級")
	assert_eq(curve.exp_to_next(3), 5 + step * 2, "第 3 → 4 級")
	assert_eq(curve.exp_to_next(10), 5 + step * 9)


func test_level_up_exactly_at_threshold() -> void:
	var xp := HeroExperience.new(load(DIFFICULTY) as DifficultyData)
	assert_eq(xp.add(4), 0)
	assert_eq(xp.current(), 4)
	assert_eq(xp.needed(), 5)
	assert_eq(xp.add(1), 1, "第 5 點升到第 2 級")
	assert_eq(xp.level, 2)
	assert_eq(xp.current(), 0)
	assert_eq(xp.needed(), 5 + (load(DIFFICULTY) as DifficultyData).exp_step_per_level)


func test_overflow_carries_into_next_level_and_can_skip_levels() -> void:
	var xp := HeroExperience.new(load(DIFFICULTY) as DifficultyData)
	var step := (load(DIFFICULTY) as DifficultyData).exp_step_per_level
	assert_eq(xp.add(5 + (5 + step) + 2), 2, "5 + (5 + 每級增加) + 2 → 升兩級")
	assert_eq(xp.level, 3)
	assert_eq(xp.current(), 2)


func test_fractional_exp_mult_is_kept() -> void:
	var xp := HeroExperience.new(load(DIFFICULTY) as DifficultyData)
	for i in 4:
		xp.add(1, 1.2)
	assert_eq(xp.level, 1, "4 × 1.2 = 4.8,還不夠")
	assert_eq(xp.current(), 4, "顯示整數部分")
	assert_eq(xp.add(1, 1.2), 1, "5 × 1.2 = 6.0 ≥ 5")
	assert_eq(xp.get_centi(), 100, "多出的 1.0 保留")


func test_exp_collected_applies_exp_mult_and_emits_exp_changed() -> void:
	GameState.player_stats.exp_mult = 1.5
	var changed := watch_signal(EventBus.exp_changed)
	EventBus.exp_collected.emit(2)
	assert_eq(changed.last_args(), [3, 5], "2 × 1.5 = 3")


func test_level_up_applies_one_trick_immediately_without_a_prompt() -> void:
	var leveled := watch_signal(EventBus.leveled_up)
	var offered := watch_signal(EventBus.trick_offered)
	var chosen := watch_signal(EventBus.trick_chosen)
	EventBus.exp_collected.emit(5)
	assert_eq(leveled.count, 1)
	assert_eq(leveled.last_args(), [2])
	assert_eq(GameState.hero_level, 2)
	assert_eq(chosen.count, 1)
	assert_eq(GameState.active_tricks, chosen.last_args())
	assert_eq(progression.tricks_this_level, GameState.active_tricks)
	if chosen.count == 1:
		assert_true(progression.get_deck().has_trick(chosen.last_args()[0]))
	await wait_frames(2)
	assert_eq(chosen.count, 1, "沒有延遲重複發獎")
	assert_eq(offered.count, 0)


func test_multiple_level_ups_apply_each_opening_lesson_in_order() -> void:
	progression.opening_lesson = true
	var leveled := watch_signal(EventBus.leveled_up)
	var offered := watch_signal(EventBus.trick_offered)
	var chosen := watch_signal(EventBus.trick_chosen)
	EventBus.exp_collected.emit(5 + 5 + (load(DIFFICULTY) as DifficultyData).exp_step_per_level)     # 剛好升到第 3 級
	assert_eq(leveled.count, 2)
	assert_eq(leveled.calls, [[2], [3]])
	assert_eq(chosen.count, 2, "同一次拾取逐級發獎")
	assert_eq(GameState.active_tricks.size(), 2)
	assert_eq(progression.tricks_this_level, GameState.active_tricks)
	assert_eq(chosen.calls, [[&"arc_rune"], [&"bark"]])
	assert_eq(GameState.active_tricks, [&"arc_rune", &"bark"])
	await wait_frames(2)
	assert_eq(chosen.count, 2)
	assert_eq(offered.count, 0)


func test_trick_notifications_cannot_grant_or_replay_an_upgrade() -> void:
	EventBus.trick_chosen.emit(&"sit")
	assert_eq(GameState.active_tricks.size(), 0)
	EventBus.exp_collected.emit(5)
	var learned := GameState.active_tricks.duplicate()
	assert_eq(learned.size(), 1)
	if not learned.is_empty():
		EventBus.trick_chosen.emit(learned[0])
	EventBus.trick_chosen.emit(&"not_offered_trick")
	assert_eq(GameState.active_tricks, learned)
	assert_eq(progression.tricks_this_level, learned)


func test_exp_outside_a_level_is_ignored() -> void:
	progression.end_level()
	var changed := watch_signal(EventBus.exp_changed)
	var chosen := watch_signal(EventBus.trick_chosen)
	EventBus.exp_collected.emit(50)
	assert_eq(changed.count, 0)
	assert_eq(GameState.hero_level, 1)
	assert_false(progression.offer_bonus_choice())
	assert_eq(chosen.count, 0)


func test_exhausted_pool_awards_no_extra_stacks_and_exp_still_levels_up() -> void:
	var curve := progression.difficulty.duplicate() as DifficultyData
	curve.trick_pool = [&"bark"]
	progression.setup(curve, 99)
	progression.reset_run()
	progression.begin_level()
	var chosen := watch_signal(EventBus.trick_chosen)
	var offered := watch_signal(EventBus.trick_offered)
	assert_false(progression.offer_bonus_choice(0))
	assert_true(progression.offer_bonus_choice(3))
	assert_false(progression.offer_bonus_choice())
	EventBus.exp_collected.emit(5)
	assert_eq(GameState.hero_level, 2)
	assert_eq(chosen.count, 3)
	assert_eq(GameState.active_tricks, [&"bark", &"bark", &"bark"])
	assert_eq(progression.tricks_this_level, GameState.active_tricks)
	assert_eq(offered.count, 0)


func test_snapshot_restores_level_exp_stats_and_tricks() -> void:
	EventBus.exp_collected.emit(3)
	var snapshot := progression.take_snapshot()
	EventBus.exp_collected.emit(2)
	assert_eq(GameState.active_tricks.size(), 1)
	GameState.player_stats.move_speed = 999.0
	progression.restore_snapshot(snapshot)
	assert_eq(GameState.hero_level, 1)
	assert_eq(progression.get_exp(), 3)
	assert_eq(GameState.active_tricks.size(), 0)
	assert_almost_eq(GameState.player_stats.move_speed, 70.0)
