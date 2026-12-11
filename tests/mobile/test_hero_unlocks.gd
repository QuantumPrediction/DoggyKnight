extends TestCase
const PATH := "user://mobile-unlock-test.json"
func after_each() -> void:
	SaveStore.new(PATH).delete()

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
	for chapter in range(1, 7):
		for room in range(1, 7):
			profile.journey.seen_stages.append("%d-%d" % [chapter, room])
	assert_eq(JourneyProgression.shard_clear_hint(profile, cost), tr("UI_CHAR_REPEAT_GAP") % [11, 6])
	profile.hero_shards = cost
	assert_eq(JourneyProgression.shard_clear_hint(profile, cost), tr("UI_CHAR_SHARD_READY"))
