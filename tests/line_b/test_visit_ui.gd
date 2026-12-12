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
		var button := page.find_child("ShareButton" if screen == "results" else "ReceiptButton", true, false) as Button
		assert_not_null(button, screen)
		if button != null:
			assert_true(button.is_visible_in_tree(), screen)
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
