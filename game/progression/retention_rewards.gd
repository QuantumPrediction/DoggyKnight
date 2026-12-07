class_name RetentionRewards
extends RefCounted
## Commercial D1/D3/D7 retention engine:
## 1. 7-Day Knight's Welcome Carnival (cumulative non-punishing daily check-in).
## 2. Offline Royal Patrol Rewards (scales with chapters_cleared, capped at 12h, min 10m).
## Persists state in user://retention.cfg (zero v13 save schema mutation) and provides
## explicit commit hooks so rewards are only marked claimed after atomic SaveService writes.

const STATE_PATH := "user://retention.cfg"
const MIN_PATROL_SECONDS: int = 600
const MAX_PATROL_SECONDS: int = 43200  # 12 hours

const SEVEN_DAY_REWARDS: Array[Dictionary] = [
	{"day": 1, "coins": 150, "gems": 0, "shards": 0, "hero_shards": 0},
	{"day": 2, "coins": 0, "gems": 20, "shards": 0, "hero_shards": 0},
	{"day": 3, "coins": 0, "gems": 0, "shards": 10, "hero_shards": 0},
	{"day": 4, "coins": 0, "gems": 0, "shards": 0, "hero_shards": 5},
	{"day": 5, "coins": 0, "gems": 30, "shards": 0, "hero_shards": 0},
	{"day": 6, "coins": 250, "gems": 0, "shards": 15, "hero_shards": 0},
	{"day": 7, "coins": 0, "gems": 60, "shards": 0, "hero_shards": 10},
]


static func today_key() -> String:
	var d := Time.get_date_dict_from_system(true)
	return "%04d-%02d-%02d" % [int(d.year), int(d.month), int(d.day)]


static func _now(now_unix: int) -> int:
	return now_unix if now_unix > 0 else int(Time.get_unix_time_from_system())


static func _day(day_override: String) -> String:
	return day_override if not day_override.is_empty() else today_key()


static func _load_cfg(path: String) -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(path)
	return cfg


static func ensure_patrol_started(path: String = STATE_PATH, now_unix: int = 0) -> int:
	var cfg := _load_cfg(path)
	var started := int(cfg.get_value("patrol", "started_unix", 0))
	if started <= 0:
		started = _now(now_unix)
		cfg.set_value("patrol", "started_unix", started)
		cfg.save(path)
	return started


static func checkin_status(path: String = STATE_PATH, day_override: String = "") -> Dictionary:
	var cfg := _load_cfg(path)
	var claimed_days := clampi(int(cfg.get_value("carnival", "claimed_days", 0)), 0, SEVEN_DAY_REWARDS.size())
	var last_day := str(cfg.get_value("carnival", "last_day", ""))
	var today := _day(day_override)
	var completed := claimed_days >= SEVEN_DAY_REWARDS.size()
	var can_claim := not completed and last_day != today
	var next_day := mini(claimed_days + 1, SEVEN_DAY_REWARDS.size())
	return {
		"claimed_days": claimed_days,
		"total_days": SEVEN_DAY_REWARDS.size(),
		"last_day": last_day,
		"today": today,
		"completed": completed,
		"can_claim": can_claim,
		"next_day": next_day,
		"next_reward": SEVEN_DAY_REWARDS[next_day - 1] if not completed else {},
	}


static func patrol_status(chapters_cleared: int, path: String = STATE_PATH, now_unix: int = 0,
		monthly_path: String = MonthlyBlessing.STATE_PATH) -> Dictionary:
	var now := _now(now_unix)
	var cfg := _load_cfg(path)
	var started := int(cfg.get_value("patrol", "started_unix", 0))
	if started <= 0:
		started = ensure_patrol_started(path, now)
	# Protect against backward device clock jumps cleanly.
	var elapsed := clampi(now - started, 0, MAX_PATROL_SECONDS)
	var tier := clampi(chapters_cleared + 1, 1, GameState.CHAPTER_COUNT)
	var coins_per_hour := 40 + tier * 20
	var shards_per_hour := 1 + int(tier >= 3) + int(tier >= 5)
	var coins := int(floor(float(elapsed) * float(coins_per_hour) / 3600.0))
	var shards := int(floor(float(elapsed) * float(shards_per_hour) / 3600.0))
	if elapsed >= MIN_PATROL_SECONDS:
		coins = maxi(coins, 10)
	var bonus_pct := MonthlyBlessing.PATROL_BONUS_PCT if MonthlyBlessing.is_active(monthly_path) else 0
	if bonus_pct > 0 and coins > 0:
		coins = roundi(float(coins) * (1.0 + float(bonus_pct) / 100.0))
	return {
		"started_unix": started,
		"elapsed_sec": elapsed,
		"max_sec": MAX_PATROL_SECONDS,
		"tier": tier,
		"coins": coins,
		"shards": shards,
		"patrol_bonus_pct": bonus_pct,
		"claimable": elapsed >= MIN_PATROL_SECONDS and (coins > 0 or shards > 0),
	}


static func has_any_claimable(chapters_cleared: int, path: String = STATE_PATH,
		day_override: String = "", now_unix: int = 0) -> bool:
	var c := checkin_status(path, day_override)
	if bool(c.can_claim):
		return true
	var p := patrol_status(chapters_cleared, path, now_unix)
	return bool(p.claimable)


static func reward_summary(reward: Dictionary) -> String:
	var parts: Array[String] = []
	if int(reward.get("coins", 0)) > 0:
		parts.append(String(TranslationServer.translate("UI_SHOP_REWARD_COINS")) % int(reward.coins))
	if int(reward.get("gems", 0)) > 0:
		parts.append(String(TranslationServer.translate("UI_SHOP_REWARD_GEMS")) % int(reward.gems))
	if int(reward.get("shards", 0)) > 0:
		parts.append(String(TranslationServer.translate("UI_SHOP_REWARD_SHARDS")) % int(reward.shards))
	if int(reward.get("hero_shards", 0)) > 0:
		parts.append(String(TranslationServer.translate("UI_RETENTION_REWARD_HERO_SHARDS")) % int(reward.hero_shards))
	return " · ".join(parts)


static func short_reward_label(reward: Dictionary) -> String:
	var parts: Array[String] = []
	if int(reward.get("gems", 0)) > 0:
		parts.append(String(TranslationServer.translate("UI_SHOP_REWARD_GEMS")) % int(reward.gems))
	if int(reward.get("hero_shards", 0)) > 0:
		parts.append(String(TranslationServer.translate("UI_FORGE_COST_HERO_SHARDS")) % int(reward.hero_shards))
	if int(reward.get("shards", 0)) > 0:
		parts.append(String(TranslationServer.translate("UI_SHOP_REWARD_SHARDS")) % int(reward.shards))
	if int(reward.get("coins", 0)) > 0:
		parts.append(String(TranslationServer.translate("UI_SHOP_REWARD_COINS")) % int(reward.coins))
	return "\n".join(parts)


static func _apply_wallet(snapshot: Dictionary, reward: Dictionary) -> Dictionary:
	var equipment: Dictionary = snapshot.get("equipment", {})
	var profile: Dictionary = snapshot.get("profile", {})
	for key in ["coins", "gems", "shards"]:
		var add := int(reward.get(key, 0))
		if add > 0 and int(equipment.get(key, 0)) + add > EquipmentInventory.LIMIT:
			return {"ok": false, "reason": "wallet_full"}
	for key in ["coins", "gems", "shards"]:
		var add := int(reward.get(key, 0))
		if add > 0:
			equipment[key] = int(equipment.get(key, 0)) + add
	var h_add := int(reward.get("hero_shards", 0))
	if h_add > 0:
		profile["hero_shards"] = int(profile.get("hero_shards", 0)) + h_add
	return {"ok": true}


static func prepare_checkin(snapshot: Dictionary, path: String = STATE_PATH, day_override: String = "") -> Dictionary:
	var status := checkin_status(path, day_override)
	if status.completed:
		return {"ok": false, "reason": "all_claimed"}
	if not status.can_claim:
		return {"ok": false, "reason": "already_claimed_today"}
	var reward: Dictionary = status.next_reward
	var applied := _apply_wallet(snapshot, reward)
	if not applied.get("ok", false):
		return applied
	return {
		"ok": true,
		"kind": "checkin",
		"day": int(status.next_day),
		"reward": reward.duplicate(true),
		"today": str(status.today),
	}


static func commit_checkin(day: int, today: String, path: String = STATE_PATH) -> void:
	var cfg := _load_cfg(path)
	cfg.set_value("carnival", "claimed_days", clampi(day, 0, SEVEN_DAY_REWARDS.size()))
	cfg.set_value("carnival", "last_day", today)
	cfg.save(path)


static func claim_checkin(snapshot: Dictionary, path: String = STATE_PATH, day_override: String = "") -> Dictionary:
	var res := prepare_checkin(snapshot, path, day_override)
	if res.get("ok", false):
		commit_checkin(int(res.day), str(res.today), path)
	return res


static func prepare_patrol(snapshot: Dictionary, chapters_cleared: int, path: String = STATE_PATH, now_unix: int = 0,
		monthly_path: String = MonthlyBlessing.STATE_PATH) -> Dictionary:
	var now := _now(now_unix)
	var status := patrol_status(chapters_cleared, path, now, monthly_path)
	if not status.claimable:
		return {"ok": false, "reason": "not_ready"}
	var reward := {"coins": int(status.coins), "gems": 0, "shards": int(status.shards), "hero_shards": 0}
	var applied := _apply_wallet(snapshot, reward)
	if not applied.get("ok", false):
		return applied
	return {
		"ok": true,
		"kind": "patrol",
		"reward": reward,
		"claimed_unix": now,
	}


static func commit_patrol(claimed_unix: int, path: String = STATE_PATH) -> void:
	var cfg := _load_cfg(path)
	cfg.set_value("patrol", "started_unix", claimed_unix)
	cfg.save(path)


static func claim_patrol(snapshot: Dictionary, chapters_cleared: int, path: String = STATE_PATH, now_unix: int = 0,
		monthly_path: String = MonthlyBlessing.STATE_PATH) -> Dictionary:
	var res := prepare_patrol(snapshot, chapters_cleared, path, now_unix, monthly_path)
	if res.get("ok", false):
		commit_patrol(int(res.claimed_unix), path)
	return res
