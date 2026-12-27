extends TestCase


func test_wrapped_credits_release_measurement_labels() -> void:
	var before := Node.get_orphan_node_ids()
	var credits := preload("res://ui/screens/credits.tscn").instantiate()
	add_child(credits)
	# Force the narrow-screen path regardless of the host display.
	var long_title := "StorySans / StorySerif — Noto CJK"
	for i in 3:
		var row := credits.call("_heading", long_title, 130.0) as Control
		var label := row.get_child(0).get_child(0) as Label
		assert_eq(label.text, long_title)
		assert_ne(label.autowrap_mode, TextServer.AUTOWRAP_OFF)
	credits.queue_free()
	await wait_frames(3)
	var leftovers := 0
	for id in Node.get_orphan_node_ids():
		if id not in before:
			var node := instance_from_id(id)
			if node is Label and node.text == long_title:
				leftovers += 1
				node.free()
	assert_eq(leftovers, 0, "Wrapping a heading must not leave its unparented measuring label alive")
