extends "res://tests/line_b/flow_test_base.gd"

const Drill = preload("res://game/practice/hero_practice_round.gd")
var picker: HeroClassSelect
var yard: HeroPractice

func before_each() -> void:
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.select_character(&"golden_knight")
	GameState.sound_on = false

func after_each() -> void:
	if is_instance_valid(picker) and flow == null:
		picker.queue_free()
	picker = null
	yard = null
	await super()

func open_yard() -> void:
	picker = HeroClassSelect.new()
	picker.offer_reinforcements = true
	add_child(picker)
	picker.practice_button.pressed.emit()
	yard = picker.practice

func tap(tag: String) -> void:
	for button in yard.buttons:
		if button.name == tag:
			button.pressed.emit()
			return
	assert_true(false, "Missing button " + tag)

func finish_round() -> void:
	yard.field.drill.advance(45, Vector2.ZERO)
	yard.field._physics_process(1.0 / 60)

func test_front_guard_and_single_counter_depend_on_timing() -> void:
	var shield := Drill.new(&"shield_warden")
	shield.advance(2.4, Vector2.ZERO)
	shield.advance(0.1, Vector2.UP)
	shield.advance(0.4, Vector2.ZERO)
	assert_eq(shield.record.blocks, 1)
	assert_eq(shield.record.taken, 9)
	assert_eq(shield.last_received, 9)
	assert_eq(shield.cue(), "UI_DRILL_BLOCK")
	assert_eq(shield.record.counters, 0, "A block alone is not a counter")
	shield.advance(0.4, Vector2.ZERO)
	assert_eq(shield.record.counters, 1)
	assert_eq(shield.cue(), "UI_DRILL_COUNTER")
	var contacts: int = shield.record.attacks
	shield.advance(1.0, Vector2.ZERO)
	assert_eq(shield.record.counters, 1)
	assert_eq(shield.damage, 10)
	var knight := Drill.new(&"golden_knight")
	knight.advance(2.4, Vector2.ZERO)
	knight.advance(0.1, Vector2.UP)
	knight.advance(0.8, Vector2.ZERO)
	assert_eq(knight.record.blocks, 0)
	assert_eq(knight.record.taken, 20)
	assert_eq(knight.last_received, 20)
	assert_eq(knight.record.attacks, contacts)
	var early := Drill.new(&"shield_warden")
	early.advance(0.1, Vector2.UP)
	early.advance(2.8, Vector2.ZERO)
	assert_eq(early.record.blocks, 0)

func test_charge_requires_real_travel_and_longest_chain_hits_unique_targets() -> void:
	var mage := Drill.new(&"storm_weaver")
	mage.advance(1.1, Vector2.UP)
	mage.advance(1.1, Vector2.DOWN)
	mage.advance(0.4, Vector2.ZERO)
	assert_eq(mage.record.charges, 1)
	assert_eq(mage.record.turns, 1)
	assert_eq(mage.record.multi, 1)
	assert_eq(mage.record.jumps, 3)
	assert_eq(mage.links.size(), 3)
	assert_false(mage.main_target in mage.links)
	for target in mage.links:
		assert_eq(mage.links.count(target), 1)
	mage.advance(2.0, Vector2.ZERO)
	assert_eq(mage.record.jumps, 3)
	var wall := Drill.new(&"storm_weaver")
	wall.advance(3, Vector2.RIGHT)
	assert_eq(wall.record.charges, 0)

func test_free_arc_rune_hits_one_other_dummy_every_third_contact() -> void:
	var mage := Drill.new(&"moon_sage")
	mage.advance(2, Vector2.ZERO)
	assert_eq(mage.record.attacks, 2)
	assert_eq(mage.record.jumps, 0)
	mage.advance(0.2, Vector2.ZERO)
	assert_eq(mage.record.attacks, 3)
	assert_eq(mage.record.jumps, 1)

func test_fixed_step_is_bounded_and_identical_at_30_and_120_hz() -> void:
	for id: StringName in Characters.IDS.slice(0, 2) + Drill.PAIRS.keys():
		var first := Drill.new(id)
		var second := Drill.new(id)
		for i in 1350:
			first.advance(1.0 / 30, Vector2.ZERO)
		for i in 5400:
			second.advance(1.0 / 120, Vector2.ZERO)
		assert_eq(first.ticks, 2700)
		assert_eq(second.ticks, 2700)
		var end := first.record.duplicate()
		first.advance(6, Vector2.RIGHT)
		assert_eq(end, first.record)
		assert_eq(end, second.record)

func test_pairs_orders_replay_and_survey_are_isolated() -> void:
	open_yard()
	var before := GameState.profile.duplicate(true)
	var inventory := GameState.equipment.duplicate(true)
	var trophies := GameCenterService.load_state()
	var starts := watch_signal(picker.confirmed)
	var charges := watch_signal(EventBus.ultimate_requested)
	for candidate in Drill.PAIRS:
		for first in [candidate, Drill.PAIRS[candidate]]:
			tap(candidate)
			tap(first)
			var old := yard.buttons[0]
			old.pressed.emit()
			picker.confirm_button.pressed.emit()
			assert_eq(yard.field.drill.id, first)
			yard._prices()
			assert_eq(yard.page, HeroPractice.Page.FIGHT)
			finish_round()
			assert_eq(yard.page, HeroPractice.Page.NEXT)
			tap(yard.order[1])
			assert_ne(yard.field.drill.id, first)
			finish_round()
			assert_eq(yard.page, HeroPractice.Page.REPLAY)
			yard._prices()
			assert_eq(yard.page, HeroPractice.Page.REPLAY)
			tap(candidate)
			assert_eq(yard.field.drill.ticks, 0)
			assert_eq(yard.field.drill.record.attacks, 0)
			finish_round()
			assert_eq(yard.results.size(), 3)
			tap("Info")
			assert_eq(yard.page, HeroPractice.Page.PRICES)
			tap("hero_" + String(candidate))
			assert_eq(yard.price_choice, "hero_" + String(candidate))
			yard._choose("starter_pack")
			assert_ne(yard.price_choice, "starter_pack")
			tap("Again")
			assert_true(yard.results.is_empty())
			assert_null(yard.field.drill)
	tap("Return")
	assert_null(picker.practice)
	assert_eq(starts.count, 0)
	assert_eq(charges.count, 0)
	assert_eq(GameState.current_character(), &"golden_knight")
	assert_eq(GameState.profile, before)
	assert_eq(GameState.equipment, inventory)
	assert_eq(GameCenterService.load_state(), trophies)

func test_stop_and_free_choice_do_not_require_a_replay_or_sale() -> void:
	open_yard()
	tap("storm_weaver")
	tap("moon_sage")
	finish_round()
	tap("storm_weaver")
	finish_round()
	tap("Stop")
	assert_eq(yard.replay_choice, &"none")
	tap("Info")
	tap("Free")
	assert_eq(yard.price_choice, "free")
	assert_eq(yard.results.size(), 2)
	tap("Leave")
	assert_null(picker.practice)
	assert_true(picker._panel.visible)

func test_reserved_daily_trial_and_story_save_survive_background_exit_and_restart() -> void:
	make_flow()
	await wait_frames(1)
	flow.use_stand_ins = false
	flow.show_title()
	await wait_frames(2)
	GameState.profile = ProfileState.defaults()
	assert_true(DailyTrials.reserve(GameState.profile, &"shield_warden", 86400,
			{"source": "mock", "request_id": "practice", "rewarded": true}, true).ok)
	assert_true(flow.save_now())
	var saved := read_save()
	var title := flow.get_screen()
	title._open_class_select(false)
	picker = title.get_class_select()
	picker.open_practice()
	yard = picker.practice
	tap("storm_weaver")
	tap("storm_weaver")
	yard.field.drill.advance(1.1, Vector2.LEFT)
	var tick := yard.field.drill.ticks
	AppLifecycle.simulate_background()
	await wait_frames(3)
	assert_eq(yard.page, HeroPractice.Page.PAUSED)
	assert_eq(yard.field.drill.ticks, tick)
	AppLifecycle.simulate_foreground()
	tap("Resume")
	AppLifecycle.simulate_back()
	assert_eq(yard.page, HeroPractice.Page.PAUSED)
	tap("Leave")
	assert_null(picker.practice)
	assert_true(picker._panel.visible)
	assert_eq(read_save(), saved)
	picker.open_practice()
	yard = picker.practice
	tap("shield_warden")
	tap("shield_warden")
	flow.queue_free()
	flow = null
	await wait_frames(3)
	make_flow(true)
	await wait_frames(1)
	assert_eq(read_save(), saved)
	assert_eq(GameState.profile.daily_trial, saved.profile.daily_trial)
	assert_false(EntitlementResolver.owns(GameState.profile, &"shield_warden"))
	assert_eq(GameState.current_character(), &"golden_knight")

func test_touch_ownership_background_and_no_campaign_ultimate() -> void:
	open_yard()
	tap("shield_warden")
	tap("shield_warden")
	var event := watch_signal(EventBus.ultimate_requested)
	var start := InputEventScreenTouch.new()
	start.index = 1
	start.pressed = true
	start.position = SafeArea.get_safe_rect().get_center()
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = start.position + Vector2.RIGHT * 20
	var release := start.duplicate() as InputEventScreenTouch
	release.pressed = false
	assert_true(yard.field.motion(start))
	assert_true(yard.field.motion(drag))
	yard.field._physics_process(0.1)
	assert_true(yard.field.drill.hero.x > 0.0)
	release.index = 3
	assert_false(yard.field.motion(release))
	assert_true(yard.field.stick.is_active())
	yard.pause_round()
	assert_false(yard.field.stick.is_active())
	tap("Resume")
	release.index = 1
	for i in 2:
		assert_true(yard.field.motion(start))
		assert_true(yard.field.motion(release))
	assert_eq(event.count, 0)
	assert_false(yard.field.stick.is_active())

func test_owned_options_are_unselectable_and_do_not_grant_duplicates() -> void:
	assert_true(EntitlementResolver.reconcile(GameState.profile, {"status": "verified",
			"entitlements": {"all_heroes": true, "starter_pack_owned": true}}))
	var before := GameState.profile.duplicate(true)
	open_yard()
	tap("shield_warden")
	tap("golden_knight")
	finish_round()
	tap("shield_warden")
	finish_round()
	tap("Stop")
	tap("Info")
	assert_true(yard.buttons[0].disabled and yard.buttons[1].disabled)
	tap("hero_shield_warden")
	tap("starter_pack")
	assert_eq(yard.price_choice, "")
	tap("Free")
	assert_eq(yard.price_choice, "free")
	assert_eq(GameState.profile, before)
