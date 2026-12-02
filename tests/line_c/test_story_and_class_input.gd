extends TestCase

const DIALOGUE := preload("res://ui/dialogue/dialogue_box.tscn")
const PROLOGUE := preload("res://data/story/prologue.tres")

func _key(code: Key, down: bool, shift := false, echo := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.shift_pressed = shift
	event.echo = echo
	event.pressed = down
	get_viewport().push_input(event, true)

func _tap(code: Key, backwards := false) -> void:
	_key(code, true, backwards)
	_key(code, false, backwards)

func test_class_picker_keeps_both_tab_directions_inside_with_or_without_reinforcements() -> void:
	var behind := Button.new()
	add_child(behind)
	var background := watch_signal(behind.pressed)
	for reinforced: bool in [false, true]:
		var sheet := HeroClassSelect.new()
		sheet.offer_reinforcements = reinforced
		add_child(sheet)
		for backwards: bool in [false, true]:
			for i in 12:
				_tap(KEY_TAB, backwards)
				var focus := get_viewport().gui_get_focus_owner()
				assert_true(focus != null and sheet.is_ancestor_of(focus))
		sheet.choices[1].grab_focus()
		_tap(KEY_ENTER)
		assert_eq(sheet.selected, &"mage")
		assert_eq(background.count, 0)
		sheet.free()
	behind.free()

func test_reading_honours_typing_guard_holds_orphan_releases_and_pause() -> void:
	var seen := GameState.story_seen.duplicate(true)
	var behind := Button.new()
	add_child(behind)
	behind.grab_focus()
	var activated := watch_signal(behind.pressed)
	var dialogue := DIALOGUE.instantiate()
	add_child(dialogue)
	dialogue.play(PROLOGUE)
	_key(KEY_ENTER, true)
	dialogue.set("_since_line", 0.3)
	_key(KEY_ENTER, true, false, true)
	_key(KEY_ENTER, false)
	assert_true(dialogue.is_typing(), "按下早於入場防誤觸時間，需要另按一次")
	_tap(KEY_ENTER)
	assert_false(dialogue.is_typing(), "逐字中先顯示本句")
	assert_eq(dialogue.get("_index"), 0)
	_key(KEY_ENTER, false)
	assert_eq(dialogue.get("_index"), 0)
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, true, false, true)
	assert_eq(dialogue.get("_index"), 0)
	_key(KEY_ENTER, false)
	assert_eq(dialogue.get("_index"), 1)
	dialogue.set("_since_line", 0.3)
	_key(KEY_SPACE, true)
	EventBus.game_paused.emit(true)
	EventBus.game_paused.emit(false)
	_key(KEY_SPACE, false)
	assert_true(dialogue.is_typing(), "暫停前的按住不能在恢復時計入")
	assert_eq(activated.count, 0)
	dialogue.free()
	behind.free()
	GameState.story_seen = seen

func test_skip_has_its_own_focus_and_final_release_does_not_trigger_the_next_screen() -> void:
	var seen := GameState.story_seen.duplicate(true)
	var next := Button.new()
	add_child(next)
	var activations := watch_signal(next.pressed)
	var dialogue := DIALOGUE.instantiate()
	add_child(dialogue)
	dialogue.finished.connect(func() -> void: next.grab_focus())
	dialogue.play(PROLOGUE)
	_tap(KEY_TAB)
	assert_true((dialogue.get("_skip") as Button).has_focus())
	_tap(KEY_TAB, true)
	assert_false((dialogue.get("_skip") as Button).has_focus())
	_tap(KEY_TAB)
	_key(KEY_ENTER, true)
	assert_true(dialogue.is_active())
	_key(KEY_ENTER, false)
	assert_false(dialogue.is_active())
	assert_true(next.has_focus())
	assert_eq(activations.count, 0)
	_tap(KEY_ENTER)
	assert_eq(activations.count, 1, "下一個畫面只接收新一次按鍵")
	dialogue.free()
	next.free()
	GameState.story_seen = seen

func test_unskippable_pages_keep_confirm_available_after_tab() -> void:
	var story := PROLOGUE.duplicate() as DialogueScript
	story.skippable = false
	var dialogue := DIALOGUE.instantiate()
	add_child(dialogue)
	dialogue.play(story)
	_tap(KEY_TAB)
	assert_false((dialogue.get("_skip") as Button).is_visible_in_tree())
	dialogue.set("_since_line", 0.3)
	_tap(KEY_ENTER)
	assert_false(dialogue.is_typing())
	assert_true(dialogue.is_active())
	dialogue.free()
