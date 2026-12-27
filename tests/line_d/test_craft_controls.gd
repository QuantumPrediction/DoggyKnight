extends TestCase

var game: MinigameBase

func before_each() -> void:
	GameState.reset_run()

func after_each() -> void:
	if is_instance_valid(game):
		game.queue_free()
	SafeArea.simulate_notch = false
	AppLifecycle.simulate_foreground()
	await wait_frames(2)

func _make(kind: String) -> MinigameBase:
	game = load("res://game/minigames/%s/%s_minigame.tscn" % [kind, kind]).instantiate()
	game.config = game.config.duplicate(true)
	game.config.rng_seed = 31415
	game.auto_start = false
	add_child(game)
	game.set_process(false)
	game.start()
	game.step(game.config.countdown_sec + 0.001)
	return game

func _key(code: Key, pressed: bool = true, echo: bool = false) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	event.echo = echo
	return event

func _pad(code: JoyButton, pressed: bool = true) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = code
	event.pressed = pressed
	return event

func test_wake_keyboard_and_pad_judge_the_actual_chart_once_per_press() -> void:
	var wake := _make("wake") as WakeMinigame
	var first: Dictionary = wake.notes[0]
	wake.step(float(first.time) - wake.play_elapsed)
	var code: Key = [KEY_J, KEY_K, KEY_L][int(first.lane)]
	wake._input(_key(code))
	assert_eq(wake.perfects, 1)
	var points := wake.points
	wake._input(_key(code, true, true))
	wake._input(_key(code, false))
	assert_eq(wake.points, points, "repeat and release cannot score")
	var second: Dictionary = wake.notes[1]
	wake.step(float(second.time) - wake.play_elapsed)
	wake._input(_pad([JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT][int(second.lane)]))
	assert_eq(wake.perfects, 2)
	assert_eq(wake.controls.mode, "pad")

func test_fish_held_motion_stops_on_release_and_touch_reclaims_control() -> void:
	var fish := _make("fish") as FishMinigame
	var x := fish.goldie_x
	fish._input(_key(KEY_D))
	fish.step(0.05)
	assert_true(fish.goldie_x > x)
	assert_eq(fish.goldie_animation(), &"run")
	fish._input(_key(KEY_D, false))
	x = fish.goldie_x
	fish.step(0.05)
	assert_almost_eq(fish.goldie_x, x)
	assert_eq(fish.goldie_animation(), &"idle")
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = Vector2(fish._x_min, fish.catch_y())
	fish._unhandled_input(touch)
	fish.step(0.1)
	assert_eq(fish.controls.mode, "touch")
	assert_true(fish.goldie_x < x)

func test_controller_deadzone_keeps_goldie_still_then_allows_analog_motion() -> void:
	var fish := _make("fish") as FishMinigame
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_LEFT_X
	event.axis_value = 0.12
	var x := fish.goldie_x
	fish._input(event)
	fish.step(0.05)
	assert_almost_eq(fish.goldie_x, x)
	event.axis_value = -0.8
	fish._input(event)
	fish.step(0.05)
	assert_true(fish.goldie_x < x)

func test_scroll_hold_and_release_require_stopping_at_ink() -> void:
	var scroll := _make("scroll") as ScrollMinigame
	scroll._input(_key(KEY_SPACE))
	for i in 180:
		scroll.step(1.0 / 60.0)
		if scroll.ink_state == ScrollMinigame.Ink.STOP:
			break
	assert_eq(scroll.ink_state, ScrollMinigame.Ink.STOP)
	for i in 30:
		scroll.step(1.0 / 60.0)
	assert_eq(scroll.blots_passed, 0, "holding cannot bypass ink")
	scroll._input(_key(KEY_SPACE, false))
	for i in 60:
		scroll.step(1.0 / 60.0)
	assert_true(scroll.blots_passed > 0, "release permits the existing ink mechanic")
	assert_true(scroll.swipe_count > 0)

func test_pause_consumes_held_controls_and_resumes_without_stale_movement() -> void:
	var fish := _make("fish") as FishMinigame
	fish._input(_key(KEY_A))
	fish.step(0.05)
	fish.play_ribbon.pause_button.pressed.emit()
	assert_true(fish.is_paused())
	var time := fish.time_left
	var x := fish.goldie_x
	fish.step(1)
	assert_almost_eq(fish.time_left, time)
	assert_almost_eq(fish.goldie_x, x)
	fish._input(_pad(JOY_BUTTON_A))
	assert_eq(fish.state, MinigameBase.State.PLAYING)
	fish.step(0.05)
	assert_almost_eq(fish.goldie_x, x)
	assert_true(fish.controls.keys.is_empty())

func test_back_and_start_pause_countdown_without_advancing_clock() -> void:
	_make("wake")
	game.start()
	EventBus.back_requested.emit()
	assert_true(game.is_paused())
	var count := game.countdown_left
	game.step(2)
	assert_almost_eq(game.countdown_left, count)
	game._input(_pad(JOY_BUTTON_START))
	assert_eq(game.state, MinigameBase.State.COUNTDOWN)
	game._input(_key(KEY_P))
	assert_true(game.is_paused())
	game._resume_button.pressed.emit()
	assert_eq(game.state, MinigameBase.State.COUNTDOWN)

func test_grade_ribbon_uses_real_thresholds_and_configured_warning() -> void:
	_make("fish")
	var grade := game.config.grading
	var goal := grade.grade_thresholds[0]
	game.play_ribbon.update_state(&"fish", 4.2, 0.4, goal - 1, grade, true, 5.0)
	assert_eq(game.play_ribbon.goal_label.text, tr("CAMP_PLAY_NEXT_STAR") % [1, 1])
	assert_eq(game.play_ribbon.clock_label.text, tr("CAMP_PLAY_SECONDS") % 5)
	assert_true(game.play_ribbon.warning)
	game.play_ribbon.update_state(&"fish", 4.2, 0.4, grade.grade_thresholds[-1], grade, true)
	assert_eq(game.play_ribbon.goal_label.text, tr("CAMP_PLAY_ALL_STARS"))
	assert_false(game.play_ribbon.warning)

func test_result_and_pause_controls_stay_in_safe_area_with_notch() -> void:
	for kind: String in ["wake", "fish", "scroll"]:
		_make(kind)
		SafeArea.simulate_notch = true
		game._relayout()
		await wait_frames(3)
		var safe := SafeArea.get_safe_rect()
		assert_true(safe.encloses(game.play_ribbon.get_global_rect()), kind + " header")
		assert_true(safe.encloses(game.play_ribbon.pause_button.get_global_rect()), kind + " pause target")
		game.pause_game()
		await wait_frames(3)
		assert_true(safe.encloses(game._resume_button.get_global_rect()), kind + " resume")
		game.resume_game()
		game.step(game.time_left + 0.1)
		game.step(game.config.results_delay_sec + 0.1)
		await wait_frames(3)
		assert_eq(game.state, MinigameBase.State.RESULTS)
		assert_true(safe.encloses(game._results_box.get_global_rect()), kind + " result")
		assert_false(game.play_ribbon.visible)
		if game is ScrollMinigame:
			assert_true(game._results_panel_rect().position.y >= (game as ScrollMinigame)._goldie_pos.y + 20, "scroll actor clears report")
		game.free()
		game = null
		SafeArea.simulate_notch = false

func test_original_reward_is_applied_once_after_pause_and_finish() -> void:
	_make("wake")
	var report := watch_signal(game.finished)
	game.pause_game()
	game.resume_game()
	game.step(game.time_left + 0.1)
	var snacks := GameState.snacks
	var rewards := game.rewards.duplicate(true)
	game.step(10)
	game.step(10)
	assert_eq(report.count, 1)
	assert_eq(GameState.snacks, snacks)
	assert_eq(game.rewards, rewards)
	assert_eq(game.grade, game.config.grading.grade_for(game.score))


func test_pausing_preserves_the_age_of_the_countdown_and_active_session() -> void:
	_make("scroll")
	game.start()
	game.step(0.52)
	var age := game.get_state_time()
	var countdown := game.countdown_left
	game.pause_game()
	game.step(12.0)
	game.resume_game()
	assert_almost_eq(game.get_state_time(), age)
	assert_almost_eq(game.countdown_left, countdown)
	game.step(countdown)
	game.step(0.4)
	game.pause_game()
	game.step(3.0)
	game.resume_game()
	assert_almost_eq(game.get_state_time(), 0.4)
	assert_almost_eq(game.play_elapsed, 0.4)


func test_long_frame_never_adds_playtime_beyond_the_remaining_clock() -> void:
	_make("fish")
	game.step(0.25)
	game.step(20.0)
	assert_almost_eq(game.play_elapsed, game.config.duration_sec)
	assert_almost_eq(game.time_left, 0.0)
	assert_eq(game.state, MinigameBase.State.ENDING)


func test_workshop_props_keep_their_painted_aspect_ratio_and_distinct_silhouettes() -> void:
	for i in CampWorkshopArt.REGIONS.size():
		var prop := CampWorkshopArt.prop(i) as AtlasTexture
		assert_true(Rect2(Vector2.ZERO, prop.atlas.get_size()).encloses(prop.region))
		assert_true(prop.region.has_area())
		assert_eq(prop, CampWorkshopArt.prop(i))
	assert_true(CampWorkshopArt.prop(0).get_width() > CampWorkshopArt.prop(0).get_height() * 2)
	for i in 3:
		for pose in 3:
			assert_not_null(CampWorkshopArt.portrait(i, pose))
	for backdrop in ["coast", "winter", "autumn", "scriptorium", "hall"]:
		var art := CampWorkshopArt.texture(backdrop)
		assert_true(art.get_height() > art.get_width())
