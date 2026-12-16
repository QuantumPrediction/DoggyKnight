class_name JourneyProgression
extends RefCounted
const RULES: JourneyRules = preload("res://data/progression/journey.tres")

static func rank_for(clears: int) -> int:
	var rank := 0
	for threshold in RULES.mastery_thresholds:
		if clears >= threshold:
			rank += 1
	return maxi(0, rank - 1)

static func award_clear(profile: Dictionary, run_id: String, stage: String) -> Dictionary:
	var run: Dictionary = profile.active_run
	if not ProfileState.valid_stage(stage) or run.is_empty() or run.id != run_id or run.status != "active" or run.mode != "story" or int(stage.get_slice("-", 0)) != int(run.chapter) or run.cleared.has(stage):
		return {}
	var journey: Dictionary = profile.journey
	var first: bool = not journey.seen_stages.has(stage)
	var amount := RULES.first_clear_shards if first else RULES.repeat_clear_shards
	var before := int(profile.hero_shards)
	profile.hero_shards = mini(9999999, before + amount)
	amount = int(profile.hero_shards) - before
	if first:
		journey.seen_stages.append(stage)
	var old_mastery := int(journey.mastery.get(run.character_id, 0))
	var mastery := mini(9999999, old_mastery + 1)
	journey.mastery[run.character_id] = mastery
	run.cleared.append(stage)
	profile.story_run = run.duplicate(true)
	var result := {"stage": stage, "character_id": run.character_id, "shards": amount, "mastery": mastery, "rank_up": rank_for(mastery) > rank_for(old_mastery), "first": first}
	journey.last_reward = result.duplicate(true)
	return result

## An attainable route even when an old save has already claimed every first-clear reward.
static func shard_clear_hint(profile: Dictionary, cost: int) -> String:
	var gap := maxi(0, cost - int(profile.hero_shards))
	if gap == 0:
		return TranslationServer.translate("UI_CHAR_SHARD_READY")
	var fresh := ceili(float(gap) / RULES.first_clear_shards)
	var remaining := ChapterLooks.total_rooms(GameState.CHAPTER_COUNT) - int(profile.journey.seen_stages.size())
	if fresh <= remaining:
		return TranslationServer.translate("UI_CHAR_SHARD_GAP") % [gap, fresh]
	var repeats := ceili(float(gap - remaining * RULES.first_clear_shards) / RULES.repeat_clear_shards)
	if remaining > 0:
		return TranslationServer.translate("UI_CHAR_MIXED_GAP") % [gap, remaining, repeats]
	return TranslationServer.translate("UI_CHAR_REPEAT_GAP") % [gap, repeats]

## Preserve the selected goal until owned, then offer the other earnable hero.
static func recruitment_target(profile: Dictionary) -> StringName:
	var preferred := Characters.valid_id(profile.journey.target_character)
	if Characters.get_data(preferred).access == &"earned" and not EntitlementResolver.owns(profile, preferred):
		return preferred
	for id in Characters.IDS:
		if Characters.get_data(id).access == &"earned" and not EntitlementResolver.owns(profile, id):
			return id
	return &""

static func next_goal(profile: Dictionary) -> String:
	var trn := func(key: String) -> String: return TranslationServer.translate(key)
	var seen: Array = profile.journey.seen_stages
	if seen.is_empty():
		return trn.call("UI_JOURNEY_FIRST_STEP")
	var id := recruitment_target(profile)
	if id != &"":
		var missing := maxi(0, Characters.get_data(id).shards - int(profile.hero_shards))
		return trn.call("UI_JOURNEY_TARGET_READY") % Characters.display_name(id) if missing == 0 else trn.call("UI_JOURNEY_TARGET") % [Characters.display_name(id), missing]
	for chapter in range(1, GameState.CHAPTER_COUNT + 1):
		if not seen.has("%d-%d" % [chapter, ChapterLooks.rooms(chapter)]):
			return trn.call("UI_JOURNEY_CHAPTER") % chapter
	return trn.call("UI_JOURNEY_MASTERY_GOAL")
