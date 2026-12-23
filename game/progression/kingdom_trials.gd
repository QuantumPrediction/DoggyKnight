class_name KingdomTrials
extends RefCounted
## Single Source of Truth (SSOT) for v1.2 High-Replayability Endgame Modes:
## 1. Daily Seeded Run: Deterministic UTC date seed, 2-mutator rotation, 6-wave curated trial, medals & streak.
## 2. 6-Boss Rush Gauntlet: Back-to-back all 6 chapter bosses (Black Knight -> Mordred) with inter-boss heal,
##    Royal Codex Relic blessings, and speedrun PB tracking.
## 3. 邊境討伐 Frontier Hunt (v1.4): four selectable single-boss stages (Crow King -> Azure Salamander),
##    unlocked in order, each with its own clear record and best time.
## Persists cleanly to user://kingdom_trials.cfg without modifying GameState or save schema v13.

const STATE_PATH := "user://kingdom_trials.cfg"
const SECTION_DAILY := "daily_trial"
const SECTION_RUSH := "boss_rush"
const SECTION_CODEX := "synergy_codex"
const SECTION_FRONTIER := "frontier_hunt"

const MODE_NONE: StringName = &""
const MODE_DAILY: StringName = &"daily_trial"
const MODE_BOSS_RUSH: StringName = &"boss_rush"
const MODE_FRONTIER: StringName = &"frontier_hunt"

const DAILY_MUTATORS: Array[Dictionary] = [
	{"id": &"glass_cannon", "name_key": "DAILY_MUT_GLASS_CANNON_NAME", "desc_key": "DAILY_MUT_GLASS_CANNON_DESC",
		"damage_mult": 0.35, "damage_taken_mult": 0.25},
	{"id": &"hyper_tempo", "name_key": "DAILY_MUT_HYPER_TEMPO_NAME", "desc_key": "DAILY_MUT_HYPER_TEMPO_DESC",
		"speed_mult": 0.18, "dodge_cd_mult": 0.72},
	{"id": &"synergy_surge", "name_key": "DAILY_MUT_SYNERGY_SURGE_NAME", "desc_key": "DAILY_MUT_SYNERGY_SURGE_DESC",
		"synergy_mult": 0.45, "loyalty_mult": 0.15},
	{"id": &"crit_storm", "name_key": "DAILY_MUT_CRIT_STORM_NAME", "desc_key": "DAILY_MUT_CRIT_STORM_DESC",
		"crit_bonus": 0.22, "crit_damage_bonus": 0.30},
	{"id": &"arcane_overcharge", "name_key": "DAILY_MUT_ARCANE_OVERCHARGE_NAME", "desc_key": "DAILY_MUT_ARCANE_OVERCHARGE_DESC",
		"ult_damage_mult": 0.40, "loyalty_mult": 0.25},
	{"id": &"iron_oath", "name_key": "DAILY_MUT_IRON_OATH_NAME", "desc_key": "DAILY_MUT_IRON_OATH_DESC",
		"damage_reduction": 0.18, "wave_heal_flat": 8},
	{"id": &"boss_frenzy", "name_key": "DAILY_MUT_BOSS_FRENZY_NAME", "desc_key": "DAILY_MUT_BOSS_FRENZY_DESC",
		"boss_damage_mult": 0.28, "damage_mult": 0.12},
	{"id": &"royal_fortune", "name_key": "DAILY_MUT_ROYAL_FORTUNE_NAME", "desc_key": "DAILY_MUT_ROYAL_FORTUNE_DESC",
		"speed_mult": 0.10, "crit_bonus": 0.12, "loyalty_mult": 0.15},
]

const BOSS_RUSH_STAGES: Array[Dictionary] = [
	{"stage": 1, "bosses": [&"black_knight"], "escort": &"scarecrow", "bg": "res://assets/backgrounds/bridge.tscn", "title_key": "ENEMY_BLACK_KNIGHT"},
	{"stage": 2, "bosses": [&"green_knight"], "escort": &"gargoyle", "bg": "res://assets/backgrounds/green_chapel.tscn", "title_key": "ENEMY_GREEN_KNIGHT"},
	{"stage": 3, "bosses": [&"morgana"], "escort": &"foxfire", "bg": "res://assets/backgrounds/tower_top.tscn", "title_key": "ENEMY_MORGANA"},
	{"stage": 4, "bosses": [&"kraken"], "escort": &"crab", "bg": "res://assets/backgrounds/sunken_palace.tscn", "title_key": "ENEMY_KRAKEN"},
	{"stage": 5, "bosses": [&"red_dragon", &"white_dragon"], "escort": &"", "bg": "res://assets/backgrounds/dragon_nest.tscn", "title_key": "ENEMY_TWIN_DRAGONS"},
	{"stage": 6, "bosses": [&"mordred"], "escort": &"shadow_knight", "bg": "res://assets/backgrounds/avalon_hill.tscn", "title_key": "ENEMY_MORDRED"},
]

## 邊境討伐 / 第二部《無劍之王》（第 7–10 章）:四個劇情章節,各有一位舊王頭目與前後對白。
## escorts 每一筆是 [小怪代號, 數量, 出場隊形];par_time / damage_budget 只用來顯示,不影響獎勵。
const FRONTIER_STAGES: Array[Dictionary] = [
	{"stage": 1, "chapter": 7, "boss": &"crow_king", "title_key": "UI_FRONTIER_STAGE_1", "bg": "res://assets/backgrounds/crow_forest.tscn",
		"companions": [&"bulldog"],
		"story_before": "res://data/story/arc2/c7_before.tres", "story_after": "res://data/story/arc2/c7_after.tres",
		"escorts": [[&"crow", 4, &"edges"], [&"scarecrow_archer", 2, &"line_top"]], "par_time": 110.0, "coins": 60, "shards": 2},
	{"stage": 2, "chapter": 8, "boss": &"moon_wolf", "title_key": "UI_FRONTIER_STAGE_2", "bg": "res://assets/backgrounds/stone_circle.tscn",
		"companions": [&"bulldog", &"lancelot"],
		"story_before": "res://data/story/arc2/c8_before.tres", "story_after": "res://data/story/arc2/c8_after.tres",
		"escorts": [[&"shadow_wolf", 3, &"corners"], [&"foxfire", 2, &"line_top"]], "par_time": 120.0, "coins": 70, "shards": 2},
	{"stage": 3, "chapter": 9, "boss": &"jellyfish_queen", "title_key": "UI_FRONTIER_STAGE_3", "bg": "res://assets/backgrounds/sunken_city.tscn",
		"companions": [&"tristan", &"gawain"],
		"story_before": "res://data/story/arc2/c9_before.tres", "story_after": "res://data/story/arc2/c9_after.tres",
		"escorts": [[&"jellyfish", 4, &"surround"], [&"crab", 2, &"edges"]], "par_time": 130.0, "coins": 80, "shards": 3},
	{"stage": 4, "chapter": 10, "boss": &"azure_salamander", "title_key": "UI_FRONTIER_STAGE_4", "bg": "res://assets/backgrounds/crystal_cave.tscn",
		"companions": [&"bulldog", &"lancelot", &"tristan", &"gawain"],
		"story_before": "res://data/story/arc2/c10_before.tres", "story_after": "res://data/story/arc2/c10_after.tres",
		"escorts": [[&"salamander", 3, &"edges"], [&"snowman", 2, &"corners"]], "par_time": 140.0, "coins": 90, "shards": 3},
]

const DAILY_ENEMY_POOL: Array[StringName] = [
	&"scarecrow", &"crow", &"scarecrow_archer", &"scarecrow_elite", &"armored_husk",
	&"gargoyle", &"spellbook", &"foxfire", &"crab", &"snowman", &"salamander",
]

const DAILY_BOSSES: Array[StringName] = [
	&"black_knight", &"green_knight", &"morgana", &"kraken", &"mordred",
]

const DAILY_BACKGROUNDS: Array[String] = [
	"res://assets/backgrounds/meadow.tscn",
	"res://assets/backgrounds/castle_courtyard.tscn",
	"res://assets/backgrounds/misty_lake.tscn",
	"res://assets/backgrounds/golden_beach.tscn",
	"res://assets/backgrounds/snowfield.tscn",
	"res://assets/backgrounds/avalon_hill.tscn",
]

## Active runtime trial context (kept outside frozen GameState).
static var active_mode: StringName = MODE_NONE
static var active_day_key: String = ""
static var active_seed: int = 0
static var active_mutators: Array[Dictionary] = []
static var active_relics: Array[StringName] = []
static var boss_rush_cleared_bosses: int = 0
static var run_elapsed_sec: float = 0.0
static var active_frontier_stage: int = 0


static func utc_day_key(now_unix: int = 0) -> String:
	var ts := now_unix if now_unix > 0 else int(Time.get_unix_time_from_system())
	var dt := Time.get_datetime_dict_from_unix_time(ts)
	return "%04d-%02d-%02d" % [int(dt.year), int(dt.month), int(dt.day)]


static func daily_seed_for(day_key: String = "") -> int:
	var key := day_key if not day_key.is_empty() else utc_day_key()
	var h: int = 2166136261
	for i in key.length():
		h = int((h ^ key.unicode_at(i)) * 16777619) & 0x7fffffff
	return maxi(1, h)


static func daily_code(day_key: String = "") -> String:
	var s := daily_seed_for(day_key)
	return "DK-%06X" % (s & 0xFFFFFF)


static func daily_spec(day_key: String = "") -> Dictionary:
	var key := day_key if not day_key.is_empty() else utc_day_key()
	var seed_val := daily_seed_for(key)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var first_idx := rng.randi_range(0, DAILY_MUTATORS.size() - 1)
	var second_idx := (first_idx + 1 + rng.randi_range(0, DAILY_MUTATORS.size() - 2)) % DAILY_MUTATORS.size()
	var boss_id := DAILY_BOSSES[rng.randi_range(0, DAILY_BOSSES.size() - 1)]
	var bg_path := DAILY_BACKGROUNDS[rng.randi_range(0, DAILY_BACKGROUNDS.size() - 1)]
	var starter_relic := RoyalSynergies.RELICS[rng.randi_range(0, RoyalSynergies.RELICS.size() - 1)]
	return {
		"day": key,
		"seed": seed_val,
		"code": daily_code(key),
		"mutators": [DAILY_MUTATORS[first_idx].duplicate(true), DAILY_MUTATORS[second_idx].duplicate(true)],
		"boss_id": boss_id,
		"background": bg_path,
		"starter_relic": starter_relic.id,
	}


static func build_daily_level(day_key: String = "") -> LevelData:
	var spec := daily_spec(day_key)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(spec.seed) ^ 0x5A3C
	var level := LevelData.new()
	level.id = &"daily_trial"
	level.display_name = "UI_TRIAL_DAILY_TITLE"
	level.is_boss = true
	level.companions = [&"bulldog"] as Array[StringName]
	if ResourceLoader.exists(str(spec.background)):
		level.background = load(str(spec.background)) as PackedScene
	level.par_time = 150.0
	level.damage_budget = 60
	# 5 escalating seeded waves + 6th featured daily boss wave.
	for w in range(1, 6):
		var wave := WaveData.new()
		var picks := 3 + w
		var primary := DAILY_ENEMY_POOL[rng.randi_range(0, DAILY_ENEMY_POOL.size() - 1)]
		var secondary := DAILY_ENEMY_POOL[rng.randi_range(0, DAILY_ENEMY_POOL.size() - 1)]
		var e1 := SpawnEntry.new()
		e1.enemy_id = primary
		e1.count = maxi(2, picks / 2)
		e1.delay = 0.0
		e1.pattern = &"edges" if w % 2 == 1 else &"corners"
		wave.spawns.append(e1)
		var e2 := SpawnEntry.new()
		e2.enemy_id = secondary
		e2.count = maxi(1, picks - e1.count)
		e2.delay = 2.6
		e2.pattern = &"line_top" if w < 4 else &"surround"
		wave.spawns.append(e2)
		level.waves.append(wave)
	var boss_wave := WaveData.new()
	var be := SpawnEntry.new()
	be.enemy_id = spec.boss_id
	be.count = 1
	be.delay = 0.0
	be.pattern = &"line_top"
	boss_wave.spawns.append(be)
	level.waves.append(boss_wave)
	return level


static func build_boss_rush_level() -> LevelData:
	var level := LevelData.new()
	level.id = &"boss_rush"
	level.display_name = "UI_TRIAL_BOSS_RUSH_TITLE"
	level.is_boss = true
	level.companions = [&"bulldog"] as Array[StringName]
	if ResourceLoader.exists("res://assets/backgrounds/avalon_hill.tscn"):
		level.background = load("res://assets/backgrounds/avalon_hill.tscn") as PackedScene
	level.par_time = 240.0
	level.damage_budget = 90
	for stage_def in BOSS_RUSH_STAGES:
		var wave := WaveData.new()
		var bosses: Array = stage_def.bosses
		for i in bosses.size():
			var se := SpawnEntry.new()
			se.enemy_id = bosses[i]
			se.count = 1
			se.delay = float(i) * 0.4
			se.pattern = &"line_top" if i == 0 else &"edges"
			wave.spawns.append(se)
		level.waves.append(wave)
	return level


# --- 邊境討伐 ---------------------------------------------------------------------

## 選關按鈕送出的代號:"frontier_hunt:2" = 第 2 關。
static func frontier_request(stage: int) -> StringName:
	return StringName("%s:%d" % [MODE_FRONTIER, stage])


## 由按鈕代號取回關卡編號;不是邊境討伐的代號或編號不存在時傳回 0。
static func frontier_stage_of(request: StringName) -> int:
	var parts := String(request).split(":")
	if parts.size() != 2 or parts[0] != String(MODE_FRONTIER) or not parts[1].is_valid_int():
		return 0
	var stage := int(parts[1])
	return stage if stage >= 1 and stage <= FRONTIER_STAGES.size() else 0


static func frontier_stage(stage: int) -> Dictionary:
	return FRONTIER_STAGES[clampi(stage, 1, FRONTIER_STAGES.size()) - 1]


static func build_frontier_level(stage: int) -> LevelData:
	var def := frontier_stage(stage)
	var level := LevelData.new()
	level.id = StringName("frontier_hunt_%d" % int(def.stage))
	level.display_name = str(def.title_key)
	level.is_boss = true
	var roster: Array[StringName] = []
	for cid in def.get("companions", [&"bulldog"]):
		roster.append(StringName(cid))
	level.companions = roster
	if ResourceLoader.exists(str(def.bg)):
		level.background = load(str(def.bg)) as PackedScene
	var before_path := str(def.get("story_before", ""))
	if not before_path.is_empty() and ResourceLoader.exists(before_path):
		level.story_before = load(before_path) as DialogueScript
	var after_path := str(def.get("story_after", ""))
	if not after_path.is_empty() and ResourceLoader.exists(after_path):
		level.story_after = load(after_path) as DialogueScript
	level.par_time = float(def.par_time)
	level.damage_budget = 60
	var escort_wave := WaveData.new()
	var escorts: Array = def.escorts
	for i in escorts.size():
		var pick: Array = escorts[i]
		var entry := SpawnEntry.new()
		entry.enemy_id = pick[0]
		entry.count = int(pick[1])
		entry.delay = 2.4 * float(i)
		entry.pattern = pick[2]
		escort_wave.spawns.append(entry)
	level.waves.append(escort_wave)
	var boss_wave := WaveData.new()
	var boss := SpawnEntry.new()
	boss.enemy_id = def.boss
	boss.count = 1
	boss.delay = 0.0
	boss.pattern = &"line_top"
	boss_wave.spawns.append(boss)
	level.waves.append(boss_wave)
	return level


static func begin_frontier(stage: int) -> Dictionary:
	var def := frontier_stage(stage)
	active_mode = MODE_FRONTIER
	active_frontier_stage = int(def.stage)
	active_day_key = ""
	active_seed = 0
	active_mutators.clear()
	active_relics.clear()
	boss_rush_cleared_bosses = 0
	run_elapsed_sec = 0.0
	return def


## 第 1 關一開始就能打;之後每一關要先打贏前一關。
static func frontier_unlocked(stage: int, path: String = STATE_PATH) -> bool:
	if stage <= 1:
		return stage == 1
	if stage > FRONTIER_STAGES.size():
		return false
	return frontier_cleared_stages(path).has(stage - 1)


static func frontier_cleared_stages(path: String = STATE_PATH) -> Array[int]:
	var out: Array[int] = []
	for value: Variant in (_load_cfg(path).get_value(SECTION_FRONTIER, "cleared", []) as Array):
		var stage := int(value)
		if stage >= 1 and stage <= FRONTIER_STAGES.size() and not out.has(stage):
			out.append(stage)
	out.sort()
	return out


static func frontier_best_times(path: String = STATE_PATH) -> Dictionary:
	var out := {}
	var stored: Dictionary = _load_cfg(path).get_value(SECTION_FRONTIER, "best_time_sec", {}) as Dictionary
	for def in FRONTIER_STAGES:
		out[int(def.stage)] = maxf(0.0, float(stored.get(str(def.stage), 0.0)))
	return out


static func record_frontier_result(stage: int, cleared: bool, elapsed_sec: float,
		path: String = STATE_PATH) -> Dictionary:
	var number := int(frontier_stage(stage).stage)
	var cfg := _load_cfg(path)
	var done := frontier_cleared_stages(path)
	var times: Dictionary = (cfg.get_value(SECTION_FRONTIER, "best_time_sec", {}) as Dictionary).duplicate()
	var clears := int(cfg.get_value(SECTION_FRONTIER, "clears", 0))
	var best := float(times.get(str(number), 0.0))
	var first_clear := false
	var new_pb := false
	if cleared:
		clears += 1
		first_clear = not done.has(number)
		if first_clear:
			done.append(number)
			done.sort()
		if elapsed_sec > 0.0 and (best <= 0.0 or elapsed_sec < best):
			best = elapsed_sec
			new_pb = true
			times[str(number)] = best
		cfg.set_value(SECTION_FRONTIER, "cleared", done)
		cfg.set_value(SECTION_FRONTIER, "best_time_sec", times)
		cfg.set_value(SECTION_FRONTIER, "clears", clears)
		cfg.save(path)
	return {
		"stage": number,
		"cleared": cleared,
		"first_clear": first_clear,
		"best_time_sec": best,
		"new_pb": new_pb,
		"clears": clears,
		"stages_cleared": done.size(),
		"unlocked_next": first_clear and number < FRONTIER_STAGES.size(),
	}


static func begin_daily(day_key: String = "") -> Dictionary:
	var spec := daily_spec(day_key)
	active_mode = MODE_DAILY
	active_day_key = str(spec.day)
	active_seed = int(spec.seed)
	active_mutators.clear()
	for m in spec.mutators:
		active_mutators.append(m)
	active_relics = [spec.starter_relic] as Array[StringName]
	boss_rush_cleared_bosses = 0
	run_elapsed_sec = 0.0
	return spec


static func begin_boss_rush() -> void:
	active_mode = MODE_BOSS_RUSH
	active_day_key = ""
	active_seed = 0
	active_mutators.clear()
	active_relics = [&"excalibur_shard"] as Array[StringName]
	boss_rush_cleared_bosses = 0
	run_elapsed_sec = 0.0


static func clear_active() -> void:
	active_mode = MODE_NONE
	active_frontier_stage = 0
	active_day_key = ""
	active_seed = 0
	active_mutators.clear()
	active_relics.clear()
	boss_rush_cleared_bosses = 0
	run_elapsed_sec = 0.0


static func is_trial_active() -> bool:
	return active_mode != MODE_NONE


static func grant_next_relic(seed_offset: int = 0) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = (active_seed if active_seed > 0 else 777) + active_relics.size() * 97 + seed_offset
	var pool: Array[Dictionary] = []
	for r in RoyalSynergies.RELICS:
		if not active_relics.has(r.id):
			pool.append(r)
	if pool.is_empty():
		return {}
	var chosen := pool[rng.randi_range(0, pool.size() - 1)]
	active_relics.append(chosen.id)
	return chosen


static func active_modifiers() -> Dictionary:
	var out := RoyalSynergies.aggregate_relic_bonuses(active_relics)
	out["damage_taken_mult"] = 0.0
	for m in active_mutators:
		for fk in ["damage_mult", "loyalty_mult", "synergy_mult", "crit_bonus", "crit_damage_bonus",
				"boss_damage_mult", "ult_damage_mult", "speed_mult", "damage_reduction", "damage_taken_mult"]:
			if m.has(fk):
				out[fk] = float(out[fk]) + float(m[fk])
		if m.has("wave_heal_flat"):
			out["wave_heal_flat"] = int(out["wave_heal_flat"]) + int(m["wave_heal_flat"])
		if m.has("dodge_cd_mult"):
			out["dodge_cd_mult"] = float(out["dodge_cd_mult"]) * float(m["dodge_cd_mult"])
	out["damage_reduction"] = minf(0.45, float(out["damage_reduction"]))
	out["dodge_cd_mult"] = maxf(0.55, float(out["dodge_cd_mult"]))
	return out


static func daily_medal_for(cleared: bool, time_sec: float, damage_taken: int) -> String:
	if not cleared:
		return "none"
	if time_sec <= 125.0 and damage_taken <= 25:
		return "crown"
	if time_sec <= 160.0 and damage_taken <= 55:
		return "gold"
	if time_sec <= 210.0:
		return "silver"
	return "bronze"


static func _medal_rank(medal: String) -> int:
	return {"none": 0, "bronze": 1, "silver": 2, "gold": 3, "crown": 4}.get(medal, 0)


static func _load_cfg(path: String) -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(path)
	return cfg


static func record_daily_result(day_key: String, cleared: bool, time_sec: float, damage_taken: int,
		path: String = STATE_PATH) -> Dictionary:
	var cfg := _load_cfg(path)
	var medal := daily_medal_for(cleared, time_sec, damage_taken)
	var medals: Dictionary = (cfg.get_value(SECTION_DAILY, "medals", {}) as Dictionary).duplicate()
	var prev_medal := str(medals.get(day_key, "none"))
	if _medal_rank(medal) > _medal_rank(prev_medal):
		medals[day_key] = medal
	var streak := int(cfg.get_value(SECTION_DAILY, "streak", 0))
	var best_streak := int(cfg.get_value(SECTION_DAILY, "best_streak", 0))
	var last_clear := str(cfg.get_value(SECTION_DAILY, "last_clear_day", ""))
	if cleared and last_clear != day_key:
		streak = streak + 1 if _is_next_day(last_clear, day_key) else 1
		best_streak = maxi(best_streak, streak)
		last_clear = day_key
	var total_clears := int(cfg.get_value(SECTION_DAILY, "total_clears", 0))
	if cleared and prev_medal == "none":
		total_clears += 1
	cfg.set_value(SECTION_DAILY, "medals", medals)
	cfg.set_value(SECTION_DAILY, "streak", streak)
	cfg.set_value(SECTION_DAILY, "best_streak", best_streak)
	cfg.set_value(SECTION_DAILY, "last_clear_day", last_clear)
	cfg.set_value(SECTION_DAILY, "total_clears", total_clears)
	cfg.save(path)
	return {
		"day": day_key,
		"medal": medal,
		"best_medal": str(medals.get(day_key, "none")),
		"streak": streak,
		"best_streak": best_streak,
		"total_clears": total_clears,
	}


static func record_boss_rush_result(bosses_cleared: int, elapsed_sec: float,
		path: String = STATE_PATH) -> Dictionary:
	var cfg := _load_cfg(path)
	var cleared_clamped := clampi(bosses_cleared, 0, BOSS_RUSH_STAGES.size())
	var best_bosses := maxi(int(cfg.get_value(SECTION_RUSH, "best_bosses", 0)), cleared_clamped)
	var clears := int(cfg.get_value(SECTION_RUSH, "clears", 0))
	var best_time := float(cfg.get_value(SECTION_RUSH, "best_time_sec", 0.0))
	var new_pb := false
	if cleared_clamped >= BOSS_RUSH_STAGES.size():
		clears += 1
		if elapsed_sec > 0.0 and (best_time <= 0.0 or elapsed_sec < best_time):
			best_time = elapsed_sec
			new_pb = true
	cfg.set_value(SECTION_RUSH, "best_bosses", best_bosses)
	cfg.set_value(SECTION_RUSH, "clears", clears)
	cfg.set_value(SECTION_RUSH, "best_time_sec", best_time)
	cfg.save(path)
	return {
		"bosses_cleared": cleared_clamped,
		"best_bosses": best_bosses,
		"clears": clears,
		"best_time_sec": best_time,
		"new_pb": new_pb,
	}


static func record_discovered_synergy(synergy_id: StringName, path: String = STATE_PATH) -> bool:
	var key := String(synergy_id)
	if key.is_empty():
		return false
	var cfg := _load_cfg(path)
	var seen: Array = (cfg.get_value(SECTION_CODEX, "synergies", []) as Array).duplicate()
	if seen.has(key):
		return false
	seen.append(key)
	cfg.set_value(SECTION_CODEX, "synergies", seen)
	cfg.save(path)
	return true


static func summary(day_key: String = "", path: String = STATE_PATH) -> Dictionary:
	var key := day_key if not day_key.is_empty() else utc_day_key()
	var cfg := _load_cfg(path)
	var medals: Dictionary = (cfg.get_value(SECTION_DAILY, "medals", {}) as Dictionary).duplicate()
	var seen_syn: Array = (cfg.get_value(SECTION_CODEX, "synergies", []) as Array).duplicate()
	return {
		"day": key,
		"daily": daily_spec(key),
		"today_medal": str(medals.get(key, "none")),
		"medals": medals,
		"streak": int(cfg.get_value(SECTION_DAILY, "streak", 0)),
		"best_streak": int(cfg.get_value(SECTION_DAILY, "best_streak", 0)),
		"daily_clears": int(cfg.get_value(SECTION_DAILY, "total_clears", 0)),
		"rush_best_bosses": int(cfg.get_value(SECTION_RUSH, "best_bosses", 0)),
		"rush_clears": int(cfg.get_value(SECTION_RUSH, "clears", 0)),
		"rush_best_time_sec": float(cfg.get_value(SECTION_RUSH, "best_time_sec", 0.0)),
		"discovered_synergies": seen_syn,
		"total_synergies": RoyalSynergies.total_synergy_count(),
		"frontier_cleared": frontier_cleared_stages(path),
		"frontier_best_times": frontier_best_times(path),
		"frontier_clears": int(cfg.get_value(SECTION_FRONTIER, "clears", 0)),
	}


static func export_sidecar(path: String = STATE_PATH) -> Dictionary:
	var st := summary("", path)
	return {
		"medals": st.medals,
		"streak": st.streak,
		"best_streak": st.best_streak,
		"daily_clears": st.daily_clears,
		"rush_best_bosses": st.rush_best_bosses,
		"rush_clears": st.rush_clears,
		"rush_best_time_sec": st.rush_best_time_sec,
		"discovered_synergies": st.discovered_synergies,
		"frontier_cleared": st.frontier_cleared,
		"frontier_best_times": st.frontier_best_times,
		"frontier_clears": st.frontier_clears,
	}


static func _is_next_day(prev_day: String, curr_day: String) -> bool:
	if prev_day.length() != 10 or curr_day.length() != 10:
		return false
	var p := _day_to_unix(prev_day)
	var c := _day_to_unix(curr_day)
	return p > 0 and c > p and (c - p) <= 86400 + 3600


static func _day_to_unix(day: String) -> int:
	var parts := day.split("-")
	if parts.size() != 3:
		return 0
	return Time.get_unix_time_from_datetime_dict({
		"year": int(parts[0]),
		"month": int(parts[1]),
		"day": int(parts[2]),
		"hour": 0,
		"minute": 0,
		"second": 0,
	})
