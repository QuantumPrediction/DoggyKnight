extends "res://tests/framework/test_case.gd"

const FAILURE_SCENE: PackedScene = preload("res://ui/screens/failure.tscn")
const TITLE_SCENE: PackedScene = preload("res://ui/screens/title.tscn")
const ARENA_SCENE: PackedScene = preload("res://game/combat/arena.tscn")

var _saved_profile: Dictionary
var _saved_equipment: Dictionary
var _saved_meta: Dictionary
var _saved_chapter: int
var _saved_level: int
var _saved_cleared: int
var _saved_char: StringName


func before_each() -> void:
	_saved_profile = GameState.profile.duplicate(true)
	_saved_equipment = GameState.equipment.duplicate(true)
	_saved_meta = GameState.meta_upgrades.duplicate(true)
	_saved_chapter = GameState.chapter
	_saved_level = GameState.level_index
	_saved_cleared = GameState.chapters_cleared
	_saved_char = GameState.character_id
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.meta_upgrades = {}
	GameState.chapter = 1
	GameState.level_index = 0
	GameState.chapters_cleared = 0
	GameState.select_character(&"golden_knight")
	RoundTableHeroes.set_active_hero(&"", 0)
	KingdomTrials.clear_active()


func after_each() -> void:
	GameState.profile = _saved_profile
	GameState.equipment = _saved_equipment
	GameState.meta_upgrades = _saved_meta
	GameState.chapter = _saved_chapter
	GameState.level_index = _saved_level
	GameState.chapters_cleared = _saved_cleared
	GameState.select_character(_saved_char)
	KingdomTrials.clear_active()
	await wait_frames(1)


func test_gradual_chapter_difficulty_locks_ch1_and_ramps_ch2_to_ch6() -> void:
	var s := DifficultyScaling.get_default()
	assert_almost_eq(s.chapter_hp(1), 1.0, 0.001, "Ch.1 HP stays locked at 1.0x")
	assert_almost_eq(s.chapter_damage(1), 1.0, 0.001, "Ch.1 damage stays locked at 1.0x")
	assert_almost_eq(s.chapter_hp(2), 1.35, 0.001, "Ch.2 soft friction HP ramp")
	assert_almost_eq(s.chapter_hp(3), 1.80, 0.001, "Ch.3 AoE wall HP ramp")
	assert_almost_eq(s.chapter_hp(6), 3.75, 0.001, "Ch.6 endgame HP ramp")
	assert_almost_eq(s.chapter_damage(6), 2.18, 0.001, "Ch.6 endgame damage ramp")
	for c in range(2, GameState.CHAPTER_COUNT + 1):
		assert_true(s.chapter_hp(c) > s.chapter_hp(c - 1))
		assert_true(s.chapter_damage(c) > s.chapter_damage(c - 1))


func test_paid_heroes_and_gear_measurably_raise_power_against_stage_targets() -> void:
	var base_knight := ConversionAdvisor.player_power(GameState.profile, GameState.equipment, {}, &"golden_knight")
	var warden := ConversionAdvisor.player_power(GameState.profile, GameState.equipment, {}, &"shield_warden")
	var storm := ConversionAdvisor.player_power(GameState.profile, GameState.equipment, {}, &"storm_weaver")
	var dawn := ConversionAdvisor.player_power(GameState.profile, GameState.equipment, {}, &"dawn_knight")
	assert_true(warden > base_knight + 100, "Shield Warden grants a clear readiness boost")
	assert_true(storm > base_knight + 100, "Storm Weaver grants a clear readiness boost")
	assert_true(dawn > warden, "Dawn Knight sits at top readiness tier")

	var eq := EquipmentInventory.defaults()
	eq.owned = {"training_sword": 5, "oathplate": 5, "pack_bell": 3, "hearth_heart": 3}
	eq.loadouts = {"shield_warden": {"weapon": "training_sword", "armor": "oathplate", "treasure_a": "pack_bell", "treasure_b": "hearth_heart"}}
	eq.elements = {"training_sword": "earth", "oathplate": "earth"}
	var geared_warden := ConversionAdvisor.player_power(GameState.profile, eq, {"strength": 3, "vigor": 3}, &"shield_warden")
	assert_true(geared_warden > warden * 1.4, "Upgraded gear + resonance + seal scales power meaningfully")

	var rec_ch1 := ConversionAdvisor.recommended_power(1, 0)
	var rec_ch2 := ConversionAdvisor.recommended_power(2, 5)
	var rec_ch6 := ConversionAdvisor.recommended_power(6, 5)
	assert_true(base_knight >= rec_ch1, "Base Lv0 Knight is ready for Ch.1 opening")
	assert_true(rec_ch2 > base_knight, "Ch.2 finale creates authentic upgrade motivation for Lv0 Knight")
	assert_true(rec_ch6 > rec_ch2 * 2.0, "Ch.6 finale demands endgame progression")


func test_defeat_prescription_matches_chapter_counters_and_piggy_bank() -> void:
	# Ch.1 1-1: never nags
	var rx11 := ConversionAdvisor.defeat_prescription({"mode": &"story", "chapter": 1, "level_index": 0}, GameState.profile, GameState.equipment, {})
	assert_eq(rx11.action_kind, &"", "Ch.1 opening room never nags with offers")

	# Ch.1 1-4 after seen 1-1: starter pack eligible
	GameState.profile.journey.seen_stages = ["1-1", "1-2", "1-3"]
	var rx14 := ConversionAdvisor.defeat_prescription({"mode": &"story", "chapter": 1, "level_index": 3}, GameState.profile, GameState.equipment, {})
	assert_eq(rx14.action_kind, &"shop")
	assert_eq(rx14.target_id, &"featured")

	# Ch.2 unowned Shield Warden -> 45s try-before-you-buy drill
	var rx2 := ConversionAdvisor.defeat_prescription({"mode": &"story", "chapter": 2, "level_index": 5}, GameState.profile, GameState.equipment, {})
	assert_eq(rx2.action_kind, &"practice")
	assert_eq(rx2.target_id, &"shield_warden")

	# Ch.3 unowned Storm Weaver -> 45s try-before-you-buy drill
	var rx3 := ConversionAdvisor.defeat_prescription({"mode": &"story", "chapter": 3, "level_index": 5}, GameState.profile, GameState.equipment, {})
	assert_eq(rx3.action_kind, &"practice")
	assert_eq(rx3.target_id, &"storm_weaver")

	# After owning Shield Warden and earning >= 180 Growth Fund gems -> Growth Fund piggy bank CTA
	GameState.profile.store.verified = true
	GameState.profile.store.characters = ["shield_warden"]
	GameState.profile.journey.seen_stages = ["1-1", "1-3", "1-6", "2-3"]
	var rx2_fund := ConversionAdvisor.defeat_prescription({"mode": &"story", "chapter": 2, "level_index": 5}, GameState.profile, GameState.equipment, {})
	assert_eq(rx2_fund.action_kind, &"shop")
	assert_eq(rx2_fund.target_id, &"growth")
	assert_eq(int(rx2_fund.locked_fund_gems), 260)


func test_failure_screen_shows_power_meter_and_preserves_retry_focus() -> void:
	var screen := FAILURE_SCENE.instantiate()
	add_child(screen)
	await wait_frames(2)
	var emitted: Array = []
	screen.advisor_action_pressed.connect(func(k: StringName, t: StringName) -> void: emitted.append([k, t]))
	screen.setup({"mode": &"story", "chapter": 2, "level_index": 5, "level_name": "LEVEL_2_6", "time_sec": 45.0, "kills": 18, "snacks": 0, "can_revive": false})
	await wait_frames(2)
	var power_box := screen.find_child("PowerDiagnosisBox", true, false) as Control
	var coach_card := screen.find_child("TacticalCoachCard", true, false) as Control
	var cta := screen.find_child("AdvisorActionButton", true, false) as Button
	assert_not_null(power_box)
	assert_not_null(coach_card)
	assert_true(power_box.visible, "Power diagnosis is visible on Story defeat")
	assert_true(coach_card.visible, "Ch.2 tactical coach card is visible")
	assert_eq(get_viewport().gui_get_focus_owner(), screen.retry_button, "Retry button keeps initial focus")
	cta.pressed.emit()
	assert_eq(emitted.size(), 1)
	assert_eq(emitted[0][0], &"practice")
	assert_eq(emitted[0][1], &"shield_warden")
	screen.queue_free()
	await wait_frames(1)


func test_hero_practice_open_candidate_jumps_straight_to_counter_drill() -> void:
	var hp := HeroPractice.new()
	add_child(hp)
	await wait_frames(1)
	hp.open_candidate(&"storm_weaver")
	assert_eq(hp.page, HeroPractice.Page.ORDER)
	assert_eq(hp.candidate, &"storm_weaver")
	hp.queue_free()
	await wait_frames(1)


func test_title_piggy_badge_and_shop_piggy_card_reflect_earned_fund_gems() -> void:
	GameState.profile.journey.seen_stages = ["1-1", "1-3", "1-6"]
	var title := TITLE_SCENE.instantiate()
	add_child(title)
	await wait_frames(2)
	var badge := title.find_child("ShopPiggyBadge", true, false) as Control
	assert_not_null(badge)
	assert_true(badge.visible, "Shop piggy badge appears when earned Growth Fund gems await")
	title.queue_free()
	await wait_frames(1)

	var store := CommerceMockSaveStore.new()
	store.delete()
	var svc := PurchaseService.new(
		store,
		func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment},
		func(_d: Dictionary) -> void: pass
	)
	var shop := ShopPanel.new()
	shop.service = svc
	shop.group = "featured"
	add_child(shop)
	await wait_frames(2)
	var piggy_card := shop.find_child("PiggyBankCard", true, false) as Button
	assert_not_null(piggy_card, "PiggyBankCard surfaces earned Growth Fund gems in featured tab")
	shop.queue_free()
	await wait_frames(1)

	# All 5 live SDK flags strictly remain false
	assert_false(NativeStoreBridge.LIVE_BILLING_ENABLED)
	assert_false(PlatformAds.ENABLED)
	assert_false(PlatformAnalytics.ENABLED)
	assert_false(CloudSaveBridge.LIVE_CLOUD_ENABLED)
	assert_false(GameCenterService.LIVE_GAME_CENTER_ENABLED)
