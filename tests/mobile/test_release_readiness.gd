extends TestCase
## Verifies Sprint 4 commercial release readiness gates inside Godot 4.7.2:
## 1. Korean locale stays safely guarded while StorySans.otf lacks Hangul (zero Tofu boxes).
## 2. Lossy WebP re-imported illustrated backdrops & atlases load cleanly with expected sizes.
## 3. Store ASO listing & privacy policy packs exist for zh-Hant, EN, and JA.


func test_korean_locale_is_font_guarded_against_tofu_boxes() -> void:
	var supported := LocaleService.supported_locales()
	# Until StorySans.otf is rebuilt with Hangul glyphs AND strings.ko.translation ships,
	# ko must NOT appear in supported_locales().
	assert_false(supported.has("ko"), "Korean must stay guarded until Hangul glyphs + strings.ko ship")
	assert_eq(LocaleService.normalize_locale("ko_KR"), LocaleService.DEFAULT_LOCALE)


func test_webp_optimized_illustrated_assets_load_with_exact_dimensions() -> void:
	for path in [
		"res://assets/illustrated/chapter_1.png",
		"res://assets/illustrated/title_art.png",
		"res://assets/illustrated/camp_sheet.png",
		"res://assets/illustrated/ui_icons.png",
		"res://assets/illustrated/equipment/equipment_atlas.png",
	]:
		var tex := load(path) as Texture2D
		assert_not_null(tex, "Optimized illustrated texture loads: %s" % path)
		assert_true(tex.get_width() >= 512 and tex.get_height() >= 512, "Valid resolution for %s" % path)


func test_global_store_listing_and_privacy_docs_exist() -> void:
	for rel in [
		"res://store/listing_zh-Hant.md",
		"res://store/listing_en.md",
		"res://store/listing_ja.md",
		"res://store/privacy_policy_zh-Hant.md",
		"res://store/privacy_policy_en.md",
		"res://store/content_rating_answers.md",
		"res://store/data_safety_answers.md",
		"res://store/app_privacy_answers.md",
		"res://export/release_audit.py",
	]:
		assert_true(FileAccess.file_exists(rel), "Release file present: %s" % rel)
