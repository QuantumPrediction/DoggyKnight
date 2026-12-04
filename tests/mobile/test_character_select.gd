extends TestCase
var picker: HeroClassSelect
func before_each() -> void:
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.select_character(&"golden_knight")
func after_each() -> void:
	if picker != null:
		picker.queue_free()
	picker = null
	GameState.profile = ProfileState.defaults()
	GameState.select_character(&"golden_knight")
	await wait_frames(2)

func test_six_cards_and_locked_preview_cannot_emit_departure() -> void:
	picker = HeroClassSelect.new()
	add_child(picker)
	var starts := watch_signal(picker.confirmed)
	assert_eq(picker.choices.size(), 6)
	picker.select(&"storm_weaver")
	assert_true(picker.confirm_button.disabled)
	assert_not_null(picker._portrait.texture)
	assert_ne(picker._tactic.text, "")
	picker.confirm_button.pressed.emit()
	assert_eq(starts.count, 0)
	picker.select(&"knight")
	picker.confirm_button.pressed.emit()
	assert_eq(starts.count, 1)

func test_unlock_confirmation_requires_second_action_and_stays_in_safe_area() -> void:
	GameState.profile.hero_shards = 45
	picker = HeroClassSelect.new()
	var transactions := [0]
	picker.transact = func(action: String, id: StringName, currency: String) -> Dictionary:
		transactions[0] += 1
		return HeroUnlocks.purchase(GameState.profile, GameState.equipment, id, currency) if action == "unlock" else {"ok": false}
	add_child(picker)
	picker.select(&"forest_ranger")
	picker.access_panel._request("hero_shards")
	assert_eq(transactions[0], 0)
	assert_true(picker.access_panel._confirm.visible)
	picker.access_panel._confirm_unlock()
	assert_eq(transactions[0], 1)
	assert_false(picker.confirm_button.disabled)
	assert_eq(GameState.profile.hero_shards, 0)
	await wait_frames(3)
	assert_true(UiKit.safe_rect().encloses(picker._panel.get_global_rect()))
	assert_true(picker._panel.get_global_rect().encloses(picker.cancel_button.get_global_rect()))

func test_all_character_actions_fit_two_phone_sizes_and_notches() -> void:
	var window := get_window()
	var original_size := window.size
	var original_notch := SafeArea.simulate_notch
	picker = HeroClassSelect.new()
	picker.offer_reinforcements = true
	add_child(picker)
	for dimensions in [Vector2i(360, 640), Vector2i(390, 844)]:
		window.size = dimensions
		for notched in [false, true]:
			SafeArea.simulate_notch = notched
			for id in HeroClassSelect.SELECTION_IDS:
				picker.select(id)
				picker._layout()
				await wait_frames(4)
				var safe := UiKit.safe_rect()
				assert_true(safe.encloses(picker._panel.get_global_rect()), "%s %s notch=%s" % [dimensions, id, notched])
				assert_true(safe.encloses(picker.cancel_button.get_global_rect()))
				assert_true(safe.encloses(picker.confirm_button.get_global_rect()))
				for card in picker.choices:
					assert_true(safe.encloses(card.get_global_rect()))
					assert_true(card.size.x >= UiKit.MIN_TOUCH and card.size.y >= UiKit.MIN_TOUCH)
	window.size = original_size
	SafeArea.simulate_notch = original_notch
