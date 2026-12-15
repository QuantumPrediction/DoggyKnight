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
static var _colorblind_safe := false
static var _compact_hud := false
static var _high_refresh := true
static var _reduce_motion := false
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
		return {
			"left_handed": false,
			"double_tap_ult": false,
			"reduce_flashes": false,
			"reduce_motion": false,
			"colorblind_safe": false,
			"compact_hud": false,
			"high_refresh": true,
		}
	return {
		"left_handed": bool(cfg.get_value(SECTION, "left_handed", false)),
		"reduce_flashes": bool(cfg.get_value(SECTION, "reduce_flashes", false)),
		"reduce_motion": bool(cfg.get_value(SECTION, "reduce_motion", false)),
		"double_tap_ult": bool(cfg.get_value(SECTION, "double_tap_ult", false)),
		"colorblind_safe": bool(cfg.get_value(SECTION, "colorblind_safe", false)),
		"compact_hud": bool(cfg.get_value(SECTION, "compact_hud", false)),
		"high_refresh": bool(cfg.get_value(SECTION, "high_refresh", true)),
	}


static func _ensure_cache() -> void:
	if _cache_loaded:
		return
	var data := _load(CONFIG_PATH)
	_reduce_flashes = bool(data.reduce_flashes)
	_reduce_motion = bool(data.reduce_motion)
	_left_handed = bool(data.left_handed)
	_double_tap_ult = bool(data.double_tap_ult)
	_colorblind_safe = bool(data.colorblind_safe)
	_compact_hud = bool(data.compact_hud)
	_high_refresh = bool(data.high_refresh)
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


static func reduce_motion(path: String = CONFIG_PATH) -> bool:
	if path == CONFIG_PATH:
		_ensure_cache()
		return _reduce_motion or _reduce_flashes
	var data := _load(path)
	return bool(data.reduce_motion) or bool(data.reduce_flashes)


static func set_reduce_motion(enabled: bool, path: String = CONFIG_PATH) -> bool:
	var cfg := ConfigFile.new()
	cfg.load(path)
	cfg.set_value(SECTION, "reduce_motion", enabled)
	if cfg.save(path) != OK:
		return false
	if path == CONFIG_PATH:
		_ensure_cache()
		_reduce_motion = enabled
	return true


static func colorblind_safe(path: String = CONFIG_PATH) -> bool:
	if path == CONFIG_PATH:
		_ensure_cache()
		return _colorblind_safe
	return bool(_load(path).colorblind_safe)


static func set_colorblind_safe(enabled: bool, path: String = CONFIG_PATH) -> bool:
	var cfg := ConfigFile.new()
	cfg.load(path)
	cfg.set_value(SECTION, "colorblind_safe", enabled)
	if cfg.save(path) != OK:
		return false
	if path == CONFIG_PATH:
		_ensure_cache()
		_colorblind_safe = enabled
	return true


static func compact_hud(path: String = CONFIG_PATH) -> bool:
	if path == CONFIG_PATH:
		_ensure_cache()
		return _compact_hud
	return bool(_load(path).compact_hud)


static func set_compact_hud(enabled: bool, path: String = CONFIG_PATH) -> bool:
	var cfg := ConfigFile.new()
	cfg.load(path)
	cfg.set_value(SECTION, "compact_hud", enabled)
	if cfg.save(path) != OK:
		return false
	if path == CONFIG_PATH:
		_ensure_cache()
		_compact_hud = enabled
	return true


static func high_refresh(path: String = CONFIG_PATH) -> bool:
	if path == CONFIG_PATH:
		_ensure_cache()
		return _high_refresh
	return bool(_load(path).high_refresh)


static func set_high_refresh(enabled: bool, path: String = CONFIG_PATH) -> bool:
	var cfg := ConfigFile.new()
	cfg.load(path)
	cfg.set_value(SECTION, "high_refresh", enabled)
	if cfg.save(path) != OK:
		return false
	if path == CONFIG_PATH:
		_ensure_cache()
		_high_refresh = enabled
	return true


static func reset_cache() -> void:
	_cache_loaded = false
	_reduce_flashes = false
	_reduce_motion = false
	_left_handed = false
	_double_tap_ult = false
	_colorblind_safe = false
	_compact_hud = false
	_high_refresh = true
	_dash_listeners.clear()
