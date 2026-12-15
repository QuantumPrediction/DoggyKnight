class_name WardrobeLedger
extends RefCounted
## Main-save wardrobe. Legacy files are import sources, never a second commit.
## This ledger is local to the active save and grants no store entitlements.

static func clean(raw: Variant) -> Dictionary:
	var out := {"owned": ["default"], "equipped": {}, "season": KnightPass.SEASON_ID, "claimed": []}
	if not raw is Dictionary:
		return out
	var ids := WardrobeService.skin_ids()
	if raw.get("owned") is Array:
		for item in raw.owned:
			if item is String and item in ids and item not in out.owned:
				out.owned.append(item)
	if raw.get("equipped") is Dictionary:
		for hero in Characters.IDS:
			var key := Characters.equipment_key(hero)
			var item: Variant = raw.equipped.get(key)
			if item is String and item in out.owned:
				out.equipped[key] = item
	if raw.get("season") == KnightPass.SEASON_ID and raw.get("claimed") is Array:
		for item in raw.claimed:
			if item is String and item in out.owned and item not in out.claimed and item != "default":
				out.claimed.append(item)
	return out


# Never rewrite an unreadable ownership list as an empty wardrobe.
static func from_save(raw: Variant) -> Dictionary:
	var book := clean(raw)
	if not raw is Dictionary or raw.has("blocked") or not raw.get("owned") is Array \
			or not raw.get("equipped") is Dictionary or not raw.get("claimed") is Array \
			or not raw.get("season") is String or "default" not in raw.owned:
		book.blocked = true
		return book
	for item in raw.owned:
		if item not in book.owned:
			book.blocked = true
	if raw.season == KnightPass.SEASON_ID:
		for item in raw.claimed:
			if item not in book.claimed:
				book.blocked = true
	return book


static func import_legacy(profile: Dictionary, path: String, pass_path: String) -> bool:
	if profile.has("wardrobe"):
		return not profile.wardrobe.has("blocked")
	var cfg := ConfigFile.new()
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(path)):
		return false
	if FileAccess.file_exists(path) and cfg.load(path) != OK:
		return false
	var owned: Variant = cfg.get_value("wardrobe", "owned", [])
	if not owned is Array:
		return false
	var book := clean({"owned": owned, "equipped": {}})
	for hero in Characters.IDS:
		var key := Characters.equipment_key(hero)
		var sid: Variant = cfg.get_value("equipped", key, "")
		if sid is String and sid in book.owned:
			book.equipped[key] = sid
	# Repair a tier that was marked before the old side-file write failed.
	var old_pass := ConfigFile.new()
	if FileAccess.file_exists(pass_path):
		if old_pass.load(pass_path) != OK:
			return false
		if old_pass.get_value("season", "id", "") == KnightPass.SEASON_ID:
			for track: String in ["free", "golden"]:
				var tiers: Variant = old_pass.get_value("season", track + "_claimed", [])
				if not tiers is Array:
					return false
				for tier in tiers:
					if not tier is int or tier < 1 or tier > KnightPass.MAX_TIER:
						continue
					var reward := KnightPass.free_reward_for_tier(tier) if track == "free" else KnightPass.golden_reward_for_tier(tier)
					if not reward.skin.is_empty():
						_record(book, reward.skin)
	profile.wardrobe = book
	return true


static func _record(book: Dictionary, sid: String) -> void:
	if sid not in book.owned:
		book.owned.append(sid)
	if sid not in book.claimed:
		book.claimed.append(sid)


static func _uses_profile(path: String) -> bool:
	return path in [WardrobeService.STATE_PATH, CommerceMockSaveStore.WARDROBE_PATH] and GameState.profile.has("wardrobe")


static func owns(sid: String, path: String = WardrobeService.STATE_PATH) -> bool:
	if _uses_profile(path):
		return sid in GameState.profile.wardrobe.owned
	return WardrobeService.owns(sid, path)


static func worn(hero: StringName, path: String = WardrobeService.STATE_PATH) -> String:
	if _uses_profile(path):
		return GameState.profile.wardrobe.equipped.get(Characters.equipment_key(hero), "default")
	return WardrobeService.equipped_skin(hero, path)


static func change(snapshot: Dictionary, hero: StringName, sid: String, buy: bool) -> Dictionary:
	if not snapshot.profile.has("wardrobe") or snapshot.profile.wardrobe.has("blocked"):
		return {"ok": false, "reason": "save_failed"}
	if hero not in Characters.IDS and not Characters.LEGACY.has(String(hero)):
		return {"ok": false, "reason": "invalid"}
	if sid not in WardrobeService.skin_ids():
		return {"ok": false, "reason": "invalid_skin"}
	var book: Dictionary = snapshot.profile.wardrobe
	var cost := 0
	if buy:
		if sid in book.owned:
			return {"ok": false, "reason": "already_owned"}
		cost = int(WardrobeService.skin_data(sid).gems)
		if int(snapshot.equipment.gems) < cost:
			return {"ok": false, "reason": "insufficient_gems"}
		snapshot.equipment.gems -= cost
		book.owned.append(sid)
	elif sid not in book.owned:
		return {"ok": false, "reason": "skin_locked"}
	book.equipped[Characters.equipment_key(hero)] = sid
	return {"ok": true, "kind": "skin_unlock" if buy else "skin_equip", "skin_id": sid, "cost_gems": cost}


static func include_tier(candidate: Dictionary, result: Dictionary) -> Dictionary:
	if not result.get("ok", false) or result.reward.skin.is_empty():
		return result
	if not candidate.profile.has("wardrobe") or candidate.profile.wardrobe.has("blocked"):
		return {"ok": false, "reason": "save_failed"}
	var book: Dictionary = candidate.profile.wardrobe
	var sid: String = result.reward.skin
	if sid in book.claimed:
		return {"ok": false, "reason": "already_claimed"}
	result.duplicate_skin = sid in book.owned
	_record(book, sid)
	return result
