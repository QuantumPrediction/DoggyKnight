class_name MonthlyBlessing
extends RefCounted
## 30-Day Royal Monthly Blessing (high-value LTV pass):
## Costs 300 Gems to activate for 30 days (pairs cleanly with $4.99 gems_360 pack without mutating v13 save schema).
## Grants +50 Gems & +120 Coins once per UTC day (1,500 Gems + 3,600 Coins total = 5x return) plus +10% Offline Patrol Coins.

const STATE_PATH := "user://monthly_blessing.cfg"
const SECTION := "blessing"
const COST_GEMS: int = 300
const DURATION_DAYS: int = 30
const DAILY_GEMS: int = 50
const DAILY_COINS: int = 120
const PATROL_BONUS_PCT: int = 10


static func _day(day_override: String) -> String:
	return day_override if not day_override.is_empty() else RetentionRewards.today_key()


static func _load_cfg(path: String) -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(path)
	return cfg


static func status(path: String = STATE_PATH, day_override: String = "") -> Dictionary:
	var cfg := _load_cfg(path)
	var today := _day(day_override)
	var days_left := clampi(int(cfg.get_value(SECTION, "days_left", 0)), 0, DURATION_DAYS * 3)
	var last_claim := str(cfg.get_value(SECTION, "last_claim_day", ""))
	var active := days_left > 0
	var claimable := active and last_claim != today
	return {
		"active": active,
		"days_left": days_left,
		"claimable": claimable,
		"claimed_today": active and last_claim == today,
		"cost_gems": COST_GEMS,
		"daily_gems": DAILY_GEMS,
		"daily_coins": DAILY_COINS,
		"patrol_bonus_pct": PATROL_BONUS_PCT if active else 0,
	}


static func is_active(path: String = STATE_PATH) -> bool:
	return int(_load_cfg(path).get_value(SECTION, "days_left", 0)) > 0


static func has_claimable(path: String = STATE_PATH, day_override: String = "") -> bool:
	return bool(status(path, day_override).claimable)


static func prepare_activate(snapshot: Dictionary, path: String = STATE_PATH) -> Dictionary:
	var eq: Dictionary = snapshot.get("equipment", {})
	if eq.is_empty():
		return {"ok": false, "reason": "invalid_snapshot"}
	if int(eq.get("gems", 0)) < COST_GEMS:
		return {"ok": false, "reason": "insufficient_gems"}
	var cur_days := clampi(int(_load_cfg(path).get_value(SECTION, "days_left", 0)), 0, DURATION_DAYS * 3)
	if cur_days + DURATION_DAYS > DURATION_DAYS * 3:
		return {"ok": false, "reason": "max_stack_reached"}
	eq["gems"] = int(eq.get("gems", 0)) - COST_GEMS
	return {
		"ok": true,
		"kind": "monthly_activate",
		"cost_gems": COST_GEMS,
		"new_days_left": cur_days + DURATION_DAYS,
	}


static func commit_activate(res: Dictionary, path: String = STATE_PATH) -> void:
	var cfg := _load_cfg(path)
	cfg.set_value(SECTION, "days_left", int(res.get("new_days_left", DURATION_DAYS)))
	cfg.save(path)


static func activate(snapshot: Dictionary, path: String = STATE_PATH) -> Dictionary:
	var res := prepare_activate(snapshot, path)
	if res.get("ok", false):
		commit_activate(res, path)
	return res


static func prepare_claim_daily(snapshot: Dictionary, path: String = STATE_PATH, day_override: String = "") -> Dictionary:
	var eq: Dictionary = snapshot.get("equipment", {})
	if eq.is_empty():
		return {"ok": false, "reason": "invalid_snapshot"}
	var st := status(path, day_override)
	if not bool(st.active):
		return {"ok": false, "reason": "not_active"}
	if not bool(st.claimable):
		return {"ok": false, "reason": "already_claimed_today"}
	if int(eq.get("gems", 0)) + DAILY_GEMS > EquipmentInventory.LIMIT or int(eq.get("coins", 0)) + DAILY_COINS > EquipmentInventory.LIMIT:
		return {"ok": false, "reason": "wallet_full"}
	eq["gems"] = int(eq.get("gems", 0)) + DAILY_GEMS
	eq["coins"] = int(eq.get("coins", 0)) + DAILY_COINS
	return {
		"ok": true,
		"kind": "monthly_daily",
		"gems": DAILY_GEMS,
		"coins": DAILY_COINS,
		"today": _day(day_override),
		"next_days_left": maxi(0, int(st.days_left) - 1),
	}


static func commit_claim_daily(res: Dictionary, path: String = STATE_PATH) -> void:
	var cfg := _load_cfg(path)
	cfg.set_value(SECTION, "days_left", int(res.get("next_days_left", 0)))
	cfg.set_value(SECTION, "last_claim_day", str(res.get("today", "")))
	cfg.save(path)


static func claim_daily(snapshot: Dictionary, path: String = STATE_PATH, day_override: String = "") -> Dictionary:
	var res := prepare_claim_daily(snapshot, path, day_override)
	if res.get("ok", false):
		commit_claim_daily(res, path)
	return res
