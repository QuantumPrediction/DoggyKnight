class_name ProfileState
extends RefCounted
const ROOMS_PER_CHAPTER := 6
## Local durable state; derived entitlements are never read as authorization.
static func defaults() -> Dictionary:
	return {"selected_character": "golden_knight", "hero_shards": 0, "battle_routes": {},
		"ownership": {"earned": [], "legacy": []},
		"store": {"verified": false, "ad_free": false, "growth_fund_owned": false, "all_heroes": false, "starter_pack_owned": false, "characters": [], "verified_at": 0},
		"commerce": CommerceState.defaults(),
		"reward_grants": {}, "daily_trial": {"day": -1, "highest_day": -1, "character_id": "", "state": "", "request_id": "", "run_id": ""},
		"active_run": {}, "story_run": {}, "endless_checkpoint": {}, "growth_fund_milestones": [],
		"journey": {"seen_stages": [], "mastery": {"golden_knight": 0, "moon_sage": 0, "forest_ranger": 0, "shield_warden": 0, "storm_weaver": 0, "dawn_knight": 0}, "target_character": "moon_sage", "runs_started": 0, "last_reward": {}}}

## Save only the preferred style per archetype. Starter skills and stat bonuses
## belong to a single run and are restored exclusively through its checkpoint.
static func preferred_route(profile: Dictionary, hero: StringName) -> StringName:
	var known: Variant = profile.get("battle_routes", {})
	if known is Dictionary:
		var saved := BuildRoutes.valid_id(known.get(String(hero)), hero)
		if saved != &"":
			return saved
	for id in BuildRoutes.IDS:
		if BuildRoutes.get_route(id).hero == hero:
			return id
	return &""


static func remember_route(profile: Dictionary, hero: StringName, selected: Variant) -> void:
	var id := BuildRoutes.valid_id(selected, hero)
	if id != &"":
		if not profile.get("battle_routes") is Dictionary:
			profile.battle_routes = {}
		profile.battle_routes[String(hero)] = String(id)


static func ids(value: Variant) -> Array[String]:
	var out: Array[String] = []
	if value is Array:
		for id: Variant in value:
			if Characters.known(id) and not out.has(str(id)):
				out.append(str(id))
	return out

static func stage_ids(value: Variant) -> Array[String]:
	var out: Array[String] = []
	if value is Array:
		for id: Variant in value:
			if id is String and valid_stage(id) and not out.has(id):
				out.append(id)
	return out

static func valid_stage(id: String) -> bool:
	var parts := id.split("-")
	return parts.size() == 2 and parts[0].is_valid_int() and parts[1].is_valid_int() and int(parts[0]) in range(1, GameState.CHAPTER_COUNT + 1) and int(parts[1]) in range(1, ROOMS_PER_CHAPTER + 1) and id == "%d-%d" % [int(parts[0]), int(parts[1])]

static func flag(value: Variant) -> bool:
	return value is bool and value

static func number(value: Variant, maximum: int = 9999999) -> int:
	return EquipmentInventory.number(value, 0, maximum)

static func sanitize(raw: Variant) -> Dictionary:
	var out := defaults()
	if not raw is Dictionary:
		return out
	out.selected_character = String(Characters.valid_id(raw.get("selected_character", "golden_knight")))
	out.hero_shards = number(raw.get("hero_shards", 0))
	var routes: Variant = raw.get("battle_routes")
	if routes is Dictionary:
		for hero in HeroClasses.IDS:
			remember_route(out, hero, routes.get(String(hero)))
	var ownership: Variant = raw.get("ownership", {})
	if ownership is Dictionary:
		out.ownership.earned = ids(ownership.get("earned", [])).filter(func(id: String) -> bool: return Characters.get_data(id).access == &"earned")
		out.ownership.legacy = ids(ownership.get("legacy", [])).filter(func(id: String) -> bool: return Characters.IDS.find(StringName(id)) < 3)
	var cached: Variant = raw.get("store", {})
	if cached is Dictionary and flag(cached.get("verified", false)):
		out.store.verified = true
		for key in ["ad_free", "growth_fund_owned", "all_heroes", "starter_pack_owned"]:
			out.store[key] = flag(cached.get(key, false))
		out.store.characters = ids(cached.get("characters", []))
		out.store.verified_at = number(cached.get("verified_at", 0), 4102444800)
	if raw.has("wardrobe"):
		out.wardrobe = WardrobeLedger.from_save(raw.wardrobe)
	out.commerce = CommerceState.sanitize(raw.get("commerce", {}))
	var grants: Variant = raw.get("reward_grants", {})
	if grants is Dictionary:
		for key in grants:
			if not key is String or key.length() > 80 or not flag(grants[key]):
				continue
			if key == "starter_pack" or key.begins_with("growth:") or (key.begins_with("rt_unlock:") and RoundTableHeroes.known(StringName(key.substr(10)))):
				out.reward_grants[key] = true
	var trial: Variant = raw.get("daily_trial", {})
	if trial is Dictionary:
		for key in ["day", "highest_day"]:
			var value: Variant = trial.get(key, -1)
			out.daily_trial[key] = clampi(int(value), -1, 47482) if (value is int or value is float) and is_finite(float(value)) else -1
		if str(trial.get("character_id", "")) in ["shield_warden", "storm_weaver"] and str(trial.get("state", "")) in ["reserved", "active", "finished"]:
			out.daily_trial.character_id = str(trial.character_id)
			out.daily_trial.state = str(trial.state)
			out.daily_trial.request_id = str(trial.get("request_id", "")).left(96)
			out.daily_trial.run_id = str(trial.get("run_id", "")).left(96)
	out.active_run = clean_run(raw.get("active_run", {}))
	out.story_run = clean_run(raw.get("story_run", {}))
	out.endless_checkpoint = EndlessCheckpoint.sanitize(raw.get("endless_checkpoint", {}))
	out.growth_fund_milestones = stage_ids(raw.get("growth_fund_milestones", []))
	var journey: Variant = raw.get("journey", {})
	if journey is Dictionary:
		out.journey.seen_stages = stage_ids(journey.get("seen_stages", []))
		out.journey.target_character = String(Characters.valid_id(journey.get("target_character", "moon_sage")))
		out.journey.runs_started = number(journey.get("runs_started", 0))
		var mastery: Variant = journey.get("mastery", {})
		if mastery is Dictionary:
			for id in Characters.IDS:
				out.journey.mastery[String(id)] = number(mastery.get(String(id), 0))
		var last: Variant = journey.get("last_reward", {})
		if last is Dictionary and valid_stage(str(last.get("stage", ""))):
			out.journey.last_reward = {"stage": str(last.stage), "character_id": String(Characters.valid_id(last.get("character_id", ""))), "shards": number(last.get("shards", 0)), "mastery": number(last.get("mastery", 0)), "rank_up": flag(last.get("rank_up", false)), "first": flag(last.get("first", false))}
	return out

static func clean_run(raw: Variant) -> Dictionary:
	if not raw is Dictionary or not Characters.known(raw.get("character_id")):
		return {}
	var id := str(raw.get("id", ""))
	if id.is_empty() or id.length() > 96 or str(raw.get("mode", "")) not in ["story", "endless"]:
		return {}
	var run := {"id": id, "character_id": str(raw.character_id), "mode": str(raw.mode), "chapter": clampi(number(raw.get("chapter", 1)), 1, 6),
		"trial": flag(raw.get("trial", false)), "status": "finished" if str(raw.get("status", "")) == "finished" else "active",
		"cleared": stage_ids(raw.get("cleared", [])), "rewards": number(raw.get("rewards", 0), 15),
		"endless_wave": number(raw.get("endless_wave", 0), 100000)}
	# Story and endless may have different styles for the same hero.
	var route := BuildRoutes.valid_id(raw.get("route"), Characters.archetype(run.character_id))
	if route != &"":
		run.route = String(route)
	# Older v13 saves have no vanguard. Validate access at resume after chapter progress loads.
	if raw.has("round_table_id"):
		var vanguard := StringName(str(raw.round_table_id))
		run.round_table_id = String(vanguard) if RoundTableHeroes.known(vanguard) else ""
	return run
