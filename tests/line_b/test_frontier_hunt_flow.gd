extends "res://tests/line_b/flow_test_base.gd"
## v1.4.0「邊境討伐」的流程:標題選關 → 先清小怪 → 頭目 → 結算 → 紀錄與解鎖 → 回標題。
## 用替身場地(不打真的頭目;頭目本身的戰鬥在 tests/mobile/test_v140_frontier_hunts.gd)。


func _forget_records() -> void:
	if FileAccess.file_exists(KingdomTrials.STATE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(KingdomTrials.STATE_PATH))
	KingdomTrials.clear_active()


func before_each() -> void:
	_forget_records()


func after_each() -> void:
	await super()
	_forget_records()


func _ask(stage: int) -> void:
	flow._on_title_trial(KingdomTrials.frontier_request(stage))


func test_a_hunt_runs_from_the_title_to_a_recorded_clear() -> void:
	make_flow()
	await wait_frames(1)
	var started := watch_signal(EventBus.level_started)
	_ask(1)
	assert_true(await wait_until(flow.is_level_running), "第 1 關開始")
	assert_eq(KingdomTrials.active_mode, KingdomTrials.MODE_FRONTIER)
	assert_eq(KingdomTrials.active_frontier_stage, 1)
	assert_eq(started.last_args(), [&"frontier_hunt_1"])
	assert_eq(flow.get_session().level.waves.size(), 2)
	assert_eq(GameState.difficulty, &"normal")
	assert_true(KingdomTrials.active_relics.is_empty(), "開打時沒有祝福")
	assert_true(await play_until_level_ends(20.0))
	assert_eq(flow.state, FlowMain.State.RESULTS, "打贏")
	assert_eq(KingdomTrials.active_relics.size(), 1, "清完小怪後得到一件王室遺物的祝福")
	var result := flow.get_last_result()
	assert_true(result["victory"])
	assert_eq(result["mode"], KingdomTrials.MODE_FRONTIER)
	assert_eq(result["level_name"], "UI_FRONTIER_STAGE_1")
	assert_eq(int(result["equipment_reward"]["coins"]), int(KingdomTrials.FRONTIER_STAGES[0].coins))
	var record: Dictionary = result["trial_record"]
	assert_true(record["cleared"] and record["first_clear"] and record["unlocked_next"])
	assert_eq(KingdomTrials.frontier_cleared_stages(), [1] as Array[int])
	assert_true(KingdomTrials.frontier_unlocked(2) and not KingdomTrials.frontier_unlocked(3))
	assert_eq(int(read_save().get("level_index", 0)), 0, "劇情進度不受影響")
	# 結算按「繼續」回標題,離開試煉狀態。
	flow.get_screen().emit_signal(&"continue_pressed")
	assert_true(await wait_until(func() -> bool: return flow.state == FlowMain.State.TITLE and not flow.is_switching()))
	assert_false(KingdomTrials.is_trial_active())
	assert_eq(GameState.mode, &"story")


func test_locked_stages_cannot_be_started_and_retry_stays_on_the_same_stage() -> void:
	make_flow()
	await wait_frames(1)
	_ask(3)
	await wait_frames(6)
	assert_eq(flow.state, FlowMain.State.TITLE, "第 3 關還鎖著,按了沒有反應")
	assert_false(KingdomTrials.is_trial_active())
	flow._on_title_trial(&"frontier_hunt:9")
	await wait_frames(4)
	assert_eq(flow.state, FlowMain.State.TITLE)
	KingdomTrials.record_frontier_result(1, true, 60.0)
	_ask(2)
	assert_true(await wait_until(flow.is_level_running), "第 2 關開放後可以開始")
	assert_eq(KingdomTrials.active_frontier_stage, 2)
	flow.get_arena().call(&"debug_down_player")
	assert_true(await wait_until(func() -> bool: return flow.state == FlowMain.State.FAILURE))
	assert_eq(flow.get_last_result()["level_name"], "UI_FRONTIER_STAGE_2")
	assert_false(flow.get_last_result()["can_revive"])
	assert_eq(KingdomTrials.frontier_cleared_stages(), [1] as Array[int], "打輸不記通關")
	flow.retry_level()
	assert_true(await wait_until(flow.is_level_running), "再試一次")
	assert_eq(KingdomTrials.active_frontier_stage, 2, "仍是第 2 關")
	assert_eq(String(flow.get_session().level.id), "frontier_hunt_2")
