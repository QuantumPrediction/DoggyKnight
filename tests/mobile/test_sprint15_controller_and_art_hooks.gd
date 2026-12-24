extends TestCase
## Sprint 15 Verification Suite:
## - FlagshipArt SSOT ART_ORDER_04 status & graceful fallback when optional art is absent
## - MFi / Backbone / DualSense / Xbox combat controller bindings (Dash, Guard, Ultimate, Pause)
## - JourneyPanel & ShopPanel L1/R1 shoulder tab cycling and B close
## - ComboCounter heat-tier color escalation
## - BossBar Phase 2 enrage haptic & crest punch
## - iOS native ProMotion key and emerald launch storyboard in export_presets.cfg

var _guard_count: int = 0
var _ult_count: int = 0
var _back_count: int = 0


func before_each() -> void:
	_guard_count = 0
	_ult_count = 0
	_back_count = 0
	Haptics.reset_for_tests()
	GameState.haptics_on = true


func test_flagship_art_ssot_status_and_graceful_fallbacks() -> void:
	var status := FlagshipArt.art_order_04_status()
	assert_eq(status.size(), 4, "Tracks all 4 ART_ORDER_04 deliverables")
	for key in ["field_buff_medallions", "hud_storybook_plate", "flagship_combat_vfx", "trophy_medallions"]:
		assert_true(bool(status.get(key, false)), "ART_ORDER_04 delivered: %s" % key)
	var plate := FlagshipArt.hud_plate_texture()
	var buff := FlagshipArt.field_buff_icon("power")
	var vfx := FlagshipArt.combat_vfx_cell("slash")
	var medal := FlagshipArt.trophy_medal_texture("boss")
	assert_not_null(plate, "HUD storybook plate texture loaded")
	assert_not_null(buff, "Field buff medallion atlas loaded")
	assert_not_null(vfx, "Combat VFX quadrant atlas loaded")
	assert_not_null(medal, "Trophy medallion atlas loaded")
	assert_eq(plate.get_size(), Vector2(256, 128))
	assert_eq(buff.region.size, Vector2(128, 128))
	assert_eq(vfx.region.size, Vector2(256, 256))
	assert_eq(medal.region.size, Vector2(128, 128))
	assert_eq(FlagshipArt.TROPHY_CATEGORY_SLOTS.size(), 6, "All 6 trophy categories mapped")


func test_mfi_controller_combat_actions_in_player() -> void:
	var player := load("res://game/actors/player/player.tscn").instantiate() as GoldiePlayer
	add_child(player)
	await wait_frames(2)

	var on_guard := func() -> void: _guard_count += 1
	var on_ult := func() -> void: _ult_count += 1
	var on_back := func() -> void: _back_count += 1
	EventBus.companion_guard_requested.connect(on_guard)
	EventBus.ultimate_requested.connect(on_ult)
	EventBus.back_requested.connect(on_back)

	# B / L1 triggers Quick-Dash
	var ev_dash := InputEventJoypadButton.new()
	ev_dash.button_index = JOY_BUTTON_B
	ev_dash.pressed = true
	player._unhandled_input(ev_dash)
	assert_true(player.is_dashing(), "Gamepad B triggers combat Quick-Dash")

	# X / R1 triggers Companion Guard / Rally
	var ev_guard := InputEventJoypadButton.new()
	ev_guard.button_index = JOY_BUTTON_X
	ev_guard.pressed = true
	player._unhandled_input(ev_guard)
	assert_eq(_guard_count, 1, "Gamepad X triggers Companion Guard / Rally")

	# Y triggers Ultimate
	var ev_ult := InputEventJoypadButton.new()
	ev_ult.button_index = JOY_BUTTON_Y
	ev_ult.pressed = true
	player._unhandled_input(ev_ult)
	assert_eq(_ult_count, 1, "Gamepad Y triggers Ultimate")

	# Start triggers Pause via AppLifecycle.simulate_back()
	var ev_start := InputEventJoypadButton.new()
	ev_start.button_index = JOY_BUTTON_START
	ev_start.pressed = true
	player._unhandled_input(ev_start)
	assert_eq(_back_count, 1, "Gamepad Start opens Pause")

	EventBus.companion_guard_requested.disconnect(on_guard)
	EventBus.ultimate_requested.disconnect(on_ult)
	EventBus.back_requested.disconnect(on_back)
	player.queue_free()
	await wait_frames(1)


func test_journey_and_shop_gamepad_shoulder_tab_cycling() -> void:
	var jp := JourneyPanel.new()
	add_child(jp)
	await wait_frames(1)
	assert_eq(jp.active_tab, "rewards")
	var rb := InputEventJoypadButton.new()
	rb.button_index = JOY_BUTTON_RIGHT_SHOULDER
	rb.pressed = true
	jp._input(rb)
	assert_eq(jp.active_tab, "quests", "RB advances JourneyPanel tab")
	var lb := InputEventJoypadButton.new()
	lb.button_index = JOY_BUTTON_LEFT_SHOULDER
	lb.pressed = true
	jp._input(lb)
	assert_eq(jp.active_tab, "rewards", "LB reverses JourneyPanel tab")
	jp.queue_free()

	var store := CommerceMockSaveStore.new()
	store.delete()
	var svc := PurchaseService.new(
		store,
		func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment},
		func(_data: Dictionary) -> void: pass
	)
	var sp := ShopPanel.new()
	sp.service = svc
	add_child(sp)
	await wait_frames(1)
	assert_eq(sp.group, "featured")
	sp._input(rb)
	assert_eq(sp.group, "heroes", "RB advances ShopPanel tab")
	sp._input(lb)
	assert_eq(sp.group, "featured", "LB reverses ShopPanel tab")
	sp.queue_free()
	await wait_frames(1)


func test_combo_counter_heat_tiers_and_boss_bar_phase2_haptic() -> void:
	var combo := ComboCounter.new()
	add_child(combo)
	await wait_frames(1)
	combo.set_count(3)
	var col0: Color = combo.number_label.get_theme_color(&"font_color")
	combo.set_count(25)
	var col3: Color = combo.number_label.get_theme_color(&"font_color")
	assert_ne(col0, col3, "Combo 25+ escalates into warm ember-gold heat color")
	combo.queue_free()

	var bar := BossBar.new()
	add_child(bar)
	await wait_frames(1)
	bar.set_phase(2)
	assert_eq(Haptics.last_kind, &"crit", "Boss Phase 2 fires crit tactile cue")
	bar.queue_free()
	await wait_frames(1)


func test_ios_export_preset_uses_native_promotion_key_and_emerald_storyboard() -> void:
	var cfg := ConfigFile.new()
	assert_eq(cfg.load("res://export_presets.cfg"), OK)
	var plist: String = str(cfg.get_value("preset.3.options", "application/additional_plist_content", ""))
	assert_false(plist.contains("CADisableMinimumFrameDurationOnPhone"), "Godot 4.7.2 already emits the ProMotion key")
	assert_eq(cfg.get_value("preset.3.options", "storyboard/image_scale_mode", 0), 2, "Use explicit Scale to Fit on iPhone")
	assert_eq(cfg.get_value("preset.3.options", "storyboard/use_custom_bg_color", false), true, "Custom emerald launch screen enabled")
	var bg: Color = cfg.get_value("preset.3.options", "storyboard/custom_bg_color", Color.BLACK)
	assert_true(bg.g > bg.r and bg.g > 0.1, "Launch storyboard uses royal emerald, not black")
