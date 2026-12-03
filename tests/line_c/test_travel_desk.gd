extends TestCase

const PAUSE := preload("res://ui/pause/pause.tscn")
const TITLE := preload("res://ui/screens/title.tscn")
const CREDITS := preload("res://ui/screens/credits.tscn")
const HUD := preload("res://ui/hud/hud.tscn")

var saved: Dictionary = {}
var nodes: Array[Node] = []

func before_each() -> void:
	for key: StringName in [&"mode", &"hero_class", &"chapter", &"chapters_cleared", &"chapter_cleared",
			&"difficulty", &"endless_best", &"best_stars", &"sound_on", &"music_on", &"haptics_on", &"level_index"]:
		saved[key] = GameState.get(key)

func after_each() -> void:
	for node in nodes:
		if is_instance_valid(node):
			node.free()
	nodes.clear()
	for key in saved:
		GameState.set(key, saved[key])

func _open(scene: PackedScene) -> Variant:
	var ui := scene.instantiate()
	nodes.append(ui)
	add_child(ui)
	return ui

func test_switches_bind_distinct_atlas_cells_and_accessible_state_to_each_setting() -> void:
	var pause = _open(PAUSE)
	EventBus.game_paused.emit(true)
	var buttons: Array[Button] = [pause.sound_button, pause.music_button, pause.haptics_button]
	for i in buttons.size():
		GameState.set([&"sound_on", &"music_on", &"haptics_on"][i], true)
		pause._refresh_sound()
		var button := buttons[i]
		var on := button.icon as AtlasTexture
		assert_eq(on.region, Rect2(96 * i, 0, 96, 96))
		assert_true(button.button_pressed)
		button.pressed.emit()
		var off := button.icon as AtlasTexture
		assert_eq(off.atlas, on.atlas)
		assert_eq(off.region, Rect2(96 * i, 96, 96, 96))
		assert_false(button.button_pressed)
		assert_eq(button.accessibility_name, button.text)

func test_hidden_guard_does_not_advertise_an_unavailable_action() -> void:
	var pause = _open(PAUSE)
	for state: StringName in [&"unavailable", &"ready"]:
		EventBus.companion_guard_state.emit(state, 0.0, 0.0)
		assert_eq(pause._guard_help.visible, state == &"ready")
	GameState.mode = &"endless"
	EventBus.companion_guard_state.emit(&"ready", 0.0, 0.0)
	assert_true(pause._guard_help.visible)
	assert_false(pause.lesson_button.visible)

func test_silent_guide_switches_all_three_poses_and_returns_to_its_launcher() -> void:
	GameState.sound_on = false
	var pause = _open(PAUSE)
	EventBus.game_paused.emit(true)
	pause._guide_button.pressed.emit()
	var guide = pause._guide
	var club: Array = []
	for plate in guide._plates:
		club.append(plate.texture)
	guide.get_node("bow_lock").pressed.emit()
	for i in guide._plates.size():
		assert_ne(guide._plates[i].texture, club[i])
	assert_false(guide._preview.playing)
	assert_true(pause.back_from_guide())
	assert_true(pause.visible)
	assert_false(pause.back_from_guide())
	if UiKit.uses_keyboard_hints():
		assert_eq(get_viewport().gui_get_focus_owner(), pause._guide_button)

func test_opening_pause_uses_the_settled_hit_rects_before_first_input() -> void:
	GameState.mode = &"story"
	GameState.chapter = 1
	GameState.level_index = 1
	var pause = _open(PAUSE)
	EventBus.game_paused.emit(true)
	var buttons: Array[Button] = [pause.resume_button, pause.sound_button, pause.music_button, pause.title_button]
	var initial: Array[Rect2] = []
	for button in buttons:
		initial.append(button.get_global_rect())
	await wait_frames(3)
	for i in buttons.size():
		assert_eq(buttons[i].get_global_rect(), initial[i])
	var place := pause.find_child("PauseLocation", true, false) as Label
	assert_eq(place.text.count("1-2"), 1)

func test_cancelling_difficulty_leaves_original_hero_chapter_and_workshop_role() -> void:
	GameState.chapter_cleared = true
	GameState.chapters_cleared = 2
	GameState.chapter = 1
	GameState.hero_class = &"mage"
	GameState.best_stars = {"2-1": 3, "2-1:hard": 1}
	var title = _open(TITLE)
	title.select_chapter(2)
	title._open_class_select(false)
	title._confirm_class(&"archer")
	assert_true(title.is_difficulty_open())
	assert_true(title._departure.caption.text.contains(tr("UI_CLASS_ARCHER")))
	assert_true(title._stars_normal.text.contains("3 / 18"))
	assert_true(title._stars_hard.text.contains("1 / 18"))
	assert_eq(get_viewport().gui_get_focus_owner(), title.normal_button)
	assert_false(title._gallery_button.is_visible_in_tree())
	assert_eq(GameState.hero_class, &"mage")
	assert_eq(GameState.chapter, 1)
	assert_true(title.close_difficulty())
	assert_eq(get_viewport().gui_get_focus_owner(), title.new_game_button)
	assert_eq(GameState.hero_class, &"mage")
	title._open_class_select(false)
	title._confirm_class(&"archer")
	var depart := watch_signal(title.new_game_pressed)
	title.hard_button.pressed.emit()
	assert_eq(depart.count, 1)
	assert_eq(GameState.hero_class, &"archer")
	assert_eq(GameState.chapter, 2)
	assert_eq(GameState.difficulty, &"hard")

func test_credits_can_hold_read_license_then_return_to_the_painted_team_page() -> void:
	var credits = _open(CREDITS)
	await wait_frames(3)
	var contact := InputEventScreenTouch.new()
	contact.index = 1
	contact.pressed = true
	credits._input(contact)
	credits._auto_scroll(5.0)
	credits._auto_scroll(1.0)
	assert_eq(credits.scroll.scroll_vertical, 0)
	contact.pressed = false
	credits._input(contact)
	credits._index_button.pressed.emit()
	assert_true(credits._in_licenses())
	credits._roll_button.pressed.emit()
	var position: int = credits.scroll.scroll_vertical
	credits._auto_scroll(4.0)
	assert_eq(credits.scroll.scroll_vertical, position)
	credits._index_button.pressed.emit()
	assert_eq(credits.scroll.scroll_vertical, 0)
	assert_not_null(credits.find_child("HomecomingArt", true, false))

func test_trial_first_record_is_awarded_once_on_clear_and_does_not_write_the_profile() -> void:
	GameState.mode = &"endless"
	GameState.endless_best = 0
	var hud = _open(HUD)
	EventBus.level_started.emit(&"endless")
	EventBus.wave_started.emit(1, 0)
	assert_eq(hud.best_label.text, "0")
	EventBus.wave_cleared.emit(1)
	EventBus.wave_cleared.emit(1)
	EventBus.wave_started.emit(2, 0)
	assert_eq(hud.wave_label.text, "2")
	assert_eq(hud.best_label.text, "1")
	assert_eq(hud.banner_texts().count(tr("UI_TRIAL_FIRST_CLEAR") % 1), 1)
	assert_eq(GameState.endless_best, 0)
