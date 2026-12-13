extends "res://tests/line_b/flow_test_base.gd"

func test_short_opening_keeps_every_original_line_once() -> void:
	var book := preload("res://data/story/prologue.tres")
	var before := preload("res://data/story/l1_before.tres")
	var after := preload("res://data/story/l1_after.tres")
	assert_eq(book.lines.size() + before.lines.size(), 4)
	var keys := []
	for line in book.lines + before.lines + after.lines:
		keys.append(line.text_key)
	for prefix: String in ["STORY_PROLOGUE_", "STORY_L1_BEFORE_", "STORY_L1_AFTER_"]:
		for i in range(1, 6 if prefix == "STORY_L1_AFTER_" else 7):
			assert_eq(keys.count(prefix + "%02d" % i), 1)

func test_previous_prologue_is_not_required_again() -> void:
	make_flow(false, 1234, true)
	await wait_frames(1)
	GameState.story_seen[&"prologue"] = true
	flow.get_screen().emit_signal(&"new_game_pressed")
	assert_true(await wait_for_story())
	assert_eq(flow.get_story_id(), &"l1_before")
	skip_dialogue()
	assert_true(await wait_until(in_level))
	assert_true(GameState.story_seen[&"prologue"])
