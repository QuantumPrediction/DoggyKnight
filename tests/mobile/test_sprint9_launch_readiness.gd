extends TestCase
## Sprint 9: PR #61 ART_ORDER_02 Part 2 Integration, CutIn Solo vs. Boss Round Table Climax Fix,
## Wardrobe skins_art.json Portrait Sync, Apple 3.1.1 Forge Drop Rates Disclosure, and ATT/GDPR Privacy UI.

var _saved_locale: String = "zh_TW"
var _saved_char: StringName = &"golden_knight"
var _nodes: Array[Node] = []

const TMP_CONSENT := "user://test_s9_privacy.cfg"
const TMP_WARDROBE := "user://test_s9_wardrobe.cfg"


func before_each() -> void:
	_saved_locale = TranslationServer.get_locale()
	_saved_char = GameState.character_id
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.select_character(&"golden_knight")
	GameState.reset_run()
	_cleanup_tmp()


func after_each() -> void:
	for n in _nodes:
		if is_instance_valid(n):
			n.queue_free()
	_nodes.clear()
	await wait_frames(1)
	LocaleService.apply_locale(_saved_locale, false)
	GameState.select_character(_saved_char)
	SafeArea.simulate_notch = false
	_cleanup_tmp()


func _cleanup_tmp() -> void:
	for p in [TMP_CONSENT, TMP_WARDROBE, PlatformAnalytics.QUEUE_PATH]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	var store := CommerceMockSaveStore.new()
	store.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()


func test_cut_in_keeps_solo_ultimates_crisp_on_notched_390x844_and_reserves_round_table_for_climax() -> void:
	assert_not_null(CutIn.round_table_texture(), "ART_ORDER_02 round_table_ult_cutin.webp must be loaded")
	LocaleService.apply_locale("en", false)
	var win := get_window()
	var prev_size := win.size
	win.size = Vector2i(390, 844)
	SafeArea.simulate_notch = true
	await wait_frames(2)

	var cut := CutIn.new()
	add_child(cut)
	_nodes.append(cut)
	GameState.select_character(&"dawn_knight")

	# Ordinary solo ultimate must NOT hijack to "ROUND TABLE! Daybreak Blade".
	cut.play(1.0, [], false)
	cut.freeze_at(0.45)
	await wait_frames(2)
	assert_false(cut.is_round_table, "Solo ultimate must keep is_round_table=false even when 4-dog art exists")
	assert_eq(cut.active_label, tr("UI_CHAR_DAWN_ULT"), "Solo Dawn Knight must show concise Daybreak Blade")
	assert_true(cut.rendered_font_size >= 7, "Notched 390x844 solo CutIn must stay >= 7pt (got %d)" % cut.rendered_font_size)

	# Explicit Boss Round Table climax activates 4-Dog art while preserving readable font floor (>= 6pt).
	cut.play(1.0, [], true)
	cut.freeze_at(0.45)
	await wait_frames(2)
	assert_true(cut.is_round_table, "Boss climax must activate Round Table mode")
	assert_true(cut.rendered_font_size >= 6, "Notched 390x844 Round Table CutIn must stay >= 6pt (got %d)" % cut.rendered_font_size)

	win.size = prev_size
	SafeArea.simulate_notch = false


func test_art_order_02_skins_manifest_portraits_and_pass_banner_loaded() -> void:
	assert_not_null(JourneyPanel.pass_banner_texture(), "ART_ORDER_02 knights_pass_banner.webp must be loaded")
	for sid: String in ["royal_coronation", "sakura_samurai", "starlight_astral"]:
		var tex := WardrobeService.custom_art_texture(sid)
		assert_not_null(tex, "Skin banner %s.webp must exist" % sid)
		var region := WardrobeService.portrait_region(sid)
		assert_true(region.has_area(), "skins_art.json must provide portrait_xywh_in_asset for %s" % sid)
		var portrait := WardrobeService.portrait_texture(sid)
		assert_not_null(portrait, "portrait_texture(%s) must return valid AtlasTexture" % sid)

	WardrobeService.grant_skin("sakura_samurai", TMP_WARDROBE)
	WardrobeService.equip_skin(&"knight", "sakura_samurai", TMP_WARDROBE)
	var picker := HeroClassSelect.new()
	picker.wardrobe_state_path = TMP_WARDROBE
	add_child(picker)
	_nodes.append(picker)
	await wait_frames(2)
	var portrait_rect := (picker.choices[0] as CharacterCard).get_node("Portrait") as TextureRect
	assert_true(portrait_rect.texture is AtlasTexture, "Equipped skin must update HeroClassSelect CharacterCard portrait")
	assert_eq((portrait_rect.texture as AtlasTexture).atlas, WardrobeService.custom_art_texture("sakura_samurai"))

	var jp := JourneyPanel.new()
	add_child(jp)
	_nodes.append(jp)
	jp.select_tab("pass")
	await wait_frames(2)
	assert_not_null(jp.find_child("PassSeasonBanner", true, false), "JourneyPanel Pass tab must render knights_pass_banner.webp")


func test_shop_forge_odds_disclosure_card_toggles_cleanly_in_all_locales() -> void:
	var store := CommerceMockSaveStore.new()
	store.delete()
	var service := PurchaseService.new(
		store,
		func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment},
		func(data: Dictionary) -> void:
			GameState.profile = data.profile
			GameState.equipment = data.equipment
	)
	var shop := ShopPanel.new()
	shop.service = service
	add_child(shop)
	_nodes.append(shop)
	await wait_frames(2)

	for loc: String in ["zh_TW", "en", "ja"]:
		LocaleService.apply_locale(loc, false)
		shop.select_group("currency")
		await wait_frames(1)
		var odds_btn := shop.find_child("ForgeOddsButton", true, false) as Button
		assert_not_null(odds_btn, "Currency tab must show ForgeOddsButton in %s" % loc)
		assert_null(shop.find_child("ForgeOddsCard", true, false), "ForgeOddsCard hidden before toggle in %s" % loc)
		odds_btn.pressed.emit()
		await wait_frames(1)
		var card := shop.find_child("ForgeOddsCard", true, false)
		assert_not_null(card, "Pressing ForgeOddsButton must reveal ForgeOddsCard in %s" % loc)
		var labels := card.find_children("*", "Label", true, false)
		var combined := ""
		for l in labels:
			combined += (l as Label).text + "\n"
		assert_true(combined.contains("20%") and combined.contains("10"), "ForgeOddsCard must disclose 20%% base & 10-pull pity in %s" % loc)
		odds_btn = shop.find_child("ForgeOddsButton", true, false) as Button
		assert_not_null(odds_btn, "ForgeOddsButton must stay present after expanding")
		odds_btn.pressed.emit()
		await wait_frames(1)
		assert_null(shop.find_child("ForgeOddsCard", true, false), "Second toggle must collapse ForgeOddsCard in %s" % loc)


func test_offline_policy_links_use_the_current_language() -> void:
	var previous := LocaleService.current_locale()
	for code: String in ["zh_TW", "en", "ja"]:
		LocaleService.apply_locale(code, false)
		var suffix := "zh-Hant" if code == "zh_TW" else code
		assert_true(PurchaseSettings.policy_url().ends_with("/store/privacy_policy_" + suffix + ".md"))
		assert_true(tr("UI_IOS_PRIVACY").contains("256"))
		assert_true(tr("UI_IOS_PRIVACY").contains("GitHub"))
	LocaleService.apply_locale(previous, false)


func test_purchase_settings_privacy_consent_and_policy_fit_safe_areas() -> void:
	var store := CommerceMockSaveStore.new()
	store.delete()
	var service := PurchaseService.new(
		store,
		func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment},
		func(_data: Dictionary) -> void: pass
	)
	var win := get_window()
	var prev_size := win.size
	var settings := PurchaseSettings.new()
	settings.service = service
	settings.consent_path = TMP_CONSENT
	add_child(settings)
	_nodes.append(settings)
	await wait_frames(2)

	assert_false(PlatformAnalytics.load_saved_consent(TMP_CONSENT), "Consent must default to false (opt-in)")
	settings.analytics_button.pressed.emit()
	await wait_frames(1)
	assert_true(PlatformAnalytics.load_saved_consent(TMP_CONSENT), "Toggling consent must persist true")
	settings.analytics_button.pressed.emit()
	await wait_frames(1)
	assert_false(PlatformAnalytics.load_saved_consent(TMP_CONSENT), "Revoking consent must persist false")

	settings.privacy_button.pressed.emit()
	await wait_frames(2)
	assert_not_null(settings.find_child("PrivacyInfoCard", true, false), "PrivacyInfoCard must expand on click")

	for dims in [Vector2i(360, 640), Vector2i(390, 844)]:
		win.size = dims
		for notch in [false, true]:
			SafeArea.simulate_notch = notch
			settings._layout()
			await wait_frames(2)
			var safe := UiKit.safe_rect()
			assert_true(safe.encloses(settings._panel.get_global_rect()), "Settings with PrivacyInfoCard must fit %s notch=%s" % [dims, notch])

	win.size = prev_size
	SafeArea.simulate_notch = false
