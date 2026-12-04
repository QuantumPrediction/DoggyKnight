extends TestCase

const CAMP := preload("res://game/camp/camp.tscn")

var camp: Camp
var previous_chapter: int
var previous_level: int

func before_each() -> void:
	previous_chapter = GameState.chapter
	previous_level = GameState.level_index

func after_each() -> void:
	if is_instance_valid(camp):
		camp.free()
	GameState.chapter = previous_chapter
	GameState.level_index = previous_level
	await wait_frames(1)

func enter(chapter: int, level: int) -> void:
	GameState.chapter = chapter
	GameState.level_index = level
	camp = CAMP.instantiate() as Camp
	camp.story_override = DialogueScript.new()
	add_child(camp)
	camp.finish_intro()
	await wait_frames(2)

func pad(index: JoyButton) -> void:
	for down: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = index
		event.pressed = down
		get_viewport().push_input(event, true)

func key(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		get_viewport().push_input(event, true)

func test_lone_host_waits_for_greeting_and_keeps_the_same_line_through_cooldown() -> void:
	await enter(1, 1)
	var lines: Array[String] = []
	camp.merlin_spoke.connect(func(line: String): lines.append(line))
	camp.open_companion()
	var book := camp.find_child("CampCompany", true, false) as CampCompany
	assert_eq(book.selected, &"merlin")
	var action := book.find_child("Visit", true, false) as Button
	assert_true(action.has_focus())
	assert_true(lines.is_empty())
	key(KEY_ENTER)
	key(KEY_ENTER)
	assert_eq(lines.size(), 1)
	var words := book.find_child("Words", true, false) as Label
	if not lines.is_empty():
		assert_eq(words.text, tr(lines[0]))
	camp.leave_camp()
	camp.open_minigame()
	camp.open_training()
	assert_false(camp.has_left)
	assert_null(camp.get_minigame())
	assert_eq(camp.find_children("CampCompany", "", true, false).size(), 1)
	key(KEY_ESCAPE)
	assert_true(camp.is_menu_visible())
	assert_true((camp.find_child("CompanionButton", true, false) as Button).has_focus())

func test_pad_opens_and_navigates_the_actual_cast_and_back_returns_to_visited_seat() -> void:
	await enter(4, 1)
	var opener := camp.find_child("CompanionButton", true, false) as Button
	opener.grab_focus()
	pad(JOY_BUTTON_A)
	await wait_frames(2)
	var book := camp.find_child("CampCompany", true, false) as CampCompany
	assert_not_null(book)
	if book == null:
		return
	assert_true((book.find_child("merlin", true, false) as Button).has_focus())
	pad(JOY_BUTTON_DPAD_RIGHT)
	pad(JOY_BUTTON_DPAD_RIGHT)
	assert_true((book.find_child("tristan", true, false) as Button).has_focus())
	pad(JOY_BUTTON_A)
	assert_eq(book.selected, &"tristan")
	assert_eq(camp.friend_taps, 1, "one selection plays one actual greeting")
	assert_true(camp.get_friend(&"tristan").is_poking())
	var line := (book.find_child("Words", true, false) as Label).text
	pad(JOY_BUTTON_B)
	pad(JOY_BUTTON_A)
	assert_eq((book.find_child("Words", true, false) as Label).text, line, "reopening during the original cooldown retains the line")
	assert_eq(camp.friend_taps, 1, "reopening does not retrigger the actor")
	pad(JOY_BUTTON_B)
	assert_eq(book.selected, &"")
	assert_true((book.find_child("tristan", true, false) as Button).has_focus())
	pad(JOY_BUTTON_B)
	assert_true(camp.is_menu_visible())
	assert_true(opener.has_focus())
	assert_false(camp.has_left)

func test_silent_morgana_only_has_a_seat_when_the_actor_is_present() -> void:
	await enter(5, 3)
	assert_false(camp.company_members().has(&"morgana"))
	camp.free()
	await enter(6, 3)
	var reactions: Array = []
	camp.friend_spoke.connect(func(id: StringName, line: String): reactions.append([id, line]))
	camp.open_companion()
	var book := camp.find_child("CampCompany", true, false) as CampCompany
	assert_eq(book.members.size(), 7)
	(book.find_child("morgana", true, false) as Button).pressed.emit()
	assert_eq(reactions, [[&"morgana", ""]])
	assert_true(camp.get_friend(&"morgana").is_poking())
	var words := book.find_child("Words", true, false) as Label
	assert_eq(words.text, tr("UI_CAMP_MORGANA_GESTURE"))
	EventBus.back_requested.emit()
	assert_eq(book.selected, &"")
	EventBus.back_requested.emit()
	assert_true(camp.is_menu_visible())
