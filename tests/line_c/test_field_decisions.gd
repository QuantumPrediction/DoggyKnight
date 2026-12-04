extends TestCase

const TRICK := preload("res://ui/trick_choice/trick_choice.tscn")
const EVENT := preload("res://ui/event_choice/event_choice.tscn")
const NOTES := preload("res://ui/event_choice/roadside_preview.gd")
const FIRST_CHAPTER := preload("res://data/routes/first_chapter_events.tres")
const DIFFICULTY := preload("res://game/progression/difficulty.tres")

var prior_stats: StatBlock
var prior_vigor: int
var prior_snacks: int
var prior_chapter: int
var prior_mode: StringName
var prior_hero: StringName
var prior_tricks: Array[StringName]
var screen: Control

func before_each() -> void:
	prior_stats = GameState.player_stats
	prior_vigor = GameState.vigor
	prior_snacks = GameState.snacks
	prior_chapter = GameState.chapter
	prior_mode = GameState.mode
	prior_hero = GameState.hero_class
	prior_tricks = GameState.active_tricks.duplicate()
	GameState.hero_class = &"knight"
	GameState.mode = &"story"
	GameState.chapter = 1
	GameState.player_stats = GameState.base_stats().duplicate()
	GameState.active_tricks.clear()

func after_each() -> void:
	if is_instance_valid(screen):
		screen.free()
	GameState.player_stats = prior_stats
	GameState.vigor = prior_vigor
	GameState.snacks = prior_snacks
	GameState.chapter = prior_chapter
	GameState.mode = prior_mode
	GameState.hero_class = prior_hero
	GameState.active_tricks.assign(prior_tricks)
	await wait_frames(1)

func test_rank_two_shows_the_actual_spin_bark_and_roll_and_next_rank() -> void:
	screen = TRICK.instantiate()
	add_child(screen)
	GameState.active_tricks.assign([&"spin", &"bark", &"roll"])
	screen.show_options([TrickDeck.load_trick(&"spin"), TrickDeck.load_trick(&"bark"), TrickDeck.load_trick(&"roll")])
	var expected := [
		tr("UI_FIELD_SPIN_SWEEP") % "34→40" + "\n" + tr("UI_FIELD_RECHARGE") % "6→4.8",
		tr("UI_FIELD_BARK_STUN") % "1.5→2" + "\n" + tr("UI_FIELD_RECHARGE") % "8→6.8",
		tr("UI_FIELD_ROLL_SAFE") % "0.3→0.35" + "\n" + tr("UI_FIELD_RECHARGE") % "3→2.4",
	]
	for i in expected.size():
		var card: Button = screen.cards[i]
		assert_eq(card.get_node(^"Description").text, expected[i])
		assert_eq(card.get_node(^"Rank").text, "1→2/3")
		assert_eq(card.accessibility_name, card.get_node(^"Name").text)
		assert_true(card.accessibility_description.contains(expected[i]))

func test_evolution_clue_respects_boon_limit_partner_and_weapon() -> void:
	screen = TRICK.instantiate()
	add_child(screen)
	var progression := RunProgression.new()
	progression.setup(DIFFICULTY, 191)
	progression.bonus_trick_levels = 2
	screen.progression = progression
	GameState.active_tricks.assign([&"spin", &"spin", &"wag"])
	screen.show_options([TrickDeck.load_trick(&"spin"), TrickDeck.load_trick(&"tornado_tail")])
	var spin: Button = screen.cards[0]
	assert_eq(spin.get_node(^"Rank").text, "2→3/3")
	assert_eq(spin.get_node(^"Recipe").text, tr("UI_FIELD_RECIPE_READY") % tr("TRICK_TORNADO_TAIL_NAME"))
	assert_eq(screen.cards[1].get_node(^"Recipe").text, tr("UI_FIELD_RECIPE_FUSE"))
	GameState.active_tricks.clear()
	GameState.hero_class = &"archer"
	progression.reset_run()
	screen.show_options([TrickDeck.load_trick(&"zoomies"), TrickDeck.load_trick(&"spin")])
	assert_false(screen.cards[0].has_node(^"Recipe"), "archers cannot draw pounce")
	assert_eq(screen.cards[1].get_node(^"Recipe").text, tr("UI_FIELD_RECIPE_HINT") % tr("TRICK_WAG_NAME"))
	screen.progression = null
	progression.free()

func test_vigor_predictions_match_actual_event_application_including_full_and_one() -> void:
	var progression := RunProgression.new()
	progression.setup(DIFFICULTY, 191)
	var rewards := RunRewards.new()
	var events := LevelEvents.new()
	events.setup(progression, rewards)
	var cases := [
		[FIRST_CHAPTER.get_event(&"chapter1_supply"), 0, 63, 100],
		[FIRST_CHAPTER.get_event(&"chapter1_supply"), 1, 63, 44],
		[FIRST_CHAPTER.get_event(&"chapter1_supply"), 1, 1, 1],
		[LevelEventTable.load_default().get_event(&"sword_glow"), 0, 100, 100],
		[LevelEventTable.load_default().get_event(&"sword_glow"), 1, 96, 80],
		[LevelEventTable.load_default().get_event(&"moon_pool"), 0, 52, 100],
	]
	for example: Array in cases:
		var event: LevelEvent = example[0]
		var option := event.get_option(example[1])
		GameState.player_stats = GameState.base_stats().duplicate()
		GameState.vigor = example[2]
		var preview := NOTES.vigor_after(NOTES.source_option(event, example[1], option.to_offer()))
		assert_eq(GameState.vigor, example[2])
		events.apply(option)
		assert_eq(GameState.vigor, example[3])
		var key := "UI_FIELD_VIGOR_FULL" if example[2] == 100 and option.effects.has("heal_ratio") else "UI_FIELD_VIGOR_AFTER"
		assert_eq(preview, tr(key) % [GameState.vigor, GameState.player_stats.max_vigor])
	var known: LevelEvent = FIRST_CHAPTER.get_event(&"chapter1_supply")
	var changed := known.options[1].to_offer()
	changed.title = "ANOTHER_OPTION"
	assert_eq(NOTES.vigor_after(NOTES.source_option(known, 1, changed)), "")
	events.free()
	rewards.free()
	progression.free()

func test_route_names_actual_granted_maxed_or_consumed_starters() -> void:
	var deck := TrickDeck.new(DIFFICULTY.trick_pool)
	var event := BuildRoutes.event_for(&"knight")
	var option := event.options[0]
	GameState.active_tricks.assign([&"bark"])
	assert_eq(NOTES.route_starter(option, deck), tr("TRICK_BARK_NAME") + "　1→2")
	GameState.active_tricks.assign([&"bark", &"bark", &"bark"])
	assert_eq(NOTES.route_starter(option, deck), tr("TRICK_BARK_NAME") + " · " + tr("TRAINING_MAX"))
	GameState.active_tricks.assign([&"lion_roar"])
	assert_true(NOTES.route_starter(option, deck).contains(tr("TRICK_LION_ROAR_NAME")))

func test_third_chapter_lady_has_her_own_portraits_and_only_in_story() -> void:
	screen = EVENT.instantiate()
	add_child(screen)
	GameState.chapter = 3
	var event := LevelEventTable.load_default().get_event(&"moon_pool")
	for mode: StringName in [&"story", &"endless"]:
		GameState.mode = mode
		screen.set_event_source(event, null)
		screen.show_event(event.id, event.offer_options())
		var card: Button = screen.cards[0]
		var face := card.get_node(^"Portrait").get_child(0) as TextureRect
		var stamp := card.get_node(^"Icon") as TextureRect
		var path_part := "/lady_lake/" if mode == &"story" else "/merlin/"
		assert_true(face.texture.resource_path.contains(path_part))
		assert_true(stamp.texture.resource_path.contains(path_part))
		assert_eq(card.accessibility_name, tr(event.options[0].title))
		assert_true(card.accessibility_description.contains(card.get_node(^"Projection").text))

func test_pointer_pressed_before_guard_cannot_commit_by_releasing_afterward() -> void:
	screen = EVENT.instantiate()
	add_child(screen)
	var event := FIRST_CHAPTER.get_event(&"chapter1_supply")
	screen.show_event(event.id, event.offer_options())
	var watch := watch_signal(EventBus.event_chosen)
	var button: Button = screen.cards[1]
	var point := button.get_global_rect().get_center()
	var initial := button.get_global_rect()
	_pointer(point, true)
	await wait_frames(5)
	assert_eq(button.get_global_rect(), initial)
	screen.set("_accept_at", 0)
	_pointer(point, false)
	assert_eq(watch.count, 0)
	_pointer(point, true)
	_pointer(point, false)
	assert_eq(watch.calls, [[event.id, 1]])

func _pointer(at: Vector2, pressed: bool) -> void:
	var move := InputEventMouseMotion.new()
	move.position = at
	get_viewport().push_input(move, true)
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	event.pressed = pressed
	event.position = at
	event.global_position = at
	get_viewport().push_input(event, true)
