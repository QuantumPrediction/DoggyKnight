extends "res://tests/line_b/flow_test_base.gd"

func test_starter_never_appears_before_victory_and_only_once_after_save() -> void:
	make_flow()
	await wait_frames(1)
	flow._maybe_starter_invitation()
	assert_null(flow._commerce_panel)
	assert_true(await start_new_game())
	assert_true(await play_until_level_ends())
	flow._maybe_starter_invitation()
	assert_null(flow._commerce_panel, "A fast first clear must not show a minute-one offer")
	assert_false(GameState.profile.commerce.starter_offer_seen)
	GameState.profile.commerce.completed_play_seconds = CommerceCatalog.RULES.starter_offer_min_seconds
	flow._maybe_starter_invitation()
	assert_true(flow._commerce_panel is StarterInvitation)
	assert_true(read_save().profile.commerce.starter_offer_seen)
	flow._close_commerce()
	flow._maybe_starter_invitation()
	assert_null(flow._commerce_panel)
	assert_true(CommerceCatalog.starter_eligible(GameState.profile))
	flow._on_results_continue()
	await wait_frames(4)
	assert_ne(flow.state, FlowMain.State.RESULTS)

func test_failed_invitation_save_does_not_mark_offer_seen() -> void:
	make_flow()
	await wait_frames(1)
	assert_true(await start_new_game())
	assert_true(await play_until_level_ends())
	GameState.profile.commerce.completed_play_seconds = CommerceCatalog.RULES.starter_offer_min_seconds
	flow.save_store.simulate_crash_during_write = true
	flow._maybe_starter_invitation()
	assert_null(flow._commerce_panel)
	assert_false(GameState.profile.commerce.starter_offer_seen)
	flow.save_store.simulate_crash_during_write = false
	flow._maybe_starter_invitation()
	assert_true(flow._commerce_panel is StarterInvitation)

func test_owned_fund_rewards_actual_clear_and_never_duplicate_callback() -> void:
	make_flow()
	await wait_frames(1)
	GameState.profile.store.verified = true
	GameState.profile.store.growth_fund_owned = true
	assert_true(await start_new_game())
	assert_true(await play_until_level_ends())
	assert_eq(GameState.equipment.gems, 40)
	assert_eq(flow.get_last_result().growth_rewards.size(), 1)
	assert_true(read_save().profile.reward_grants.has("growth:1-1"))
	flow._on_level_cleared()
	assert_eq(GameState.equipment.gems, 40)
	assert_eq(flow._grant_growth_rewards(), [])

func test_shop_settings_and_armory_share_modal_ownership_and_return_focus() -> void:
	make_flow()
	await wait_frames(1)
	flow._open_shop()
	assert_true(flow._commerce_panel is ShopPanel)
	flow._open_equipment()
	assert_null(flow._equipment_screen)
	flow._on_back_requested()
	assert_null(flow._commerce_panel)
	flow._open_purchase_settings()
	assert_true(flow._commerce_panel is PurchaseSettings)
	flow._on_back_requested()
	assert_null(flow._commerce_panel)
	flow._open_equipment()
	assert_not_null(flow._equipment_screen)
	EventBus.shop_requested.emit()
	assert_null(flow._equipment_screen)
	assert_true(flow._commerce_panel is ShopPanel)

func test_mock_visit_survives_reload_without_changing_normal_save() -> void:
	CommerceMockSaveStore.new().delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()
	var normal := SaveStore.new()
	normal.write_data({"equipment": {"coins": 4321}})
	var fingerprint := FileAccess.get_sha256(normal.path)
	var visit: Node = load("res://game/flow/shop_visit.tscn").instantiate()
	add_child(visit)
	await wait_frames(3)
	var controller := visit.get_node("Main") as FlowMain
	assert_true(controller.purchases.is_mock())
	assert_true((await controller.purchases.purchaseProduct("gems_120")).ok)
	assert_eq(GameState.equipment.gems, 120)
	visit.queue_free()
	await wait_frames(3)
	visit = load("res://game/flow/shop_visit.tscn").instantiate()
	add_child(visit)
	await wait_frames(3)
	assert_eq(GameState.equipment.gems, 120)
	assert_eq(FileAccess.get_sha256(normal.path), fingerprint)
	visit.queue_free()
	await wait_frames(3)
	normal.delete()
	CommerceMockSaveStore.new().delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()


func test_switching_language_updates_the_same_title_and_keeps_the_players_place() -> void:
	var previous := LocaleService.current_locale()
	LocaleService.apply_locale("zh_TW", false)
	flow = (load(MAIN_SCENE) as PackedScene).instantiate() as FlowMain
	flow.save_path = SAVE_PATH
	add_child(flow)
	await wait_frames(2)
	var title: Control = flow.get_screen()
	var settings := title.find_child("SettingsButton", true, false) as Button
	settings.grab_focus(true)
	settings.pressed.emit()
	var panel := flow._commerce_panel as PurchaseSettings
	assert_not_null(panel)
	panel.language_button.pressed.emit()
	await wait_frames(2)
	assert_eq(LocaleService.current_locale(), "en")
	assert_true(panel.language_button.has_focus())
	assert_eq(title.new_game_button.text, "Start Adventure")
	assert_eq(settings.text, "Settings")
	assert_eq(title.get_window().title, "The Golden Knight")
	var logo := title.get_node("Logo") as TextureRect
	var imprint := preload("res://ui/illustrated/texture_surface.gd")
	var copy := tr("GAME_TITLE")
	var points := imprint.wordmark_font_size(copy, logo.size.x)
	assert_true(imprint.TITLE_FONT.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x + 4.0 <= logo.size.x)
	assert_true(UiKit.safe_rect().encloses(logo.get_global_rect()))
	panel.back()
	await wait_frames(2)
	assert_null(flow._commerce_panel)
	assert_eq(flow.get_screen(), title)
	assert_true(settings.has_focus())
	LocaleService.apply_locale(previous, true)
