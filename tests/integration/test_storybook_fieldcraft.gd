extends TestCase

const Art = preload("res://ui/illustrated/fieldcraft_art.gd")
const Screen := preload("res://ui/screens/results.tscn")
const Wipe := preload("res://ui/transition/transition.tscn")

func test_heraldry_and_attack_symbols_are_distinct_and_cached() -> void:
	var unique := {}
	for chapter in range(1, 7):
		var seal := Art.chapter(chapter)
		assert_not_null(seal)
		assert_eq(seal, Art.chapter(chapter))
		unique[seal] = true
	for shape in 3:
		unique[Art.threat(shape)] = true
	assert_eq(unique.size(), 9)
	for mark in 16:
		assert_not_null(Art.mark(mark))

func test_release_stops_walking_and_cancel_clears_the_fading_bezel() -> void:
	var pad := TouchJoystick.new()
	add_child(pad)
	var finger := InputEventScreenTouch.new()
	finger.index = 6
	finger.position = Vector2(48, 136)
	finger.pressed = true
	pad.handle_input(finger)
	var drag := InputEventScreenDrag.new()
	drag.index = 6
	drag.position = finger.position + Vector2(14, 0)
	pad.handle_input(drag)
	assert_true(pad.get_vector().x > 0)
	finger.pressed = false
	pad.handle_input(finger)
	assert_eq(pad.get_vector(), Vector2.ZERO)
	assert_true(pad._afterglow > 0)
	finger.pressed = true
	pad.handle_input(finger)
	assert_eq(pad._afterglow, 0.0)
	pad.enabled = false
	assert_false(pad.is_active())
	assert_eq(pad._afterglow, 0.0)
	pad.free()

func test_meter_snap_and_repeated_samples_do_not_replay_transient_effects() -> void:
	var meter := PixelBar.new()
	add_child(meter)
	meter.set_values(2, 10)
	meter.snap_to_value()
	meter.set_values(6, 10)
	assert_almost_eq(meter._gain_from, 0.2)
	meter._process(0.12)
	var left := meter._gain_flash
	meter.set_values(6, 10)
	assert_almost_eq(meter._gain_flash, left)
	meter.snap_to_value()
	assert_almost_eq(meter._gain_flash, 0.0)
	meter.set_values(3, 10)
	meter._process(0.1)
	left = meter._trail_wait
	meter.set_values(3, 10)
	assert_almost_eq(meter._trail_wait, left)
	meter.free()

func test_boss_keeps_its_anchor_and_zero_first_sample_stays_hidden() -> void:
	var boss := BossBar.new()
	add_child(boss)
	boss.layout(150)
	boss.position = Vector2(14, 40)
	boss.set_hp(0, 100)
	assert_false(boss.visible)
	boss.set_hp(90,100)
	boss.set_phase(2)
	assert_eq(boss.icon.texture, Art.mark(Art.FURY))
	await wait_frames(4)
	assert_eq(boss.position, Vector2(14,40))
	boss.set_hp(0,100)
	boss.reset()
	boss.set_boss(&"morgana")
	boss.set_hp(50,100)
	assert_eq(boss.icon.texture, Art.mark(Art.HELM))
	assert_true(boss.is_shown())
	boss.free()

func test_route_and_departure_remain_visible_while_scrolling_long_report() -> void:
	var page := Screen.instantiate()
	add_child(page)
	page.setup({"victory":true, "level_index":4,"level_count":6,"stars":3,"snacks_earned":19,"tricks":AttackTechniques.IDS})
	await wait_frames(10)
	var route: Rect2 = page.progress.get_global_rect()
	var depart: Rect2 = page.continue_button.get_global_rect()
	assert_true(SafeArea.get_safe_rect().encloses(route))
	assert_true(route.end.y <= depart.position.y)
	page._scroll.scroll_vertical = 1000
	await wait_frames(2)
	assert_eq(route, page.progress.get_global_rect())
	assert_eq(depart, page.continue_button.get_global_rect())
	page.setup({})
	assert_false(page.progress.visible)
	page.free()

func test_an_interrupted_reveal_cannot_release_a_new_cover() -> void:
	var wipe := Wipe.instantiate()
	add_child(wipe)
	var ended := watch_signal(Signal(wipe, "revealed"))
	await wipe.cover(0.0)
	wipe.reveal(0.4)
	await wait_frames(2)
	await wipe.cover(0.0)
	await wait_frames(2)
	assert_true(wipe.is_covered())
	assert_eq(wipe.get_node("Wipe").mouse_filter, Control.MOUSE_FILTER_STOP)
	assert_eq(ended.count, 0)
	await wipe.reveal(0.0)
	assert_eq(ended.count, 1)
	assert_eq(wipe.get_node("Wipe").mouse_filter, Control.MOUSE_FILTER_IGNORE)
	wipe.free()
