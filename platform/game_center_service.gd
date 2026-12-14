class_name GameCenterService
extends RefCounted
## Production-grade, fail-closed Apple Game Center & Google Play Games Services contract.
## - 30 curated Dog Knight achievements + 2 Endless Leaderboards (weekly & all-time).
## - Strictly fail-closed (LIVE_GAME_CENTER_ENABLED = false) until native GameKit/GPGS
##   singletons are linked on the signed release branch.
## - Persists offline unlocks and pending sync queue in user://game_center.cfg (zero v13 save schema mutation).

const LIVE_GAME_CENTER_ENABLED: bool = false
const BUNDLE_PREFIX := "com.quantumprediction.doggyknight."
const STATE_PATH := "user://game_center.cfg"

const LEADERBOARDS: Array[Dictionary] = [
	{
		"id": "endless_weekly",
		"store_id": BUNDLE_PREFIX + "lb.endless_weekly",
		"title_key": "UI_GC_LB_WEEKLY",
		"sort": "high_to_low",
	},
	{
		"id": "endless_alltime",
		"store_id": BUNDLE_PREFIX + "lb.endless_alltime",
		"title_key": "UI_GC_LB_ALLTIME",
		"sort": "high_to_low",
	},
]

const ACHIEVEMENTS: Array[Dictionary] = [
	# Story & Bosses (12)
	{"id": "excalibur_drawn", "cat": "story", "pts": 20, "title_key": "UI_ACH_EXCALIBUR_TITLE", "desc_key": "UI_ACH_EXCALIBUR_DESC"},
	{"id": "ch1_clear", "cat": "story", "pts": 25, "title_key": "UI_ACH_CH1_TITLE", "desc_key": "UI_ACH_CH1_DESC"},
	{"id": "ch2_clear", "cat": "story", "pts": 25, "title_key": "UI_ACH_CH2_TITLE", "desc_key": "UI_ACH_CH2_DESC"},
	{"id": "ch3_clear", "cat": "story", "pts": 30, "title_key": "UI_ACH_CH3_TITLE", "desc_key": "UI_ACH_CH3_DESC"},
	{"id": "ch4_clear", "cat": "story", "pts": 30, "title_key": "UI_ACH_CH4_TITLE", "desc_key": "UI_ACH_CH4_DESC"},
	{"id": "ch5_clear", "cat": "story", "pts": 35, "title_key": "UI_ACH_CH5_TITLE", "desc_key": "UI_ACH_CH5_DESC"},
	{"id": "ch6_clear", "cat": "story", "pts": 50, "title_key": "UI_ACH_CH6_TITLE", "desc_key": "UI_ACH_CH6_DESC"},
	{"id": "boss_black_knight", "cat": "boss", "pts": 25, "title_key": "UI_ACH_BOSS1_TITLE", "desc_key": "UI_ACH_BOSS1_DESC"},
	{"id": "boss_green_knight", "cat": "boss", "pts": 25, "title_key": "UI_ACH_BOSS2_TITLE", "desc_key": "UI_ACH_BOSS2_DESC"},
	{"id": "boss_morgana", "cat": "boss", "pts": 30, "title_key": "UI_ACH_BOSS3_TITLE", "desc_key": "UI_ACH_BOSS3_DESC"},
	{"id": "boss_kraken", "cat": "boss", "pts": 30, "title_key": "UI_ACH_BOSS4_TITLE", "desc_key": "UI_ACH_BOSS4_DESC"},
	{"id": "boss_twin_dragons", "cat": "boss", "pts": 40, "title_key": "UI_ACH_BOSS5_TITLE", "desc_key": "UI_ACH_BOSS5_DESC"},
	# Combat Mastery (8)
	{"id": "combo_10", "cat": "combat", "pts": 15, "title_key": "UI_ACH_COMBO10_TITLE", "desc_key": "UI_ACH_COMBO10_DESC"},
	{"id": "combo_25", "cat": "combat", "pts": 25, "title_key": "UI_ACH_COMBO25_TITLE", "desc_key": "UI_ACH_COMBO25_DESC"},
	{"id": "combo_50", "cat": "combat", "pts": 40, "title_key": "UI_ACH_COMBO50_TITLE", "desc_key": "UI_ACH_COMBO50_DESC"},
	{"id": "perfect_dodge_counter", "cat": "combat", "pts": 25, "title_key": "UI_ACH_DODGE_TITLE", "desc_key": "UI_ACH_DODGE_DESC"},
	{"id": "shield_guard_hero", "cat": "combat", "pts": 25, "title_key": "UI_ACH_GUARD_TITLE", "desc_key": "UI_ACH_GUARD_DESC"},
	{"id": "synergy_spark", "cat": "combat", "pts": 30, "title_key": "UI_ACH_SYNERGY_TITLE", "desc_key": "UI_ACH_SYNERGY_DESC"},
	{"id": "trick_evolution", "cat": "combat", "pts": 30, "title_key": "UI_ACH_EVOLVE_TITLE", "desc_key": "UI_ACH_EVOLVE_DESC"},
	{"id": "round_table_climax", "cat": "combat", "pts": 35, "title_key": "UI_ACH_CLIMAX_TITLE", "desc_key": "UI_ACH_CLIMAX_DESC"},
	# Roster, Forge & Cozy Camp (6)
	{"id": "recruit_lancelot", "cat": "roster", "pts": 30, "title_key": "UI_ACH_LANCELOT_TITLE", "desc_key": "UI_ACH_LANCELOT_DESC"},
	{"id": "recruit_tristan", "cat": "roster", "pts": 30, "title_key": "UI_ACH_TRISTAN_TITLE", "desc_key": "UI_ACH_TRISTAN_DESC"},
	{"id": "full_roster", "cat": "roster", "pts": 50, "title_key": "UI_ACH_ROSTER_TITLE", "desc_key": "UI_ACH_ROSTER_DESC"},
	{"id": "royal_wardrobe", "cat": "roster", "pts": 25, "title_key": "UI_ACH_WARDROBE_TITLE", "desc_key": "UI_ACH_WARDROBE_DESC"},
	{"id": "epic_forge", "cat": "roster", "pts": 30, "title_key": "UI_ACH_FORGE_TITLE", "desc_key": "UI_ACH_FORGE_DESC"},
	{"id": "campfire_pats", "cat": "camp", "pts": 20, "title_key": "UI_ACH_PET_TITLE", "desc_key": "UI_ACH_PET_DESC"},
	# Endless Trials (4)
	{"id": "endless_w5", "cat": "endless", "pts": 20, "title_key": "UI_ACH_EW5_TITLE", "desc_key": "UI_ACH_EW5_DESC"},
	{"id": "endless_w10", "cat": "endless", "pts": 30, "title_key": "UI_ACH_EW10_TITLE", "desc_key": "UI_ACH_EW10_DESC"},
	{"id": "endless_w20", "cat": "endless", "pts": 45, "title_key": "UI_ACH_EW20_TITLE", "desc_key": "UI_ACH_EW20_DESC"},
	{"id": "endless_w50", "cat": "endless", "pts": 100, "title_key": "UI_ACH_EW50_TITLE", "desc_key": "UI_ACH_EW50_DESC"},
]

static var _listeners: Array[Callable] = []


static func connect_unlocked(cb: Callable) -> void:
	if cb.is_valid() and not _listeners.has(cb):
		_listeners.append(cb)


static func disconnect_unlocked(cb: Callable) -> void:
	_listeners.erase(cb)


static func clear_listeners() -> void:
	_listeners.clear()


static func is_live_available(provider: Object = null) -> bool:
	if not LIVE_GAME_CENTER_ENABLED or provider == null:
		return false
	return provider.has_method(&"report_achievement") and provider.has_method(&"submit_score")


static func store_id_for(achievement_id: String) -> String:
	return BUNDLE_PREFIX + "ach." + achievement_id


static func spec_for(achievement_id: String) -> Dictionary:
	for item in ACHIEVEMENTS:
		if String(item.id) == achievement_id:
			return item
	return {}


static func total_points() -> int:
	var sum := 0
	for item in ACHIEVEMENTS:
		sum += int(item.pts)
	return sum


static func load_state(path: String = STATE_PATH) -> Dictionary:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return {"unlocked": {}, "progress": {}, "pending": [], "scores": {}}
	return {
		"unlocked": (cfg.get_value("gc", "unlocked", {}) as Dictionary).duplicate(true),
		"progress": (cfg.get_value("gc", "progress", {}) as Dictionary).duplicate(true),
		"pending": (cfg.get_value("gc", "pending", []) as Array).duplicate(true),
		"scores": (cfg.get_value("gc", "scores", {}) as Dictionary).duplicate(true),
	}


static func _save_state(state: Dictionary, path: String = STATE_PATH) -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("gc", "unlocked", state.get("unlocked", {}))
	cfg.set_value("gc", "progress", state.get("progress", {}))
	cfg.set_value("gc", "pending", state.get("pending", []))
	cfg.set_value("gc", "scores", state.get("scores", {}))
	return cfg.save(path) == OK


static func is_unlocked(achievement_id: String, path: String = STATE_PATH) -> bool:
	var state := load_state(path)
	return (state.unlocked as Dictionary).has(achievement_id)


static func unlock(achievement_id: String, path: String = STATE_PATH, now_unix: int = 0) -> Dictionary:
	var spec := spec_for(achievement_id)
	if spec.is_empty():
		return {"ok": false, "reason": "unknown_achievement"}
	var state := load_state(path)
	var unlocked: Dictionary = state.unlocked
	if unlocked.has(achievement_id):
		return {"ok": true, "newly_unlocked": false, "spec": spec}
	var ts := now_unix if now_unix > 0 else int(Time.get_unix_time_from_system())
	unlocked[achievement_id] = ts
	var progress: Dictionary = state.progress
	progress[achievement_id] = 100.0
	var pending: Array = state.pending
	if not pending.has(achievement_id):
		pending.append(achievement_id)
	state["unlocked"] = unlocked
	state["progress"] = progress
	state["pending"] = pending
	var saved := _save_state(state, path)
	if saved and path == STATE_PATH:
		for i in range(_listeners.size() - 1, -1, -1):
			var cb: Callable = _listeners[i]
			if not cb.is_valid():
				_listeners.remove_at(i)
				continue
			cb.call(spec)
	return {"ok": saved, "newly_unlocked": saved, "spec": spec}


static func report_progress(achievement_id: String, percent: float, path: String = STATE_PATH) -> Dictionary:
	var spec := spec_for(achievement_id)
	if spec.is_empty():
		return {"ok": false, "reason": "unknown_achievement"}
	var clamped := clampf(percent, 0.0, 100.0)
	if clamped >= 100.0:
		return unlock(achievement_id, path)
	var state := load_state(path)
	var progress: Dictionary = state.progress
	progress[achievement_id] = maxf(float(progress.get(achievement_id, 0.0)), clamped)
	state["progress"] = progress
	return {"ok": _save_state(state, path), "newly_unlocked": false, "percent": progress[achievement_id]}


static func submit_score(leaderboard_id: String, score: int, path: String = STATE_PATH) -> Dictionary:
	var valid := false
	for lb in LEADERBOARDS:
		if String(lb.id) == leaderboard_id:
			valid = true
			break
	if not valid:
		return {"ok": false, "reason": "unknown_leaderboard"}
	var state := load_state(path)
	var scores: Dictionary = state.scores
	var prev := int(scores.get(leaderboard_id, 0))
	var best := maxi(prev, maxi(0, score))
	scores[leaderboard_id] = best
	state["scores"] = scores
	return {"ok": _save_state(state, path), "best": best, "improved": best > prev, "synced_live": false}


static func flush_pending(provider: Object = null, path: String = STATE_PATH) -> Dictionary:
	var state := load_state(path)
	var pending: Array = state.pending
	if not is_live_available(provider):
		return {"ok": false, "reason": "live_game_center_disabled", "pending": pending.size()}
	var flushed := 0
	var remaining: Array = []
	for ach_id in pending:
		if bool(provider.call(&"report_achievement", store_id_for(String(ach_id)), 100.0)):
			flushed += 1
		else:
			remaining.append(ach_id)
	state["pending"] = remaining
	_save_state(state, path)
	return {"ok": remaining.is_empty(), "flushed": flushed, "pending": remaining.size()}


static func summary(path: String = STATE_PATH) -> Dictionary:
	var state := load_state(path)
	var unlocked: Dictionary = state.unlocked
	var earned_pts := 0
	for item in ACHIEVEMENTS:
		if unlocked.has(String(item.id)):
			earned_pts += int(item.pts)
	var total := ACHIEVEMENTS.size()
	return {
		"unlocked_count": unlocked.size(),
		"total_count": total,
		"earned_points": earned_pts,
		"total_points": total_points(),
		"ratio": float(unlocked.size()) / float(maxi(1, total)),
		"pending_sync": (state.pending as Array).size(),
		"scores": state.scores,
	}


## Permanent roster access only. A daily trial never counts as ownership.
static func sync_roster(chapters: int, profile: Dictionary, path: String = STATE_PATH,
		rt_path: String = RoundTableHeroes.STATE_PATH) -> int:
	var newly := 0
	var all_round_table := true
	for id: StringName in RoundTableHeroes.HERO_IDS:
		if not RoundTableHeroes.is_unlocked(id, chapters, rt_path):
			all_round_table = false
			continue
		var achievement: String = RoundTableHeroes.spec(id).achievement
		if unlock(achievement, path).get("newly_unlocked", false):
			newly += 1
	if all_round_table and EntitlementResolver.resolve(profile).unlocked_characters.size() == Characters.IDS.size():
		if unlock("full_roster", path).get("newly_unlocked", false):
			newly += 1
	return newly


static func forged_epic(id: String) -> bool:
	var item := EquipmentInventory.item(id)
	return item.get("quality") == "epic" and item.get("slot") in ["weapon", "armor"]


## Deterministic profile backfill so returning players see earned trophies immediately.
static func sync_from_state(chapters_cleared: int, endless_best: int, path: String = STATE_PATH) -> int:
	var newly := sync_roster(chapters_cleared, GameState.profile, path)
	var chapter_ids := ["ch1_clear", "ch2_clear", "ch3_clear", "ch4_clear", "ch5_clear", "ch6_clear"]
	var boss_ids := ["boss_black_knight", "boss_green_knight", "boss_morgana", "boss_kraken", "boss_twin_dragons"]
	for i in mini(chapters_cleared, chapter_ids.size()):
		if bool(unlock(chapter_ids[i], path).get("newly_unlocked", false)):
			newly += 1
		if i < boss_ids.size() and bool(unlock(boss_ids[i], path).get("newly_unlocked", false)):
			newly += 1
	for pair: Array in [[5, "endless_w5"], [10, "endless_w10"], [20, "endless_w20"], [50, "endless_w50"]]:
		if endless_best >= int(pair[0]):
			if bool(unlock(String(pair[1]), path).get("newly_unlocked", false)):
				newly += 1
	if endless_best > 0:
		submit_score("endless_alltime", endless_best, path)
	return newly
