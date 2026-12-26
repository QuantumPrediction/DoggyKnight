extends "res://tests/line_b/flow_test_base.gd"
## 從新遊戲一路玩到打敗黑騎士(headless):用替身場地打倒敵人、自動學會把戲、
## 經 EventBus 離開營地,直到最後的結算(is_final)並進入第二章。六關、兩次營地。


func test_new_game_to_final_results() -> void:
	make_flow()
	await wait_frames(1)
	var started := watch_signal(EventBus.level_started)
	var completed := watch_signal(EventBus.level_completed)
	var failed := watch_signal(EventBus.level_failed)
	var camps := watch_signal(EventBus.camp_entered)
	var leveled := watch_signal(EventBus.leveled_up)
	var offered := watch_signal(EventBus.trick_offered)
	var chosen := watch_signal(EventBus.trick_chosen)
	var results: Array[Dictionary] = []
	var in_camp_after: Array[int] = []

	flow.get_screen().emit_signal(&"new_game_pressed")
	var finished := await wait_until(func() -> bool:
		match flow.state:
			FlowMain.State.LEVEL:
				_auto_step()
			FlowMain.State.RESULTS:
				var result := flow.get_last_result()
				if results.is_empty() or results.back()["level_id"] != result["level_id"]:
					results.append(result)
					if result["is_final"]:
						return true
					flow.get_screen().emit_signal(&"continue_pressed")
			FlowMain.State.CAMP:
				if not in_camp_after.has(flow.get_level_index()):
					in_camp_after.append(flow.get_level_index())
					EventBus.camp_left.emit()
			FlowMain.State.TITLE:
				return started.count > 0
		return false, 60.0)

	assert_true(finished, "在時限內玩完")
	assert_eq(started.count, 6, "六關")
	assert_eq(completed.count, 6)
	assert_eq(failed.count, 0)
	assert_eq(camps.count, 2, "兩次營地")
	assert_eq(in_camp_after, [1, 3] as Array[int], "1-2 與 1-4 之後")
	assert_eq(results.size(), 6)
	var ids: Array = results.map(func(r: Dictionary) -> StringName: return r["level_id"])
	assert_eq(ids, [&"1-1", &"1-2", &"1-3", &"1-4", &"1-5", &"1-6"])
	for i in results.size():
		assert_eq(results[i]["next_is_camp"], i == 1 or i == 3, "%s next_is_camp" % ids[i])
		assert_eq(results[i]["is_final"], i == 5, "%s is_final" % ids[i])
		assert_eq(results[i]["victory"], true)
	assert_eq(offered.count, 0)
	assert_eq(chosen.count, leveled.count, "每升一級即時學會一個把戲")
	var recorded: Array[StringName] = []
	for summary in results:
		recorded.append_array(summary["tricks"])
	assert_eq(recorded.size(), leveled.count, "各關結算均記錄自動升級")
	var expected: Array[StringName] = []
	for i in recorded.size():
		var id := recorded[i]
		assert_eq(chosen.calls[i], [id])
		for source in flow.progression.get_deck().sources_of(id):
			while expected.has(source):
				expected.erase(source)
		expected.append(id)
	assert_eq(GameState.active_tricks, expected, "保留進化結果並移除已消耗的把戲")
	assert_true(leveled.count >= 6 and leveled.count <= 12, "整章升 %d 級(一關 1 至 2 級)" % leveled.count)
	flow.get_screen().emit_signal(&"continue_pressed")
	assert_true(await wait_until(func() -> bool: return flow.get_run_chapter() == 2 and flow.is_level_running()))
	assert_eq(started.last_args(), [&"2-1"])
	assert_true(flow.has_save(), "第二章第一關有檢查點")
	assert_eq(GameState.hero_level, 1, "每章重新成長")
	assert_false(get_tree().paused)
