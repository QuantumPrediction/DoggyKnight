extends TestCase

const Results := preload("res://ui/screens/results.gd")
const Screen := preload("res://ui/screens/results.tscn")

var screen: Results
var sound: bool
var haptics: bool


func before_each() -> void:
	sound = GameState.sound_on
	haptics = GameState.haptics_on
	GameState.sound_on = false
	GameState.haptics_on = false
	screen = Screen.instantiate() as Results
	add_child(screen)


func after_each() -> void:
	screen.queue_free()
	await wait_frames(3)
	GameState.sound_on = sound
	GameState.haptics_on = haptics


func _text(node_name: String) -> String:
	var label := screen.find_child(node_name, true, false) as Label
	return label.text if label != null else ""


func _boss_reward(profile: Dictionary) -> Dictionary:
	profile.boss_misses = EquipmentInventory.RULES.boss_pity - 1
	var rng := RandomNumberGenerator.new()
	rng.seed = 49
	return EquipmentInventory.reward_clear(profile, 6, true, false, rng)


func test_snack_receipt_separates_gross_and_post_spending_balance() -> void:
	var result := {"snacks_earned": 31, "snack_bonus": 17, "snacks": 9, "equipment_reward": {"coins": 40}}
	var untouched := result.duplicate(true)
	screen.setup(result)
	assert_eq(_text("EarnedSnacks"), tr("UI_LEDGER_SNACKS") % 31)
	assert_eq(_text("SnackBreakdown"), tr("UI_LEDGER_BREAKDOWN") % [14, 17])
	assert_eq(_text("SnackBalance"), tr("UI_LEDGER_BALANCE") % 9)
	assert_eq(_text("Coins"), tr("UI_LEDGER_COINS") + " +40")
	assert_eq(_text("Gems"), "")
	assert_eq(_text("RelicStatus"), "")
	screen.setup(result)
	assert_eq(result, untouched)
	assert_eq(screen.find_children("EarnedSnacks", "Label", true, false).size(), 1)
	screen.setup({"snacks_earned": 0})
	assert_eq(_text("EarnedSnacks"), tr("UI_LEDGER_SNACKS") % 0)
	assert_eq(_text("SnackBreakdown"), "")
	assert_eq(_text("Coins"), "")
	screen.setup({})
	assert_false(screen.reward_receipt.visible)


func test_illustrated_boss_drop_and_duplicate_match_inventory() -> void:
	var fresh := EquipmentInventory.defaults()
	var first := _boss_reward(fresh)
	var item := EquipmentInventory.item(first.item)
	assert_false(item.is_empty())
	assert_false(first.duplicate)
	screen.setup({"equipment_reward": first})
	assert_eq(_text("RelicName"), item.name)
	assert_eq(_text("RelicStatus"), tr("UI_LEDGER_NEW_RELIC"))
	assert_eq(_text("Gems"), tr("UI_LEDGER_GEMS") + " +%d" % first.gems)
	var image := screen.reward_receipt.find_child("Relic", true, false).get_child(0) as TextureRect
	var expected := EquipmentScreen.icon(item) as AtlasTexture
	assert_eq((image.texture as AtlasTexture).atlas, expected.atlas)
	assert_eq((image.texture as AtlasTexture).region, expected.region)
	var shards_before := int(fresh.shards)
	var second := _boss_reward(fresh)
	assert_true(second.duplicate)
	assert_eq(second.item, first.item)
	screen.setup({"equipment_reward": second})
	assert_eq(_text("RelicStatus"), tr("UI_LEDGER_DUPLICATE"))
	assert_eq(_text("Shards"), tr("UI_LEDGER_SHARDS") + " +%d" % (int(fresh.shards) - shards_before))
	assert_eq(_text("Gems"), "")
	assert_eq(int(fresh.owned[first.item]), 1)


func test_capped_awards_match_the_wallet_and_receipt() -> void:
	var profile := EquipmentInventory.defaults()
	for entry: Dictionary in EquipmentInventory.RULES.items:
		profile.owned[entry.id] = 1
	profile.coins = EquipmentInventory.LIMIT - 2
	profile.shards = EquipmentInventory.LIMIT
	profile.gems = EquipmentInventory.LIMIT - 1
	var grant := _boss_reward(profile)
	assert_eq(grant.coins, 2)
	assert_eq(grant.shards, 0)
	assert_eq(grant.gems, 1)
	assert_eq(profile.coins, EquipmentInventory.LIMIT)
	assert_eq(profile.shards, EquipmentInventory.LIMIT)
	assert_eq(profile.gems, EquipmentInventory.LIMIT)
	assert_eq(grant, profile.last_reward)
	screen.setup({"equipment_reward": grant})
	assert_eq(_text("Coins"), tr("UI_LEDGER_COINS") + " +2")
	assert_ne(tr("UI_LEDGER_DUPLICATE_FULL"), "UI_LEDGER_DUPLICATE_FULL")
	assert_eq(_text("RelicStatus"), tr("UI_LEDGER_DUPLICATE_FULL"))
	var again := _boss_reward(profile)
	screen.setup({"equipment_reward": again})
	assert_eq(_text("Coins"), tr("UI_LEDGER_FULL"))
	assert_eq(_text("Shards"), "")


func test_actual_destination_names_and_keyboard_reading_preserve_route() -> void:
	for number in range(1, GameState.CHAPTER_COUNT + 1):
		var chapter := load("res://data/levels/chapter_%d.tres" % number) as ChapterData
		for i in chapter.level_count() - 1:
			var current := chapter.get_level(i)
			screen.setup({"level_id": current.id, "chapter": number, "level_index": i, "level_count": chapter.level_count(),
					"next_is_camp": chapter.has_camp_after(i), "victory": true})
			var expected := tr("UI_LEDGER_ENTER_CAMP") if chapter.has_camp_after(i) else tr("UI_LEDGER_GO_ROOM") % tr(chapter.get_level(i + 1).display_name)
			assert_eq(screen.continue_button.text, expected)
	screen.setup({"level_id": &"1-2", "chapter": 1, "level_index": 1, "victory": true,
			"next_is_camp": true, "snacks": 80, "snacks_earned": 31, "snack_bonus": 17,
			"equipment_reward": _boss_reward(EquipmentInventory.defaults()), "stars": 3,
			"tricks": AttackTechniques.IDS, "landed_pairs": {&"arc_gale": 8, &"arc_star": 6, &"gale_star": 4}})
	await wait_frames(12)
	assert_true(screen.continue_button.has_focus())
	var before := screen.continue_button.get_global_rect()
	var key := InputEventAction.new()
	key.action = &"ui_page_down"
	key.pressed = true
	get_viewport().push_input(key, true)
	assert_true(screen._scroll.scroll_vertical > 0)
	assert_eq(screen.continue_button.get_global_rect(), before)
	key = InputEventAction.new()
	key.action = &"ui_page_up"
	key.pressed = true
	get_viewport().push_input(key, true)
	assert_eq(screen._scroll.scroll_vertical, 0)
	assert_true(screen.continue_button.has_focus())


func test_star_report_gives_actual_margins_only_for_missed_thresholds() -> void:
	var level := load("res://data/levels/level_1_1.tres") as LevelData
	var time := level.par_time + 1.21
	screen.setup({"star_goals": StarRating.goals(level, true, time, level.damage_budget + 4),
			"time_sec": time, "damage_taken": level.damage_budget + 4})
	var misses := screen.goals_box.find_children("MissedBy", "Label", true, false)
	assert_eq(misses.size(), 2)
	assert_eq(misses[0].text, tr("UI_LEDGER_TIME_OVER") % 1.3)
	assert_eq(misses[1].text, tr("UI_LEDGER_DAMAGE_OVER") % 4)
	assert_eq(screen.goals_box.get_child(2).get_child(1).text, tr("UI_LEDGER_DAMAGE_LIMIT") % [level.damage_budget + 4, level.damage_budget])
	time = level.par_time + 1.2
	screen.setup({"star_goals": StarRating.goals(level, true, time, 0), "time_sec": time, "damage_taken": 0})
	assert_eq(screen.goals_box.find_child("MissedBy", true, false).text, tr("UI_LEDGER_TIME_OVER") % 1.2)
	screen.setup({"star_goals": StarRating.goals(level, true, 40.0, 0), "time_sec": 40.0, "damage_taken": 0})
	assert_true(screen.goals_box.find_children("MissedBy", "Label", true, false).is_empty())

func test_shield_story_only_recounts_the_opportunities_and_attacks_in_this_room() -> void:
	screen.setup({"guard_chances": 2, "guard_followups": 1})
	assert_eq(screen.guard_recap.text, tr("UI_GUARD_RECAP_USED") % [2, 1])
	screen.setup({"guard_chances": 1, "guard_followups": 0})
	assert_eq(screen.guard_recap.text, tr("UI_GUARD_RECAP_GIVEN") % 1)
	screen.setup({})
	assert_false(screen.guard_recap.visible)
