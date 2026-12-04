extends "res://tests/line_b/flow_test_base.gd"

func _open() -> EquipmentScreen:
	make_flow()
	await wait_frames(2)
	EventBus.equipment_requested.emit()
	await wait_frames(3)
	return flow.get("_equipment_screen")

func test_slot_filters_keep_class_and_ownership_constraints_without_spending() -> void:
	var screen := await _open()
	var before := GameState.equipment.duplicate(true)
	for hero: String in EquipmentInventory.HEROES:
		screen._choose_hero(hero)
		for category: String in ["common", "epic", "owned"]:
			screen._choose_tab(category)
			for slot: String in ["weapon", "armor", "treasure", "all"]:
				screen._choose_filter(slot)
				var expected := 0
				for item: Dictionary in EquipmentInventory.RULES.items:
					if item.hero not in [String(Characters.archetype(hero)), "all"] or (slot != "all" and item.slot != slot):
						continue
					if (category == "owned" and int(before.owned.get(item.id, 0)) > 0) or item.quality == category:
						expected += 1
				assert_eq(screen._list.find_children("Item_*", "Button", true, false).size(), expected, hero + "/" + category + "/" + slot)
	assert_eq(GameState.equipment, before)

func test_empty_loadout_opens_matching_shelf_and_empty_treasure_has_a_route() -> void:
	var screen := await _open()
	screen._choose_tab("owned")
	(screen._list.find_child("Loadout_armor", true, false) as Button).pressed.emit()
	assert_eq(screen.slot_filter, "armor")
	assert_eq(screen.tab, "common")
	assert_not_null(screen._list.find_child("Item_quilted_vest", true, false))
	assert_null(screen._list.find_child("Item_training_sword", true, false))
	screen._choose_filter("treasure")
	(screen._list.find_child("BrowseEmptyShelf", true, false) as Button).pressed.emit()
	assert_eq(screen.tab, "epic")
	assert_not_null(screen._list.find_child("Item_pack_bell", true, false))

func test_back_restores_shelf_scroll_and_selected_item_focus() -> void:
	var screen := await _open()
	screen._choose_tab("epic")
	await wait_frames(4)
	screen._body_scroll.scroll_vertical = 65
	var at := screen._body_scroll.scroll_vertical
	screen.show_item("pack_bell")
	await wait_frames(3)
	assert_true(screen.back())
	await wait_frames(4)
	assert_eq(screen._body_scroll.scroll_vertical, at)
	assert_eq(String(get_viewport().gui_get_focus_owner().name), "Item_pack_bell")

func test_confirmation_defaults_to_cancel_and_back_only_dismisses_confirmation() -> void:
	var screen := await _open()
	screen.show_item("training_sword")
	screen._ask("buy", "", "coins")
	await wait_frames(3)
	assert_eq(String(get_viewport().gui_get_focus_owner().name), "CancelTransaction")
	assert_true(screen._help_button.disabled)
	for button: Node in screen._details.find_children("*", "Button", true, false):
		assert_true((button as Button).disabled)
	assert_true(screen._confirm.message.contains("250 → 110"))
	assert_true(screen.back())
	await wait_frames(3)
	assert_true(screen._showing_details)
	assert_true(screen._confirm.is_empty())
	assert_eq(String(get_viewport().gui_get_focus_owner().name), "Buy_coins")
	assert_eq(GameState.equipment.coins, 250)

func test_purchase_receipt_uses_committed_wallet_and_cannot_double_charge() -> void:
	var screen := await _open()
	screen.show_item("training_sword")
	screen._ask("buy", "", "coins")
	screen._confirm_transaction()
	screen._confirm_transaction()
	await wait_frames(3)
	assert_eq(GameState.equipment.coins, 110)
	assert_eq(read_save().equipment.coins, 110)
	assert_eq(screen._receipt, "金幣 250 → 110")
	assert_eq(String(get_viewport().gui_get_focus_owner().name), "EquipItem")

func test_failed_commit_shows_error_without_a_false_receipt() -> void:
	var screen := await _open()
	var before := GameState.equipment.duplicate(true)
	screen.commit = func(_a: String, _i: String, _h: String, _s: String, _c: String) -> Dictionary:
		return {"ok": false, "message": "儲存失敗"}
	screen.show_item("training_sword")
	screen._ask("buy", "", "coins")
	screen._confirm_transaction()
	assert_eq(screen._receipt, "")
	assert_eq(screen._message.text, "儲存失敗")
	assert_eq(GameState.equipment, before)

func test_controller_back_and_focus_ring_stay_inside_workshop() -> void:
	var screen := await _open()
	screen.show_item("training_sword")
	await wait_frames(3)
	for node: Node in screen._root.find_children("*", "Button", true, false):
		var button := node as Button
		if button.is_visible_in_tree() and not button.disabled:
			var next := button.get_node_or_null(button.focus_next)
			assert_not_null(next)
			assert_true(screen.is_ancestor_of(next))
	var event := InputEventJoypadButton.new()
	event.button_index = JOY_BUTTON_B
	event.pressed = true
	screen._input(event)
	await wait_frames(3)
	assert_false(screen._showing_details)
	assert_not_null(flow.get("_equipment_screen"))

func test_filter_header_and_confirmation_fit_notched_safe_area() -> void:
	var screen := await _open()
	SafeArea.simulate_notch = true
	screen._layout()
	await wait_frames(4)
	var safe := SafeArea.get_safe_rect()
	assert_true(safe.encloses(screen._root.get_global_rect()), "root %s safe %s" % [screen._root.get_global_rect(), safe])
	assert_true(safe.encloses(screen._filters.get_global_rect()))
	screen.show_item("sunblade")
	screen._ask("buy", "", "gems")
	await wait_frames(4)
	assert_true(safe.encloses(screen._actions.get_global_rect()), "actions %s safe %s" % [screen._actions.get_global_rect(), safe])
	assert_true(safe.encloses(screen._root.get_global_rect()), "root %s safe %s" % [screen._root.get_global_rect(), safe])
	SafeArea.simulate_notch = false
