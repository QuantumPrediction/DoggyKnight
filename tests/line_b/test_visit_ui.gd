extends TestCase

func test_visit_controls_on_all_three_screens() -> void:
	var previous := PlayLog.first_visit
	PlayLog.first_visit = true
	var pages := {
		"results": "res://ui/screens/results.tscn",
		"failure": "res://ui/screens/failure.tscn",
		"pause": "res://ui/pause/pause.tscn"
	}
	for screen in pages:
		var page := (load(pages[screen]) as PackedScene).instantiate() as Control
		add_child(page)
		if screen == "results":
			page.call("setup", {"victory": true, "level_id": "1-1", "level_index": 0, "level_count": 6})
		if screen == "pause":
			page.call("_on_game_paused", true)
		await wait_frames(3)
		var button := page.find_child("ReceiptButton", true, false) as Button
		assert_not_null(button, screen)
		if button != null:
			assert_true(button.is_visible_in_tree(), screen)
			assert_true(button.size.y >= 22 and SafeArea.get_safe_rect().encloses(button.get_global_rect()), screen)
			assert_eq(button.text, tr("UI_FIRST_RECEIPT"), screen)
			button.pressed.emit()
			await wait_frames(2)
			var view := page.get_node("FirstReceipt")
			assert_eq(view.get("origin"), screen)
			assert_true(view.get("copy").disabled)
			view.call("_close")
		page.queue_free()
		await wait_frames(2)
	PlayLog.first_visit = previous


func test_v1_entrance_stays_above_boss_image() -> void:
	var hud := preload("res://ui/hud/hud.tscn").instantiate()
	add_child(hud)
	hud.call("_on_boss_appeared", &"scarecrow_captain")
	hud.call("_on_boss_hp_changed", 320, 320)
	hud.call("_on_boss_intent", &"scarecrow_captain", &"opening", 1.5)
	await wait_frames(45)
	var banner: Control = hud.get("banner")
	var tactic: Control = hud.get("boss_tactic")
	assert_true(banner.is_visible_in_tree() and banner.modulate.a >= 0.99 and tactic.is_visible_in_tree())
	# The captain's visible body, measured on the short screen during its approach.
	var area := SafeArea.get_safe_rect()
	var body := Rect2(Vector2(area.get_center().x - 24, area.position.y + 70), Vector2(48, 48))
	for label in [banner, tactic]:
		assert_true(area.encloses(label.get_global_rect()), label.name)
		assert_false(body.intersects(label.get_global_rect()), "V1 " + String(label.name))
	hud.queue_free()
	await wait_frames(2)


func test_v4_receipt_visible_without_scrolling() -> void:
	var previous := PlayLog.first_visit
	PlayLog.first_visit = true
	var page := preload("res://ui/screens/results.tscn").instantiate()
	add_child(page)
	page.call("setup", {"victory": true, "level_id": "1-1", "level_index": 0, "level_count": 6,
		"tricks": ["arc_rune", "starfall"], "stars": 3, "star_goals": [{}, {}, {}]})
	await wait_frames(90)
	var action := page.find_child("ReceiptButton", true, false) as Button
	assert_not_null(action, "V4 dedicated action")
	if action != null:
		assert_true(action.is_visible_in_tree() and action.size.y >= 22)
		assert_true(SafeArea.get_safe_rect().encloses(action.get_global_rect()))
		assert_false(page.get("_scroll").is_ancestor_of(action))
		assert_false(page.get("share_button").visible)
	page.queue_free()
	PlayLog.first_visit = previous
	await wait_frames(2)
