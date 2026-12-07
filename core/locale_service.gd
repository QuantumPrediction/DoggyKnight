class_name LocaleService
extends RefCounted
## Runtime locale management (zh_TW / en, extensible to ja once strings.ja.translation ships).
## Persists user choice in user://locale.cfg without touching save schema v13.
## Defaults to zh_TW when no user preference is saved so existing tests stay deterministic.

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
	var lower := code.to_lower()
	if lower.begins_with("en") and supported.has("en"):
		return "en"
	if lower.begins_with("ja") and supported.has("ja"):
		return "ja"
	if lower.begins_with("ko") and supported.has("ko"):
		return "ko"
	return DEFAULT_LOCALE


static func load_saved_locale(path: String = CONFIG_PATH) -> String:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return DEFAULT_LOCALE
	return normalize_locale(str(cfg.get_value(SECTION, KEY, DEFAULT_LOCALE)))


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
	return apply_locale(load_saved_locale(path), false, path)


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
