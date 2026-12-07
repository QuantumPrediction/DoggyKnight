extends TestCase
var shop: ShopPanel
var settings: PurchaseSettings
var service: PurchaseService
var store: CommerceMockSaveStore

func before_each() -> void:
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	store = CommerceMockSaveStore.new()
	store.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()
	service = PurchaseService.new(store, func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment}, func(data: Dictionary) -> void:
		GameState.profile = data.profile
		GameState.equipment = data.equipment)

func after_each() -> void:
	if is_instance_valid(shop):
		shop.queue_free()
	if is_instance_valid(settings):
		settings.queue_free()
	shop = null
	settings = null
	store.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	await wait_frames(2)

func test_confirmation_cancel_first_then_success_refreshes_wallet_and_ownership() -> void:
	shop = ShopPanel.new()
	shop.service = service
	add_child(shop)
	shop.show_product("gems_120")
	shop._request_confirmation()
	await wait_frames(2)
	assert_true(shop.confirming)
	assert_eq(GameState.equipment.gems, 0)
	assert_eq(get_viewport().gui_get_focus_owner().name, &"CancelPurchase")
	shop.back()
	assert_false(shop.confirming)
	assert_eq(GameState.equipment.gems, 0)
	shop._request_confirmation()
	await shop._purchase()
	assert_eq(GameState.equipment.gems, 120)
	assert_true(shop._wallet.text.contains("120"))
	assert_true(shop._feedback.text.contains("120"))
	shop.show_product("remove_ads")
	shop._request_confirmation()
	await shop._purchase()
	assert_true(service.getEntitlements().ad_free)
	assert_null(shop.find_child("ReviewPurchase", true, false))

func test_restore_buttons_exist_in_shop_and_settings_and_explain_empty_restore() -> void:
	shop = ShopPanel.new()
	shop.service = service
	add_child(shop)
	assert_true(shop.restore_button.is_visible_in_tree())
	await shop._restore()
	assert_eq(shop._feedback.text, tr("UI_SHOP_NOTHING_RESTORE"))
	shop.queue_free()
	shop = null
	settings = PurchaseSettings.new()
	settings.service = service
	add_child(settings)
	assert_true(settings.restore_button.is_visible_in_tree())
	await settings._restore()
	assert_eq(settings._feedback.text, tr("UI_SHOP_NOTHING_RESTORE"))
	var current := LocaleService.current_locale()
	var prior_message := settings._feedback.text
	settings.language_button.pressed.emit()
	assert_ne(settings._feedback.text, prior_message)
	assert_eq(settings._feedback.text, tr("UI_SHOP_NOTHING_RESTORE"))
	LocaleService.apply_locale(current, true)

func test_all_groups_and_product_details_fit_phone_safe_areas() -> void:
	var window := get_window()
	var size_before := window.size
	var notch_before := SafeArea.simulate_notch
	GameState.profile.journey.seen_stages = ["1-1"]
	shop = ShopPanel.new()
	shop.service = service
	add_child(shop)
	for dimensions in [Vector2i(360, 640), Vector2i(390, 844)]:
		window.size = dimensions
		for notch in [false, true]:
			SafeArea.simulate_notch = notch
			shop._layout()
			for group in ["featured", "heroes", "growth", "currency"]:
				shop.select_group(group)
				await wait_frames(4)
				_check_bounds("%s %s notch=%s" % [dimensions, group, notch])
			for entry in CommerceCatalog.RULES.products:
				shop.show_product(entry.id)
				await wait_frames(4)
				_check_bounds(entry.id)
				shop._request_confirmation()
				await wait_frames(3)
				_check_bounds(entry.id + " confirmation")
	window.size = size_before
	SafeArea.simulate_notch = notch_before

func _check_bounds(context: String) -> void:
	var safe := UiKit.safe_rect()
	assert_true(safe.encloses(shop._panel.get_global_rect()), context + " panel %s (minimum %s) inside %s" % [shop._panel.get_global_rect(), shop._panel.get_combined_minimum_size(), safe])
	assert_true(safe.encloses(shop.back_button.get_global_rect()), context + " back")
	assert_true(safe.encloses(shop.restore_button.get_global_rect()), context + " restore")
	assert_true(shop._body.size.x <= shop._scroll.size.x + 0.5, context + " body width")
	assert_true(shop._scroll.size.y > 40, context + " readable scrolling area")
	for button in shop._tabs:
		assert_true(safe.encloses(button.get_global_rect()), context + " tab")

func test_normal_shop_has_no_fake_price_or_working_purchase_button() -> void:
	service = PurchaseService.new(SaveStore.new("user://shop-ui-normal.json"), func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment}, func(_saved: Dictionary) -> void: pass)
	shop = ShopPanel.new()
	shop.service = service
	add_child(shop)
	assert_eq(shop._price("remove_ads"), tr("UI_SHOP_UNAVAILABLE"))
	shop.show_product("remove_ads")
	assert_true(shop.find_child("ReviewPurchase", true, false).disabled)
	shop._request_confirmation()
	assert_false(shop.confirming)

func test_title_and_armory_entry_actions_are_distinct_and_fit_safe_areas() -> void:
	var size_before := get_window().size
	var notch_before := SafeArea.simulate_notch
	var chapters_before := GameState.chapters_cleared
	GameState.chapters_cleared = 6
	var title: Control = load("res://ui/screens/title.tscn").instantiate()
	add_child(title)
	title.setup(true)
	var opened_shop := watch_signal(title.shop_pressed)
	var opened_settings := watch_signal(title.settings_pressed)
	var shop_button := title.find_child("ShopButton", true, false) as Button
	var settings_button := title.find_child("SettingsButton", true, false) as Button
	for dimensions in [Vector2i(360, 640), Vector2i(390, 844)]:
		get_window().size = dimensions
		for notch in [false, true]:
			SafeArea.simulate_notch = notch
			title._layout()
			await wait_frames(4)
			assert_true(UiKit.safe_rect().encloses(shop_button.get_global_rect()))
			assert_true(UiKit.safe_rect().encloses(settings_button.get_global_rect()))
			assert_false(shop_button.get_global_rect().intersects(title.training_button.get_global_rect()))
	shop_button.pressed.emit()
	assert_eq(opened_shop.count, 1)
	assert_eq(opened_settings.count, 0)
	settings_button.pressed.emit()
	assert_eq(opened_settings.count, 1)
	title.free()
	var armory := EquipmentScreen.new()
	add_child(armory)
	await wait_frames(4)
	var armory_request := watch_signal(EventBus.shop_requested)
	var actions := 0
	for button in armory.find_children("*", "Button", true, false):
		if button.text == tr("UI_SHOP_TITLE"):
			assert_true(UiKit.safe_rect().encloses(button.get_global_rect()))
			button.pressed.emit()
			actions += 1
	assert_eq(actions, 1)
	assert_eq(armory_request.count, 1)
	armory.free()
	get_window().size = size_before
	SafeArea.simulate_notch = notch_before
	GameState.chapters_cleared = chapters_before

func test_settings_and_invitation_fit_safe_area_and_back_dismisses() -> void:
	var size_before := get_window().size
	var notch_before := SafeArea.simulate_notch
	get_window().size = Vector2i(360, 640)
	SafeArea.simulate_notch = true
	settings = PurchaseSettings.new()
	settings.service = service
	add_child(settings)
	await wait_frames(4)
	settings._layout()
	assert_true(UiKit.safe_rect().encloses(settings._panel.get_global_rect()))
	for outcome in ["verified", "cancelled", "failed", "pending"]:
		service.backend.next_outcome = outcome
		await settings._restore()
		await wait_frames(3)
		assert_true(UiKit.safe_rect().encloses(settings._panel.get_global_rect()), "Settings restore " + outcome)
	settings.queue_free()
	settings = null
	var invitation := StarterInvitation.new()
	add_child(invitation)
	var dismissed := watch_signal(invitation.dismissed)
	await wait_frames(4)
	invitation._layout()
	assert_true(UiKit.safe_rect().encloses(invitation._panel.get_global_rect()))
	invitation.back()
	assert_eq(dismissed.count, 1)
	invitation.queue_free()
	get_window().size = size_before
	SafeArea.simulate_notch = notch_before
