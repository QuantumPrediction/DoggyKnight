extends TestCase
const PATH := "user://mobile-unlock-test.json"
func after_each() -> void:
	SaveStore.new(PATH).delete()

## 全部故事關卡的代號(第一部每章六關,第二部每章四關;見 ChapterLooks)。
func _all_stages() -> Array[String]:
	var out: Array[String] = []
	for chapter in range(1, GameState.CHAPTER_COUNT + 1):
		for room in range(1, ChapterLooks.rooms(chapter) + 1):
			out.append("%d-%d" % [chapter, room])
	return out

func test_coin_transaction_commits_once_and_roundtrips() -> void:
	var save := SaveStore.sanitize({})
	save.equipment.coins = 600
	save.equipment.shards = 19
	var service := SaveService.new(SaveStore.new(PATH))
	var unlock := func(candidate: Dictionary) -> Dictionary: return HeroUnlocks.purchase(candidate.profile, candidate.equipment, &"moon_sage", "coins")
	var result := service.commit(save, unlock)
	assert_true(result.ok)
	assert_eq(result.saved.equipment.coins, 300)
	assert_eq(save.equipment.coins, 600, "candidate does not mutate caller")
	assert_eq(result.saved.equipment.shards, 19)
	assert_false(service.commit(result.saved, unlock).ok)
	assert_eq(service.store.read().equipment.coins, 300)
	assert_true(EntitlementResolver.owns(service.store.read().profile, &"moon_sage"))

func test_failed_write_retains_wallet_and_no_unlock() -> void:
	var save := SaveStore.sanitize({})
	save.profile.hero_shards = 45
	var store := SaveStore.new(PATH)
	assert_true(store.write_data(save))
	store.simulate_crash_during_write = true
	var service := SaveService.new(store)
	var result := service.commit(save, func(candidate: Dictionary) -> Dictionary: return HeroUnlocks.purchase(candidate.profile, candidate.equipment, &"forest_ranger", "hero_shards"))
	assert_false(result.ok)
	assert_eq(result.reason, "save_failed")
	assert_eq(save.profile.hero_shards, 45)
	store.simulate_crash_during_write = false
	assert_eq(store.read().profile.hero_shards, 45)
	assert_false(EntitlementResolver.owns(store.read().profile, &"forest_ranger"))

func test_insufficient_wrong_currency_and_premium_do_not_spend() -> void:
	var p := ProfileState.defaults()
	var wallet := EquipmentInventory.defaults()
	for id in [&"moon_sage", &"shield_warden", &"dawn_knight", &"unknown"]:
		assert_false(HeroUnlocks.purchase(p, wallet, id, "coins").ok)
	assert_false(HeroUnlocks.purchase(p, wallet, &"moon_sage", "shards").ok)
	assert_eq(wallet.coins, 250)
	assert_eq(p.ownership.earned, [])

func test_six_loadouts_share_collection_but_not_selected_weapon() -> void:
	var raw := EquipmentInventory.defaults()
	raw.owned = {"training_sword": 5, "apprentice_staff": 3}
	raw.loadouts = {"knight": {"weapon": "training_sword"}, "shield_warden": {"weapon": "training_sword"}, "storm_weaver": {"weapon": "apprentice_staff"}}
	var clean := EquipmentInventory.sanitize(raw)
	assert_eq(clean.loadouts.shield_warden.weapon, "training_sword")
	assert_eq(clean.loadouts.storm_weaver.weapon, "apprentice_staff")
	EquipmentInventory.transact(clean, "unequip", "training_sword", "shield_warden", "weapon")
	assert_eq(clean.loadouts.knight.weapon, "training_sword")
	assert_true(clean.loadouts.shield_warden.is_empty())

func test_shard_route_uses_available_story_clears_and_current_balance() -> void:
	var profile := ProfileState.defaults()
	var cost := Characters.get_data(&"forest_ranger").shards
	assert_eq(JourneyProgression.shard_clear_hint(profile, cost), tr("UI_CHAR_SHARD_GAP") % [45, 5])
	profile.hero_shards = 34
	for stage in _all_stages():
		profile.journey.seen_stages.append(stage)
	assert_eq(JourneyProgression.shard_clear_hint(profile, cost), tr("UI_CHAR_REPEAT_GAP") % [11, 6])
	profile.hero_shards = cost
	assert_eq(JourneyProgression.shard_clear_hint(profile, cost), tr("UI_CHAR_SHARD_READY"))

func test_mixed_route_on_a_returning_save_and_target_after_purchase() -> void:
	var profile := ProfileState.defaults()
	var wallet := EquipmentInventory.defaults()
	profile.journey.target_character = "forest_ranger"
	profile.hero_shards = 34
	for stage in _all_stages():
		if stage != "6-6":
			profile.journey.seen_stages.append(stage)
	assert_eq(JourneyProgression.recruitment_target(profile), &"forest_ranger")
	assert_eq(JourneyProgression.shard_clear_hint(profile, 45), tr("UI_CHAR_MIXED_GAP") % [11, 1, 1])
	RunAccess.begin(profile, &"golden_knight", "story", 6, "return")
	assert_eq(JourneyProgression.award_clear(profile, "return", "6-5").shards, 2)
	assert_true(JourneyProgression.award_clear(profile, "return", "6-5").is_empty())
	assert_eq(JourneyProgression.shard_clear_hint(profile, 45), tr("UI_CHAR_SHARD_GAP") % [9, 1])
	assert_eq(JourneyProgression.award_clear(profile, "return", "6-6").shards, 10)
	assert_true(HeroUnlocks.purchase(profile, wallet, &"forest_ranger", "hero_shards").ok)
	assert_eq(profile.hero_shards, 1)
	assert_eq(JourneyProgression.recruitment_target(profile), &"moon_sage")
	assert_eq(JourneyProgression.next_goal(profile), tr("UI_JOURNEY_TARGET") % [Characters.display_name(&"moon_sage"), 29])

func test_fresh_free_recruitment_reaches_both_heroes_in_eight_rooms() -> void:
	var profile := ProfileState.defaults()
	var wallet := EquipmentInventory.defaults()
	for chapter in [1, 2]:
		RunAccess.begin(profile, &"golden_knight", "story", chapter, str(chapter))
		var rooms := 6 if chapter == 1 else 2
		for room in range(1, rooms + 1):
			var stage := "%d-%d" % [chapter, room]
			assert_eq(JourneyProgression.award_clear(profile, str(chapter), stage).shards, 10)
			if stage == "1-3" or stage == "2-2":
				var target := JourneyProgression.recruitment_target(profile)
				assert_eq(target, &"moon_sage" if chapter == 1 else &"forest_ranger")
				assert_true(HeroUnlocks.purchase(profile, wallet, target, "hero_shards").ok)
	assert_eq(profile.hero_shards, 5)
	assert_eq(wallet.coins, 250)
	assert_eq(JourneyProgression.recruitment_target(profile), &"")

func test_hint_matches_shortest_clear_mix_for_both_prices_at_every_balance() -> void:
	var profile := ProfileState.defaults()
	var stages: Array = profile.journey.seen_stages
	var fresh_reward := JourneyProgression.RULES.first_clear_shards
	var replay_reward := JourneyProgression.RULES.repeat_clear_shards
	var all := _all_stages()
	var total := all.size()
	assert_eq(total, ChapterLooks.total_rooms(GameState.CHAPTER_COUNT))
	for seen in range(total + 1):
		for id in [&"moon_sage", &"forest_ranger"]:
			var cost := Characters.get_data(id).shards
			for balance in range(cost + 1):
				profile.hero_shards = balance
				var gap := cost - balance
				var expected := tr("UI_CHAR_SHARD_READY")
				for clears in range(1, gap + 1):
					var new_rooms := mini(clears, total - seen)
					var repeats := clears - new_rooms
					if fresh_reward * new_rooms + replay_reward * repeats < gap:
						continue
					if new_rooms == 0:
						expected = tr("UI_CHAR_REPEAT_GAP") % [gap, repeats]
					elif repeats == 0:
						expected = tr("UI_CHAR_SHARD_GAP") % [gap, new_rooms]
					else:
						expected = tr("UI_CHAR_MIXED_GAP") % [gap, new_rooms, repeats]
					break
				assert_eq(JourneyProgression.shard_clear_hint(profile, cost), expected)
		if seen < total:
			stages.append(all[seen])

func test_completed_map_recruits_both_from_zero_in_38_replays() -> void:
	var p := ProfileState.defaults()
	var wallet := EquipmentInventory.defaults()
	for chapter in range(1, 7):
		for room in range(1, 7):
			p.journey.seen_stages.append("%d-%d" % [chapter, room])
	for replay in range(1, 39):
		var run_id := "return-%d" % replay
		RunAccess.begin(p, &"golden_knight", "story", 1, run_id)
		assert_eq(JourneyProgression.award_clear(p, run_id, "1-1").shards, 2)
		assert_true(JourneyProgression.award_clear(p, run_id, "1-1").is_empty())
		if replay == 15 or replay == 38:
			var id := JourneyProgression.recruitment_target(p)
			assert_eq(id, &"moon_sage" if replay == 15 else &"forest_ranger")
			assert_true(HeroUnlocks.purchase(p, wallet, id, "hero_shards").ok)
		RunAccess.finish(p, run_id)
	assert_eq(p.hero_shards, 1)
	assert_eq(p.ownership.earned, ["moon_sage", "forest_ranger"])
