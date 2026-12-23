extends TestCase
## Sprint 11 (v1.0.0-rc3) Wave 2 P1 Engineering Verification:
## 1. Universal Active Quick-Dash + Perfect Dodge Counter + DashControl HUD layout (right & left handed).
## 2. All-4-Companion Round Table Rally (Bedivere + Lancelot + Tristan + Gawain).
## 3. EndlessSeason Weekly Rotating Mutators + Wave-Milestone Chests + JourneyPanel UI flow.
## 4. Real Visual Storybook Victory Share Card PNG export + RoundTableHeroes auto-wire loader.

const TEST_ENDLESS_PATH := "user://test_sprint11_endless.cfg"
const TEST_SHARE_PNG := "user://test_sprint11_share_card.png"
const TEST_RT_MANIFEST := "user://test_sprint11_rt_manifest.json"
const TEST_RT_PNG := "user://test_sprint11_lancelot.png"
const ARENA_SCENE := preload("res://game/combat/arena.tscn")
const HUD_SCENE := preload("res://ui/hud/hud.tscn")
const RESULTS_SCRIPT := preload("res://ui/screens/results.gd")
const SCARECROW_SCENE := preload("res://game/actors/enemies/scarecrow_elite.tscn")
const SCARECROW_DATA := preload("res://data/enemies/scarecrow_elite.tres")


func _cleanup() -> void:
	for p in [TEST_ENDLESS_PATH, TEST_SHARE_PNG, TEST_RT_MANIFEST, TEST_RT_PNG]:
		var abs_p := ProjectSettings.globalize_path(p)
		if FileAccess.file_exists(abs_p):
			DirAccess.remove_absolute(abs_p)
	ControlsConfig.reset_cache()
	RoundTableHeroes.clear_cache()
	GameState.mode = &"story"
	GameState.active_tricks.clear()
	GameState.select_character(&"golden_knight")


func before_each() -> void:
	_cleanup()


func after_each() -> void:
	_cleanup()


func test_active_quick_dash_and_perfect_dodge_counter() -> void:
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	var player := arena.get_player() as GoldiePlayer
	assert_not_null(player, "Arena spawns GoldiePlayer")
	player.global_position = Vector2(70, 180)
	player.facing = Vector2.RIGHT
	GameState.vigor = GameState.player_stats.max_vigor
	var start_vigor := GameState.vigor
	var start_loyalty := player.loyalty
	var start_x := player.global_position.x

	assert_true(player.request_dash(), "Quick-dash succeeds when ready")
	assert_eq(player.dash_count, 1)
	assert_true(player.is_dashing(), "Player enters active dash state")
	assert_false(player.request_dash(), "Second dash rejected while active/on cooldown")

	# Incoming damage during dash invulnerability triggers Perfect Dodge Counter instead of hurting player.
	player.take_damage(18)
	assert_eq(GameState.vigor, start_vigor, "Perfect Dodge negates incoming damage")
	assert_eq(player.perfect_dodge_count, 1, "Perfect Dodge counter increments once per dash")
	assert_true(player.loyalty >= start_loyalty + GoldiePlayer.PERFECT_DODGE_LOYALTY - 0.01, "Perfect Dodge grants +12 Loyalty")
	assert_true(player.equipment_combat.charged_left > 0.0, "Perfect Dodge charges +50% counter strike")
	assert_true(is_equal_approx(player.equipment_combat.charge_bonus, GoldiePlayer.PERFECT_DODGE_COUNTER_BONUS))

	# Second hit during same dash does not double-trigger Perfect Dodge.
	player.take_damage(18)
	assert_eq(player.perfect_dodge_count, 1, "Perfect Dodge triggers at most once per dash")

	await wait_frames(5)
	assert_true(player.global_position.x > start_x + 12.0, "Quick-dash bursts forward smoothly")

	# Roll trick synergy cuts dash cooldown cleanly.
	var base_cd := player.dash_cooldown_total()
	GameState.active_tricks.append(&"roll")
	assert_true(player.dash_cooldown_total() < base_cd, "Roll trick shortens Quick-Dash cooldown")
	remove_child(arena)
	arena.queue_free()
	await wait_frames(1)


func test_dash_control_layout_safe_area_and_left_hand_mirror() -> void:
	var hud := HUD_SCENE.instantiate() as Control
	add_child(hud)
	var dash_ctl: DashControl = hud.dash_control
	assert_not_null(dash_ctl, "HUD creates DashControl")
	assert_true(dash_ctl.button.is_in_group(&"ui_touch_blocker"), "DashButton blocks joystick touch")
	assert_false(dash_ctl.visible, "DashControl stays hidden until live player emits tactics")

	# Emitting live player tactics reveals DashControl cleanly.
	EventBus.player_tactics_changed.emit({
		"hero": &"knight", "phase": &"ready", "focus": 0.0, "character": {},
		"warning_count": 0, "locked_warning_count": 0, "focus_bonus": 1.0, "focus_seconds": 0.0,
		"roll": &"absent", "roll_left": 0.0, "roll_total": 1.0, "roll_active_left": 0.0, "roll_duration": 0.2,
		"dash_left": 0.0, "dash_total": 2.2, "dash_active": false,
		"attack_left": 0.0, "attack_total": 0.5,
	})
	assert_true(dash_ctl.visible, "DashControl becomes visible once player tactics arrive")
	assert_false(dash_ctl.button.disabled, "DashButton enabled when dash is ready")

	var safe := Rect2(0, 24, 180, 286)
	var game := Rect2(0, 0, 180, 320)
	ControlsConfig._left_handed = false
	ControlsConfig._cache_loaded = true
	hud.apply_layout(safe, game)
	var rh_rect := Rect2(dash_ctl.position, dash_ctl.size)
	assert_true(safe.encloses(rh_rect), "Right-handed DashControl fits inside safe rect")
	assert_false(rh_rect.intersects(Rect2(hud.ultimate_button.position, hud.ultimate_button.size)), "No overlap with UltimateButton")
	assert_false(rh_rect.intersects(Rect2(hud.companion_guard.position, hud.companion_guard.size)), "No overlap with CompanionGuard")

	ControlsConfig._left_handed = true
	hud.apply_layout(safe, game)
	var lh_rect := Rect2(dash_ctl.position, dash_ctl.size)
	assert_true(safe.encloses(lh_rect), "Left-handed DashControl fits inside safe rect")
	assert_true(lh_rect.position.x < rh_rect.position.x - 60.0, "DashControl mirrors to left thumb edge in left-handed mode")
	remove_child(hud)
	hud.queue_free()
	await wait_frames(1)


func test_round_table_all_four_companions_respond_to_rally() -> void:
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	var player := arena.get_player() as GoldiePlayer
	player.global_position = Vector2(90, 180)
	GameState.vigor = maxi(1, GameState.player_stats.max_vigor - 20)
	var vigor_before := GameState.vigor

	var enemy := SCARECROW_SCENE.instantiate() as EnemyBase
	enemy.setup(SCARECROW_DATA)
	arena.add_child(enemy)
	enemy.global_position = Vector2(130, 180)

	var lance := arena.spawn_companion(&"lancelot") as LancelotCompanion
	var tristan := arena.spawn_companion(&"tristan") as TristanCompanion
	var gawain := arena.spawn_companion(&"gawain") as GawainCompanion
	lance.global_position = Vector2(78, 175)
	tristan.global_position = Vector2(75, 195)
	gawain.global_position = Vector2(102, 172)
	await wait_frames(2)

	EventBus.companion_guard_requested.emit()
	assert_eq(lance.rally_commands, 1, "Lancelot answers Round Table Rally")
	assert_true(lance.is_dashing(), "Lancelot immediately launches Lance Charge on rally")
	assert_eq(tristan.rally_commands, 1, "Tristan answers Round Table Rally")
	assert_eq(tristan.rally_heals, 1, "Tristan plays restorative Harmony Chord")
	assert_eq(GameState.vigor, vigor_before + TristanCompanion.RALLY_HEAL, "Tristan rally heals player +5 Vigor")
	assert_eq(gawain.rally_commands, 1, "Gawain answers Round Table Rally")
	assert_true(gawain.is_slamming(), "Gawain immediately rushes/slams on rally")
	remove_child(arena)
	arena.queue_free()
	await wait_frames(1)


func test_endless_season_weekly_mutators_milestones_and_journey_ui() -> void:
	# 4 consecutive weeks rotate cleanly through all 4 distinct mutators.
	var seen: Array[StringName] = []
	for i in 4:
		var m := EndlessSeason.active_mutator("W%d" % (3000 + i))
		assert_false(seen.has(m.id), "Weekly mutator rotates cleanly across 4 weeks")
		seen.append(m.id)
	assert_eq(seen.size(), 4)

	# Recording wave 12 unlocks Wave 5 & Wave 10 chests in week W3001.
	assert_eq(EndlessSeason.record_wave(12, TEST_ENDLESS_PATH, "W3001"), 12)
	var st := EndlessSeason.status(TEST_ENDLESS_PATH, "W3001")
	assert_eq(int(st.claimable_count), 2, "Wave 12 unlocks both W5 and W10 chests")
	assert_true(EndlessSeason.has_claimable(TEST_ENDLESS_PATH, "W3001"))

	var snap := {
		"profile": GameState.profile.duplicate(true),
		"equipment": {"coins": 100, "gems": 50, "shards": 10, "owned": [], "equipped": {}},
	}
	var c5 := EndlessSeason.claim_milestone(snap, 5, TEST_ENDLESS_PATH, "W3001")
	assert_true(bool(c5.get("ok", false)), "Wave 5 chest claim succeeds")
	assert_eq(int(snap.equipment.coins), 250, "Wave 5 grants +150 Coins")
	assert_eq(int(snap.equipment.shards), 15, "Wave 5 grants +5 Star Iron")
	var dup5 := EndlessSeason.claim_milestone(snap, 5, TEST_ENDLESS_PATH, "W3001")
	assert_false(bool(dup5.get("ok", false)), "Wave 5 cannot be double-claimed")

	# JourneyPanel renders EndlessSeasonCard and claims W10 via button before week rollover.
	var panel := JourneyPanel.new()
	panel.endless_state_path = TEST_ENDLESS_PATH
	panel.week_override = "W3001"
	GameState.equipment = {"coins": 250, "gems": 50, "shards": 15, "owned": [], "equipped": {}}
	add_child(panel)
	await wait_frames(2)
	var card := panel.find_child("EndlessSeasonCard", true, false)
	var btn := panel.find_child("ClaimEndlessMilestoneButton", true, false) as Button
	assert_not_null(card, "JourneyPanel displays EndlessSeasonCard")
	assert_not_null(btn, "JourneyPanel displays ClaimEndlessMilestoneButton")
	assert_false(btn.disabled, "W10 chest is claimable in JourneyPanel")
	btn.pressed.emit()
	await wait_frames(2)
	assert_eq(int(GameState.equipment.gems), 70, "W10 chest grants +20 Gems via JourneyPanel")
	remove_child(panel)
	panel.queue_free()
	await wait_frames(1)

	# Week rollover resets weekly wave progress and claimed list cleanly.
	var st_next := EndlessSeason.status(TEST_ENDLESS_PATH, "W3002")
	assert_eq(int(st_next.best_wave), 0, "New UTC week resets weekly best wave")
	assert_eq(int(st_next.claimable_count), 0, "New UTC week clears prior claims")


func test_victory_share_card_png_and_round_table_heroes_loader() -> void:
	var res := RESULTS_SCRIPT.export_share_card_png(
		{"level_id": "1-6", "level_name": "LEVEL_1_6", "stars": 3, "time_sec": 74.5, "kills": 32},
		TEST_SHARE_PNG,
		&"golden_knight",
		"royal_coronation"
	)
	assert_true(bool(res.get("ok", false)), "Victory share card PNG export succeeds")
	assert_eq(res.get("size"), Vector2i(360, 480), "Share card uses 360x480 portrait aspect")
	assert_true(int(res.get("bytes", 0)) > 8000, "Exported PNG contains rich painted storybook art")
	var loaded := Image.load_from_file(str(res.get("path", "")))
	assert_not_null(loaded)
	assert_eq(loaded.get_size(), Vector2i(360, 480))
	assert_eq(loaded.get_format(), Image.FORMAT_RGB8, "Share card exports opaque RGB8 PNG")

	# ART_ORDER_03 Batch 2 (PR #62) has landed: verify live lancelot_shiba & tristan_corgi banners + portraits.
	RoundTableHeroes.clear_cache()
	assert_eq(Characters.IDS.size(), 6, "Characters.IDS launch roster invariant stays 6 while v1.1 breeds preview cleanly")
	assert_eq(RoundTableHeroes.available_heroes(), [&"lancelot_shiba", &"tristan_corgi"], "Both Round Table breeds load cleanly from art_round_table_heroes.json")
	for hid in [&"lancelot_shiba", &"tristan_corgi"]:
		assert_true(RoundTableHeroes.has_art(hid), "ART_ORDER_03 hero art exists: %s" % hid)
		var banner := RoundTableHeroes.banner_texture(hid)
		assert_not_null(banner, "Banner loads for %s" % hid)
		assert_eq(banner.get_size(), Vector2(1440, 810), "Banner resolves Plan B 2K 1440x810 for %s" % hid)
		var live_portrait := RoundTableHeroes.portrait_texture(hid) as AtlasTexture
		assert_not_null(live_portrait, "Atlas portrait loads for %s" % hid)
		var expected_crop := HdArt.scale_region(Rect2(104, 8, 240, 132), HdArt.LEGACY_PHASE_HERO_SIZE, banner)
		assert_almost_eq(live_portrait.region.size.x, expected_crop.size.x, 1.0, "Portrait width scales proportionally for %s" % hid)
		assert_almost_eq(live_portrait.region.size.y, expected_crop.size.y, 1.0, "Portrait height scales proportionally for %s" % hid)
		assert_true(Rect2(Vector2.ZERO, banner.get_size()).encloses(live_portrait.region), "Scaled portrait stays inside 2K banner for %s" % hid)

	# Verify JourneyPanel surfaces RoundTableShowcaseCard with both painted banners.
	var rt_panel := JourneyPanel.new()
	add_child(rt_panel)
	await wait_frames(2)
	assert_not_null(rt_panel.find_child("RoundTableShowcaseCard", true, false), "JourneyPanel renders RoundTableShowcaseCard")
	assert_not_null(rt_panel.find_child("RtBanner_lancelot_shiba", true, false), "JourneyPanel renders Lancelot banner")
	assert_not_null(rt_panel.find_child("RtBanner_tristan_corgi", true, false), "JourneyPanel renders Tristan banner")
	remove_child(rt_panel)
	rt_panel.queue_free()
	await wait_frames(1)

	# Custom manifest override path still resolves isolated user:// assets cleanly.
	var dummy := Image.create(512, 256, false, Image.FORMAT_RGB8)
	dummy.fill(Color("225566"))
	dummy.save_png(ProjectSettings.globalize_path(TEST_RT_PNG))
	var f := FileAccess.open(ProjectSettings.globalize_path(TEST_RT_MANIFEST), FileAccess.WRITE)
	f.store_string(JSON.stringify({
		"assets": [{
			"character_id": "lancelot_shiba",
			"repository_path": TEST_RT_PNG,
			"portrait_xywh_in_asset": [80, 10, 200, 120],
		}]
	}))
	f.close()
	assert_true(RoundTableHeroes.has_art(&"lancelot_shiba", TEST_RT_MANIFEST))
	assert_eq(RoundTableHeroes.portrait_region(&"lancelot_shiba", TEST_RT_MANIFEST), Rect2(80, 10, 200, 120))
	var portrait := RoundTableHeroes.portrait_texture(&"lancelot_shiba", TEST_RT_MANIFEST)
	assert_not_null(portrait, "RoundTableHeroes auto-wires AtlasTexture portrait from custom manifest")
