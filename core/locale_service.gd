class_name LocaleService
extends RefCounted
## Runtime locale management for installed translations.
## Persists user choice in user://locale.cfg without touching save schema v13.
## Follow the device on first iOS launch until the player makes an explicit choice.

const DEFAULT_LOCALE := "zh_TW"
const CONFIG_PATH := "user://locale.cfg"
const SECTION := "locale"
const KEY := "code"

const LOCALE_LABELS := {
	"zh_TW": "繁體中文",
	"en": "English",
	"ja": "日本語",
	"ko": "한국어",
}


static func _has_korean_font_glyphs() -> bool:
	var font := load("res://assets/fonts/StorySans.otf") as Font
	return font != null and font.has_char(0xAC00) and font.has_char(0xD55C)


static func supported_locales() -> PackedStringArray:
	var list := PackedStringArray(["zh_TW"])
	if ResourceLoader.exists("res://i18n/strings.en.translation"):
		list.append("en")
	if ResourceLoader.exists("res://i18n/strings.ja.translation"):
		list.append("ja")
	if ResourceLoader.exists("res://i18n/strings.ko.translation") and _has_korean_font_glyphs():
		list.append("ko")
	return list


static func normalize_locale(code: String) -> String:
	var supported := supported_locales()
	if supported.has(code):
		return code
	var lower := code.to_lower().replace("-", "_").get_slice("_", 0)
	if lower == "en" and supported.has("en"):
		return "en"
	if lower == "ja" and supported.has("ja"):
		return "ja"
	if lower == "ko" and supported.has("ko"):
		return "ko"
	return DEFAULT_LOCALE


static func load_saved_locale(path: String = CONFIG_PATH, device_locale: String = DEFAULT_LOCALE) -> String:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK or not cfg.has_section_key(SECTION, KEY):
		return normalize_locale(device_locale)
	return normalize_locale(str(cfg.get_value(SECTION, KEY)))


static func save_locale(code: String, path: String = CONFIG_PATH) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value(SECTION, KEY, normalize_locale(code))
	cfg.save(path)


static func apply_locale(code: String, persist: bool = true, path: String = CONFIG_PATH) -> String:
	var valid := normalize_locale(code)
	TranslationServer.set_locale(valid)
	if persist:
		save_locale(valid, path)
	return valid


static func apply_saved(path: String = CONFIG_PATH) -> String:
	var device_locale := OS.get_locale() if OS.has_feature("ios") or OS.has_feature("offline_ios") else DEFAULT_LOCALE
	return apply_locale(load_saved_locale(path, device_locale), false, path)


static func current_locale() -> String:
	return normalize_locale(TranslationServer.get_locale())


static func current_label() -> String:
	var code := current_locale()
	return str(LOCALE_LABELS.get(code, code))


static func cycle_locale(persist: bool = true, path: String = CONFIG_PATH) -> String:
	var supported := supported_locales()
	if supported.size() <= 1:
		return apply_locale(DEFAULT_LOCALE, persist, path)
	var idx := supported.find(current_locale())
	var next_code := supported[(idx + 1) % supported.size()]
	return apply_locale(next_code, persist, path)
