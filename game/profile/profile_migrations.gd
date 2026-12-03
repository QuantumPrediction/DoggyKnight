class_name ProfileMigrations
extends RefCounted
static func from_save(raw: Dictionary) -> Dictionary:
	if raw.has("profile"):
		return ProfileState.sanitize(raw.profile)
	var out := ProfileState.defaults()
	# Only a pre-v12 saved document receives legacy rights; a fresh profile does not.
	if EquipmentInventory.number(raw.get("version", 11), 12, 100000) < 12 and (raw.has("version") or raw.has("hero_class")):
		out.ownership.legacy = ["golden_knight", "moon_sage", "forest_ranger"]
		out.selected_character = String(Characters.valid_id(raw.get("hero_class", "knight")))
		var stars: Variant = raw.get("best_stars", {})
		if stars is Dictionary:
			for key in stars:
				var stage := str(key).get_slice(":", 0)
				if ProfileState.valid_stage(stage) and ProfileState.number(stars[key], 3) > 0 and not out.journey.seen_stages.has(stage):
					out.journey.seen_stages.append(stage)
		for chapter in range(1, ProfileState.number(raw.get("chapters_cleared", 0), 6) + 1):
			for room in range(1, 7):
				var stage := "%d-%d" % [chapter, room]
				if not out.journey.seen_stages.has(stage):
					out.journey.seen_stages.append(stage)
	return out
