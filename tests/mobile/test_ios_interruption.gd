extends "res://tests/line_b/flow_test_base.gd"
## Interrupted iPhone sessions must stay paused and preserve a retryable downed state.

func test_delayed_resume_and_back_cannot_unpause_background_combat() -> void:
	make_flow()
	assert_true(await start_new_game())
	AppLifecycle.simulate_background()
	EventBus.resume_requested.emit()
	assert_true(flow.is_pause_open())
	assert_true(get_tree().paused)
	AppLifecycle.simulate_back()
	assert_true(flow.is_pause_open())
	AppLifecycle.simulate_foreground()
	assert_true(get_tree().paused)
	EventBus.resume_requested.emit()
	assert_false(get_tree().paused)


func _down(endless: bool) -> void:
	make_flow()
	GameState.snacks = 500
	if endless:
		GameState.chapter_cleared = true
		GameState.chapters_cleared = 1
		flow.start_endless()
		assert_true(await wait_until(in_level))
	else:
		assert_true(await start_new_game())
	await wait_frames(3)
	flow.rewards.add_snacks(7)
	flow.get_arena().call(&"debug_down_player")
	assert_true(await wait_until(func() -> bool: return flow.state == FlowMain.State.FAILURE))


func _interrupt_revive(endless: bool) -> void:
	await _down(endless)
	var balance := GameState.snacks
	var cost := int(flow.get_last_result().revive_cost)
	var previous := read_save()
	var changed := watch_signal(EventBus.snacks_changed)
	var screen := flow.get_screen()
	flow.save_store.simulate_crash_during_write = true
	screen.emit_signal(&"revive_pressed")
	assert_eq(flow.state, FlowMain.State.FAILURE)
	assert_eq(flow.get_screen(), screen)
	assert_true(flow.get_session().is_downed())
	assert_false(flow._revive_used)
	assert_eq(GameState.snacks, balance)
	assert_eq(changed.count, 0)
	assert_eq(read_save(), previous)
	if endless:
		assert_true(GameState.profile.endless_checkpoint.downed)
		assert_false(GameState.profile.endless_checkpoint.revive_used)
	if flow.state != FlowMain.State.FAILURE:
		return
	flow.save_store.simulate_crash_during_write = false
	screen.emit_signal(&"revive_pressed")
	assert_true(flow.is_level_running())
	assert_eq(GameState.snacks, balance - cost)
	assert_eq(changed.count, 1)
	var saved := read_save()
	if endless:
		assert_eq(saved.snacks, balance - cost)
		assert_false(saved.profile.endless_checkpoint.downed)
		assert_true(saved.profile.endless_checkpoint.revive_used)
		assert_eq(saved.profile.endless_checkpoint.progress.snacks, balance - cost)
	else:
		assert_eq(saved.snacks, 500 - cost, "Unbanked stage treats are not checkpoint rewards")
		assert_eq(saved.checkpoint.snacks, saved.snacks)
	AppLifecycle.simulate_background()
	assert_eq(read_save().snacks, saved.snacks, "A second write must not charge twice")


func test_story_revive_is_retryable_after_storage_interruption() -> void:
	await _interrupt_revive(false)


func test_endless_revive_commits_quota_and_wallet_together() -> void:
	await _interrupt_revive(true)


func test_real_failure_screen_preserves_retry_on_storage_error() -> void:
	var screen := preload("res://ui/screens/failure.tscn").instantiate() as Control
	add_child(screen)
	var report := {"mode": &"story", "level_id": "1-2", "level_name": "LEVEL_1_2",
		"waves_cleared": 1, "waves_total": 4, "revive_used": false,
		"can_revive": true, "revive_cost": 23, "snacks": 45, "time_sec": 93.2, "kills": 12}
	screen.call("setup", report)
	var button := screen.get("revive_button") as Button
	var hint := screen.get("revive_hint") as Label
	var requests := watch_signal(Signal(screen, "revive_pressed"))
	button.pressed.emit()
	assert_true(button.disabled)
	screen.call("show_save_error")
	await wait_frames(4)
	assert_false(button.disabled)
	assert_eq(hint.text, tr("UI_REVIVE_SAVE_FAILED"))
	assert_true(hint.is_visible_in_tree())
	assert_eq(button.accessibility_description, hint.text)
	var kept := screen.find_child("JourneyProgressKept", true, false) as Label
	assert_false(kept.is_visible_in_tree())
	assert_true(SafeArea.get_safe_rect().encloses(hint.get_global_rect()))
	button.pressed.emit()
	assert_eq(requests.count, 2)
	screen.call("setup", report)
	assert_true(kept.is_visible_in_tree())
	assert_ne(hint.text, tr("UI_REVIVE_SAVE_FAILED"))
	screen.free()


func test_resumed_endless_run_does_not_repay_a_replayed_wave() -> void:
	make_flow()
	GameState.chapter_cleared = true
	GameState.chapters_cleared = 1
	flow.start_endless()
	assert_true(await wait_until(in_level))
	var first := flow.get_session()
	await _clear_endless_wave(first, 1)
	var banked := read_save()
	assert_eq(banked.profile.endless_checkpoint.completed, 1)
	flow.queue_free()
	flow = null
	await wait_frames(2)
	GameState.mode = &"story"
	make_flow(true)
	flow.continue_game()
	assert_true(await wait_until(in_level))
	var resumed := flow.get_session()
	assert_eq(resumed.waves_cleared, 1)
	var balance := GameState.snacks
	var grants := watch_signal(EventBus.snacks_changed)
	for stale: int in [1, 1, 0, 3]:
		resumed.spawner.wave_done.emit(stale)
	assert_eq(grants.count, 0)
	assert_eq(GameState.snacks, balance)
	assert_eq(resumed.waves_cleared, 1)
	assert_eq(read_save().profile.endless_checkpoint.get("completed", -1), 1)
	await _clear_endless_wave(resumed, 2)
	assert_eq(read_save().profile.endless_checkpoint.completed, 2)
	assert_true(GameState.snacks > balance)


func _clear_endless_wave(session: LevelSession, target: int) -> void:
	# Groups arrive 4.5 game seconds apart. Keep the five-second gameplay budget
	# even when a loaded host schedules fewer frames. Bound stalled clocks too.
	var start := session.time_sec
	var advanced := await wait_until(func() -> bool:
		if session.waves_cleared >= target or session.time_sec - start > 5.0:
			return true
		_auto_step()
		return false, 15.0)
	assert_true(advanced, "Endless clock stalled while waiting for wave %d" % target)
	assert_eq(session.waves_cleared, target)
	assert_true(session.time_sec - start <= 5.0, "Endless wave exceeded five seconds of play")
