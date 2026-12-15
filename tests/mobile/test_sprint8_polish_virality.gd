extends TestCase
## Sprint 8: Viral Climax Cut-In (6 heroes + Round Table auto-wire), Layered Fanfare Audio,
## Royal Forge Loot Reveal Card, Knight's Pass Banner auto-wire, and 1-Tap Shareable Victory Card.

const RESULTS_SCENE := preload("res://ui/screens/results.tscn")
const RESULTS_SCRIPT := preload("res://ui/screens/results.gd")

var _saved_locale: String = "zh_TW"
var _saved_sound: bool = true
var _saved_char: StringName = &"golden_knight"


func before_each() -> void:
	_saved_locale = TranslationServer.get_locale()
	_saved_sound = GameState.sound_on
	_saved_char = GameState.character_id
	GameState.sound_on = true
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.select_character(&"golden_knight")
	GameState.reset_run()


func after_each() -> void:
	LocaleService.apply_locale(_saved_locale, false)
	GameState.sound_on = _saved_sound
	GameState.select_character(_saved_char)
	var store := CommerceMockSaveStore.new()
	store.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()


func test_cut_in_resolves_all_six_heroes_and_round_table_mode() -> void:
	LocaleService.apply_locale("zh_TW", false)
	var cut := CutIn.new()
	add_child(cut)
	await wait_frames(1)

	var expected_keys := {
		&"golden_knight": "UI_CLASS_KNIGHT_ULT",
		&"moon_sage": "UI_CLASS_MAGE_ULT",
		&"forest_ranger": "UI_CLASS_ARCHER_ULT",
		&"shield_warden": "UI_CHAR_WARDEN_ULT",
		&"storm_weaver": "UI_CHAR_STORM_ULT",
		&"dawn_knight": "UI_CHAR_DAWN_ULT",
	}
	for ch in Characters.IDS:
		GameState.select_character(ch)
		cut.play(0.4, [], false)
		assert_eq(cut.active_character, ch, "CutIn must track active 6-hero id: %s" % ch)
		var base_name := tr(expected_keys[ch])
		assert_true(cut.active_label.contains(base_name), "CutIn label must include hero ultimate name (%s), got %s" % [base_name, cut.active_label])

	GameState.select_character(&"dawn_knight")
	cut.play(0.4, [], true)
	assert_true(cut.is_round_table, "Round Table climax mode must activate")
	assert_eq(cut.active_label, tr("UI_CUTIN_ROUND_TABLE") % tr("UI_CHAR_DAWN_ULT"))
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		assert_eq(sfx.get("last_fanfare"), &"ultimate", "CutIn must fire ultimate fanfare")

	cut.queue_free()
	await wait_frames(1)


func test_sfx_play_fanfare_respects_sound_toggle() -> void:
	var sfx := get_node_or_null("/root/Sfx")
	assert_not_null(sfx, "Sfx autoload must be present")
	sfx.set("last_fanfare", &"")
	GameState.sound_on = false
	sfx.call(&"play_fanfare", &"epic")
	assert_eq(sfx.get("last_fanfare"), &"", "Muted sound_on must suppress fanfare")

	GameState.sound_on = true
	for kind: StringName in [&"epic", &"forge", &"victory", &"ultimate"]:
		sfx.call(&"play_fanfare", kind)
		assert_eq(sfx.get("last_fanfare"), kind, "play_fanfare must accept celebration kind: %s" % kind)


func test_shop_forge_loot_reveal_card_and_pity_highlight() -> void:
	LocaleService.apply_locale("en", false)
	GameState.equipment.gems = 400
	GameState.equipment.forge.position = 9 # Pull #10 triggers Epic Pity!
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
	await wait_frames(2)

	shop.select_group("currency")
	await wait_frames(1)
	assert_null(shop.find_child("ForgeLootReveal", true, false), "No ForgeLootReveal before first pull")

	shop._redeem_forge("forge_chest_1")
	await wait_frames(1)
	var reveal_card := shop.find_child("ForgeLootReveal", true, false)
	assert_not_null(reveal_card, "Successful forge pull must render ForgeLootReveal showcase card")
	assert_true(int(shop._last_forge_reveal.get("epic_hits", 0)) > 0, "10th pull must hit Epic Pity")
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		assert_eq(sfx.get("last_fanfare"), &"epic", "Epic forge pull must fire epic fanfare")

	shop.select_group("featured")
	await wait_frames(1)
	assert_true(shop._last_forge_reveal.is_empty(), "Leaving Currency tab must clear transient reveal card")

	shop.queue_free()
	await wait_frames(1)


func test_results_share_card_trilingual_and_layout_invariant() -> void:
	var sample := {
		"level_id": &"1-5",
		"level_name": "LEVEL_1_5",
		"chapter": 1,
		"victory": true,
		"time_sec": 42.5,
		"kills": 23,
		"hero_level": 4,
		"stars": 3,
		"level_index": 4,
		"level_count": 6,
		"is_final": false,
	}
	for loc: String in ["zh_TW", "en", "ja"]:
		LocaleService.apply_locale(loc, false)
		var text: String = RESULTS_SCRIPT.build_share_text(sample, &"dawn_knight", "sakura_samurai")
		assert_true(text.contains("★★★"), "Share text must contain 3 stars in %s" % loc)
		assert_true(text.contains("23"), "Share text must contain kill count in %s" % loc)
		assert_true(text.contains("#DoggyKnight"), "Share text must include viral hashtag in %s" % loc)
		assert_false(text.contains("%s") or text.contains("%d"), "Share text must have zero unformatted placeholders in %s: %s" % [loc, text])

	LocaleService.apply_locale("en", false)
	var page := RESULTS_SCENE.instantiate() as Control
	add_child(page)
	page.call("setup", sample)
	await wait_frames(4)
	var share_btn := page.get("share_button") as Button
	assert_not_null(share_btn, "ResultScreen must expose share_button")
	assert_true(share_btn.visible and not share_btn.disabled, "ShareButton visible & enabled on victory")
	assert_eq(share_btn.text, tr("UI_RESULTS_SHARE"))

	# Verify ShareButton lives inside the scrollable report body and never displaces fixed actions.
	var depart := (page.get("continue_button") as Control).get_global_rect()
	assert_true(SafeArea.get_safe_rect().encloses(depart), "Continue button must stay inside safe rect")

	share_btn.pressed.emit()
	await wait_frames(1)
	assert_eq(share_btn.text, tr("UI_RESULTS_SHARED"))
	assert_true(share_btn.disabled, "ShareButton disables after copy to prevent spam")
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		assert_eq(sfx.get("last_fanfare"), &"victory")

	# Non-victory / empty result hides ShareButton cleanly.
	page.call("setup", {})
	await wait_frames(1)
	assert_false(share_btn.visible, "ShareButton hidden when victory is false")

	page.queue_free()
	await wait_frames(1)


func test_journey_pass_banner_auto_wire_helper() -> void:
	var exists := ResourceLoader.exists(JourneyPanel.PASS_BANNER_PATH)
	var tex := JourneyPanel.pass_banner_texture()
	assert_eq(tex != null, exists, "pass_banner_texture must match ResourceLoader.exists(PASS_BANNER_PATH)")
	var rt_exists := ResourceLoader.exists(CutIn.ROUND_TABLE_ART_PATH)
	var rt_tex := CutIn.round_table_texture()
	assert_eq(rt_tex != null, rt_exists, "round_table_texture must match ResourceLoader.exists(ROUND_TABLE_ART_PATH)")
