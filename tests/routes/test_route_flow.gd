extends "res://tests/line_b/flow_test_base.gd"

func test_production_applies_the_preselected_route_once_after_the_lesson_and_on_retry() -> void:
	make_flow(false, 1234, false, true)
	GameState.hero_class = &"knight"
	ProfileState.remember_route(GameState.profile, &"knight", &"vanguard")
	var offered := watch_signal(EventBus.event_offered)
	await wait_frames(1)
	assert_true(await start_new_game())
	assert_true(await play_until_level_ends())
	assert_eq(flow.get_last_result().level_id, &"1-1")
	assert_eq(GameState.run_route, &"")
	var banked := GameState.active_tricks.duplicate()
	flow.get_screen().emit_signal(&"continue_pressed")
	assert_true(await wait_until(in_level))
	assert_eq(flow.get_session().level.id, &"1-2")
	assert_eq(offered.count, 0)
	assert_false(flow.is_event_open())
	assert_eq(GameState.run_route, &"vanguard")
	assert_false(get_tree().paused)
	assert_eq(GameState.active_tricks.count(&"pounce"), banked.count(&"pounce") + 1)
	flow.get_arena().call(&"debug_down_player")
	assert_true(await wait_until(func() -> bool: return flow.state == FlowMain.State.FAILURE))
	flow.get_screen().emit_signal(&"retry_pressed")
	assert_true(await wait_until(in_level))
	assert_eq(GameState.run_route, &"vanguard")
	assert_eq(GameState.active_tricks.count(&"pounce"), banked.count(&"pounce") + 1)
	assert_eq(GameState.active_tricks.size(), banked.size() + 1)
	assert_eq(offered.count, 0)
	assert_false(get_tree().paused)

func test_banked_route_survives_actual_save_and_continue() -> void:
	make_flow(false, 1234)
	GameState.hero_class = &"archer"
	await wait_frames(1)
	assert_true(await start_new_game())
	assert_true(flow.progression.choose_route(&"marksman"))
	assert_true(await play_until_level_ends())
	var saved := read_save()
	assert_eq(saved.version, 13)
	assert_eq(saved.checkpoint.route, "marksman")
	flow.queue_free()
	flow = null
	await wait_frames(2)
	make_flow(true)
	await wait_frames(1)
	flow.continue_game()
	assert_true(await wait_until(in_level))
	assert_eq(GameState.run_route, &"marksman")
	assert_true(GameState.player_stats.attack_range > GameState.base_stats().attack_range)

func test_route_cards_show_costs_fit_safe_area_and_reject_double_taps() -> void:
	SafeArea.simulate_notch = true
	var ui := preload("res://ui/event_choice/event_choice.tscn").instantiate() as Control
	add_child(ui)
	for hero in HeroClasses.IDS:
		var event := BuildRoutes.event_for(hero)
		ui.call(&"show_event", event.id, event.offer_options())
		await get_tree().create_timer(0.8).timeout
		assert_eq(ui.get("cards").size(), 2)
		for card: Button in ui.get("cards"):
			assert_true(SafeArea.get_safe_rect().encloses(card.get_global_rect()))
			var desc := card.get_node("Description") as Label
			assert_ne(desc.text, event.options[0].desc)
			assert_true(desc.get_line_count() * desc.get_line_height() <= desc.size.y + 1, "full route cost must remain readable")
	var chosen := watch_signal(EventBus.event_chosen)
	ui.call(&"choose", 0)
	ui.call(&"choose", 1)
	assert_eq(chosen.count, 1)
	ui.queue_free()
	SafeArea.simulate_notch = false


func test_style_preferences_are_per_class_and_validate_older_profiles() -> void:
	var legacy := ProfileState.sanitize({"selected_character": "golden_knight"})
	assert_eq(ProfileState.preferred_route(legacy, &"knight"), &"bulwark")
	ProfileState.remember_route(legacy, &"knight", &"vanguard")
	ProfileState.remember_route(legacy, &"mage", &"mistwalker")
	ProfileState.remember_route(legacy, &"mage", &"vanguard")
	legacy.battle_routes.archer = ["untrusted"]
	var saved := ProfileState.sanitize(legacy)
	assert_eq(saved.battle_routes, {"knight": "vanguard", "mage": "mistwalker"})
	assert_eq(ProfileState.preferred_route(saved, &"archer"), &"marksman")
	assert_eq(ProfileState.preferred_route(saved, &"knight"), &"vanguard")
	assert_eq(ProfileState.preferred_route(saved, &"mage"), &"mistwalker")


func test_departure_save_keeps_the_story_style_across_chapters() -> void:
	make_flow(false, 1234, false, true)
	GameState.select_character(&"golden_knight")
	ProfileState.remember_route(GameState.profile, &"knight", &"vanguard")
	await wait_frames(1)
	assert_true(await start_new_game())
	flow._start_level(5)
	assert_true(await wait_until(in_level))
	assert_eq(GameState.run_route, &"vanguard")
	assert_true(await play_until_level_ends())
	assert_eq(read_save().chapter_departure, 1)
	# A different style can have been used for an intervening endless run.
	ProfileState.remember_route(GameState.profile, &"knight", &"bulwark")
	assert_true(flow.save_now())
	flow.queue_free()
	flow = null
	await wait_frames(2)
	make_flow(true, 1234, false, true)
	await wait_frames(1)
	flow.continue_game()
	assert_true(await wait_until(in_level))
	assert_eq(flow.get_session().level.id, &"2-1")
	assert_eq(GameState.run_route, &"vanguard")
	assert_eq(GameState.active_tricks.count(&"pounce"), 1)
	assert_false(flow.is_event_open())
	assert_false(get_tree().paused)


func test_free_supplies_never_impose_an_unapproved_trade() -> void:
	var encounter := BuildRoutes.encounter_for(&"1-2")
	var watch := BuildRoutes.encounter_for(&"1-5")
	assert_eq(LevelEvents.safe_option(encounter), 0)
	assert_eq(LevelEvents.safe_option(watch), -1)
	for event in LevelEventTable.load_default().events:
		assert_eq(LevelEvents.safe_option(event), 0, String(event.id))
	var unsafe := encounter.duplicate(true) as LevelEvent
	for effect: Dictionary in [{"stats": {"max_vigor": -0.01}}, {"stats": {"attack_interval": 0.1}},
			{"snacks": -1}, {"vigor_keep_ratio": 0.7}, {"future_effect": 1}]:
		unsafe.options[0].effects = effect
		assert_eq(LevelEvents.safe_option(unsafe), -1)
	make_flow(false, 1234, false, true)
	await wait_frames(1)
	assert_true(await start_new_game())
	var supply := watch_signal(flow.level_events.supply_applied)
	var before := GameState.snacks
	GameState.vigor = 50
	flow.level_events.resolve_supply(watch, -1, 0)
	assert_eq(supply.last_args(), [&"chapter1_watch", -1])
	assert_true(flow.level_events.last_choice.is_empty())
	assert_eq(GameState.vigor, 50)
	flow.level_events.resolve_supply(encounter, -1, 1)
	assert_true(GameState.vigor > 50)
	assert_eq(GameState.snacks, before)
	GameState.vigor = 50
	flow.level_events.resolve_supply(encounter, 1, 2)
	flow.level_events.resolve_supply(encounter, 1, 2)
	assert_eq(GameState.snacks, before + 25)
	assert_eq(GameState.vigor, 35)
	assert_eq(supply.count, 3)
	assert_false(get_tree().paused)


func test_report_trade_is_opt_in_and_can_be_reverted() -> void:
	var screen := preload("res://ui/screens/results.tscn").instantiate()
	add_child(screen)
	screen.setup({"victory": true, "level_id": &"1-1"})
	screen.set_supply_plan(&"1-2", BuildRoutes.encounter_for(&"1-2"), true)
	var panel = screen.supply_plan
	assert_eq(screen.get_supply_plan().choice, -1)
	assert_false(screen.get_supply_plan().shield)
	panel.opener.button_pressed = true
	await wait_frames(5)
	panel.buttons[1].pressed.emit()
	assert_eq(screen.get_supply_plan().choice, 1)
	panel.shield.button_pressed = true
	assert_true(screen.get_supply_plan().shield)
	panel.buttons[1].pressed.emit()
	assert_eq(screen.get_supply_plan().choice, -1)
	assert_true(SafeArea.get_safe_rect().encloses(screen.continue_button.get_global_rect()))
	screen.queue_free()
