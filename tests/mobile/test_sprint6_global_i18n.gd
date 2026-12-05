extends TestCase
## Sprint 6 Global Trilingual Localization (zh_TW / en / ja) & Font Glyph Completeness Verification:
## - Confirms LocaleService exposes zh_TW, en, ja (and keeps ko safely guarded while Hangul is unbundled)
## - Verifies 100% key coverage across strings.csv & story.csv in zh_TW, en, and ja
## - Verifies 0 missing glyphs in StorySans.otf, StorySerif.otf, and Cubic_11.ttf via live Font.has_char()


func test_locale_service_supports_trilingual_cycle_and_guards_korean() -> void:
	var prev := LocaleService.current_locale()
	var supported := LocaleService.supported_locales()
	assert_true(supported.has("zh_TW"), "zh_TW must be supported")
	assert_true(supported.has("en"), "en must be supported")
	assert_true(supported.has("ja"), "ja must be supported")
	assert_false(supported.has("ko"), "ko must stay guarded until Hangul glyphs & strings.ko ship")

	LocaleService.apply_locale("zh_TW", false)
	assert_eq(LocaleService.current_label(), "繁體中文")
	assert_eq(LocaleService.cycle_locale(false), "en")
	assert_eq(LocaleService.current_label(), "English")
	assert_eq(LocaleService.cycle_locale(false), "ja")
	assert_eq(LocaleService.current_label(), "日本語")
	assert_eq(LocaleService.cycle_locale(false), "zh_TW")

	LocaleService.apply_locale(prev, false)


func test_strings_and_story_resolve_100_percent_in_zh_tw_en_and_ja() -> void:
	var prev := LocaleService.current_locale()
	for csv_path in ["res://i18n/strings.csv", "res://i18n/story.csv"]:
		var file := FileAccess.open(csv_path, FileAccess.READ)
		assert_not_null(file, "Must open " + csv_path)
		var header := file.get_csv_line()
		assert_eq(header[0], "keys")
		assert_eq(header[1], "zh_TW")
		assert_eq(header[2], "en")
		assert_eq(header[3], "ja")
		var keys: Array[String] = []
		while not file.eof_reached():
			var row := file.get_csv_line()
			if row.size() == 1 and row[0].is_empty():
				continue
			assert_eq(row.size(), 4, "%s row %s must have 4 columns" % [csv_path, row[0]])
			assert_false(row[1].strip_edges().is_empty(), "%s empty zh_TW on %s" % [csv_path, row[0]])
			assert_false(row[2].strip_edges().is_empty(), "%s empty en on %s" % [csv_path, row[0]])
			assert_false(row[3].strip_edges().is_empty(), "%s empty ja on %s" % [csv_path, row[0]])
			keys.append(row[0])

		for loc in ["zh_TW", "en", "ja"]:
			LocaleService.apply_locale(loc, false)
			for key in keys:
				var val := String(TranslationServer.translate(key))
				assert_ne(val, key, "%s (%s) missing runtime translation for %s" % [csv_path, loc, key])
				assert_false(val.strip_edges().is_empty(), "%s (%s) empty runtime translation for %s" % [csv_path, loc, key])

	LocaleService.apply_locale(prev, false)


func test_all_bundled_fonts_cover_100_percent_of_trilingual_glyphs() -> void:
	var fonts: Array[Font] = [
		load("res://assets/fonts/StorySans.otf") as Font,
		load("res://assets/fonts/StorySerif.otf") as Font,
		load("res://assets/fonts/Cubic_11.ttf") as Font,
	]
	for font in fonts:
		assert_not_null(font)

	var seen := {}
	for csv_path in ["res://i18n/strings.csv", "res://i18n/story.csv"]:
		var file := FileAccess.open(csv_path, FileAccess.READ)
		file.get_csv_line() # skip header
		while not file.eof_reached():
			var row := file.get_csv_line()
			if row.size() < 4:
				continue
			for col in range(1, 4):
				var text := row[col]
				for i in range(text.length()):
					var cp := text.unicode_at(i)
					if cp >= 0x20:
						seen[cp] = true

	var missing_report: Array[String] = []
	var names := ["StorySans.otf", "StorySerif.otf", "Cubic_11.ttf"]
	for idx in range(fonts.size()):
		var font := fonts[idx]
		var missing := 0
		for cp: int in seen.keys():
			if not font.has_char(cp):
				missing += 1
		if missing > 0:
			missing_report.append("%s missing %d glyphs" % [names[idx], missing])
	assert_eq(missing_report.size(), 0, "Bundled font glyph gaps: %s" % ", ".join(missing_report))


func test_japanese_armory_and_story_dialogue_render_cleanly() -> void:
	var prev := LocaleService.current_locale()
	LocaleService.apply_locale("ja", false)
	assert_eq(tr("GAME_TITLE"), "ゴールデンナイト")
	assert_eq(tr("UI_SHOP_TITLE"), "王室ショップ")
	assert_eq(tr("UI_SHOP_ARMORY"), "武器工房")
	assert_eq(tr("SPEAKER_GOLDIE"), "ゴールデン")
	assert_true(tr("STORY_PROLOGUE_01").contains("キャメロット"))
	assert_eq(tr("UI_HUD_RESONANCE"), "共鳴")
	assert_eq(tr("UI_CAMP_ARMORY"), "工房")
	var ja_prof := EquipmentInventory.defaults()
	ja_prof.coins = 500
	var ja_buy := EquipmentInventory.transact(ja_prof, "buy", "training_sword", "knight", "", "coins", 1)
	assert_true(ja_buy.ok)
	assert_true(str(ja_buy.message).contains("衛兵の長剣"))
	assert_true(str(ja_buy.message).contains("入手しました"))

	LocaleService.apply_locale("en", false)
	assert_eq(tr("GAME_TITLE"), "The Golden Knight")
	assert_eq(tr("SPEAKER_GOLDIE"), "Goldie")
	assert_true(tr("STORY_PROLOGUE_01").contains("Camelot"))
	assert_eq(tr("UI_HUD_RESONANCE"), "Resonance")
	assert_eq(tr("UI_CAMP_ARMORY"), "Armory")
	var en_prof := EquipmentInventory.defaults()
	en_prof.coins = 500
	var en_buy := EquipmentInventory.transact(en_prof, "buy", "training_sword", "knight", "", "coins", 1)
	assert_true(en_buy.ok)
	assert_eq(str(en_buy.message), "Guard Longsword: Owned")
	var en_err := EquipmentInventory.transact(en_prof, "buy", "training_sword", "knight", "", "coins", 1)
	assert_false(en_err.ok)
	assert_true(str(en_err.message).contains("Already owned"))
	var en_gem := GemStore.request(&"gems_120", null)
	assert_eq(str(en_gem.get("message", "")), "Real payments are not enabled yet.")

	LocaleService.apply_locale(prev, false)
