extends TestCase

func test_fresh_profile_only_has_starter_and_four_derived_flags() -> void:
	var save := SaveStore.sanitize({})
	var ent := EntitlementResolver.resolve(save.profile)
	assert_eq(ent.unlocked_characters, ["golden_knight"])
	assert_false(ent.ad_free)
	assert_false(ent.growth_fund_owned)
	assert_false(ent.starter_pack_claimed)
	assert_eq(SaveStore.VERSION, 14)

func test_all_legacy_versions_preserve_classes_currency_and_equipment() -> void:
	for version in range(1, 12):
		var old := {"version": version, "hero_class": "mage", "level_index": 2, "snacks": 83,
			"equipment": {"coins": 555, "gems": 17, "shards": 9, "owned": {"apprentice_staff": 3}, "loadouts": {"mage": {"weapon": "apprentice_staff"}}}}
		var save := SaveStore.sanitize(old)
		assert_eq(save.profile.selected_character, "moon_sage")
		assert_eq(save.profile.ownership.legacy.size(), 3)
		assert_false(save.profile.store.verified)
		assert_eq(save.equipment.coins, 555)
		assert_eq(save.equipment.gems, 17)
		assert_eq(save.equipment.shards, 9)
		assert_eq(save.snacks, 83)
		assert_eq(save.level_index, 2)
		assert_eq(SaveStore.sanitize(save).profile, save.profile)

func test_malformed_profile_does_not_grant_authority_or_nonfinite_currency() -> void:
	var p := ProfileState.sanitize({"hero_shards": NAN, "selected_character": "cheater", "entitlements": {"ad_free": true},
		"ownership": {"earned": ["storm_weaver", "moon_sage", "moon_sage"], "legacy": ["dawn_knight"]},
		"store": {"ad_free": true, "all_heroes": true}, "daily_trial": {"day": INF}, "reward_grants": {"starter_pack": "yes"}})
	assert_eq(p.hero_shards, 0)
	assert_eq(p.selected_character, "golden_knight")
	assert_eq(p.ownership.earned, ["moon_sage"])
	assert_eq(p.ownership.legacy, [])
	assert_false(EntitlementResolver.resolve(p).ad_free)
	assert_false(EntitlementResolver.owns(p, &"dawn_knight"))
	assert_eq(p.daily_trial.day, -1)

func test_v12_migration_preserves_earned_roster_without_adding_legacy_or_commerce() -> void:
	var old := SaveStore.defaults()
	old.version = 12
	old.profile.erase("commerce")
	old.profile.store.erase("starter_pack_owned")
	old.profile.ownership.earned = ["forest_ranger"]
	old.profile.selected_character = "forest_ranger"
	old.profile.hero_shards = 17
	var migrated := SaveStore.sanitize(old)
	assert_eq(migrated.profile.ownership.earned, ["forest_ranger"])
	assert_eq(migrated.profile.ownership.legacy, [])
	assert_eq(migrated.profile.selected_character, "forest_ranger")
	assert_eq(migrated.profile.hero_shards, 17)
	assert_eq(migrated.profile.commerce, CommerceState.defaults())
	assert_false(migrated.profile.store.starter_pack_owned)
	assert_eq(SaveStore.sanitize(migrated), migrated)

func test_stage_ids_are_canonical_and_mastery_survives_roundtrip() -> void:
	var p := ProfileState.sanitize({"journey": {"seen_stages": ["1-1", "1-1", "01-1", "7-5", "11-1", "6-6"], "mastery": {"shield_warden": 14, "bad": 999}}})
	assert_eq(p.journey.seen_stages, ["1-1", "6-6"])
	assert_eq(p.journey.mastery.shield_warden, 14)
	assert_false(p.journey.mastery.has("bad"))
