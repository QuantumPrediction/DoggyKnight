extends Node
## Live OpenGL visual audit capture (Dual-AI Protocol Iron Law #3).
## Captures AFTER frames matching BEFORE baseline for side-by-side comparison.
## Usage: xvfb-run -a godot --path . --rendering-driver opengl3 --audio-driver Dummy res://tools/visual_audit_capture.tscn

const OUT_DIR := "res://docs/validation/dual-ai-foundation/frames"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_run.call_deferred()


func _set_window(sz: Vector2i, notch: bool) -> void:
	get_tree().root.size = sz
	SafeArea.simulate_notch = notch
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame


func _snap(filename: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_tree().root.get_texture().get_image()
	var full := ProjectSettings.globalize_path(OUT_DIR + "/" + filename)
	var err := img.save_png(full)
	print("CAPTURED ", filename, " (", img.get_width(), "x", img.get_height(), ") err=", err)


func _run() -> void:
	GameState.profile = ProfileState.defaults()
	GameState.profile.journey.seen_stages = ["1-1", "1-2", "1-3"]
	GameState.profile.journey.target_character = "moon_sage"
	GameState.profile.hero_shards = 10
	GameState.equipment = EquipmentInventory.defaults()
	GameState.equipment.coins = 480
	GameState.equipment.gems = 620
	GameState.equipment.shards = 24
	GameState.chapters_cleared = 1

	var store := CommerceMockSaveStore.new()
	store.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()
	var service := PurchaseService.new(
		store,
		func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment},
		func(data: Dictionary) -> void:
			GameState.profile = data.profile
			GameState.equipment = data.equipment
	)

	# 1. Royal Shop — Featured (Golden Retriever merchant + commerce badges!)
	await _set_window(Vector2i(360, 640), false)
	var shop := ShopPanel.new()
	shop.service = service
	add_child(shop)
	await _snap("shop_featured_360x640.png")

	# 1b. Royal Shop — Starter Bundle detail (pack_starter_bundle.webp)
	shop.show_product("starter_pack")
	await _snap("shop_starter_detail_360x640.png")

	# 2. Royal Shop — Growth Fund visual track (growth_fund_banner.webp)
	shop.select_group("growth")
	await _snap("shop_growth_360x640.png")

	# 3. Royal Shop — Currency & Forge Exchange (gems_tiers_sheet + forge badge)
	shop.select_group("currency")
	await _snap("shop_currency_forge_360x640.png")
	shop._scroll.scroll_vertical = 175
	await _snap("shop_forge_cards_360x640.png")

	# 4. Royal Shop — 540x960 & Notched iPhone 15 (390x844)
	shop.select_group("featured")
	await _set_window(Vector2i(540, 960), false)
	shop._layout()
	await _snap("shop_featured_540x960.png")
	await _set_window(Vector2i(390, 844), true)
	shop._layout()
	await _snap("shop_featured_390x844_notch.png")
	shop.queue_free()
	await get_tree().process_frame

	# 5. 6-Character Select — verify all 3 Art Order 01 hero banners at 360x640 & 540x960
	await _set_window(Vector2i(540, 960), false)
	var picker := HeroClassSelect.new()
	picker.mock_allowed = true
	add_child(picker)
	picker.select(&"shield_warden")
	await _snap("class_select_shield_warden_540x960.png")
	await _set_window(Vector2i(360, 640), false)
	picker._layout()
	picker.select(&"storm_weaver")
	await _snap("class_select_storm_weaver_360x640.png")
	picker.select(&"dawn_knight")
	await _snap("class_select_360x640.png")
	picker.queue_free()
	await get_tree().process_frame

	# 6. Results 1-6 (verify zero green star bleed & unclipped 55s goal)
	var res := preload("res://ui/screens/results.tscn").instantiate() as Control
	add_child(res)
	res.call("setup", {
		"level_id": &"1-6",
		"level_name": "LEVEL_1_6",
		"chapter": 1,
		"victory": true,
		"time_sec": 62.4,
		"kills": 18,
		"hero_level": 5,
		"tricks": [],
		"stars": 2,
		"star_goals": [
			{"key": "STAR_CLEAR", "met": true},
			{"key": "UI_STAR_TIME", "met": false, "value": 55, "text": "55 秒內過關"},
			{"key": "UI_STAR_DAMAGE", "met": true, "value": 30, "text": "受傷不超過 30"},
		],
		"level_index": 5,
		"level_count": 6,
		"is_final": true,
	})
	await get_tree().create_timer(0.1).timeout
	await _snap("results_1_6_360x640.png")
	res.queue_free()
	await get_tree().process_frame

	# 7. Failure 1-4
	var failure := preload("res://ui/screens/failure.tscn").instantiate() as Control
	add_child(failure)
	failure.call("setup", {
		"level_id": &"1-4",
		"level_name": "LEVEL_1_4",
		"chapter": 1,
		"time_sec": 54.0,
		"kills": 14,
		"waves_cleared": 2,
		"waves_total": 3,
		"can_revive": true,
		"revive_cost": 35,
	})
	await _snap("failure_screen_360x640.png")
	failure.queue_free()
	await get_tree().process_frame

	# 8. Armory (compact filter header)
	var armory := EquipmentScreen.new()
	add_child(armory)
	await _snap("armory_360x640.png")
	armory.queue_free()
	await get_tree().process_frame

	# 9. Camp (grounded Merlin + glowing heart, no white box)
	var camp := preload("res://game/camp/camp.tscn").instantiate()
	add_child(camp)
	await get_tree().process_frame
	await _snap("camp_360x640.png")
	camp.queue_free()
	await get_tree().process_frame

	# 10. Live 1-4 Battle HUD
	GameState.hero_class = &"knight"
	GameState.reset_run()
	var bg := TextureRect.new()
	bg.texture = StoryArt.world(1, 3)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var hud := preload("res://ui/hud/hud.tscn").instantiate() as Control
	add_child(hud)
	hud.call("show_guard_lesson")
	EventBus.vigor_changed.emit(78, 100)
	EventBus.exp_changed.emit(6, 10)
	EventBus.loyalty_changed.emit(100.0, 100.0)
	EventBus.snacks_changed.emit(42)
	EventBus.companion_guard_state.emit(&"ready", 0.0, 0.0)
	EventBus.player_tactics_changed.emit({
		"hero": &"knight", "phase": &"ready", "attack_left": 0.0, "attack_total": 0.5,
		"roll": &"ready", "roll_left": 0.0, "roll_active_left": 0.0,
		"focus": 0.0, "focus_bonus": 1.0, "warning_count": 1, "locked_warning_count": 1,
	})
	await _snap("hud_1_4_guard_360x640.png")
	hud.queue_free()
	bg.queue_free()
	await get_tree().process_frame

	# 11. Sprint 2: Live CombatArena with Ch.1 Hay Bale + Supply Crate props
	await _set_window(Vector2i(360, 640), false)
	var arena1 := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(arena1)
	arena1.set_background(load("res://assets/backgrounds/meadow.tscn") as PackedScene)
	arena1.setup_stage_props(1, 0)
	await _snap("arena_props_ch1_360x640.png")
	arena1.queue_free()
	await get_tree().process_frame

	# 12. Sprint 2: Live CombatArena Ch.3 Room 3 with Ice Crystal + Healing Fountain
	var arena3 := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(arena3)
	arena3.setup_stage_props(3, 2)
	await _snap("arena_props_ch3_fountain_360x640.png")
	arena3.queue_free()
	await get_tree().process_frame

	# 13. Sprint 2: Live English (en) Royal Shop (540x960), Settings, and 6-Hero Select (360x640)
	LocaleService.apply_locale("en", false)
	await _set_window(Vector2i(540, 960), false)
	var shop_en := ShopPanel.new()
	shop_en.service = service
	add_child(shop_en)
	await _snap("shop_en_540x960.png")
	shop_en.queue_free()
	await get_tree().process_frame

	await _set_window(Vector2i(360, 640), false)
	var settings_en := PurchaseSettings.new()
	settings_en.service = service
	add_child(settings_en)
	await _snap("settings_en_360x640.png")
	settings_en.queue_free()
	await get_tree().process_frame

	var picker_en := HeroClassSelect.new()
	picker_en.mock_allowed = true
	add_child(picker_en)
	picker_en.select(&"golden_knight")
	await _snap("class_select_en_360x640.png")
	picker_en.queue_free()
	await get_tree().process_frame

	# 14. Sprint 3: Armory in English (localized equipment names)
	var armory_en := EquipmentScreen.new()
	add_child(armory_en)
	await _snap("armory_en_360x640.png")
	armory_en.queue_free()
	await get_tree().process_frame

	# 15. Sprint 3: Royal Journey & Rewards Hub (Patrol + 7-Day Carnival) in EN 540x960 and zh_TW 360x640
	var audit_ret := "user://audit_retention_preview.cfg"
	var abs_ret := ProjectSettings.globalize_path(audit_ret)
	if FileAccess.file_exists(abs_ret):
		DirAccess.remove_absolute(abs_ret)
	var base_unix := 1796400000
	RetentionRewards.ensure_patrol_started(audit_ret, base_unix)
	RetentionRewards.commit_checkin(2, "2026-12-03", audit_ret)

	await _set_window(Vector2i(540, 960), false)
	var journey_en := JourneyPanel.new()
	journey_en.state_path = audit_ret
	journey_en.day_override = "2026-12-04"
	journey_en.now_unix_override = base_unix + 19800 # 5h 30m patrolled
	add_child(journey_en)
	await _snap("journey_rewards_en_540x960.png")
	journey_en.queue_free()
	await get_tree().process_frame

	LocaleService.apply_locale("zh_TW", false)
	await _set_window(Vector2i(360, 640), false)
	var journey_zh := JourneyPanel.new()
	journey_zh.state_path = audit_ret
	journey_zh.day_override = "2026-12-04"
	journey_zh.now_unix_override = base_unix + 19800
	add_child(journey_zh)
	await _snap("journey_rewards_zh_360x640.png")
	journey_zh.queue_free()
	await get_tree().process_frame
	if FileAccess.file_exists(abs_ret):
		DirAccess.remove_absolute(abs_ret)

	# 16. Sprint 5 + PR #58: Illuminated Trick Choice (painted trick cards & evolution icons)
	var trick_menu := preload("res://ui/trick_choice/trick_choice.tscn").instantiate() as TrickChoiceMenu
	add_child(trick_menu)
	trick_menu.show_options([
		TrickDeck.load_trick(&"meteor_pounce"),
		TrickDeck.load_trick(&"tornado_tail"),
		TrickDeck.load_trick(&"heavy_bark"),
	])
	await get_tree().create_timer(0.1).timeout
	await _snap("trick_choice_bestiary_360x640.png")
	trick_menu.queue_free()
	await get_tree().process_frame

	# 17. Sprint 5 + PR #57/#58: Ad-Free VIP Free Revive (Failure) & 2x Victory Coins (Results)
	var vip_profile := GameState.profile.duplicate(true)
	vip_profile.store.ad_free = true
	vip_profile.store.verified = true
	GameState.profile = vip_profile

	var fail_vip := preload("res://ui/screens/failure.tscn").instantiate() as Control
	add_child(fail_vip)
	fail_vip.call("setup", {
		"level_id": &"1-4",
		"level_name": "LEVEL_1_4",
		"chapter": 1,
		"time_sec": 48.0,
		"kills": 12,
		"waves_cleared": 2,
		"waves_total": 3,
		"snacks": 0,
		"revive_cost": 15,
		"revive_used": false,
		"can_revive": false,
		"can_free_revive": true,
	})
	await _snap("failure_vip_revive_360x640.png")
	fail_vip.queue_free()
	await get_tree().process_frame

	var res_vip := preload("res://ui/screens/results.tscn").instantiate() as Control
	add_child(res_vip)
	res_vip.call("setup", {
		"level_id": &"1-5",
		"level_name": "LEVEL_1_5",
		"chapter": 1,
		"victory": true,
		"time_sec": 44.2,
		"kills": 24,
		"hero_level": 4,
		"snacks": 68,
		"snacks_earned": 22,
		"snack_bonus": 10,
		"equipment_reward": {"coins": 80, "shards": 2, "gems": 0},
		"tricks": [&"heavy_bark", &"dash_cd"],
		"stars": 3,
		"star_goals": [
			{"key": "STAR_CLEAR", "met": true},
			{"key": "UI_STAR_TIME", "met": true, "value": 60, "text": "60 秒內過關"},
			{"key": "UI_STAR_DAMAGE", "met": true, "value": 25, "text": "受傷不超過 25"},
		],
		"level_index": 4,
		"level_count": 6,
		"is_final": false,
	})
	await get_tree().create_timer(0.1).timeout
	await _snap("results_vip_double_360x640.png")
	res_vip.queue_free()
	await get_tree().process_frame

	# 18. Sprint 6: Live Japanese (ja) OpenGL visual verification (Shop, Armory, Hero Select, Trick Choice, Story Dialogue)
	LocaleService.apply_locale("ja", false)
	await _set_window(Vector2i(540, 960), false)
	var shop_ja := ShopPanel.new()
	shop_ja.service = service
	add_child(shop_ja)
	await _snap("shop_ja_540x960.png")
	shop_ja.queue_free()
	await get_tree().process_frame

	await _set_window(Vector2i(360, 640), false)
	var armory_ja := EquipmentScreen.new()
	add_child(armory_ja)
	await _snap("armory_ja_360x640.png")
	armory_ja.queue_free()
	await get_tree().process_frame

	var picker_ja := HeroClassSelect.new()
	picker_ja.mock_allowed = true
	add_child(picker_ja)
	picker_ja.select(&"shield_warden")
	await _snap("class_select_ja_360x640.png")
	picker_ja.queue_free()
	await get_tree().process_frame

	var trick_ja := preload("res://ui/trick_choice/trick_choice.tscn").instantiate() as TrickChoiceMenu
	add_child(trick_ja)
	trick_ja.show_options([
		TrickDeck.load_trick(&"meteor_pounce"),
		TrickDeck.load_trick(&"tornado_tail"),
	])
	await get_tree().create_timer(0.1).timeout
	await _snap("trick_choice_ja_360x640.png")
	trick_ja.queue_free()
	await get_tree().process_frame

	# Story Dialogue Box in Japanese & English (verify zero Tofu / clean wrapping on sword_stone scene)
	var story_bg := (load("res://assets/backgrounds/sword_stone.tscn") as PackedScene).instantiate()
	add_child(story_bg)
	var dlg := preload("res://ui/dialogue/dialogue_box.tscn").instantiate()
	add_child(dlg)
	var script := DialogueScript.new()
	script.id = &"audit_ja"
	var l1 := DialogueLine.new()
	l1.speaker = &"merlin"
	l1.expression = &"surprised"
	l1.text_key = "STORY_L1_BEFORE_01"
	script.lines.append(l1)
	dlg.call("play", script)
	await get_tree().create_timer(0.35).timeout
	dlg.call("advance") # reveal full line immediately without skipping
	await _snap("dialogue_ja_360x640.png")
	dlg.queue_free()
	await get_tree().process_frame

	LocaleService.apply_locale("en", false)
	var dlg_en := preload("res://ui/dialogue/dialogue_box.tscn").instantiate()
	add_child(dlg_en)
	var script_en := DialogueScript.new()
	script_en.id = &"audit_en"
	script_en.lines.append(l1)
	dlg_en.call("play", script_en)
	await get_tree().create_timer(0.35).timeout
	dlg_en.call("advance")
	await _snap("dialogue_en_360x640.png")
	dlg_en.queue_free()
	story_bg.queue_free()
	await get_tree().process_frame

	LocaleService.apply_locale("ja", false)
	var camp_ja := preload("res://game/camp/camp.tscn").instantiate()
	add_child(camp_ja)
	await get_tree().process_frame
	await _snap("camp_ja_360x640.png")
	camp_ja.queue_free()
	await get_tree().process_frame

	LocaleService.apply_locale("en", false)
	var camp_en := preload("res://game/camp/camp.tscn").instantiate()
	add_child(camp_en)
	await get_tree().process_frame
	await _snap("camp_en_360x640.png")
	camp_en.queue_free()
	await get_tree().process_frame

	# 19. Sprint 7: Live OpenGL verification of Quests tab, 30-Tier Knight's Pass (en/ja), and Hero Wardrobe
	var s7_pass_path := "user://audit_s7_pass.cfg"
	var s7_wardrobe_path := "user://audit_s7_wardrobe.cfg"
	KnightPass.record_event(&"stage_clear", 2, s7_pass_path, "2026-12-05", "W2970")
	KnightPass.record_event(&"enemy_defeat", 18, s7_pass_path, "2026-12-05", "W2970")
	KnightPass.record_event(&"camp_minigame", 1, s7_pass_path, "2026-12-05", "W2970")
	KnightPass.grant_xp(340, s7_pass_path, "2026-12-05", "W2970")
	WardrobeService.grant_skin("sakura_samurai", s7_wardrobe_path)
	WardrobeService.equip_skin(&"knight", "sakura_samurai", s7_wardrobe_path)

	LocaleService.apply_locale("zh_TW", false)
	await _set_window(Vector2i(360, 640), false)
	var j_quests := JourneyPanel.new()
	j_quests.pass_state_path = s7_pass_path
	j_quests.wardrobe_state_path = s7_wardrobe_path
	j_quests.day_override = "2026-12-05"
	j_quests.week_override = "W2970"
	add_child(j_quests)
	j_quests.select_tab("quests")
	await _snap("journey_quests_zh_360x640.png")
	j_quests.queue_free()
	await get_tree().process_frame

	LocaleService.apply_locale("en", false)
	await _set_window(Vector2i(540, 960), false)
	var j_pass_en := JourneyPanel.new()
	j_pass_en.pass_state_path = s7_pass_path
	j_pass_en.wardrobe_state_path = s7_wardrobe_path
	j_pass_en.day_override = "2026-12-05"
	j_pass_en.week_override = "W2970"
	add_child(j_pass_en)
	j_pass_en.select_tab("pass")
	await _snap("journey_pass_en_540x960.png")
	j_pass_en.queue_free()
	await get_tree().process_frame

	LocaleService.apply_locale("ja", false)
	await _set_window(Vector2i(360, 640), false)
	var j_pass_ja := JourneyPanel.new()
	j_pass_ja.pass_state_path = s7_pass_path
	j_pass_ja.wardrobe_state_path = s7_wardrobe_path
	j_pass_ja.day_override = "2026-12-05"
	j_pass_ja.week_override = "W2970"
	add_child(j_pass_ja)
	j_pass_ja.select_tab("pass")
	await _snap("journey_pass_ja_360x640.png")
	j_pass_ja.queue_free()
	await get_tree().process_frame

	LocaleService.apply_locale("zh_TW", false)
	var picker_skin := HeroClassSelect.new()
	picker_skin.wardrobe_state_path = s7_wardrobe_path
	picker_skin.mock_allowed = true
	add_child(picker_skin)
	picker_skin.select(&"knight")
	await _snap("class_select_wardrobe_sakura_360x640.png")
	picker_skin.queue_free()
	await get_tree().process_frame

	for tmp_p in [s7_pass_path, s7_wardrobe_path]:
		if FileAccess.file_exists(tmp_p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_p))

	# 20. Sprint 8: Viral Climax Cut-In (zh_TW & ja), Royal Forge Unboxing Reveal, & Results Share (en)
	LocaleService.apply_locale("zh_TW", false)
	await _set_window(Vector2i(360, 640), false)
	GameState.select_character(&"dawn_knight")
	GameState.reset_run()
	var s8_arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(s8_arena)
	s8_arena.set_background(load("res://assets/backgrounds/meadow.tscn") as PackedScene)
	s8_arena.setup_stage_props(1, 0)
	var s8_layer := CanvasLayer.new()
	s8_layer.layer = 10
	add_child(s8_layer)
	var s8_hud := preload("res://ui/hud/hud.tscn").instantiate() as Control
	s8_layer.add_child(s8_hud)
	(s8_hud.get("combat_readout") as Control).visible = false
	EventBus.vigor_changed.emit(92, 100)
	EventBus.exp_changed.emit(8, 10)
	EventBus.snacks_changed.emit(55)
	await get_tree().process_frame
	var s8_cut: CutIn = s8_hud.get("cut_in")
	var s8_prot: Array[Control] = [
		s8_hud.get("_plate"), s8_hud.get("level_badge"), s8_hud.get("pause_button"),
		s8_hud.get("character_label"), s8_hud.get("boss_bar"), s8_hud.get("guard_coach"),
	]
	s8_cut.play(2.0, s8_prot, true)
	s8_cut.freeze_at(0.45)
	await _snap("cutin_round_table_360x640.png")

	LocaleService.apply_locale("ja", false)
	GameState.select_character(&"storm_weaver")
	(s8_hud.get("character_label") as Label).text = Characters.display_name(&"storm_weaver")
	(s8_hud.get("combat_readout") as Control).visible = false
	s8_cut.play(2.0, s8_prot, true)
	s8_cut.freeze_at(0.45)
	await _snap("cutin_round_table_ja_360x640.png")
	s8_layer.queue_free()
	s8_arena.queue_free()
	await get_tree().process_frame

	# Royal Shop ForgeLootReveal unboxing showcase card (pinned at top of Currency tab!)
	LocaleService.apply_locale("zh_TW", false)
	GameState.equipment.gems = 620
	GameState.equipment.forge.position = 9 # Next pull guarantees Epic Pity!
	var shop_reveal := ShopPanel.new()
	shop_reveal.service = service
	add_child(shop_reveal)
	shop_reveal.select_group("currency")
	shop_reveal._redeem_forge("forge_chest_1")
	await _snap("shop_forge_reveal_360x640.png")
	shop_reveal.queue_free()
	await get_tree().process_frame

	# Results Victory Screen in English with 1-tap Share Run button (after full star/counter reveal)
	LocaleService.apply_locale("en", false)
	GameState.select_character(&"golden_knight")
	var res_share := preload("res://ui/screens/results.tscn").instantiate() as Control
	add_child(res_share)
	res_share.call("setup", {
		"level_id": &"1-5",
		"level_name": "LEVEL_1_5",
		"chapter": 1,
		"victory": true,
		"time_sec": 41.8,
		"kills": 27,
		"hero_level": 5,
		"snacks": 84,
		"snacks_earned": 24,
		"snack_bonus": 10,
		"equipment_reward": {"coins": 90, "shards": 3, "gems": 0},
		"tricks": [&"tornado_tail"],
		"stars": 3,
		"star_goals": [
			{"key": "STAR_CLEAR", "met": true},
			{"key": "UI_STAR_TIME", "met": true, "value": 60, "text": "Clear within 60s"},
			{"key": "UI_STAR_DAMAGE", "met": true, "value": 25, "text": "Take <= 25 damage"},
		],
		"level_index": 4,
		"level_count": 6,
		"is_final": false,
	})
	await get_tree().create_timer(1.25).timeout
	res_share._scroll.scroll_vertical = 999
	await _snap("results_share_en_360x640.png")
	res_share.queue_free()
	await get_tree().process_frame

	# 21. Sprint 9: PR #61 Royal Coronation & Astral Crown skins, 390x844 Notched Solo CutIn Fix,
	# Apple 3.1.1 Forge Odds Disclosure, and ATT/GDPR Privacy Settings
	var s9_wardrobe := "user://audit_s9_wardrobe.cfg"
	WardrobeService.grant_skin("royal_coronation", s9_wardrobe)
	WardrobeService.grant_skin("starlight_astral", s9_wardrobe)
	LocaleService.apply_locale("zh_TW", false)
	await _set_window(Vector2i(360, 640), false)
	WardrobeService.equip_skin(&"knight", "royal_coronation", s9_wardrobe)
	var picker_cor := HeroClassSelect.new()
	picker_cor.wardrobe_state_path = s9_wardrobe
	picker_cor.mock_allowed = true
	add_child(picker_cor)
	picker_cor.select(&"knight")
	await _snap("class_select_wardrobe_coronation_360x640.png")
	picker_cor.queue_free()
	await get_tree().process_frame

	WardrobeService.equip_skin(&"knight", "starlight_astral", s9_wardrobe)
	var picker_ast := HeroClassSelect.new()
	picker_ast.wardrobe_state_path = s9_wardrobe
	picker_ast.mock_allowed = true
	add_child(picker_ast)
	picker_ast.select(&"knight")
	await _snap("class_select_wardrobe_astral_360x640.png")
	picker_ast.queue_free()
	await get_tree().process_frame
	if FileAccess.file_exists(s9_wardrobe):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(s9_wardrobe))

	# 390x844 Notched English Solo Dawn Knight CutIn (mounted in CanvasLayer 10 like FlowMain._hud_layer)
	LocaleService.apply_locale("en", false)
	await _set_window(Vector2i(390, 844), true)
	GameState.select_character(&"dawn_knight")
	GameState.reset_run()
	var s9_arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(s9_arena)
	s9_arena.set_background(load("res://assets/backgrounds/meadow.tscn") as PackedScene)
	s9_arena.setup_stage_props(1, 0)
	var s9_layer := CanvasLayer.new()
	s9_layer.layer = 10
	add_child(s9_layer)
	var s9_hud := preload("res://ui/hud/hud.tscn").instantiate() as Control
	s9_layer.add_child(s9_hud)
	(s9_hud.get("combat_readout") as Control).visible = false
	EventBus.vigor_changed.emit(95, 100)
	EventBus.snacks_changed.emit(42)
	await get_tree().process_frame
	var s9_cut: CutIn = s9_hud.get("cut_in")
	var s9_prot: Array[Control] = [
		s9_hud.get("_plate"), s9_hud.get("level_badge"), s9_hud.get("pause_button"),
		s9_hud.get("character_label"), s9_hud.get("boss_bar"), s9_hud.get("guard_coach"),
	]
	s9_cut.play(2.0, s9_prot, false)
	s9_cut.freeze_at(0.45)
	await _snap("cutin_solo_notch_en_390x844.png")
	print("S9_CUTIN_NOTCH: label='%s' rt=%s pts=%d rect=%s" % [s9_cut.active_label, str(s9_cut.is_round_table), s9_cut.rendered_font_size, str(s9_cut.folio_rect)])
	s9_layer.queue_free()
	s9_arena.queue_free()
	await get_tree().process_frame

	# Apple 3.1.1 / Google Play Forge Odds & Pity Disclosure Card
	LocaleService.apply_locale("zh_TW", false)
	await _set_window(Vector2i(360, 640), false)
	var shop_odds := ShopPanel.new()
	shop_odds.service = service
	add_child(shop_odds)
	shop_odds.select_group("currency")
	shop_odds._toggle_forge_odds()
	await get_tree().process_frame
	await get_tree().process_frame
	var odds_btn := shop_odds.find_child("ForgeOddsButton", true, false) as Control
	var odds_card := shop_odds.find_child("ForgeOddsCard", true, false) as Control
	if odds_btn != null and odds_btn.get_parent() is Control:
		shop_odds._scroll.scroll_vertical = maxi(0, int((odds_btn.get_parent() as Control).position.y) - 2)
	elif odds_card != null:
		shop_odds._scroll.scroll_vertical = maxi(0, int(odds_card.position.y) - 28)
	await _snap("shop_forge_odds_360x640.png")
	shop_odds.queue_free()
	await get_tree().process_frame

	# ATT/GDPR Analytics Consent + Privacy & Safety + One-Hand Controls Settings
	LocaleService.apply_locale("en", false)
	var s9_priv_cfg := "user://audit_s9_privacy.cfg"
	var s10_ctrl_cfg := "user://audit_s10_controls.cfg"
	ControlsConfig.set_left_handed(true, s10_ctrl_cfg)
	ControlsConfig.set_double_tap_ult(true, s10_ctrl_cfg)
	var settings_priv := PurchaseSettings.new()
	settings_priv.service = service
	settings_priv.consent_path = s9_priv_cfg
	settings_priv.controls_path = s10_ctrl_cfg
	add_child(settings_priv)
	settings_priv._toggle_privacy_info()
	await _snap("settings_privacy_en_360x640.png")
	settings_priv.queue_free()
	await get_tree().process_frame
	for tmp_cfg in [s9_priv_cfg, s10_ctrl_cfg]:
		if FileAccess.file_exists(tmp_cfg):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_cfg))

	# 22. Sprint 10 (v1.0.0-rc2): Left-Handed HUD + Sakura Samurai Combat Aura & Range Ring + Monthly Blessing Card
	var s10_wardrobe := "user://audit_s10_wardrobe.cfg"
	var s10_monthly := "user://audit_s10_monthly.cfg"
	WardrobeService.grant_skin("sakura_samurai", s10_wardrobe)
	WardrobeService.equip_skin(&"knight", "sakura_samurai", s10_wardrobe)
	LocaleService.apply_locale("zh_TW", false)
	await _set_window(Vector2i(360, 640), false)
	ControlsConfig.set_left_handed(true)
	GameState.select_character(&"golden_knight")
	GameState.reset_run()
	var s10_arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(s10_arena)
	s10_arena.set_background(load("res://assets/backgrounds/meadow.tscn") as PackedScene)
	s10_arena.setup_stage_props(1, 0)
	var s10_player := s10_arena.get_node_or_null("Player") as GoldiePlayer
	if s10_player != null:
		s10_player.wardrobe_path = s10_wardrobe
		s10_player._equipped_skin_id = "sakura_samurai"
		s10_player.sprite.modulate = WardrobeService.visual_tint(&"golden_knight", s10_wardrobe)
		s10_player.global_position = Vector2(90, 178)
		s10_player._skin_fx_time = 1.25
		s10_player.set_physics_process(false)
		s10_player.queue_redraw()
	var s10_foe := preload("res://game/actors/enemies/scarecrow.tscn").instantiate() as EnemyBase
	s10_foe.setup(load("res://data/enemies/scarecrow.tres") as EnemyData)
	s10_arena.add_child(s10_foe)
	s10_foe.global_position = Vector2(114, 166)
	s10_foe.set_physics_process(false)
	var s10_layer := CanvasLayer.new()
	s10_layer.layer = 10
	add_child(s10_layer)
	var s10_hud := preload("res://ui/hud/hud.tscn").instantiate() as Control
	s10_layer.add_child(s10_hud)
	EventBus.vigor_changed.emit(96, 100)
	EventBus.loyalty_changed.emit(100.0, 100.0)
	EventBus.snacks_changed.emit(64)
	await get_tree().process_frame
	if s10_player != null:
		s10_player.queue_redraw()
	await _snap("hud_left_handed_sakura_360x640.png")
	s10_layer.queue_free()
	s10_arena.queue_free()
	ControlsConfig.set_left_handed(false)
	await get_tree().process_frame

	# Royal Monthly Blessing card in Shop Growth tab
	GameState.equipment.gems = 360
	var shop_monthly := ShopPanel.new()
	shop_monthly.service = service
	shop_monthly.monthly_path = s10_monthly
	shop_monthly.monthly_day_override = "2026-12-06"
	add_child(shop_monthly)
	shop_monthly.select_group("growth")
	await get_tree().process_frame
	await get_tree().process_frame
	var m_card := shop_monthly.find_child("MonthlyBlessingCard", true, false) as Control
	if m_card != null:
		shop_monthly._scroll.scroll_vertical = maxi(0, int(m_card.position.y) - 6)
	await _snap("shop_monthly_blessing_360x640.png")
	shop_monthly.queue_free()
	await get_tree().process_frame
	for tmp_s10 in [s10_wardrobe, s10_monthly]:
		if FileAccess.file_exists(tmp_s10):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_s10))

	# 23. Sprint 11 (v1.0.0-rc3): DashControl HUD, EndlessSeason Record & Journey Card, Victory Share Card PNG
	LocaleService.apply_locale("zh_TW", false)
	await _set_window(Vector2i(360, 640), false)
	ControlsConfig.set_left_handed(false)
	var s11_bg := TextureRect.new()
	s11_bg.texture = StoryArt.world(1, 3)
	s11_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s11_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	s11_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(s11_bg)
	var s11_hud := preload("res://ui/hud/hud.tscn").instantiate() as Control
	add_child(s11_hud)
	EventBus.vigor_changed.emit(92, 100)
	EventBus.exp_changed.emit(7, 10)
	EventBus.loyalty_changed.emit(100.0, 100.0)
	EventBus.snacks_changed.emit(55)
	EventBus.companion_guard_state.emit(&"ready", 0.0, 0.0)
	EventBus.player_tactics_changed.emit({
		"hero": &"knight", "phase": &"ready", "attack_left": 0.0, "attack_total": 0.5,
		"roll": &"absent", "roll_left": 0.0, "roll_active_left": 0.0,
		"dash_left": 0.0, "dash_total": 2.2, "dash_active": false,
		"focus": 0.0, "focus_bonus": 1.0, "warning_count": 0, "locked_warning_count": 0,
	})
	await _snap("hud_dash_right_handed_360x640.png")
	s11_hud.queue_free()
	s11_bg.queue_free()
	await get_tree().process_frame

	# EndlessSeason Failure Folio with Weekly Mutator
	var s11_endless_cfg := "user://audit_s11_endless.cfg"
	EndlessSeason.record_wave(12, s11_endless_cfg, "W3001")
	var s11_fail := preload("res://ui/screens/failure.tscn").instantiate() as Control
	add_child(s11_fail)
	s11_fail.call("setup", {
		"mode": &"endless",
		"endless_wave": 12,
		"endless_previous_best": 8,
		"endless_best": 12,
		"endless_new_best": true,
		"endless_week": "W3001",
		"time_sec": 192.0,
		"kills": 68,
		"snacks": 45,
		"can_revive": false,
		"revive_used": true,
	})
	await _snap("endless_season_record_360x640.png")
	s11_fail.queue_free()
	await get_tree().process_frame

	# JourneyPanel EndlessSeason Weekly Milestones Card
	var s11_journey := JourneyPanel.new()
	s11_journey.state_path = audit_ret
	s11_journey.endless_state_path = s11_endless_cfg
	s11_journey.week_override = "W3001"
	add_child(s11_journey)
	await get_tree().process_frame
	await get_tree().process_frame
	var es_card := s11_journey.find_child("EndlessSeasonCard", true, false) as Control
	if es_card != null:
		s11_journey._scroll.scroll_vertical = maxi(0, int(es_card.position.y) - 6)
	await _snap("journey_endless_season_360x640.png")
	s11_journey.queue_free()
	await get_tree().process_frame

	# Export real visual Victory Share Card PNG (live GPU SubViewport with real trilingual typography)
	var results_cls := preload("res://ui/screens/results.gd")
	await results_cls.export_share_card_live(
		self,
		{"level_id": "1-6", "level_name": "LEVEL_1_6", "stars": 3, "time_sec": 74.0, "kills": 34},
		OUT_DIR + "/victory_share_card_360x480.png",
		&"golden_knight",
		"royal_coronation"
	)
	# =========================================================================
	# 24. SPRINT 12 / ART_ORDER_03 (PR #62) LIVE OPENGL ACCEPTANCE CAPTURES
	# =========================================================================
	await _set_window(Vector2i(360, 640), false)
	# 24a. JourneyPanel scrolled to RoundTableShowcaseCard (Lancelot Shiba + Tristan Corgi banners)
	var s12_journey := JourneyPanel.new()
	s12_journey.state_path = audit_ret
	s12_journey.endless_state_path = s11_endless_cfg
	s12_journey.week_override = "W3001"
	add_child(s12_journey)
	await get_tree().process_frame
	await get_tree().process_frame
	var rt_card := s12_journey.find_child("RoundTableShowcaseCard", true, false) as Control
	if rt_card != null:
		s12_journey._scroll.scroll_vertical = maxi(0, int(rt_card.position.y) - 4)
	await _snap("journey_round_table_heroes_360x640.png")
	s12_journey.queue_free()
	await get_tree().process_frame

	# 24b. Live DialogueBox Cutscenes showcasing ART_ORDER_03 repainted panels (zero spoilers, fluffy Samoyed paws!)
	var art03_dbox_scene := preload("res://ui/dialogue/dialogue_box.tscn")
	var art03_samples: Array = [
		["story_prologue4_bandana_pup_360x640.png", "res://data/story/prologue.tres", 4],
		["story_c3_samoyed_paws_360x640.png", "res://data/story/c3_prologue.tres", 2],
		["story_c5_bedivere_farewell_360x640.png", "res://data/story/c5_prologue.tres", 0],
		["story_c6_samoyed_excalibur_360x640.png", "res://data/story/c6l6_after.tres", 5],
	]
	for art03_sample: Array in art03_samples:
		var art03_dlg := art03_dbox_scene.instantiate() as CanvasLayer
		add_child(art03_dlg)
		var art03_src := load(str(art03_sample[1])) as DialogueScript
		var art03_line_idx: int = int(art03_sample[2])
		if art03_src != null and art03_line_idx < art03_src.lines.size():
			var art03_one := DialogueScript.new()
			art03_one.id = StringName("audit_art03_%d" % art03_line_idx)
			art03_one.lines.append(art03_src.lines[art03_line_idx])
			art03_dlg.call("play", art03_one)
			await get_tree().process_frame
			await get_tree().process_frame
			var art03_lbl := art03_dlg.get("_text") as Label
			if art03_lbl != null:
				art03_lbl.visible_characters = -1
			await _snap(str(art03_sample[0]))
		art03_dlg.queue_free()
		await get_tree().process_frame

	# =========================================================================
	# 25. SPRINT 13 (v1.0.0-rc5) PLAYABLE ROUND TABLE HEROES & EXCALIBUR PULL
	# =========================================================================
	await _set_window(Vector2i(360, 640), false)
	# 25a. Title Screen with direct PassShortcutButton in 3-button commerce row
	var s13_title := preload("res://ui/screens/title.tscn").instantiate()
	add_child(s13_title)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.65).timeout
	await _snap("title_pass_shortcut_360x640.png")
	s13_title.queue_free()
	await get_tree().process_frame

	# 25b. HeroClassSelect with Sir Lancelot (Shiba Inu Lancer) active
	GameState.chapters_cleared = 4
	RoundTableHeroes.set_active_hero(&"lancelot_shiba", 4)
	var s13_picker := HeroClassSelect.new()
	add_child(s13_picker)
	await get_tree().process_frame
	await get_tree().process_frame
	await _snap("class_select_lancelot_shiba_360x640.png")
	s13_picker.queue_free()
	await get_tree().process_frame

	# 25c. Live In-Battle Playable Sir Lancelot (Shiba Inu) + HUD
	GameState.select_character(&"golden_knight")
	var s13_arena_l := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(s13_arena_l)
	s13_arena_l.set_background(load("res://assets/backgrounds/castle_courtyard.tscn") as PackedScene)
	s13_arena_l.setup_stage_props(2, 1)
	var s13_hud_l := preload("res://ui/hud/hud.tscn").instantiate() as Control
	add_child(s13_hud_l)
	var s13_foe := preload("res://game/actors/enemies/scarecrow.tscn").instantiate()
	s13_foe.global_position = Vector2(118, 175)
	s13_arena_l.add_child(s13_foe)
	s13_arena_l.player.global_position = Vector2(80, 175)
	s13_arena_l.player.facing = Vector2.RIGHT
	s13_arena_l.player.sprite.play(&"attack")
	EventBus.vigor_changed.emit(95, 100)
	EventBus.loyalty_changed.emit(100.0, 100.0)
	await _snap("combat_lancelot_shiba_360x640.png")
	await results_cls.export_share_card_live(
		self,
		{"level_id": "2-6", "level_name": "LEVEL_2_6", "stars": 3, "time_sec": 62.0, "kills": 29},
		OUT_DIR + "/victory_share_card_lancelot_360x480.png"
	)
	s13_hud_l.queue_free()
	s13_arena_l.queue_free()
	await get_tree().process_frame

	# 25d. Live In-Battle Playable Sir Tristan (Corgi Bard Knight) + HUD
	RoundTableHeroes.set_active_hero(&"tristan_corgi", 4)
	GameState.select_character(&"moon_sage")
	var s13_arena_t := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(s13_arena_t)
	s13_arena_t.set_background(load("res://assets/backgrounds/sea_cliffs.tscn") as PackedScene)
	s13_arena_t.setup_stage_props(4, 1)
	var s13_hud_t := preload("res://ui/hud/hud.tscn").instantiate() as Control
	add_child(s13_hud_t)
	s13_arena_t.player.global_position = Vector2(82, 178)
	s13_arena_t.player.facing = Vector2.RIGHT
	s13_arena_t.player.sprite.play(&"attack")
	EventBus.vigor_changed.emit(88, 100)
	EventBus.loyalty_changed.emit(100.0, 100.0)
	await _snap("combat_tristan_corgi_360x640.png")
	s13_hud_t.queue_free()
	s13_arena_t.queue_free()
	await get_tree().process_frame

	# 25e. Interactive ExcaliburPullOverlay mid-pull at 65%
	RoundTableHeroes.clear_active()
	var s13_pull := ExcaliburPullOverlay.new()
	add_child(s13_pull)
	await get_tree().process_frame
	s13_pull.set_preview_progress(0.65)
	await _snap("excalibur_pull_65pct_360x640.png")
	s13_pull.queue_free()
	await get_tree().process_frame

	if FileAccess.file_exists(s11_endless_cfg):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(s11_endless_cfg))
	if FileAccess.file_exists(RoundTableHeroes.STATE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RoundTableHeroes.STATE_PATH))
	RoundTableHeroes.clear_cache()

	LocaleService.apply_locale("zh_TW", false)
	store.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()
	SafeArea.simulate_notch = false
	get_tree().quit(0)
