class_name ControlsConfig
extends RefCounted
## Persisted one-hand mobile ergonomics preferences (user://controls.cfg).
## Zero v13 save schema mutation; shared SSOT across HUD, TouchJoystick, and PurchaseSettings.

const CONFIG_PATH := "user://controls.cfg"
const SECTION := "controls"

static var _cache_loaded := false
static var _left_handed := false
static var _double_tap_ult := false
static var _reduce_flashes := false
static var _dash_listeners: Array[Callable] = []


static func connect_dash(cb: Callable) -> void:
	if not cb.is_valid():
		return
	if not _dash_listeners.has(cb):
		_dash_listeners.append(cb)


static func disconnect_dash(cb: Callable) -> void:
	_dash_listeners.erase(cb)


static func emit_dash_requested() -> void:
	for i in range(_dash_listeners.size() - 1, -1, -1):
		var cb: Callable = _dash_listeners[i]
		if not cb.is_valid():
			_dash_listeners.remove_at(i)
			continue
		cb.call()


static func _load(path: String = CONFIG_PATH) -> Dictionary:
	var cfg := ConfigFile.new()
	var err := cfg.load(path)
	if err != OK:
		return {"left_handed": false, "double_tap_ult": false, "reduce_flashes": false}
	return {
		"left_handed": bool(cfg.get_value(SECTION, "left_handed", false)),
		"reduce_flashes": bool(cfg.get_value(SECTION, "reduce_flashes", false)),
		"double_tap_ult": bool(cfg.get_value(SECTION, "double_tap_ult", false)),
	}


static func _ensure_cache() -> void:
	if _cache_loaded:
		return
	var data := _load(CONFIG_PATH)
	_reduce_flashes = bool(data.reduce_flashes)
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
		_ensure_cache()
		_left_handed = enabled
	return cfg.save(path) == OK


static func set_double_tap_ult(enabled: bool, path: String = CONFIG_PATH) -> bool:
	var cfg := ConfigFile.new()
	cfg.load(path)
	cfg.set_value(SECTION, "double_tap_ult", enabled)
	if path == CONFIG_PATH:
		_ensure_cache()
		_double_tap_ult = enabled
	return cfg.save(path) == OK


static func reduce_flashes(path: String = CONFIG_PATH) -> bool:
	if path == CONFIG_PATH:
		_ensure_cache()
		return _reduce_flashes
	return bool(_load(path).reduce_flashes)


static func set_reduce_flashes(enabled: bool, path: String = CONFIG_PATH) -> bool:
	var cfg := ConfigFile.new()
	cfg.load(path)
	cfg.set_value(SECTION, "reduce_flashes", enabled)
	if cfg.save(path) != OK:
		return false
	if path == CONFIG_PATH:
		_ensure_cache()
		_reduce_flashes = enabled
	return true


static func reset_cache() -> void:
	_cache_loaded = false
	_reduce_flashes = false
	_left_handed = false
	_double_tap_ult = false
	_dash_listeners.clear()
