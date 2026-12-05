extends TestCase
## Sprint 7 Hit-Game Commercial Flywheel Verification:
## 1. KnightPass Daily & Weekly Quests + UTC day/week rollover.
## 2. 30-Tier Knight's Pass Free + Golden Track (280 Gems) + Tier 15/30 skin auto-grant.
## 3. WardrobeService cosmetic unlocks, equip persistence, visual tint & live HeroClassSelect strip.
## 4. PlatformAnalytics consent gating, GDPR purge, ring buffer & pluggable native provider.
## 5. CloudSaveBridge SHA-256 tamper protection & monotonic entitlement-preserving conflict merge.
## 6. JourneyPanel 3-tab hub (Rewards / Quests / Pass) end-to-end claim flow.

const PASS_PATH := "user://test_sprint7_pass.cfg"
const WARDROBE_PATH := "user://test_sprint7_wardrobe.cfg"
const RETENTION_PATH := "user://test_sprint7_retention.cfg"

var _nodes: Array[Node] = []


func before_each() -> void:
	_cleanup_files()
	GameState.reset_run()
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()


func after_each() -> void:
	for n in _nodes:
		if is_instance_valid(n):
			n.queue_free()
	_nodes.clear()
	_cleanup_files()


func _cleanup_files() -> void:
	for p in [PASS_PATH, WARDROBE_PATH, RETENTION_PATH, PlatformAnalytics.QUEUE_PATH]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func test_daily_and_weekly_quests_track_claim_and_rotate() -> void:
	var snap := {"profile": GameState.profile.duplicate(true), "equipment": EquipmentInventory.defaults()}
	KnightPass.record_event(&"stage_clear", 1, PASS_PATH, "2026-12-05", "W2970")
	var st1 := KnightPass.quest_statuses(PASS_PATH, "2026-12-05", "W2970")
	assert_eq(int(st1.daily[0].current), 1)
	assert_false(bool(st1.daily[0].claimable))

	KnightPass.record_event(&"stage_clear", 1, PASS_PATH, "2026-12-05", "W2970")
	var st2 := KnightPass.quest_statuses(PASS_PATH, "2026-12-05", "W2970")
	assert_true(bool(st2.daily[0].claimable))
	assert_true(KnightPass.has_any_claimable(PASS_PATH, "2026-12-05", "W2970"))

	var coins_before := int(snap.equipment.coins)
	var claim := KnightPass.claim_quest(snap, "daily_clear_2", PASS_PATH, "2026-12-05", "W2970")
	assert_true(claim.get("ok", false))
	assert_eq(int(snap.equipment.coins), coins_before + 60)
	assert_eq(int(KnightPass.pass_status(PASS_PATH, "2026-12-05", "W2970").xp), 40)

	# Double claim must fail closed.
	assert_false(KnightPass.claim_quest(snap, "daily_clear_2", PASS_PATH, "2026-12-05", "W2970").get("ok", false))

	# Next UTC day resets daily progress while preserving weekly progress (2/10).
	var st_next := KnightPass.quest_statuses(PASS_PATH, "2026-12-06", "W2970")
	assert_eq(int(st_next.daily[0].current), 0)
	assert_false(bool(st_next.daily[0].claimed))
	assert_eq(int(st_next.weekly[0].current), 2)


func test_knights_pass_30_tiers_golden_unlock_and_skin_grants() -> void:
	var snap := {"profile": GameState.profile.duplicate(true), "equipment": EquipmentInventory.defaults()}
	snap.equipment.gems = 100
	# Insufficient gems cannot unlock Golden Pass.
	var fail_gold := KnightPass.unlock_golden(snap, PASS_PATH, "2026-12-05", "W2970")
	assert_false(fail_gold.get("ok", false))
	assert_eq(str(fail_gold.reason), "insufficient_gems")

	snap.equipment.gems = 300
	var ok_gold := KnightPass.unlock_golden(snap, PASS_PATH, "2026-12-05", "W2970")
	assert_true(ok_gold.get("ok", false))
	assert_eq(int(snap.equipment.gems), 300 - KnightPass.GOLDEN_UNLOCK_GEMS)

	# Grant XP to reach Tier 30 (3,000 XP) and claim Free Tier 15 + Golden Tier 30.
	KnightPass.grant_xp(3000, PASS_PATH, "2026-12-05", "W2970")
	var pst := KnightPass.pass_status(PASS_PATH, "2026-12-05", "W2970")
	assert_eq(int(pst.tier), 30)
	assert_true(bool(pst.golden))

	var r15 := KnightPass.claim_tier(snap, 15, "free", PASS_PATH, WARDROBE_PATH, "2026-12-05", "W2970")
	assert_true(r15.get("ok", false))
	assert_true(WardrobeService.owns("royal_coronation", WARDROBE_PATH), "Tier 15 Free must unlock Royal Coronation skin")

	var r30 := KnightPass.claim_tier(snap, 30, "golden", PASS_PATH, WARDROBE_PATH, "2026-12-05", "W2970")
	assert_true(r30.get("ok", false))
	assert_true(WardrobeService.owns("starlight_astral", WARDROBE_PATH), "Tier 30 Golden must unlock Astral Crown skin")


func test_wardrobe_unlock_equip_and_class_select_ui() -> void:
	assert_eq(WardrobeService.equipped_skin(&"knight", WARDROBE_PATH), "default")
	assert_eq(WardrobeService.visual_tint(&"knight", WARDROBE_PATH), Color.WHITE)
	assert_false(WardrobeService.equip_skin(&"knight", "sakura_samurai", WARDROBE_PATH).get("ok", false))

	var snap := {"profile": GameState.profile.duplicate(true), "equipment": EquipmentInventory.defaults()}
	snap.equipment.gems = 250
	var res := WardrobeService.unlock_skin(snap, "sakura_samurai", WARDROBE_PATH)
	assert_true(res.get("ok", false))
	assert_eq(int(snap.equipment.gems), 10)
	assert_true(WardrobeService.equip_skin(&"knight", "sakura_samurai", WARDROBE_PATH).get("ok", false))
	assert_eq(WardrobeService.equipped_skin(&"knight", WARDROBE_PATH), "sakura_samurai")
	assert_ne(WardrobeService.visual_tint(&"knight", WARDROBE_PATH), Color.WHITE)

	var picker := HeroClassSelect.new()
	picker.wardrobe_state_path = WARDROBE_PATH
	add_child(picker)
	_nodes.append(picker)
	await wait_frames(2)
	var sakura_btn := picker.find_child("Skin_sakura_samurai", true, false) as Button
	assert_not_null(sakura_btn, "HeroClassSelect must render Wardrobe skin chip")
	assert_true(sakura_btn.text.begins_with("✓"))


func test_platform_analytics_consent_gate_and_ring_buffer() -> void:
	var analytics := PlatformAnalytics.new()
	add_child(analytics)
	_nodes.append(analytics)
	assert_false(PlatformAnalytics.ENABLED)
	assert_false(analytics.has_consent())

	# Without consent, events are NOT buffered or persisted.
	analytics.log_event(&"stage_start", {"chapter": 1})
	assert_eq(analytics.recent_events().size(), 0)

	# With consent, structured PII-free events buffer and persist locally.
	analytics.set_consent(true)
	analytics.log_event(&"stage_complete", {"chapter": 1, "level": 4})
	analytics.log_event(&"shop_view", {"tab": "featured"})
	assert_eq(analytics.recent_events().size(), 2)
	assert_eq(int(analytics.funnel_counts().get("stage_complete", 0)), 1)
	assert_true(FileAccess.file_exists(PlatformAnalytics.QUEUE_PATH))

	# Revoking consent immediately purges memory & disk queue (GDPR / ATT).
	analytics.set_consent(false)
	assert_eq(analytics.recent_events().size(), 0)
	assert_false(FileAccess.file_exists(PlatformAnalytics.QUEUE_PATH))


func test_cloud_save_bridge_verification_and_monotonic_conflict_merge() -> void:
	assert_false(CloudSaveBridge.LIVE_CLOUD_ENABLED)
	assert_false(CloudSaveBridge.is_available(null))

	var local_data := {
		"chapters_cleared": 2,
		"snacks": 40,
		"equipment": {"coins": 500, "gems": 120, "shards": 15, "owned": {"training_sword": 3}},
		"profile": {
			"hero_shards": 20,
			"journey": {"seen_stages": ["1-1", "1-2"]},
			"commerce": {"entitlements": {"remove_ads": true, "growth_fund": false, "heroes": ["moon_sage"]}},
		},
	}
	var remote_data := {
		"chapters_cleared": 4,
		"snacks": 90,
		"equipment": {"coins": 300, "gems": 260, "shards": 10, "owned": {"training_sword": 2, "sunblade": 5}},
		"profile": {
			"hero_shards": 35,
			"journey": {"seen_stages": ["1-1", "2-1", "3-6"]},
			"commerce": {"entitlements": {"remove_ads": false, "growth_fund": true, "heroes": ["forest_ranger"]}},
		},
	}
	var env_local := CloudSaveBridge.pack_envelope(local_data, 1000)
	var env_remote := CloudSaveBridge.pack_envelope(remote_data, 900)
	assert_true(CloudSaveBridge.verify_envelope(env_local))

	# Tampered checksum must be rejected cleanly.
	var tampered := env_remote.duplicate(true)
	tampered.payload.equipment.gems = 999999
	assert_false(CloudSaveBridge.verify_envelope(tampered))

	var merged := CloudSaveBridge.resolve_conflict(env_local, env_remote)
	assert_true(merged.get("ok", false))
	var p: Dictionary = merged.envelope.payload
	assert_eq(int(p.chapters_cleared), 4)
	assert_eq(int(p.equipment.coins), 500)
	assert_eq(int(p.equipment.gems), 260)
	assert_eq(int(p.equipment.owned.training_sword), 3)
	assert_eq(int(p.equipment.owned.sunblade), 5)
	assert_true(bool(p.profile.commerce.entitlements.remove_ads), "Paid remove_ads must never be lost in merge")
	assert_true(bool(p.profile.commerce.entitlements.growth_fund), "Paid growth_fund must never be lost in merge")
	assert_true((p.profile.commerce.entitlements.heroes as Array).has("moon_sage"))
	assert_true((p.profile.commerce.entitlements.heroes as Array).has("forest_ranger"))
	assert_eq((p.profile.journey.seen_stages as Array).size(), 4)


func test_journey_panel_three_tabs_render_and_claim_cleanly() -> void:
	KnightPass.record_event(&"camp_minigame", 1, PASS_PATH, "2026-12-05", "W2970")
	KnightPass.grant_xp(120, PASS_PATH, "2026-12-05", "W2970")

	var panel := JourneyPanel.new()
	panel.state_path = RETENTION_PATH
	panel.pass_state_path = PASS_PATH
	panel.wardrobe_state_path = WARDROBE_PATH
	panel.day_override = "2026-12-05"
	panel.week_override = "W2970"
	add_child(panel)
	_nodes.append(panel)
	await wait_frames(2)

	panel.select_tab("quests")
	await wait_frames(2)
	var q_btn := panel.find_child("ClaimQuest_daily_camp_1", true, false) as Button
	assert_not_null(q_btn)
	assert_false(q_btn.disabled)
	q_btn.pressed.emit()
	await wait_frames(2)
	assert_eq(int(KnightPass.pass_status(PASS_PATH, "2026-12-05", "W2970").xp), 150)

	panel.select_tab("pass")
	await wait_frames(2)
	var p_btn := panel.find_child("ClaimPass_free_1", true, false) as Button
	assert_not_null(p_btn)
	assert_false(p_btn.disabled)
	p_btn.pressed.emit()
	await wait_frames(2)
	assert_true((KnightPass.pass_status(PASS_PATH, "2026-12-05", "W2970").free_claimed as Array).has(1))
