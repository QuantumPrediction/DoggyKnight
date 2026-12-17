extends "res://tests/line_b/flow_test_base.gd"

func test_short_opening_plays_four_lines_before_the_first_fight() -> void:
	# 2026-12-17 故事重編:第一章照實際演出次序寫(開場繪本 2 句 → 1-1 前 2 句 → 打完再講傳說),不再重排舊稿。
	var book := preload("res://data/story/prologue.tres")
	var before := preload("res://data/story/l1_before.tres")
	var after := preload("res://data/story/l1_after.tres")
	assert_eq(book.lines.size() + before.lines.size(), 4)
	assert_true(after.lines.size() >= 10, "傳說留到第一場戰鬥之後才講")
	var keys := []
	for line in book.lines + before.lines + after.lines:
		keys.append(line.text_key)
	for key: String in keys:
		assert_eq(keys.count(key), 1, key)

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
