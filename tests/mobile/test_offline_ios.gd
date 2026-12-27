extends "res://tests/line_b/flow_test_base.gd"

func before_each() -> void:
	EntitlementResolver._offline_ios_for_tests = true
	reset_settings()

func after_each() -> void:
	EntitlementResolver._offline_ios_for_tests = false
	await super()

func test_chapter_bosses_enable_story_and_endless_without_buying_or_granting_rights() -> void:
	var profile := ProfileState.defaults()
	var heroes := ["shield_warden", "storm_weaver", "dawn_knight"]
	for i in heroes.size():
		var chapter := i + 1
		var run_id := "chapter-%d" % chapter
		assert_true(RunAccess.begin(profile, "golden_knight", "story", chapter, run_id).ok)
		for room in range(1, ProfileState.ROOMS_PER_CHAPTER + 1):
			assert_false(RunAccess.can_start(profile, heroes[i]))
			var stage := "%d-%d" % [chapter, room]
			assert_false(JourneyProgression.award_clear(profile, run_id, stage).is_empty())
		for mode in ["story", "endless"]:
			assert_true(RunAccess.begin(profile, heroes[i], mode, chapter, mode + run_id).ok)
			profile = ProfileState.sanitize(profile)
			assert_false(profile.active_run.trial)
			assert_true(RunAccess.can_resume(profile, profile.active_run))
		assert_eq(profile.store, ProfileState.defaults().store)
		assert_eq(profile.ownership, ProfileState.defaults().ownership)
		assert_eq(profile.reward_grants, {})
		assert_false(EntitlementResolver.resolve(profile).growth_fund_owned)
	EntitlementResolver._offline_ios_for_tests = false
	for id in heroes:
		assert_false(RunAccess.can_start(profile, id), "No store rights in the ordinary playtest")

func test_picker_explains_chapter_unlock_and_practice_has_no_price_survey() -> void:
	var picker := HeroClassSelect.new()
	picker.mock_allowed = true
	add_child(picker)
	for hero: String in EntitlementResolver.OFFLINE_HERO_CHAPTERS:
		picker.select(StringName(hero))
		assert_true(picker.confirm_button.disabled)
		assert_eq(picker.confirm_button.text, tr("UI_CLASS_DEPART"))
		assert_null(picker.access_panel._trial_hint)
		var hint := tr("UI_CHAR_UNLOCK_CHAPTER") % EntitlementResolver.OFFLINE_HERO_CHAPTERS[hero]
		assert_true(picker.access_panel.find_children("*", "Label", true, false).any(func(label: Label) -> bool: return label.text == hint))
	picker.select(&"mage")
	assert_false(picker.access_panel._buttons.is_empty(), "Earned hero unlocks remain available")
	picker.practice_button.pressed.emit()
	var yard := picker.practice
	yard.results = [{"id": &"golden_knight", "attacks": 2, "dodges": 1}, {"id": &"shield_warden", "blocks": 2, "counters": 1}]
	yard.replay_choice = &"none"
	yard._review()
	yard._prices()
	assert_eq(yard.page, HeroPractice.Page.REVIEW)
	assert_null(yard.find_child("Info", true, false))
	assert_not_null(yard.find_child("Leave", true, false))
	picker.queue_free()

func test_store_settings_and_controller_keep_only_earned_currency_actions() -> void:
	make_flow()
	await wait_frames(1)
	var coins := int(GameState.equipment.coins)
	GameState.equipment.gems = 40
	flow._open_shop("heroes")
	var shop := flow._commerce_panel as ShopPanel
	assert_eq(shop.group, "currency")
	assert_eq(shop._tabs.size(), 2)
	assert_true(shop._tabs[0].button_pressed)
	assert_null(shop.restore_button)
	assert_null(shop.find_child("Product_*", true, false))
	assert_null(shop.find_child("DailyGemSupply", true, false))
	shop.show_product("starter_pack")
	shop.select_group("featured")
	assert_eq(shop.selected_id, "")
	assert_eq(shop.group, "currency")
	shop.find_child("Forge_royal_coin_pouch", true, false).pressed.emit()
	assert_eq(GameState.equipment.gems, 0)
	assert_eq(GameState.equipment.coins, coins + 600)
	assert_eq(read_save().equipment.coins, coins + 600)
	var shoulder := InputEventJoypadButton.new()
	shoulder.button_index = JOY_BUTTON_RIGHT_SHOULDER
	shoulder.pressed = true
	shop._input(shoulder)
	assert_eq(shop.group, "growth")
	assert_true(shop._tabs[1].button_pressed)
	assert_not_null(shop.find_child("MonthlyBlessingCard", true, false))
	assert_null(shop.find_child("Product_*", true, false))
	assert_null(shop.find_child("PiggyBankCard", true, false))
	shop._input(shoulder)
	assert_eq(shop.group, "currency")
	flow._close_commerce()
	flow._open_purchase_settings()
	assert_null(flow._commerce_panel.find_child("RestorePurchases", true, false))
	assert_null(flow._commerce_panel.find_child("MockOutcome", true, false))
	assert_not_null(flow._commerce_panel.language_button)

func test_clear_and_defeat_offer_no_starter_or_fund_prompts() -> void:
	make_flow()
	await wait_frames(1)
	assert_true(await start_new_game())
	assert_true(await play_until_level_ends())
	GameState.profile.commerce.completed_play_seconds = CommerceCatalog.RULES.starter_offer_min_seconds
	assert_true(CommerceCatalog.starter_eligible(GameState.profile))
	flow._maybe_starter_invitation()
	assert_null(flow._commerce_panel)
	assert_false(GameState.profile.commerce.starter_offer_seen)
	for stage in ["1-4", "1-6", "2-6", "4-6"]:
		GameState.profile.journey.seen_stages.append(stage)
	for chapter in range(1, 7):
		var result := {"mode": &"story", "chapter": chapter, "level_index": 5}
		var advice := ConversionAdvisor.defeat_prescription(result, GameState.profile, GameState.equipment, {})
		assert_ne(advice.action_kind, &"shop")
		assert_eq(advice.locked_fund_gems, 0)

func test_ad_placements_and_daily_trial_cannot_be_activated_offline() -> void:
	var profile := ProfileState.defaults()
	profile.store.verified = true
	profile.store.ad_free = true
	assert_false(RewardedAdService.can_offer_daily_supply(profile, true))
	assert_false(RewardedAdService.can_offer_revive(profile, false, true))
	assert_false(RewardedAdService.can_offer(profile, RewardedAdService.PLACEMENT_DOUBLE_VICTORY, true))
	assert_false(DailyTrials.reserve(profile, &"shield_warden", 86400, {"request_id": "test", "source": "ad_free"}).ok)
	profile.daily_trial = {"state": "reserved", "character_id": "shield_warden"}
	assert_false(RunAccess.can_start(profile, &"shield_warden"))
