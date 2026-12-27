extends TestCase
## Verifies Sprint 2 commercial foundations:
## 1. LocaleService persistence, zh_TW <-> en runtime switching, and fallback safety.
## 2. NativeStoreBridge 12/12 SKU parity with CommerceCatalog and fail-closed live guard.
## 3. RewardedAdService opt-in gating, Ad-Free VIP instant-claim synergy, and daily caps.

const TEST_LOCALE_PATH := "user://test_locale_sprint2.cfg"
const TEST_AD_STATE_PATH := "user://test_rewarded_ads_sprint2.cfg"


func after_each() -> void:
	LocaleService.apply_locale("zh_TW", false)
	for path in [TEST_LOCALE_PATH, TEST_AD_STATE_PATH]:
		var abs_path := ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(abs_path):
			DirAccess.remove_absolute(abs_path)


func test_first_launch_device_locale_yields_to_explicit_preference() -> void:
	for code in ["en_US", "en-GB", "ja_JP", "ja-JP", "zh-Hant-TW", "fr_CA", "invalid"]:
		var expected := "en" if code.begins_with("en") else "ja" if code.begins_with("ja") else "zh_TW"
		assert_eq(LocaleService.load_saved_locale(TEST_LOCALE_PATH, code), expected, code)
	assert_false(FileAccess.file_exists(TEST_LOCALE_PATH), "Automatic selection must not pin the language")
	LocaleService.save_locale("ja", TEST_LOCALE_PATH)
	assert_eq(LocaleService.load_saved_locale(TEST_LOCALE_PATH, "en_US"), "ja")
	LocaleService.save_locale("zh_TW", TEST_LOCALE_PATH)
	assert_eq(LocaleService.load_saved_locale(TEST_LOCALE_PATH, "ja_JP"), "zh_TW")


func test_locale_service_switches_and_persists_zh_tw_and_en() -> void:
	var supported := LocaleService.supported_locales()
	assert_true(supported.has("zh_TW"), "zh_TW is supported")
	assert_true(supported.has("en"), "en is imported and supported")

	LocaleService.apply_locale("zh_TW", true, TEST_LOCALE_PATH)
	assert_eq(tr("UI_SHOP_TITLE"), "王室商店")
	assert_eq(LocaleService.load_saved_locale(TEST_LOCALE_PATH), "zh_TW")

	var next_code := LocaleService.cycle_locale(true, TEST_LOCALE_PATH)
	assert_eq(next_code, "en")
	assert_eq(tr("UI_SHOP_TITLE"), "Royal Shop")
	assert_eq(tr("UI_CLASS_SELECT"), "Choose Your Knight")
	assert_eq(tr("UI_FORGE_CHEST_1"), "Forge Chest x1")
	assert_eq(LocaleService.load_saved_locale(TEST_LOCALE_PATH), "en")

	# Back to zh_TW cleanly
	LocaleService.apply_locale("zh_TW", false)
	assert_eq(tr("UI_SHOP_TITLE"), "王室商店")


func test_native_store_bridge_covers_all_catalog_skus_and_fails_closed() -> void:
	assert_false(NativeStoreBridge.LIVE_BILLING_ENABLED, "Live billing stays fail-closed until store launch")
	assert_false(NativeStoreBridge.is_live_ready(), "Live billing must not report ready while disabled")
	var gaps := NativeStoreBridge.catalog_sku_gaps()
	assert_eq(gaps.size(), 0, "Every CommerceCatalog product has a native SKU mapping: %s" % [gaps])
	assert_eq(NativeStoreBridge.sku_for("starter_pack"), "com.quantumprediction.doggyknight.starter_pack")
	assert_eq(NativeStoreBridge.product_id_for_sku("com.quantumprediction.doggyknight.growth_fund"), "growth_fund")
	var report := NativeStoreBridge.readiness_report()
	assert_eq(int(report.sku_count), CommerceCatalog.RULES.products.size())


func test_rewarded_ad_service_respects_ad_free_vip_and_daily_cap() -> void:
	var profile := ProfileState.defaults()
	var equipment := EquipmentInventory.defaults()
	equipment.gems = 100
	var snap := {"profile": profile, "equipment": equipment}

	# Ordinary save with PlatformAds.ENABLED == false cannot claim without ad SDK
	assert_false(RewardedAdService.can_offer(profile, RewardedAdService.PLACEMENT_DAILY_SUPPLY, false, TEST_AD_STATE_PATH, "2026-12-04"))
	var blocked := RewardedAdService.claim_daily_supply(snap, false, false, TEST_AD_STATE_PATH, "2026-12-04")
	assert_false(blocked.get("ok", false))
	assert_eq(str(blocked.get("reason", "")), "unavailable")
	assert_eq(int(equipment.gems), 100)

	# Unverified ad_free flag must fail closed (anti-tamper guard)
	profile.store.ad_free = true
	assert_false(RewardedAdService.can_offer(profile, RewardedAdService.PLACEMENT_DAILY_SUPPLY, false, TEST_AD_STATE_PATH, "2026-12-04"))

	# Verified Permanent Ad-Free VIP claims immediately with zero ad wait up to daily cap (2/day)
	profile.store.verified = true
	assert_true(RewardedAdService.can_offer(profile, RewardedAdService.PLACEMENT_DAILY_SUPPLY, false, TEST_AD_STATE_PATH, "2026-12-04"))
	var c1 := RewardedAdService.claim_daily_supply(snap, false, false, TEST_AD_STATE_PATH, "2026-12-04")
	assert_true(c1.get("ok", false))
	assert_true(c1.get("ad_free_skip", false))
	assert_eq(int(equipment.gems), 115)
	assert_eq(int(c1.get("remaining", -1)), 1)

	var c2 := RewardedAdService.claim_daily_supply(snap, false, false, TEST_AD_STATE_PATH, "2026-12-04")
	assert_true(c2.get("ok", false))
	assert_eq(int(equipment.gems), 130)
	assert_eq(int(c2.get("remaining", -1)), 0)

	# 3rd claim on the same day is blocked by daily cap
	var c3 := RewardedAdService.claim_daily_supply(snap, false, false, TEST_AD_STATE_PATH, "2026-12-04")
	assert_false(c3.get("ok", false))
	assert_eq(str(c3.get("reason", "")), "daily_cap_reached")
	assert_eq(int(equipment.gems), 130)

	# Next UTC day resets cap cleanly
	var next_day := RewardedAdService.claim_daily_supply(snap, false, false, TEST_AD_STATE_PATH, "2026-12-05")
	assert_true(next_day.get("ok", false))
	assert_eq(int(equipment.gems), 145)
