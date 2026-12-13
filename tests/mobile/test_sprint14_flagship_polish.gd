extends TestCase
## Sprint 14 Flagship App Store Polish Verification Suite:
## - ControlsConfig (colorblind_safe, compact_hud, high_refresh) persistence
## - DisplayProfile 120Hz ProMotion & iPad aspect detection
## - Haptics semantic CoreHaptics signatures & scaled tension pulses
## - Sfx pentatonic XP pickup cascade & combo milestone harmonic climb
## - GameCenterService 30 achievements, 2 leaderboards, fail-closed flush, offline sync
## - AchievementToast HUD queue & display
## - AttackTelegraph colorblind-safe mode + CombatReadout compact HUD hiding idle hints
## - UiKit.force_touch_hints mobile-only override
## - ExcaliburPullOverlay progressive milestone ticks + trophy unlock
## - PurchaseSettings accessibility toggles & JourneyPanel Trophies 4th tab

const TEST_CTRL_PATH := "user://test_sprint14_controls.cfg"
const TEST_GC_PATH := "user://test_sprint14_gc.cfg"


func before_each() -> void:
	_cleanup()
	ControlsConfig.reset_cache()
	Haptics.reset_for_tests()
	GameCenterService.clear_listeners()
	UiKit.force_touch_hints = false
	GameState.sound_on = true
	GameState.haptics_on = true


func after_each() -> void:
	UiKit.force_touch_hints = false
	ControlsConfig.reset_cache()
	GameCenterService.clear_listeners()
	_cleanup()


func _cleanup() -> void:
	for p in [TEST_CTRL_PATH, TEST_GC_PATH]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func test_controls_config_accessibility_and_refresh_persistence() -> void:
	assert_false(ControlsConfig.colorblind_safe(TEST_CTRL_PATH), "colorblind defaults off")
	assert_false(ControlsConfig.compact_hud(TEST_CTRL_PATH), "compact_hud defaults off")
	assert_true(ControlsConfig.high_refresh(TEST_CTRL_PATH), "high_refresh defaults on")
	assert_true(ControlsConfig.set_colorblind_safe(true, TEST_CTRL_PATH))
	assert_true(ControlsConfig.set_compact_hud(true, TEST_CTRL_PATH))
	assert_true(ControlsConfig.set_high_refresh(false, TEST_CTRL_PATH))
	assert_true(ControlsConfig.colorblind_safe(TEST_CTRL_PATH))
	assert_true(ControlsConfig.compact_hud(TEST_CTRL_PATH))
	assert_false(ControlsConfig.high_refresh(TEST_CTRL_PATH))


func test_display_profile_promotion_and_tablet_detection() -> void:
	assert_true(DisplayProfile.supports_promotion(120.0))
	assert_false(DisplayProfile.supports_promotion(60.0))
	assert_eq(DisplayProfile.recommended_fps_cap(true, 120.0), 120)
	assert_eq(DisplayProfile.recommended_fps_cap(false, 120.0), 60)
	assert_eq(DisplayProfile.recommended_fps_cap(true, 60.0), 60)
	assert_true(DisplayProfile.is_tablet_aspect(Vector2(1024, 1366)), "iPad 3:4 detected as tablet")
	assert_false(DisplayProfile.is_tablet_aspect(Vector2(390, 844)), "iPhone 19.5:9 detected as phone")


func test_haptics_semantic_profiles_and_scaling() -> void:
	Haptics.play_scaled(&"excalibur_tick", 0.5)
	assert_eq(Haptics.last_kind, &"excalibur_tick")
	assert_true(Haptics.last_amplitude < 0.4, "Low pull tension scales amplitude down")
	Haptics.reset_for_tests()
	Haptics.play(&"excalibur_burst")
	assert_eq(Haptics.last_kind, &"excalibur_burst")
	assert_eq(Haptics.last_amplitude, 1.0)
	Haptics.reset_for_tests()
	Haptics.play(&"achievement")
	assert_eq(Haptics.last_kind, &"achievement")


func test_sfx_pentatonic_pickup_and_combo_escalation() -> void:
	var p1 := Sfx.play_pickup_cascade()
	var p2 := Sfx.play_pickup_cascade()
	assert_true(p2 > p1, "Consecutive XP pickups ascend pentatonic scale")
	var c1 := Sfx.play_combo_milestone(5)
	var c2 := Sfx.play_combo_milestone(20)
	assert_true(c2 > c1, "Higher combo milestones climb harmonic pitch")
	Sfx.play_fanfare(&"synergy")
	assert_eq(Sfx.last_fanfare, &"synergy")
	Sfx.play_fanfare(&"achievement")
	assert_eq(Sfx.last_fanfare, &"achievement")


func test_game_center_30_achievements_fail_closed_and_sync() -> void:
	assert_false(GameCenterService.LIVE_GAME_CENTER_ENABLED, "Game Center must stay fail-closed before release")
	assert_eq(GameCenterService.ACHIEVEMENTS.size(), 30, "Exactly 30 curated achievements")
	assert_eq(GameCenterService.LEADERBOARDS.size(), 2, "Weekly and All-Time Endless leaderboards")
	assert_false(GameCenterService.is_live_available(self))

	var res := GameCenterService.unlock("combo_10", TEST_GC_PATH, 1700000000)
	assert_true(bool(res.ok) and bool(res.newly_unlocked))
	var dup := GameCenterService.unlock("combo_10", TEST_GC_PATH, 1700000005)
	assert_true(bool(dup.ok) and not bool(dup.newly_unlocked), "Duplicate unlock is idempotent")

	var flush := GameCenterService.flush_pending(self, TEST_GC_PATH)
	assert_false(bool(flush.ok), "Fail-closed flush refuses live calls when disabled")
	assert_eq(int(flush.pending), 1, "Offline unlock stays queued for launch sync")

	var score := GameCenterService.submit_score("endless_weekly", 18, TEST_GC_PATH)
	assert_eq(int(score.best), 18)
	assert_true(bool(score.improved))

	var backfilled := GameCenterService.sync_from_state(2, 12, TEST_GC_PATH)
	assert_true(backfilled >= 6, "Sync backfills chapters, bosses, and endless milestones")
	var sum := GameCenterService.summary(TEST_GC_PATH)
	assert_true(int(sum.unlocked_count) >= 7)
	assert_true(int(sum.earned_points) > 0)


func test_ui_kit_touch_override_and_compact_hud_behavior() -> void:
	UiKit.force_touch_hints = true
	assert_false(UiKit.uses_keyboard_hints(), "force_touch_hints forces authentic mobile labels")
	UiKit.force_touch_hints = false

	var readout := CombatReadout.new()
	add_child(readout)
	await wait_frames(1)
	ControlsConfig.set_compact_hud(true)
	readout._on_status({
		"hero": &"knight", "phase": &"ready", "attack_left": 0.0, "attack_total": 0.5,
		"warning_count": 0, "locked_warning_count": 0, "roll": &"absent",
	})
	assert_false(readout.visible, "Compact HUD hides idle static combat readout")
	readout._on_status({
		"hero": &"knight", "phase": &"ready", "attack_left": 0.0, "attack_total": 0.5,
		"warning_count": 1, "locked_warning_count": 1, "roll": &"absent",
	})
	assert_true(readout.visible, "Compact HUD still surfaces active danger warnings")
	ControlsConfig.set_compact_hud(false)
	readout.queue_free()
	await wait_frames(1)


func test_achievement_toast_and_excalibur_unlock() -> void:
	var toast := AchievementToast.new()
	add_child(toast)
	await wait_frames(1)
	assert_false(toast.is_showing())
	toast.enqueue(GameCenterService.spec_for("excalibur_drawn"))
	assert_true(toast.is_showing(), "Toast appears when achievement unlocks")
	toast.queue_free()

	var pull := ExcaliburPullOverlay.new()
	pull.achievement_state_path = TEST_GC_PATH
	add_child(pull)
	await wait_frames(1)
	for _i in 5:
		pull.apply_pull_step(ExcaliburPullOverlay.TAP_GAIN)
	assert_true(GameCenterService.is_unlocked("excalibur_drawn", TEST_GC_PATH), "Pulling Excalibur unlocks its trophy")
	pull.queue_free()
	await wait_frames(1)


func test_settings_a11y_toggles_and_journey_trophies_tab() -> void:
	var store := CommerceMockSaveStore.new()
	store.delete()
	var svc := PurchaseService.new(
		store,
		func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment},
		func(_data: Dictionary) -> void: pass
	)
	var settings := PurchaseSettings.new()
	settings.service = svc
	settings.controls_path = TEST_CTRL_PATH
	add_child(settings)
	await wait_frames(1)
	assert_not_null(settings.colorblind_button, "Colorblind toggle present in settings")
	assert_not_null(settings.compact_hud_button, "Compact HUD toggle present in settings")
	assert_not_null(settings.high_refresh_button, "120Hz toggle present in settings")
	settings._toggle_colorblind()
	assert_true(ControlsConfig.colorblind_safe(TEST_CTRL_PATH))
	settings.queue_free()

	var jp := JourneyPanel.new()
	jp.gc_state_path = TEST_GC_PATH
	add_child(jp)
	await wait_frames(1)
	jp.select_tab("trophies")
	await wait_frames(1)
	assert_eq(jp.active_tab, "trophies")
	assert_not_null(jp.find_child("TrophiesHeaderCard", true, false), "Trophies tab renders Game Center summary")
	assert_not_null(jp.find_child("Ach_excalibur_drawn", true, false), "Trophies tab lists Excalibur achievement")
	jp.queue_free()
	await wait_frames(1)
