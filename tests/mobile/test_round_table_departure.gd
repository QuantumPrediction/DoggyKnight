extends "res://tests/line_b/flow_test_base.gd"

const TRISTAN := &"tristan_corgi"
const LANCELOT := &"lancelot_shiba"
const MAGE := &"moon_sage"
var backup: Dictionary = {}


func before_each() -> void:
	reset_settings()
	GameState.select_character(&"golden_knight")
	GameState.sound_on = false
	for path in [RoundTableHeroes.STATE_PATH, GameCenterService.STATE_PATH]:
		if FileAccess.file_exists(path):
			backup[path] = FileAccess.get_file_as_bytes(path)
			DirAccess.remove_absolute(path)
	RoundTableHeroes.clear_cache()


func after_each() -> void:
	await super()
	for path in [RoundTableHeroes.STATE_PATH, GameCenterService.STATE_PATH]:
		if backup.has(path):
			var file := FileAccess.open(path, FileAccess.WRITE)
			file.store_buffer(backup[path])
			file.close()
		elif FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	backup.clear()
	RoundTableHeroes.clear_cache()
	GameState.select_character(&"golden_knight")


func _open_title(cleared: int) -> void:
	make_flow()
	# Drop the legacy ownership supplied by make_flow and exercise the real title and picker.
	GameState.profile = ProfileState.defaults()
	GameState.chapters_cleared = cleared
	GameState.chapter_cleared = cleared > 0
	GameState.tutorial_done = true
	GameState.equipment.gems = 300
	flow.use_stand_ins = false
	flow.show_title()
	await wait_frames(2)


func _pick(hero: StringName, endless := false) -> HeroClassSelect:
	var title := flow.get_screen()
	(title.endless_button if endless else title.new_game_button).pressed.emit()
	var picker := title.get_class_select() as HeroClassSelect
	var button := picker.find_child("RtPick_" + String(hero), true, false) as Button
	button.pressed.emit()
	return picker


func test_chapter_tristan_starts_and_resumes_without_granting_moon_sage() -> void:
	await _open_title(4)
	var picker := _pick(TRISTAN)
	assert_false(picker.confirm_button.disabled)
	picker.confirm_button.pressed.emit()
	flow.get_screen().normal_button.pressed.emit()
	assert_true(await wait_until(flow.is_level_running))
	assert_eq(GameState.current_character(), MAGE)
	assert_eq(GameState.equipment.gems, 300)
	assert_false(RunAccess.can_start(GameState.profile, MAGE))
	assert_false(RunAccess.can_start(GameState.profile, &"storm_weaver", TRISTAN))
	assert_false(RunAccess.can_start(GameState.profile, MAGE, LANCELOT))
	var saved: Dictionary = flow.save_store.read().profile
	assert_eq(saved.story_run.get("round_table_id"), String(TRISTAN))
	assert_false(saved.story_run.get("trial", true))
	assert_eq(saved.daily_trial, ProfileState.defaults().daily_trial)
	flow.show_title()
	assert_true(RoundTableHeroes.set_active_hero(LANCELOT).ok)
	flow._load_save()
	flow.get_screen().continue_button.pressed.emit()
	assert_true(await wait_until(flow.is_level_running))
	assert_eq(RoundTableHeroes.active_hero(), TRISTAN)
	assert_eq(GameState.profile.active_run.id, saved.story_run.id)
	assert_false(EntitlementResolver.owns(GameState.profile, MAGE))
	flow._chapter_departure = 1
	flow._depart_for_next_chapter()
	assert_eq(GameState.profile.active_run.chapter, 2)
	assert_eq(GameState.profile.active_run.get("round_table_id"), String(TRISTAN))


func test_early_unlock_is_explicit_saved_once_and_retryable_after_io_failure() -> void:
	await _open_title(0)
	var picker := _pick(TRISTAN)
	assert_eq(GameState.equipment.gems, 300)
	assert_eq(RoundTableHeroes.active_hero(), &"")
	assert_true(picker.reinforced_button.disabled)
	assert_true(picker.confirm_button.text.contains("240"))
	flow.save_store.simulate_crash_during_write = true
	picker.confirm_button.pressed.emit()
	assert_eq(GameState.equipment.gems, 300)
	assert_false(RoundTableHeroes.is_unlocked(TRISTAN))
	flow.save_store.simulate_crash_during_write = false
	picker.confirm_button.pressed.emit()
	assert_eq(GameState.equipment.gems, 60)
	assert_eq(flow.save_store.read().equipment.gems, 60)
	assert_true(GameState.profile.active_run.is_empty())
	assert_true(flow._title_is_idle())
	assert_false(flow._retention_transaction("rt_unlock:tristan_corgi").ok)
	assert_eq(GameState.equipment.gems, 60)
	picker.reinforced_button.pressed.emit()
	assert_true(await wait_until(flow.is_level_running))
	assert_eq(GameState.difficulty, FlowMain.REINFORCED)
	assert_eq(GameState.profile.active_run.get("round_table_id"), String(TRISTAN))
	assert_false(RunAccess.can_start(GameState.profile, MAGE))
	flow.show_title()
	DirAccess.remove_absolute(RoundTableHeroes.STATE_PATH)
	RoundTableHeroes.clear_cache()
	flow._load_save()
	assert_eq(GameState.equipment.gems, 60)
	assert_true(RoundTableHeroes.is_unlocked(TRISTAN))
	assert_true(RunAccess.can_resume(GameState.profile, GameState.profile.story_run))


func test_failed_story_start_then_access_denial_leave_a_working_title() -> void:
	await _open_title(4)
	var title := flow.get_screen()
	var picker := _pick(TRISTAN)
	picker.confirm_button.pressed.emit()
	flow.save_store.simulate_crash_during_write = true
	title.normal_button.pressed.emit()
	await wait_frames(6)
	assert_true(flow._title_is_idle())
	assert_true(title.new_game_button.is_visible_in_tree())
	assert_true(title._logo.visible)
	assert_true(GameState.profile.active_run.is_empty())
	flow.save_store.simulate_crash_during_write = false
	RoundTableHeroes.clear_active()
	GameState.select_character(MAGE)
	title.new_game_pressed.emit()
	await wait_frames(6)
	assert_true(flow._title_is_idle())
	assert_true(GameState.profile.active_run.is_empty())
	title.new_game_button.pressed.emit()
	picker = title.get_class_select()
	picker.select(&"knight")
	picker.confirm_button.pressed.emit()
	title.normal_button.pressed.emit()
	assert_true(await wait_until(flow.is_level_running))
	assert_eq(GameState.current_character(), &"golden_knight")
	assert_false(GameState.profile.active_run.has("round_table_id"))


func test_endless_failure_and_resume_respect_the_saved_vanguard() -> void:
	await _open_title(4)
	flow.save_store.simulate_crash_during_write = true
	_pick(TRISTAN, true).confirm_button.pressed.emit()
	await wait_frames(6)
	assert_true(flow._title_is_idle())
	assert_false(flow.is_endless())
	flow.save_store.simulate_crash_during_write = false
	flow.get_screen().endless_button.pressed.emit()
	flow.get_screen().get_class_select().confirm_button.pressed.emit()
	assert_true(await wait_until(flow.is_level_running))
	assert_true(EndlessCheckpoint.resumable(flow.save_store.read().profile))
	# Returning to title explicitly finishes an Endless run. Simulate an app relaunch.
	flow.queue_free()
	await wait_frames(2)
	GameState.mode = FlowMain.STORY_MODE
	RoundTableHeroes.clear_active()
	make_flow(true)
	flow.continue_game()
	assert_true(flow.is_endless())
	assert_eq(RoundTableHeroes.active_hero(), TRISTAN)
	assert_false(EntitlementResolver.owns(GameState.profile, MAGE))
