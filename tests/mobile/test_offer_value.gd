extends "res://tests/line_b/flow_test_base.gd"

const MONTH := "user://offer-test-month.cfg"
const PASS_FILE := "user://offer-test-pass.cfg"
const OUTFITS := "user://offer-test-outfits.cfg"
var shop: ShopPanel
var journal: JourneyPanel
var mock: CommerceMockSaveStore

func before_each() -> void:
	reset_settings()
	GameState.sound_on = false
	mock = CommerceMockSaveStore.new()
	mock.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()
	for path: String in [MONTH, PASS_FILE, OUTFITS, CommerceMockSaveStore.MONTHLY_PATH, CommerceMockSaveStore.PASS_PATH, CommerceMockSaveStore.WARDROBE_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)

func after_each() -> void:
	for panel: Control in [shop, journal]:
		if is_instance_valid(panel):
			panel.queue_free()
	shop = null
	journal = null
	mock.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()
	await super()

func _shop() -> void:
	shop = ShopPanel.new()
	shop.service = PurchaseService.new(mock, func() -> Dictionary:
		return {"profile": GameState.profile, "equipment": GameState.equipment},
		func(data: Dictionary) -> void:
			GameState.profile = data.profile
			GameState.equipment = data.equipment)
	shop.monthly_day_override = "2026-12-14"
	add_child(shop)

func _tap(root: Control, tag: String) -> void:
	var button := root.find_child(tag, true, false) as Button
	assert_not_null(button, tag)
	if button != null:
		assert_false(button.disabled, tag)
		button.pressed.emit()

func test_all_32_rosters_use_only_missing_rights_and_a_real_route_to_dawn() -> void:
	var costs := [199, 299, 399, 399, 899]
	var heroes := ["moon_sage", "forest_ranger", "shield_warden", "storm_weaver", "dawn_knight"]
	var avoided := 0
	for mask in 32:
		var profile := ProfileState.defaults()
		var owned: Array[String] = []
		var remaining := 0
		for index in heroes.size():
			if mask & (1 << index):
				owned.append(heroes[index])
			else:
				remaining += costs[index]
		assert_true(EntitlementResolver.reconcile(profile, {"status": "verified", "entitlements": {"characters": owned}}))
		var before := profile.duplicate(true)
		var result := OfferValue.roster(profile)
		assert_eq(result.missing.size(), 5 - owned.size())
		assert_eq(result.alternative, remaining)
		assert_eq(result.includes_fund, not owned.has("dawn_knight"))
		assert_eq(result.prefer_separate, remaining > 0 and remaining <= 1199)
		avoided += int(result.prefer_separate)
		assert_eq(profile, before)
	print("OFFER rosters=32 separate=", avoided)

func test_owned_fund_and_earned_heroes_remove_overpriced_option_even_after_review() -> void:
	_shop()
	shop.show_product("all_heroes")
	shop._request_confirmation()
	assert_true(shop.confirming)
	GameState.profile.ownership.earned.assign(["moon_sage", "forest_ranger"])
	assert_true(EntitlementResolver.reconcile(GameState.profile, {"status": "verified", "entitlements": {"growth_fund_owned": true}}))
	var before := GameState.profile.duplicate(true)
	var quote := OfferValue.roster(GameState.profile)
	assert_eq(quote.alternative, 798)
	assert_eq(quote.missing, ["shield_warden", "storm_weaver"])
	await shop._purchase()
	assert_false(shop.confirming)
	assert_true(shop.find_child("ReviewPurchase", true, false).disabled)
	assert_eq(GameState.profile, before)
	assert_eq(shop.service.backend.pending_receipts().size(), 0)

func test_free_progress_reports_either_currency_and_disappears_after_unlock() -> void:
	_shop()
	for entry in CommerceCatalog.RULES.products:
		if entry.kind != "hero":
			continue
		shop.show_product(entry.id)
		var portrait := shop.find_child("ShopHeroPortrait", true, false) as TextureRect
		assert_not_null(portrait, entry.id)
		if portrait != null:
			var icon := shop._product_icon(entry) as AtlasTexture
			assert_not_null(icon, entry.id)
			var expected := HeroClassSelect._codex_banner(StringName(Characters.equipment_key(entry.character)))
			assert_not_null(expected, entry.id)
			assert_eq(portrait.texture, expected)
			if icon != null:
				assert_eq(icon.atlas, expected)
	var profile := GameState.profile
	var wallet := GameState.equipment
	assert_eq(OfferValue.free_gap(profile, wallet, &"moon_sage"), {"coins": 50, "shards": 30})
	for clear in range(1, 6):
		profile.hero_shards += 10
		wallet.coins += 40
		if clear == 3:
			assert_eq(OfferValue.free_gap(profile, wallet, &"moon_sage").shards, 0)
			assert_true(HeroUnlocks.purchase(profile, wallet, &"moon_sage", "hero_shards").ok)
	assert_eq(OfferValue.free_gap(profile, wallet, &"forest_ranger").coins, 0)
	assert_true(HeroUnlocks.purchase(profile, wallet, &"forest_ranger", "coins").ok)
	assert_eq(wallet.coins, 0)
	assert_eq(profile.hero_shards, 20)
	assert_true(OfferValue.free_gap(profile, wallet, &"moon_sage").is_empty())

func test_starter_preview_matches_delivery_and_receipt_replay() -> void:
	for duplicate in [false, true]:
		var snap := SaveStore.defaults()
		snap.profile.journey.seen_stages.append("1-1")
		snap.equipment.coins = 0
		if duplicate:
			snap.equipment.owned["leaf_compass"] = 3
		var quote := PurchaseGrants.preview_reward(snap.equipment, CommerceCatalog.product("starter_pack"))
		assert_eq(quote.shards, 8 if duplicate else 0)
		var receipt := {"transaction_id": "test-pack", "product_id": "starter_pack", "status": "verified", "entitlements": {"starter_pack_owned": true}}
		assert_true(PurchaseGrants.apply(snap, receipt).ok)
		var delivered := snap.duplicate(true)
		assert_true(PurchaseGrants.apply(snap, receipt).duplicate)
		assert_eq(snap, delivered)
		assert_eq(snap.equipment.owned.leaf_compass, 3 if duplicate else 1)
		assert_eq(snap.equipment.shards, quote.shards)
		assert_true(ForgeExchange.transact(snap, "royal_coin_pouch").ok)
		for hero in ["moon_sage", "forest_ranger"]:
			assert_true(HeroUnlocks.purchase(snap.profile, snap.equipment, hero, "coins").ok)
		assert_eq([snap.equipment.coins, snap.equipment.gems], [250, 80])

func test_fund_preview_matches_all_1024_milestone_combinations() -> void:
	var points := CommerceCatalog.RULES.milestones
	assert_eq(points.size(), 10)
	for mask in 1024:
		var snap := SaveStore.defaults()
		snap.equipment.owned["oathplate"] = 2
		snap.profile.store.verified = true
		snap.profile.store.growth_fund_owned = true
		for i in points.size():
			if mask & (1 << i):
				snap.profile.journey.seen_stages.append(points[i].stage)
		var rows := OfferValue.fund(snap.profile, snap.equipment)
		var before: int = snap.equipment.owned.size()
		assert_eq(rows.later.gems + rows.ready.gems, 1000)
		var grant := PurchaseGrants.grant_growth(snap)
		assert_true(grant.ok)
		assert_eq(grant.rewards.size(), rows.ready.count)
		assert_eq(snap.equipment.gems, rows.ready.gems)
		assert_eq(snap.equipment.shards, rows.ready.shards)
		assert_eq(snap.equipment.owned.size() - before, rows.ready.items)
		var next := OfferValue.fund(snap.profile, snap.equipment)
		assert_eq(next.ready.count, 0)
		assert_eq(next.claimed.gems, rows.ready.gems)
		assert_eq(PurchaseGrants.grant_growth(snap).rewards.size(), 0)

func test_month_skips_rollbacks_and_renewal_do_not_mint_a_second_daily_claim() -> void:
	var snap := SaveStore.defaults()
	snap.equipment.gems = 360
	snap.equipment.coins = 0
	assert_true(MonthlyBlessing.activate(snap, MONTH).ok)
	var checkpoints: Array[int] = []
	for day in range(1, 31):
		var today := ("2026-12-%02d" if day <= 5 else "2027-02-%02d") % (day if day <= 5 else day - 5)
		assert_true(MonthlyBlessing.claim_daily(snap, MONTH, today).ok)
		assert_false(MonthlyBlessing.claim_daily(snap, MONTH, today).ok)
		assert_false(MonthlyBlessing.claim_daily(snap, MONTH, "2026-11-30").ok)
		assert_eq(MonthlyBlessing.status(MONTH, today).days_left, 30 - day)
		if day in [5, 15, 30]:
			checkpoints.append(snap.equipment.gems)
	assert_eq(checkpoints, [310, 810, 1560])
	assert_eq(snap.equipment.coins, 3600)
	assert_true(MonthlyBlessing.activate(snap, MONTH).ok)
	assert_false(MonthlyBlessing.claim_daily(snap, MONTH, "2027-02-25").ok)
	assert_true(KnightPass.unlock_golden(snap, PASS_FILE).ok)
	assert_eq(snap.equipment.gems, 980)
	print("OFFER claims=5/15/30 balances=", checkpoints, " after_renew_and_pass=", snap.equipment.gems)

func test_monthly_review_cancel_failed_save_and_retired_buttons_are_safe() -> void:
	GameState.equipment.gems = 360
	var live := FileAccess.get_sha256(MonthlyBlessing.STATE_PATH) if FileAccess.file_exists(MonthlyBlessing.STATE_PATH) else ""
	_shop()
	assert_eq(shop.monthly_path, CommerceMockSaveStore.MONTHLY_PATH)
	shop.select_group("growth")
	_tap(shop, "MonthlyBlessingCard")
	assert_eq(GameState.equipment.gems, 360)
	var retired := shop.find_child("ConfirmBlessing", true, false) as Button
	shop.back()
	retired.pressed.emit()
	assert_eq(GameState.equipment.gems, 360)
	_tap(shop, "MonthlyBlessingCard")
	mock.simulate_crash_during_write = true
	_tap(shop, "ConfirmBlessing")
	assert_eq(GameState.equipment.gems, 360)
	assert_false(MonthlyBlessing.is_active(shop.monthly_path))
	mock.simulate_crash_during_write = false
	_tap(shop, "ConfirmBlessing")
	assert_eq(GameState.equipment.gems, 60)
	var old := shop.find_child("MonthlyBlessingCard", true, false) as Button
	old.pressed.emit()
	old.pressed.emit()
	assert_eq(GameState.equipment.gems, 110)
	assert_eq(MonthlyBlessing.status(shop.monthly_path, shop.monthly_day_override).days_left, 29)
	assert_eq(FileAccess.get_sha256(MonthlyBlessing.STATE_PATH) if FileAccess.file_exists(MonthlyBlessing.STATE_PATH) else "", live)

func test_pass_every_tier_late_unlock_week_rollover_and_no_double_count() -> void:
	var snap := SaveStore.defaults()
	snap.equipment.gems = 280
	var first_cover := 0
	for tier in range(31):
		if tier > 0:
			KnightPass.grant_xp(100, PASS_FILE, "2026-12-14", "W1")
		var st := KnightPass.pass_status(PASS_FILE, "2026-12-14", "W1")
		var gold := OfferValue.pass_track(st, true)
		assert_eq(gold.ready_count, tier)
		assert_eq(gold.later + gold.ready, 525)
		if first_cover == 0 and gold.ready >= 280:
			first_cover = tier
		if tier == 20:
			assert_eq(gold.ready, 300)
			assert_true(KnightPass.unlock_golden(snap, PASS_FILE, "2026-12-14", "W1").ok)
			assert_false(KnightPass.unlock_golden(snap, PASS_FILE, "2026-12-14", "W1").ok)
			assert_eq(snap.equipment.gems, 0)
	assert_eq(first_cover, 20)
	for track in ["golden", "free"]:
		for tier in range(1, 31):
			assert_true(KnightPass.claim_tier(snap, tier, track, PASS_FILE, OUTFITS, "2026-12-21", "W2").ok)
			assert_false(KnightPass.claim_tier(snap, tier, track, PASS_FILE, OUTFITS, "2026-12-21", "W2").ok)
		var left := OfferValue.pass_track(KnightPass.pass_status(PASS_FILE, "2026-12-28", "W3"), track == "golden")
		assert_eq(left.claimed, 525 if track == "golden" else 210)
		assert_eq(left.ready_count, 0)
	assert_eq(snap.equipment.gems, 735)
	print("OFFER pass=525 free=210 cover_tier=", first_cover)

func test_pass_preview_cancel_then_unlock_does_not_auto_claim() -> void:
	GameState.equipment.gems = 360
	KnightPass.grant_xp(2000, PASS_FILE)
	journal = JourneyPanel.new()
	journal.pass_state_path = PASS_FILE
	journal.wardrobe_state_path = OUTFITS
	journal.active_tab = "pass"
	add_child(journal)
	_tap(journal, "UnlockGoldenPassButton")
	assert_eq(GameState.equipment.gems, 360)
	_tap(journal, "CancelGold")
	assert_false(KnightPass.pass_status(PASS_FILE).golden)
	_tap(journal, "UnlockGoldenPassButton")
	_tap(journal, "ConfirmGold")
	assert_eq(GameState.equipment.gems, 80)
	assert_eq(OfferValue.pass_track(KnightPass.pass_status(PASS_FILE), true).ready, 300)

func test_results_opt_in_waits_does_not_steal_focus_and_can_be_skipped() -> void:
	make_flow()
	await wait_frames(1)
	assert_true(await start_new_game())
	assert_true(await play_until_level_ends())
	var report := (load("res://ui/screens/results.tscn") as PackedScene).instantiate()
	flow._screen = report
	add_child(report)
	GameState.profile.commerce.completed_play_seconds = 59
	assert_false(flow._starter_available())
	GameState.profile.commerce.completed_play_seconds = 60
	flow._queue_starter_invitation()
	await wait_frames(2)
	assert_null(report.find_child("ReportStarter", true, false))
	var focus := get_viewport().gui_get_focus_owner()
	await get_tree().create_timer(1.35).timeout
	assert_null(flow._commerce_panel)
	assert_false(GameState.profile.commerce.starter_offer_seen)
	assert_eq(focus, get_viewport().gui_get_focus_owner())
	_tap(report, "ReportStarter")
	assert_true(flow._commerce_panel is StarterInvitation)
	assert_true(read_save().profile.commerce.starter_offer_seen)
	_tap(flow._commerce_panel, "SkipStarter")
	assert_null(flow._commerce_panel)
	assert_false(flow._starter_available())
	report.queue_free()

func test_failed_claim_file_never_bills_or_advances_daily_progress() -> void:
	GameState.equipment.gems = 360
	_shop()
	shop.monthly_path = MONTH
	shop.select_group("growth")
	assert_eq(DirAccess.make_dir_absolute(MONTH + ".checkout"), OK)
	_tap(shop, "MonthlyBlessingCard")
	_tap(shop, "ConfirmBlessing")
	assert_eq(GameState.equipment.gems, 360)
	assert_false(mock.exists())
	assert_false(MonthlyBlessing.is_active(MONTH))
	assert_eq(DirAccess.remove_absolute(MONTH + ".checkout"), OK)
	_tap(shop, "ConfirmBlessing")
	assert_eq(GameState.equipment.gems, 60)
	mock.simulate_crash_during_write = true
	_tap(shop, "MonthlyBlessingCard")
	assert_eq(GameState.equipment.gems, 60)
	assert_eq(MonthlyBlessing.status(MONTH).days_left, 30)
	mock.simulate_crash_during_write = false
	_tap(shop, "MonthlyBlessingCard")
	assert_eq(GameState.equipment.gems, 110)
	assert_eq(MonthlyBlessing.status(MONTH).days_left, 29)

func test_pass_transactions_in_mock_use_separate_paths_and_survive_reload() -> void:
	var normal := FileAccess.get_sha256(KnightPass.STATE_PATH) if FileAccess.file_exists(KnightPass.STATE_PATH) else ""
	flow = load(MAIN_SCENE).instantiate() as FlowMain
	flow.save_store = mock
	add_child(flow)
	await wait_frames(2)
	GameState.equipment.gems = 360
	var path := CommerceMockSaveStore.PASS_PATH
	KnightPass.grant_xp(2000, path)
	mock.simulate_crash_during_write = true
	assert_false(flow._retention_transaction("pass_golden", KnightPass.STATE_PATH).ok)
	assert_false(KnightPass.pass_status(path).golden)
	assert_eq(GameState.equipment.gems, 360)
	mock.simulate_crash_during_write = false
	assert_true(flow._retention_transaction("pass_golden", KnightPass.STATE_PATH).ok)
	assert_true(KnightPass.pass_status(path).golden)
	assert_eq(mock.read().equipment.gems, 80)
	assert_true(flow._retention_transaction("pass_tier:golden:1", KnightPass.STATE_PATH).ok)
	assert_false(flow._retention_transaction("pass_tier:golden:1", KnightPass.STATE_PATH).ok)
	assert_eq(mock.read().equipment.gems, 95)
	assert_eq(FileAccess.get_sha256(KnightPass.STATE_PATH) if FileAccess.file_exists(KnightPass.STATE_PATH) else "", normal)

func test_supply_distinguishes_unavailable_opt_in_completion_and_ad_free_delivery() -> void:
	var path := "user://offer-test-supply.cfg"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	var snap := SaveStore.defaults()
	var day := "2026-12-14"
	var start := int(snap.equipment.gems)
	# No SDK or event upload. Exercise the service with explicit fixture responses.
	assert_eq(RewardedAdService.claim_daily_supply(snap, false, false, path, day).reason, "unavailable")
	assert_eq(RewardedAdService.claim_daily_supply(snap, true, false, path, day).reason, "ad_not_completed")
	assert_eq(snap.equipment.gems, start)
	var watched := RewardedAdService.claim_daily_supply(snap, true, true, path, day)
	assert_true(watched.ok)
	assert_false(watched.ad_free_skip)
	assert_eq(watched.remaining, 1)
	assert_true(EntitlementResolver.reconcile(snap.profile, {"status": "verified", "entitlements": {"ad_free": true}}))
	var direct := RewardedAdService.claim_daily_supply(snap, false, false, path, day)
	assert_true(direct.ok)
	assert_true(direct.ad_free_skip)
	assert_eq(direct.remaining, 0)
	assert_eq(RewardedAdService.claim_daily_supply(snap, false, false, path, day).reason, "daily_cap_reached")
	assert_eq(snap.equipment.gems, start + 2 * RewardedAdService.DAILY_SUPPLY_GEMS)
	DirAccess.remove_absolute(path)
