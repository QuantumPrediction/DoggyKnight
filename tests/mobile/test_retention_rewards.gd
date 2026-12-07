extends TestCase
## Verifies Sprint 3 deliverables:
## 1. Equipment catalog & element localization in both zh_TW and en (zero Chinese bleed in EN Shop).
## 2. 7-Day Knight's Welcome Carnival cumulative claims, same-day guard, and Day 7 grand prize.
## 3. Offline Royal Patrol rewards scaling, 10m minimum, 12h cap, and clock-rewind safety.
## 4. JourneyPanel safe-area layout and live claim wiring on 360x640 & 390x844 notched screens.

const TEST_RETENTION_PATH := "user://test_retention_sprint3.cfg"


func after_each() -> void:
	LocaleService.apply_locale("zh_TW", false)
	var abs_path := ProjectSettings.globalize_path(TEST_RETENTION_PATH)
	if FileAccess.file_exists(abs_path):
		DirAccess.remove_absolute(abs_path)


func test_equipment_and_elements_localize_in_zh_tw_and_en() -> void:
	LocaleService.apply_locale("zh_TW", false)
	assert_eq(EquipmentInventory.display_name("leaf_compass"), "尋路葉盤")
	assert_eq(EquipmentInventory.element_name("fire"), "烈焰")

	LocaleService.apply_locale("en", false)
	for entry in EquipmentInventory.RULES.items:
		var id := str(entry.id)
		var en_name := EquipmentInventory.display_name(id)
		assert_ne(en_name, str(entry.name), "Equipment %s must localize in EN" % id)
		assert_true(en_name.length() >= 4, "Equipment %s EN name readable: %s" % [id, en_name])
	assert_eq(EquipmentInventory.display_name("leaf_compass"), "Leaf Compass")
	assert_eq(EquipmentInventory.element_name("fire"), "Fire")
	var starter_copy := CommerceCatalog.reward_copy(CommerceCatalog.product("starter_pack"))
	assert_true(starter_copy.contains("Leaf Compass"), "EN starter pack uses Leaf Compass: %s" % starter_copy)
	assert_false(starter_copy.contains("尋路葉盤"), "EN starter pack has no Chinese leak: %s" % starter_copy)


func test_seven_day_welcome_carnival_claims_and_guards() -> void:
	var profile := ProfileState.defaults()
	var equipment := EquipmentInventory.defaults()
	equipment.coins = 0
	equipment.gems = 0
	equipment.shards = 0
	profile.hero_shards = 0
	var snap := {"profile": profile, "equipment": equipment}

	# Day 1 claim succeeds
	var r1 := RetentionRewards.claim_checkin(snap, TEST_RETENTION_PATH, "2026-12-01")
	assert_true(r1.get("ok", false))
	assert_eq(int(r1.day), 1)
	assert_eq(int(equipment.coins), 150)

	# Same-day second claim is blocked
	var dup := RetentionRewards.claim_checkin(snap, TEST_RETENTION_PATH, "2026-12-01")
	assert_false(dup.get("ok", false))
	assert_eq(str(dup.get("reason", "")), "already_claimed_today")
	assert_eq(int(equipment.coins), 150)

	# Days 2..7 claim cumulatively even if player skips a calendar day
	var dates := ["2026-12-02", "2026-12-04", "2026-12-05", "2026-12-06", "2026-12-08", "2026-12-09"]
	for i in dates.size():
		var res := RetentionRewards.claim_checkin(snap, TEST_RETENTION_PATH, dates[i])
		assert_true(res.get("ok", false), "Day %d should claim" % (i + 2))
		assert_eq(int(res.day), i + 2)

	# Verify total cumulative 7-day grant: 400 coins, 110 gems, 25 star-iron, 15 hero shards
	assert_eq(int(equipment.coins), 400)
	assert_eq(int(equipment.gems), 110)
	assert_eq(int(equipment.shards), 25)
	assert_eq(int(profile.hero_shards), 15)

	# Day 8 blocked as completed
	var done := RetentionRewards.claim_checkin(snap, TEST_RETENTION_PATH, "2026-12-10")
	assert_false(done.get("ok", false))
	assert_eq(str(done.get("reason", "")), "all_claimed")


func test_offline_patrol_scales_caps_and_resets_on_claim() -> void:
	var start_unix := 1796400000
	RetentionRewards.ensure_patrol_started(TEST_RETENTION_PATH, start_unix)

	# Under 10 minutes: not claimable
	var early := RetentionRewards.patrol_status(1, TEST_RETENTION_PATH, start_unix + 300)
	assert_false(early.claimable)

	# Backward clock jump does not yield negative or exploit rewards
	var rewind := RetentionRewards.patrol_status(1, TEST_RETENTION_PATH, start_unix - 5000)
	assert_false(rewind.claimable)
	assert_eq(int(rewind.elapsed_sec), 0)

	# 20 hours elapsed caps strictly at 12 hours (43200s); Ch.2 cleared -> tier 3 -> 100 coins/hr, 2 shards/hr
	var capped := RetentionRewards.patrol_status(2, TEST_RETENTION_PATH, start_unix + 72000)
	assert_true(capped.claimable)
	assert_eq(int(capped.elapsed_sec), RetentionRewards.MAX_PATROL_SECONDS)
	assert_eq(int(capped.coins), 1200)
	assert_eq(int(capped.shards), 24)

	var snap := {"profile": ProfileState.defaults(), "equipment": EquipmentInventory.defaults()}
	snap.equipment.coins = 50
	snap.equipment.shards = 5
	var claimed := RetentionRewards.claim_patrol(snap, 2, TEST_RETENTION_PATH, start_unix + 72000)
	assert_true(claimed.get("ok", false))
	assert_eq(int(snap.equipment.coins), 1250)
	assert_eq(int(snap.equipment.shards), 29)

	# Immediately after claim, patrol clock is reset
	var after := RetentionRewards.patrol_status(2, TEST_RETENTION_PATH, start_unix + 72000)
	assert_false(after.claimable)
	assert_eq(int(after.elapsed_sec), 0)


func test_journey_panel_fits_notched_safe_areas_and_claims_gifts() -> void:
	var size_before := get_window().size
	var notch_before := SafeArea.simulate_notch
	var start_unix := 1796400000
	RetentionRewards.ensure_patrol_started(TEST_RETENTION_PATH, start_unix)
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	var coins_before := int(GameState.equipment.coins)

	var panel := JourneyPanel.new()
	panel.state_path = TEST_RETENTION_PATH
	panel.day_override = "2026-12-04"
	panel.now_unix_override = start_unix + 14400 # 4 hours elapsed
	add_child(panel)
	for dims in [Vector2i(360, 640), Vector2i(390, 844)]:
		get_window().size = dims
		SafeArea.simulate_notch = true
		panel._layout()
		await wait_frames(3)
		assert_true(UiKit.safe_rect().encloses(panel._panel.get_global_rect()), "JourneyPanel inside safe rect at %s" % dims)

	var claim_day := panel.find_child("ClaimCheckinButton", true, false) as Button
	assert_not_null(claim_day)
	assert_false(claim_day.disabled)
	claim_day.pressed.emit()
	assert_eq(int(GameState.equipment.coins), coins_before + 150)

	var claim_patrol := panel.find_child("ClaimPatrolButton", true, false) as Button
	assert_not_null(claim_patrol)
	assert_false(claim_patrol.disabled)
	claim_patrol.pressed.emit()
	assert_true(int(GameState.equipment.coins) > coins_before + 150)

	panel.queue_free()
	await wait_frames(1)
	get_window().size = size_before
	SafeArea.simulate_notch = notch_before
