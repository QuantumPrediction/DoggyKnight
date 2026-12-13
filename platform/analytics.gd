class_name PlatformAnalytics
extends Node
## Commercial Funnel Telemetry & Privacy-Gated Analytics Bridge (DEV_PLAN 4.8 / Sprint 7).
##
## - Remains 100% offline / zero network transmission while ENABLED == false (fail-closed).
## - Strictly honors user privacy consent (ATT / GDPR): revoking consent clears buffered events.
## - Records bounded PII-free funnel events into an in-memory + local ring buffer (max 256)
##   and forwards cleanly to any registered native provider (Firebase Analytics / GameAnalytics)
##   once authorized on the signed store release branch.

const ENABLED: bool = false
const QUEUE_PATH := "user://telemetry_queue.jsonl"
const CONSENT_PATH := "user://privacy.cfg"
const MAX_BUFFERED_EVENTS: int = 256
static var active_instance: PlatformAnalytics = null

const FUNNEL_EVENTS: Array[StringName] = [
	&"session_start",
	&"endless_milestone_claim",
	&"rt_hero_unlock",
	&"stage_start",
	&"stage_complete",
	&"stage_fail",
	&"revive_offer",
	&"revive_accept",
	&"shop_view",
	&"iap_attempt",
	&"iap_success",
	&"quest_claim",
	&"pass_tier_claim",
	&"pass_golden_unlock",
	&"skin_unlock",
	&"skin_equip",
	&"rewarded_ad_claim",
	&"retention_claim",
]

var consent_path: String = CONSENT_PATH
var _consent: bool = false
var _provider: Object = null
var _buffer: Array[Dictionary] = []
var _session_id: String = ""


static func load_saved_consent(path: String = CONSENT_PATH) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return false
	return bool(cfg.get_value("privacy", "analytics_consent", false))


static func apply_consent(granted: bool, path: String = CONSENT_PATH) -> void:
	if active_instance != null and is_instance_valid(active_instance) and active_instance.consent_path == path:
		active_instance.set_consent(granted)
		return
	var cfg := ConfigFile.new()
	cfg.load(path)
	cfg.set_value("privacy", "analytics_consent", granted)
	cfg.save(path)
	if not granted and FileAccess.file_exists(QUEUE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(QUEUE_PATH))


func _ready() -> void:
	_session_id = "s_%d" % int(Time.get_unix_time_from_system())
	_consent = load_saved_consent(consent_path)
	active_instance = self


func _exit_tree() -> void:
	if active_instance == self:
		active_instance = null


func is_available() -> bool:
	return ENABLED and _provider != null


func has_consent() -> bool:
	return _consent


func register_provider(provider: Object) -> void:
	_provider = provider
	if _provider != null and _provider.has_method(&"set_consent"):
		_provider.call(&"set_consent", _consent)


## 玩家是否同意分析(接真實服務時,未同意前不得送出任何事件;撤回同意時清空暫存)。
func set_consent(granted: bool) -> void:
	_consent = granted
	var cfg := ConfigFile.new()
	cfg.load(consent_path)
	cfg.set_value("privacy", "analytics_consent", granted)
	cfg.save(consent_path)
	if not _consent:
		_buffer.clear()
		if FileAccess.file_exists(QUEUE_PATH):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(QUEUE_PATH))
	if _provider != null and _provider.has_method(&"set_consent"):
		_provider.call(&"set_consent", granted)
	PlatformLog.note("analytics", "set_consent(%s) live=%s" % [granted, is_available()])


func log_event(event_name: StringName, params: Dictionary = {}) -> void:
	if event_name == &"":
		return
	var sanitized := _sanitize_params(params)
	var record := {
		"event": String(event_name),
		"ts_utc": int(Time.get_unix_time_from_system()),
		"session": _session_id,
		"locale": LocaleService.current_locale(),
		"version": str(ProjectSettings.get_setting("application/config/version", "1.0.0")),
		"params": sanitized,
	}
	if _consent:
		_buffer.append(record)
		while _buffer.size() > MAX_BUFFERED_EVENTS:
			_buffer.pop_front()
		_flush_local_ring()
		if is_available() and _provider.has_method(&"log_event"):
			_provider.call(&"log_event", String(event_name), sanitized)
	PlatformLog.note("analytics", "log_event(%s, %s) consent=%s" % [event_name, sanitized, _consent])


func recent_events() -> Array[Dictionary]:
	return _buffer.duplicate(true)


func funnel_counts() -> Dictionary:
	var counts := {}
	for rec in _buffer:
		var ev := str(rec.get("event", ""))
		counts[ev] = int(counts.get(ev, 0)) + 1
	return counts


func _sanitize_params(raw: Dictionary) -> Dictionary:
	var out := {}
	for k in raw:
		var key := str(k).strip_edges().left(40)
		if key.is_empty():
			continue
		var v: Variant = raw[k]
		if v is bool or v is int or v is float:
			out[key] = v
		else:
			out[key] = str(v).left(80)
	return out


func _flush_local_ring() -> void:
	var file := FileAccess.open(QUEUE_PATH, FileAccess.WRITE)
	if file == null:
		return
	for rec in _buffer:
		file.store_line(JSON.stringify(rec))
