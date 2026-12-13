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
	var flow := preload("res://game/flow/main.tscn").instantiate() as FlowMain
	flow.rng_seed = 7
	flow.use_stand_ins = false
	add_child(flow)
	await wait_frames(8)
	flow._use_chapter(1)
	flow._start_level(3, false)
	flow.get_session().spawner.start(1.6, 2)
	var hud := flow.get_hud()
	var banner: Control = hud.get("banner")
	var tactic: Control = hud.get("boss_tactic")
	var area := SafeArea.get_safe_rect()
	var frames := 0
	var overlaps := 0
	for i in 600:
		await wait_frames(1)
		if flow.is_choice_open():
			flow.get_trick_choice().call("choose", 0)
		if not (banner.is_visible_in_tree() and banner.modulate.a >= 0.99 and tactic.is_visible_in_tree()):
			continue
		for enemy in get_tree().get_nodes_in_group("enemy"):
			if not enemy is CaptainBoss:
				continue
			for skin in enemy.find_children("*", "Node2D", true, false):
				if not ("actor_code" in skin and skin.actor_code == "scarecrow_captain" and skin.is_visible_in_tree() and skin._tex != null):
					continue
				var tex: Texture2D = skin._tex
				var used := Rect2(tex.get_image().get_used_rect())
				var rect: Rect2 = skin._rect
				var units := rect.size / tex.get_size()
				var body: Rect2 = skin.get_global_transform_with_canvas() * Rect2(rect.position + used.position * units, used.size * units)
				assert_true(body.has_area())
				for label in [banner, tactic]:
					assert_true(area.encloses(label.get_global_rect()), label.name)
					overlaps += int(body.intersects(label.get_global_rect()))
				frames += 1
		if frames >= 30:
			break
	assert_true(frames > 0, "captain, full banner and tactic visible together")
	assert_eq(overlaps, 0, "V1 actual captain artwork")
	flow.queue_free()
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
