extends TestCase

const CAMP := preload("res://game/camp/camp.tscn")
var camp: Camp
var previous: Dictionary

func before_each() -> void:
	previous = {"chapter":GameState.chapter, "level_index":GameState.level_index, "snacks":GameState.snacks,
			"vigor":GameState.vigor, "satisfaction":GameState.satisfaction, "meta_upgrades":GameState.meta_upgrades,
			"equipment":GameState.equipment, "hero_class":GameState.hero_class}
	GameState.meta_upgrades = {}
	GameState.equipment = EquipmentInventory.defaults()
	GameState.hero_class = &"knight"

func after_each() -> void:
	if is_instance_valid(camp):
		camp.free()
	for key: String in previous:
		GameState.set(key, previous[key])
	await wait_frames(1)

func enter(chapter: int, index: int, data: ChapterData = null) -> void:
	GameState.chapter = chapter
	GameState.level_index = index
	camp = CAMP.instantiate()
	camp.route_chapter = data
	camp.story_override = DialogueScript.new()
	add_child(camp)
	await wait_frames(2)

func note(id: String) -> String:
	return (camp.find_child(id, true, false).get_node("Detail") as Label).text

func test_itinerary_uses_the_next_level_of_the_active_chapter() -> void:
	var custom := ChapterData.new()
	custom.display_name = "CHAPTER_1"
	var next := LevelData.new()
	next.display_name = "LEVEL_6_3"
	custom.levels.assign([LevelData.new(), next])
	custom.camp_after = [0]
	await enter(1, 0, custom)
	assert_eq(note("ContinueButton"), tr("LEVEL_6_3"))
	assert_eq((camp.find_child("CampStop", true, false) as Label).text, tr("CAMP_STOP_COUNT") % [1, 1])
	assert_eq(note("CompanionButton"), tr("CAMP_GUEST_COUNT") % camp.company_members().size())

func test_training_price_is_witnessed_by_the_actual_shop() -> void:
	GameState.snacks = 7
	await enter(1, 1)
	assert_eq(note("TrainingButton"), tr("CAMP_TRAIN_SHORT") % 1)
	GameState.snacks = 10
	EventBus.snacks_changed.emit(10)
	camp.open_training()
	var affordable := 0
	for entry: Dictionary in camp.get_training().entries:
		if camp.get_training().can_buy(entry.id):
			affordable += 1
	camp.get_training().close()
	assert_eq(note("TrainingButton"), tr("CAMP_TRAIN_AVAILABLE") % affordable)
	assert_eq((camp.find_child("SnackBalance", true, false) as Label).text, "10")
	GameState.meta_upgrades = {"strength":5, "vitality":5, "loyalty":5, "agility":5, "luck":5}
	EventBus.snacks_changed.emit(10)
	assert_eq(note("TrainingButton"), tr("CAMP_TRAIN_FULL"))

func test_gauges_and_returning_loadout_use_current_state() -> void:
	GameState.satisfaction = 28
	GameState.vigor = 34
	await enter(4, 1)
	assert_eq((camp.find_child("VigorValue", true, false) as Label).text, "34/%d" % GameState.player_stats.max_vigor)
	assert_true(camp.pet_goldie())
	assert_eq((camp.find_child("SatisfactionValue", true, false) as Label).text, "%d/100" % GameState.satisfaction)
	GameState.equipment.owned["training_sword"] = 1
	GameState.equipment.loadouts = {"knight":{"weapon":"training_sword"}}
	camp.set_armory_open(true)
	camp.set_armory_open(false)
	assert_eq(note("EquipmentButton"), tr("CAMP_LOADOUT_COUNT") % [1, EquipmentInventory.SLOTS.size()])
	assert_true((camp.find_child("EquipmentButton", true, false) as Button).has_focus())

func test_last_pet_displays_only_the_point_banked() -> void:
	GameState.satisfaction = MinigameGrading.SATISFACTION_MAX - 1
	await enter(1, 1)
	assert_true(camp.pet_goldie())
	camp.call("_update_effects", 0.61)
	assert_eq(camp.get("_floaters").back().text, "+1")
	assert_eq(GameState.satisfaction, MinigameGrading.SATISFACTION_MAX)

func test_finished_activity_stays_labelled_focused_and_stationary() -> void:
	await enter(1, 1)
	var launcher := camp.find_child("MinigameButton", true, false) as Button
	var target := launcher.get_global_rect()
	assert_eq(note("MinigameButton"), tr("CAMP_ACTIVITY_LEFT") % 1)
	camp.finish_intro()
	launcher.button_down.emit()
	await wait_frames(4)
	assert_eq(launcher.get_global_rect(), target)
	launcher.button_up.emit()
	camp.open_minigame()
	var activity := camp.get_minigame()
	activity.set_process(false)
	activity.step(activity.config.countdown_sec + 0.01)
	activity.step(activity.config.duration_sec + 0.01)
	activity.step(activity.config.results_delay_sec + activity.config.results_min_sec + 0.1)
	activity.close()
	assert_eq(note("MinigameButton"), tr("CAMP_ACTIVITY_FINISHED"))
	assert_true(launcher.has_focus())
	assert_eq(launcher.get_global_rect(), target)
	camp.open_minigame()
	assert_null(camp.get_minigame())
	camp.config = camp.config.duplicate() as CampConfig
	camp.config.minigame_plays_per_visit = 0
	EventBus.snacks_changed.emit(GameState.snacks)
	assert_eq(note("MinigameButton"), tr("CAMP_ACTIVITY_UNLIMITED"))
