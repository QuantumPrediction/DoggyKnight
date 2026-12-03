extends "res://tests/line_b/flow_test_base.gd"

func test_fresh_game_rejects_locked_direct_start_and_preserves_free_play() -> void:
	make_flow()
	await wait_frames(1)
	GameState.profile = ProfileState.defaults()
	GameState.select_character(&"storm_weaver")
	flow.start_new_game()
	assert_eq(flow.state, FlowMain.State.TITLE)
	assert_true(GameState.profile.active_run.is_empty())
	GameState.select_character(&"golden_knight")
	assert_true(await start_new_game())
	assert_true(await play_until_level_ends())
	assert_eq(GameState.profile.hero_shards, 10)
	assert_eq(read_save().profile.hero_shards, 10)
	flow._on_level_cleared()
	assert_eq(GameState.profile.hero_shards, 10)

func test_story_trial_checkpoint_resume_keeps_run_and_character() -> void:
	make_flow()
	await wait_frames(1)
	GameState.profile = ProfileState.defaults()
	assert_true(DailyTrials.reserve(GameState.profile, &"shield_warden", 86400, {"source": "mock", "request_id": "trial", "rewarded": true}, true).ok)
	GameState.select_character(&"shield_warden")
	assert_true(await start_new_game())
	var run_id: String = GameState.profile.active_run.id
	assert_true(await play_until_level_ends())
	flow.queue_free()
	flow = null
	await wait_frames(2)
	make_flow(true)
	await wait_frames(1)
	flow.continue_game()
	assert_true(await wait_until(flow.is_level_running))
	assert_eq(GameState.current_character(), &"shield_warden")
	assert_eq(GameState.profile.active_run.id, run_id)
	assert_false(EntitlementResolver.owns(GameState.profile, &"shield_warden"))

func test_endless_resume_retains_wave_trial_and_revive_quota() -> void:
	make_flow()
	await wait_frames(1)
	GameState.profile = ProfileState.defaults()
	GameState.chapters_cleared = 1
	GameState.chapter_cleared = true
	DailyTrials.reserve(GameState.profile, &"storm_weaver", 86400, {"source": "mock", "request_id": "endless", "rewarded": true}, true)
	GameState.select_character(&"storm_weaver")
	flow.start_endless()
	assert_true(await wait_until(flow.is_level_running))
	var run_id: String = GameState.profile.active_run.id
	var session := flow.get_session()
	session.waves_cleared = 1
	flow._revive_used = true
	flow._capture_endless_checkpoint(1)
	assert_true(flow.save_now())
	var saved: Dictionary = read_save().profile.endless_checkpoint
	assert_eq(saved.completed, 1)
	flow.queue_free()
	flow = null
	await wait_frames(2)
	GameState.mode = &"story"
	make_flow(true)
	await wait_frames(1)
	assert_true(EndlessCheckpoint.resumable(GameState.profile))
	flow.continue_game()
	assert_true(await wait_until(flow.is_level_running))
	assert_true(flow.is_endless())
	assert_eq(GameState.current_character(), &"storm_weaver")
	assert_eq(GameState.profile.active_run.id, run_id)
	assert_eq(flow.get_session().waves_cleared, 1)
	assert_true(flow._revive_used)
	assert_eq(EndlessCheckpoint.pack_wave(flow.get_session().level.waves[1]), saved.next_wave)
	flow.show_title()
	assert_eq(GameState.profile.daily_trial.state, "finished")

func test_failed_unlock_and_failed_departure_do_not_consume_trial_or_currency() -> void:
	make_flow()
	await wait_frames(1)
	GameState.profile = ProfileState.defaults()
	GameState.profile.hero_shards = 40
	flow.save_store.simulate_crash_during_write = true
	assert_false(flow._character_transaction("unlock", &"moon_sage", "hero_shards").ok)
	assert_eq(GameState.profile.hero_shards, 40)
	DailyTrials.reserve(GameState.profile, &"shield_warden", 86400, {"source": "mock", "request_id": "trial", "rewarded": true}, true)
	GameState.select_character(&"shield_warden")
	flow.start_new_game()
	assert_eq(GameState.profile.daily_trial.state, "reserved")
	assert_eq(flow.state, FlowMain.State.TITLE)
