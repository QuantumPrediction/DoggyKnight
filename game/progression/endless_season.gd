class_name EndlessSeason
extends RefCounted
## Weekly Mutated Endless Trials & Wave-Milestone Chests (Endgame D7/D30 replayability).
## Persists cleanly in user://endless_season.cfg keyed to KnightPass.week_key() (zero v13 save mutation).

const STATE_PATH := "user://endless_season.cfg"
const SECTION := "endless_season"

const MUTATORS: Array[Dictionary] = [
	{
		"id": &"solar_fury",
		"name_key": "UI_MUTATOR_SOLAR_FURY_NAME",
		"desc_key": "UI_MUTATOR_SOLAR_FURY_DESC",
		"accent": Color("f6c85f"),
		"stat_mods": {},
		"loyalty_bonus": 0.20,
		"crit_bonus": 0.10,
		"dash_cd_mult": 1.0,
		"ult_damage_mult": 1.0,
	},
	{
		"id": &"gale_tempo",
		"name_key": "UI_MUTATOR_GALE_TEMPO_NAME",
		"desc_key": "UI_MUTATOR_GALE_TEMPO_DESC",
		"accent": Color("7ce2c3"),
		"stat_mods": {"move_speed": 0.14, "attack_interval": -0.12},
		"loyalty_bonus": 0.0,
		"crit_bonus": 0.0,
		"dash_cd_mult": 1.0,
		"ult_damage_mult": 1.0,
	},
	{
		"id": &"avalon_aegis",
		"name_key": "UI_MUTATOR_AVALON_AEGIS_NAME",
		"desc_key": "UI_MUTATOR_AVALON_AEGIS_DESC",
		"accent": Color("7dc6ff"),
		"stat_mods": {"max_vigor": 0.20},
		"loyalty_bonus": 0.0,
		"crit_bonus": 0.0,
		"dash_cd_mult": 0.75,
		"ult_damage_mult": 1.0,
	},
	{
		"id": &"arcane_surge",
		"name_key": "UI_MUTATOR_ARCANE_SURGE_NAME",
		"desc_key": "UI_MUTATOR_ARCANE_SURGE_DESC",
		"accent": Color("c99bff"),
		"stat_mods": {"exp_mult": 0.15},
		"loyalty_bonus": 0.0,
		"crit_bonus": 0.0,
		"dash_cd_mult": 1.0,
		"ult_damage_mult": 1.25,
	},
]

const MILESTONES: Array[Dictionary] = [
	{"wave": 5, "coins": 150, "gems": 0, "shards": 5, "hero_shards": 0},
	{"wave": 10, "coins": 0, "gems": 20, "shards": 8, "hero_shards": 0},
	{"wave": 20, "coins": 0, "gems": 35, "shards": 0, "hero_shards": 10},
	{"wave": 30, "coins": 0, "gems": 50, "shards": 18, "hero_shards": 0},
	{"wave": 50, "coins": 0, "gems": 80, "shards": 0, "hero_shards": 25},
]


static func _week(week_override: String = "", now_unix: int = 0) -> String:
	return week_override if not week_override.is_empty() else KnightPass.week_key(now_unix)


static func _week_index(week_k: String) -> int:
	var raw := week_k.trim_prefix("W")
	return int(raw) if raw.is_valid_int() else 0


static func active_mutator(week_override: String = "", now_unix: int = 0) -> Dictionary:
	var wk := _week(week_override, now_unix)
	var idx := posmod(_week_index(wk), MUTATORS.size())
	var out: Dictionary = MUTATORS[idx].duplicate(true)
	out["week"] = wk
	return out


static func active_stat_modifiers(week_override: String = "", now_unix: int = 0) -> Dictionary:
	var m := active_mutator(week_override, now_unix)
	return (m.get("stat_mods", {}) as Dictionary).duplicate()


static func mutator_title(week_override: String = "", now_unix: int = 0) -> String:
	var m := active_mutator(week_override, now_unix)
	return String(TranslationServer.translate(str(m.name_key)))


static func mutator_desc(week_override: String = "", now_unix: int = 0) -> String:
	var m := active_mutator(week_override, now_unix)
	return String(TranslationServer.translate(str(m.desc_key)))


static func _load_cfg(path: String) -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(path)
	return cfg


static func _ensure_week(cfg: ConfigFile, week_k: String) -> bool:
	if str(cfg.get_value(SECTION, "week", "")) != week_k:
		cfg.set_value(SECTION, "week", week_k)
		cfg.set_value(SECTION, "best_wave", 0)
		cfg.set_value(SECTION, "claimed", [])
		return true
	return false


static func record_wave(wave: int, path: String = STATE_PATH, week_override: String = "", now_unix: int = 0) -> int:
	var w := maxi(0, wave)
	var cfg := _load_cfg(path)
	var week_k := _week(week_override, now_unix)
	var dirty := _ensure_week(cfg, week_k)
	var best := maxi(0, int(cfg.get_value(SECTION, "best_wave", 0)))
	if w > best:
		best = w
		cfg.set_value(SECTION, "best_wave", best)
		dirty = true
	if dirty:
		cfg.save(path)
	return best


static func status(path: String = STATE_PATH, week_override: String = "", now_unix: int = 0) -> Dictionary:
	var cfg := _load_cfg(path)
	var week_k := _week(week_override, now_unix)
	if _ensure_week(cfg, week_k):
		cfg.save(path)
	var best := maxi(0, int(cfg.get_value(SECTION, "best_wave", 0)))
	var claimed_raw: Array = cfg.get_value(SECTION, "claimed", [])
	var claimed: Array[int] = []
	for item in claimed_raw:
		var v := int(item)
		if not claimed.has(v):
			claimed.append(v)
	var entries: Array[Dictionary] = []
	var claimable_waves: Array[int] = []
	var next_wave: int = 0
	for m in MILESTONES:
		var w := int(m.wave)
		var is_claimed := claimed.has(w)
		var is_claimable := best >= w and not is_claimed
		if is_claimable:
			claimable_waves.append(w)
		if next_wave == 0 and best < w:
			next_wave = w
		entries.append({
			"wave": w,
			"claimed": is_claimed,
			"claimable": is_claimable,
			"reward": {
				"coins": int(m.coins),
				"gems": int(m.gems),
				"shards": int(m.shards),
				"hero_shards": int(m.hero_shards),
			},
		})
	return {
		"week": week_k,
		"mutator": active_mutator(week_k),
		"best_wave": best,
		"claimed": claimed,
		"milestones": entries,
		"claimable_waves": claimable_waves,
		"claimable_count": claimable_waves.size(),
		"next_wave": next_wave,
	}


static func has_claimable(path: String = STATE_PATH, week_override: String = "", now_unix: int = 0) -> bool:
	return int(status(path, week_override, now_unix).claimable_count) > 0


static func _find_milestone(wave: int) -> Dictionary:
	for m in MILESTONES:
		if int(m.wave) == wave:
			return m
	return {}


static func prepare_claim_milestone(snapshot: Dictionary, wave: int, path: String = STATE_PATH,
		week_override: String = "", now_unix: int = 0) -> Dictionary:
	var mdef := _find_milestone(wave)
	if mdef.is_empty():
		return {"ok": false, "reason": "invalid_milestone"}
	var st := status(path, week_override, now_unix)
	if int(st.best_wave) < wave:
		return {"ok": false, "reason": "milestone_locked"}
	if (st.claimed as Array).has(wave):
		return {"ok": false, "reason": "already_claimed"}
	var reward := {
		"coins": int(mdef.coins),
		"gems": int(mdef.gems),
		"shards": int(mdef.shards),
		"hero_shards": int(mdef.hero_shards),
	}
	var applied := RetentionRewards._apply_wallet(snapshot, reward)
	if not applied.get("ok", false):
		return applied
	return {
		"ok": true,
		"kind": "endless_milestone",
		"wave": wave,
		"reward": reward,
		"week": str(st.week),
	}


static func commit_claim_milestone(res: Dictionary, path: String = STATE_PATH) -> void:
	var cfg := _load_cfg(path)
	var week_k := str(res.get("week", _week()))
	_ensure_week(cfg, week_k)
	var list: Array = (cfg.get_value(SECTION, "claimed", []) as Array).duplicate()
	var w := int(res.get("wave", 0))
	if w > 0 and not list.has(w):
		list.append(w)
	cfg.set_value(SECTION, "claimed", list)
	cfg.save(path)


static func claim_milestone(snapshot: Dictionary, wave: int, path: String = STATE_PATH,
		week_override: String = "", now_unix: int = 0) -> Dictionary:
	var res := prepare_claim_milestone(snapshot, wave, path, week_override, now_unix)
	if res.get("ok", false):
		commit_claim_milestone(res, path)
	return res
