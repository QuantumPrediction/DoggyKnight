class_name DailyTrials
extends RefCounted
const CANDIDATES: Array[String] = ["shield_warden", "storm_weaver"]

static func day_at(unix_time: int) -> int:
	return maxi(0, unix_time / 86400)

static func status(profile: Dictionary, id: Variant, unix_time: int) -> String:
	if EntitlementResolver.offline_ios() or str(id) not in CANDIDATES or EntitlementResolver.owns(profile, id):
		return "ineligible"
	var trial: Dictionary = profile.daily_trial
	if trial.state in ["reserved", "active"]:
		return str(trial.state) if str(trial.character_id) == str(id) else "occupied"
	var day := day_at(unix_time)
	if day < int(trial.highest_day):
		return "clock_changed"
	return "used" if int(trial.day) == day else "available"

static func reserve(profile: Dictionary, id: Variant, unix_time: int, authorization: Dictionary, mock_allowed: bool = false) -> Dictionary:
	var available := status(profile, id, unix_time)
	if available != "available":
		return {"ok": false, "reason": available}
	var source := str(authorization.get("source", ""))
	var request_id := str(authorization.get("request_id", ""))
	var permitted: bool = source == "ad_free" and EntitlementResolver.resolve(profile).ad_free
	permitted = permitted or (source == "mock" and mock_allowed and ProfileState.flag(authorization.get("rewarded", false)))
	# Native ad proof is introduced at Phase 3; no arbitrary 'success' grants here.
	if not permitted or request_id.is_empty() or request_id.length() > 96 or request_id == str(profile.daily_trial.get("request_id", "")):
		return {"ok": false, "reason": "unavailable"}
	var day := day_at(unix_time)
	profile.daily_trial = {"day": day, "highest_day": maxi(day, int(profile.daily_trial.highest_day)), "character_id": str(id), "state": "reserved", "request_id": request_id, "run_id": ""}
	return {"ok": true, "character_id": str(id)}

static func seconds_to_reset(unix_time: int) -> int:
	return 86400 - posmod(unix_time, 86400)
