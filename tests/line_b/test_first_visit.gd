extends "res://tests/line_b/flow_test_base.gd"

func test_regular_visit_keeps_the_receipt_hidden() -> void:
	assert_false(PlayLog.first_visit)
	assert_true(PlayLog.receipt("results").is_empty())
	for scene in ["res://ui/pause/pause.tscn", "res://ui/screens/failure.tscn", "res://ui/screens/results.tscn"]:
		var page := (load(scene) as PackedScene).instantiate()
		add_child(page)
		assert_null(page.find_child("ReceiptButton", true, false))
		assert_false(page.has_node("FirstReceipt"))
		page.queue_free()
	await wait_frames(2)

func test_unconsented_retry_has_no_buffer_and_numbers_each_start() -> void:
	make_flow()
	await wait_frames(1)
	assert_true(await start_new_game())
	assert_eq(flow._stage_fields().attempt, 1)
	assert_eq(flow._stage_fields().level, 1)
	flow.get_arena().call(&"debug_down_player")
	assert_true(await wait_until(func() -> bool: return flow.state == FlowMain.State.FAILURE))
	flow.get_screen().emit_signal(&"retry_pressed")
	assert_true(await wait_until(in_level))
	assert_eq(flow._stage_fields().attempt, 2)
	assert_eq(flow.analytics.recent_events(), [])
