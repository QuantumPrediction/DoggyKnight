class_name KnightPass
extends RefCounted
## Commercial D7/D30 retention & recurring engagement engine:
## 1. Daily Quests (3 UTC-day missions) & Weekly Quests (3 UTC-week missions) driven by live gameplay.
## 2. 30-Tier Knight's Pass (Free Track + Golden Track unlockable via 280 Gems, zero v13 save mutation).
## Persists in user://knight_pass.cfg with atomic prepare/commit hooks paired with SaveService.

const STATE_PATH := "user://knight_pass.cfg"
const SEASON_ID := "s1_camelot_dawn"
const MAX_TIER: int = 30
const XP_PER_TIER: int = 100
const GOLDEN_UNLOCK_GEMS: int = 280

const DAILY_QUESTS: Array[Dictionary] = [
	{"id": "daily_clear_2", "event": "stage_clear", "target": 2, "xp": 40, "coins": 60, "gems": 0, "shards": 0, "hero_shards": 0},
	{"id": "daily_defeat_30", "event": "enemy_defeat", "target": 30, "xp": 40, "coins": 0, "gems": 10, "shards": 0, "hero_shards": 0},
	{"id": "daily_camp_1", "event": "camp_minigame", "target": 1, "xp": 30, "coins": 0, "gems": 0, "shards": 5, "hero_shards": 0},
]

const WEEKLY_QUESTS: Array[Dictionary] = [
	{"id": "weekly_clear_10", "event": "stage_clear", "target": 10, "xp": 120, "coins": 0, "gems": 30, "shards": 0, "hero_shards": 0},
	{"id": "weekly_boss_3", "event": "boss_defeat", "target": 3, "xp": 120, "coins": 0, "gems": 0, "shards": 0, "hero_shards": 15},
	{"id": "weekly_forge_3", "event": "forge_action", "target": 3, "xp": 100, "coins": 0, "gems": 0, "shards": 20, "hero_shards": 0},
]


static func today_key() -> String:
	return RetentionRewards.today_key()


static func week_key(now_unix: int = 0) -> String:
	var ts := now_unix if now_unix > 0 else int(Time.get_unix_time_from_system())
	# UTC week bucket anchored on Monday (Unix epoch 1970-01-01 was Thursday -> +3 days offset).
	var week_num := int(floor(float(ts + 3 * 86400) / float(7 * 86400)))
	return "W%d" % week_num


static func _day(day_override: String) -> String:
	return day_override if not day_override.is_empty() else today_key()


static func _week(week_override: String, now_unix: int = 0) -> String:
	return week_override if not week_override.is_empty() else week_key(now_unix)


static func _load_cfg(path: String) -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(path)
	return cfg


static func _ensure_rotations(cfg: ConfigFile, day_k: String, week_k: String) -> bool:
	var dirty := false
	if str(cfg.get_value("season", "id", "")) != SEASON_ID:
		cfg.set_value("season", "id", SEASON_ID)
		cfg.set_value("season", "xp", 0)
		cfg.set_value("season", "golden", false)
		cfg.set_value("season", "free_claimed", [])
		cfg.set_value("season", "golden_claimed", [])
		dirty = true
	if str(cfg.get_value("daily", "day", "")) != day_k:
		cfg.set_value("daily", "day", day_k)
		cfg.set_value("daily", "progress", {})
		cfg.set_value("daily", "claimed", [])
		dirty = true
	if str(cfg.get_value("weekly", "week", "")) != week_k:
		cfg.set_value("weekly", "week", week_k)
		cfg.set_value("weekly", "progress", {})
		cfg.set_value("weekly", "claimed", [])
		dirty = true
	return dirty


static func free_reward_for_tier(tier: int) -> Dictionary:
	var t := clampi(tier, 1, MAX_TIER)
	if t == 30:
		return {"coins": 0, "gems": 80, "shards": 0, "hero_shards": 15, "skin": ""}
	if t == 15:
		return {"coins": 0, "gems": 30, "shards": 0, "hero_shards": 0, "skin": "royal_coronation"}
	if t % 5 == 0:
		return {"coins": 0, "gems": 25, "shards": 0, "hero_shards": 5, "skin": ""}
	if t % 3 == 0:
		return {"coins": 0, "gems": 0, "shards": 8, "hero_shards": 0, "skin": ""}
	return {"coins": 90 + t * 10, "gems": 0, "shards": 0, "hero_shards": 0, "skin": ""}


static func golden_reward_for_tier(tier: int) -> Dictionary:
	var t := clampi(tier, 1, MAX_TIER)
	if t == 30:
		return {"coins": 0, "gems": 120, "shards": 0, "hero_shards": 20, "skin": "starlight_astral"}
	if t % 5 == 0:
		return {"coins": 0, "gems": 45, "shards": 0, "hero_shards": 10, "skin": ""}
	if t % 2 == 0:
		return {"coins": 0, "gems": 0, "shards": 14, "hero_shards": 0, "skin": ""}
	return {"coins": 180 + t * 15, "gems": 15, "shards": 0, "hero_shards": 0, "skin": ""}


static func record_event(event_kind: StringName, amount: int = 1, path: String = STATE_PATH,
		day_override: String = "", week_override: String = "", now_unix: int = 0) -> bool:
	if amount <= 0:
		return false
	var cfg := _load_cfg(path)
	var day_k := _day(day_override)
	var week_k := _week(week_override, now_unix)
	var changed := _ensure_rotations(cfg, day_k, week_k)
	var kind := String(event_kind)

	var d_prog: Dictionary = (cfg.get_value("daily", "progress", {}) as Dictionary).duplicate()
	for q in DAILY_QUESTS:
		if str(q.event) == kind:
			var prev := int(d_prog.get(str(q.id), 0))
			var next := mini(int(q.target), prev + amount)
			if next != prev:
				d_prog[str(q.id)] = next
				changed = true
	cfg.set_value("daily", "progress", d_prog)

	var w_prog: Dictionary = (cfg.get_value("weekly", "progress", {}) as Dictionary).duplicate()
	for q in WEEKLY_QUESTS:
		if str(q.event) == kind:
			var prev := int(w_prog.get(str(q.id), 0))
			var next := mini(int(q.target), prev + amount)
			if next != prev:
				w_prog[str(q.id)] = next
				changed = true
	cfg.set_value("weekly", "progress", w_prog)

	if changed:
		cfg.save(path)
	return changed


static func quest_statuses(path: String = STATE_PATH, day_override: String = "",
		week_override: String = "", now_unix: int = 0) -> Dictionary:
	var cfg := _load_cfg(path)
	var day_k := _day(day_override)
	var week_k := _week(week_override, now_unix)
	if _ensure_rotations(cfg, day_k, week_k):
		cfg.save(path)
	var d_prog: Dictionary = cfg.get_value("daily", "progress", {})
	var d_claimed: Array = cfg.get_value("daily", "claimed", [])
	var w_prog: Dictionary = cfg.get_value("weekly", "progress", {})
	var w_claimed: Array = cfg.get_value("weekly", "claimed", [])

	var daily_list: Array[Dictionary] = []
	for q in DAILY_QUESTS:
		var qid := str(q.id)
		var cur := clampi(int(d_prog.get(qid, 0)), 0, int(q.target))
		var claimed := d_claimed.has(qid)
		daily_list.append({
			"id": qid, "scope": "daily", "current": cur, "target": int(q.target),
			"xp": int(q.xp), "claimed": claimed, "claimable": cur >= int(q.target) and not claimed,
			"reward": {"coins": int(q.coins), "gems": int(q.gems), "shards": int(q.shards), "hero_shards": int(q.hero_shards)},
		})

	var weekly_list: Array[Dictionary] = []
	for q in WEEKLY_QUESTS:
		var qid := str(q.id)
		var cur := clampi(int(w_prog.get(qid, 0)), 0, int(q.target))
		var claimed := w_claimed.has(qid)
		weekly_list.append({
			"id": qid, "scope": "weekly", "current": cur, "target": int(q.target),
			"xp": int(q.xp), "claimed": claimed, "claimable": cur >= int(q.target) and not claimed,
			"reward": {"coins": int(q.coins), "gems": int(q.gems), "shards": int(q.shards), "hero_shards": int(q.hero_shards)},
		})

	return {"day": day_k, "week": week_k, "daily": daily_list, "weekly": weekly_list}


static func pass_status(path: String = STATE_PATH, day_override: String = "",
		week_override: String = "", now_unix: int = 0) -> Dictionary:
	var cfg := _load_cfg(path)
	var day_k := _day(day_override)
	var week_k := _week(week_override, now_unix)
	if _ensure_rotations(cfg, day_k, week_k):
		cfg.save(path)
	var xp := clampi(int(cfg.get_value("season", "xp", 0)), 0, MAX_TIER * XP_PER_TIER)
	var tier := clampi(xp / XP_PER_TIER, 0, MAX_TIER)
	var golden := bool(cfg.get_value("season", "golden", false))
	var free_claimed: Array = cfg.get_value("season", "free_claimed", [])
	var golden_claimed: Array = cfg.get_value("season", "golden_claimed", [])
	# A restored profile may be newer than the optional pass file.
	if path in [STATE_PATH, CommerceMockSaveStore.PASS_PATH] and GameState.profile.has("wardrobe"):
		var receipts: Array = GameState.profile.wardrobe.claimed
		if not receipts.is_empty():
			for t in range(1, MAX_TIER + 1):
				if free_reward_for_tier(t).skin in receipts and t not in free_claimed:
					free_claimed.append(t)
				if golden_reward_for_tier(t).skin in receipts and t not in golden_claimed:
					golden_claimed.append(t)
	var claimable_tiers: Array[Dictionary] = []
	for t in range(1, tier + 1):
		if not free_claimed.has(t):
			claimable_tiers.append({"tier": t, "track": "free"})
		if golden and not golden_claimed.has(t):
			claimable_tiers.append({"tier": t, "track": "golden"})
	return {
		"season_id": SEASON_ID,
		"xp": xp,
		"tier": tier,
		"max_tier": MAX_TIER,
		"xp_in_tier": xp % XP_PER_TIER if tier < MAX_TIER else XP_PER_TIER,
		"xp_per_tier": XP_PER_TIER,
		"golden": golden,
		"golden_cost_gems": GOLDEN_UNLOCK_GEMS,
		"free_claimed": free_claimed.duplicate(),
		"golden_claimed": golden_claimed.duplicate(),
		"claimable_count": claimable_tiers.size(),
	}


static func has_any_claimable(path: String = STATE_PATH, day_override: String = "",
		week_override: String = "", now_unix: int = 0) -> bool:
	var q := quest_statuses(path, day_override, week_override, now_unix)
	for entry: Dictionary in q.daily:
		if bool(entry.claimable):
			return true
	for entry: Dictionary in q.weekly:
		if bool(entry.claimable):
			return true
	var p := pass_status(path, day_override, week_override, now_unix)
	return int(p.claimable_count) > 0


static func _find_quest(quest_id: String) -> Dictionary:
	for q in DAILY_QUESTS:
		if str(q.id) == quest_id:
			var out := q.duplicate(true)
			out["scope"] = "daily"
			return out
	for q in WEEKLY_QUESTS:
		if str(q.id) == quest_id:
			var out := q.duplicate(true)
			out["scope"] = "weekly"
			return out
	return {}


static func prepare_claim_quest(snapshot: Dictionary, quest_id: String, path: String = STATE_PATH,
		day_override: String = "", week_override: String = "", now_unix: int = 0) -> Dictionary:
	var qdef := _find_quest(quest_id)
	if qdef.is_empty():
		return {"ok": false, "reason": "invalid_quest"}
	var statuses := quest_statuses(path, day_override, week_override, now_unix)
	var list: Array = statuses.daily if str(qdef.scope) == "daily" else statuses.weekly
	var match_entry: Dictionary = {}
	for entry: Dictionary in list:
		if str(entry.id) == quest_id:
			match_entry = entry
			break
	if match_entry.is_empty() or not bool(match_entry.claimable):
		return {"ok": false, "reason": "quest_not_ready"}
	var reward: Dictionary = match_entry.reward
	var applied := RetentionRewards._apply_wallet(snapshot, reward)
	if not applied.get("ok", false):
		return applied
	return {
		"ok": true,
		"kind": "quest",
		"quest_id": quest_id,
		"scope": str(qdef.scope),
		"xp": int(match_entry.xp),
		"reward": reward.duplicate(true),
		"day": str(statuses.day),
		"week": str(statuses.week),
	}


static func commit_claim_quest(res: Dictionary, path: String = STATE_PATH) -> bool:
	var cfg := _load_cfg(path)
	_ensure_rotations(cfg, str(res.day), str(res.week))
	var scope := str(res.scope)
	var claimed: Array = (cfg.get_value(scope, "claimed", []) as Array).duplicate()
	var qid := str(res.quest_id)
	if not claimed.has(qid):
		claimed.append(qid)
	cfg.set_value(scope, "claimed", claimed)
	var xp := clampi(int(cfg.get_value("season", "xp", 0)) + int(res.xp), 0, MAX_TIER * XP_PER_TIER)
	cfg.set_value("season", "xp", xp)
	return cfg.save(path) == OK


static func claim_quest(snapshot: Dictionary, quest_id: String, path: String = STATE_PATH,
		day_override: String = "", week_override: String = "", now_unix: int = 0) -> Dictionary:
	var res := prepare_claim_quest(snapshot, quest_id, path, day_override, week_override, now_unix)
	if res.get("ok", false):
		commit_claim_quest(res, path)
	return res


static func prepare_unlock_golden(snapshot: Dictionary, path: String = STATE_PATH,
		day_override: String = "", week_override: String = "", now_unix: int = 0) -> Dictionary:
	var status := pass_status(path, day_override, week_override, now_unix)
	if bool(status.golden):
		return {"ok": false, "reason": "already_owned"}
	var eq: Dictionary = snapshot.get("equipment", {})
	if int(eq.get("gems", 0)) < GOLDEN_UNLOCK_GEMS:
		return {"ok": false, "reason": "insufficient_gems"}
	eq["gems"] = int(eq.get("gems", 0)) - GOLDEN_UNLOCK_GEMS
	return {
		"ok": true,
		"kind": "pass_golden",
		"cost_gems": GOLDEN_UNLOCK_GEMS,
		"day": _day(day_override),
		"week": _week(week_override, now_unix),
	}


static func commit_unlock_golden(res: Dictionary, path: String = STATE_PATH) -> bool:
	var cfg := _load_cfg(path)
	_ensure_rotations(cfg, str(res.day), str(res.week))
	cfg.set_value("season", "golden", true)
	return cfg.save(path) == OK


static func unlock_golden(snapshot: Dictionary, path: String = STATE_PATH,
		day_override: String = "", week_override: String = "", now_unix: int = 0) -> Dictionary:
	var res := prepare_unlock_golden(snapshot, path, day_override, week_override, now_unix)
	if res.get("ok", false):
		commit_unlock_golden(res, path)
	return res


static func prepare_claim_tier(snapshot: Dictionary, tier: int, track: String, path: String = STATE_PATH,
		day_override: String = "", week_override: String = "", now_unix: int = 0) -> Dictionary:
	if tier < 1 or tier > MAX_TIER or track not in ["free", "golden"]:
		return {"ok": false, "reason": "invalid_tier"}
	var status := pass_status(path, day_override, week_override, now_unix)
	if tier > int(status.tier):
		return {"ok": false, "reason": "tier_locked"}
	if track == "golden" and not bool(status.golden):
		return {"ok": false, "reason": "golden_required"}
	var claimed_list: Array = status.free_claimed if track == "free" else status.golden_claimed
	if claimed_list.has(tier):
		return {"ok": false, "reason": "already_claimed"}
	var reward := free_reward_for_tier(tier) if track == "free" else golden_reward_for_tier(tier)
	var applied := RetentionRewards._apply_wallet(snapshot, reward)
	if not applied.get("ok", false):
		return applied
	return {
		"ok": true,
		"kind": "pass_tier",
		"tier": tier,
		"track": track,
		"reward": reward,
		"day": _day(day_override),
		"week": _week(week_override, now_unix),
	}


static func mark_tier(res: Dictionary, path: String) -> bool:
	var cfg := _load_cfg(path)
	_ensure_rotations(cfg, str(res.day), str(res.week))
	var key := "free_claimed" if str(res.track) == "free" else "golden_claimed"
	var list: Array = (cfg.get_value("season", key, []) as Array).duplicate()
	var tier := int(res.tier)
	if not list.has(tier):
		list.append(tier)
	cfg.set_value("season", key, list)
	return cfg.save(path) == OK


# Only standalone panels use this adapter. FlowMain commits the outfit with the wallet.
static func commit_claim_tier(res: Dictionary, path: String = STATE_PATH,
		wardrobe_path: String = WardrobeService.STATE_PATH) -> bool:
	var previous := ConfigFile.new()
	if FileAccess.file_exists(path) and previous.load(path) != OK:
		return false
	var skin := str(res.reward.skin)
	if not skin.is_empty():
		var cfg := ConfigFile.new()
		if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(wardrobe_path)):
			return false
		if FileAccess.file_exists(wardrobe_path) and cfg.load(wardrobe_path) != OK:
			return false
		if not cfg.get_value("wardrobe", "owned", []) is Array:
			return false
		res.duplicate_skin = WardrobeService.owns(skin, wardrobe_path)
	if not mark_tier(res, path):
		return false
	if not skin.is_empty() and not res.duplicate_skin and not WardrobeService.grant_skin(skin, wardrobe_path):
		if previous.save(path) != OK:
			push_error("Cannot restore pass after standalone outfit write failed")
		return false
	return true


static func claim_tier(snapshot: Dictionary, tier: int, track: String, path: String = STATE_PATH,
		wardrobe_path: String = WardrobeService.STATE_PATH, day_override: String = "",
		week_override: String = "", now_unix: int = 0) -> Dictionary:
	var candidate := snapshot.duplicate(true)
	var res := prepare_claim_tier(candidate, tier, track, path, day_override, week_override, now_unix)
	if res.get("ok", false):
		if not commit_claim_tier(res, path, wardrobe_path):
			return {"ok": false, "reason": "save_failed"}
		snapshot.merge(candidate, true)
	return res


static func grant_xp(amount: int, path: String = STATE_PATH, day_override: String = "",
		week_override: String = "", now_unix: int = 0) -> int:
	if amount <= 0:
		return 0
	var cfg := _load_cfg(path)
	_ensure_rotations(cfg, _day(day_override), _week(week_override, now_unix))
	var xp := clampi(int(cfg.get_value("season", "xp", 0)) + amount, 0, MAX_TIER * XP_PER_TIER)
	cfg.set_value("season", "xp", xp)
	cfg.save(path)
	return xp
