class_name ControlsConfig
extends RefCounted
## Persisted one-hand mobile ergonomics preferences (user://controls.cfg).
## Zero v13 save schema mutation; shared SSOT across HUD, TouchJoystick, and PurchaseSettings.

const CONFIG_PATH := "user://controls.cfg"
const SECTION := "controls"

static var _cache_loaded := false
static var _left_handed := false
static var _double_tap_ult := false


static func _load(path: String = CONFIG_PATH) -> Dictionary:
	var cfg := ConfigFile.new()
	var err := cfg.load(path)
	if err != OK:
		return {"left_handed": false, "double_tap_ult": false}
	return {
		"left_handed": bool(cfg.get_value(SECTION, "left_handed", false)),
		"double_tap_ult": bool(cfg.get_value(SECTION, "double_tap_ult", false)),
	}


static func _ensure_cache() -> void:
	if _cache_loaded:
		return
	var data := _load(CONFIG_PATH)
	_left_handed = bool(data.left_handed)
	_double_tap_ult = bool(data.double_tap_ult)
	_cache_loaded = true


static func is_left_handed(path: String = CONFIG_PATH) -> bool:
	if path == CONFIG_PATH:
		_ensure_cache()
		return _left_handed
	return bool(_load(path).left_handed)


static func is_double_tap_ult(path: String = CONFIG_PATH) -> bool:
	if path == CONFIG_PATH:
		_ensure_cache()
		return _double_tap_ult
	return bool(_load(path).double_tap_ult)


static func set_left_handed(enabled: bool, path: String = CONFIG_PATH) -> bool:
	var cfg := ConfigFile.new()
	cfg.load(path)
	cfg.set_value(SECTION, "left_handed", enabled)
	if path == CONFIG_PATH:
		_left_handed = enabled
		_cache_loaded = true
	return cfg.save(path) == OK


static func set_double_tap_ult(enabled: bool, path: String = CONFIG_PATH) -> bool:
	var cfg := ConfigFile.new()
	cfg.load(path)
	cfg.set_value(SECTION, "double_tap_ult", enabled)
	if path == CONFIG_PATH:
		_double_tap_ult = enabled
		_cache_loaded = true
	return cfg.save(path) == OK


static func reset_cache() -> void:
	_cache_loaded = false
	_left_handed = false
	_double_tap_ult = false
