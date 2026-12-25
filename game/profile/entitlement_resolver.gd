class_name EntitlementResolver
extends RefCounted

# The iOS build has no billing provider. Story clears give access only in
# this build and never become verified purchases or legacy save grants.
const OFFLINE_HERO_CHAPTERS := {"shield_warden": 1, "storm_weaver": 2, "dawn_knight": 3}
static var _offline_ios_for_tests := false

static func offline_ios() -> bool:
	return OS.has_feature("ios") or OS.has_feature("offline_ios") or (OS.has_feature("editor") and _offline_ios_for_tests)

static func resolve(profile: Dictionary) -> Dictionary:
	var p := ProfileState.sanitize(profile)
	var unlocked: Array[String] = ["golden_knight"]
	for source in [p.ownership.earned, p.ownership.legacy, p.store.characters]:
		for id: String in source:
			if not unlocked.has(id):
				unlocked.append(id)
	if p.store.all_heroes:
		unlocked.assign(Characters.IDS)
	elif p.store.growth_fund_owned and not unlocked.has("dawn_knight"):
		unlocked.append("dawn_knight")
	if offline_ios():
		for id: String in OFFLINE_HERO_CHAPTERS:
			var boss := "%d-%d" % [OFFLINE_HERO_CHAPTERS[id], ProfileState.ROOMS_PER_CHAPTER]
			if p.journey.seen_stages.has(boss) and not unlocked.has(id):
				unlocked.append(id)
	return {"ad_free": p.store.ad_free, "unlocked_characters": unlocked,
		"growth_fund_owned": p.store.growth_fund_owned, "starter_pack_claimed": p.reward_grants.has("starter_pack") or p.store.starter_pack_owned}

static func owns(profile: Dictionary, id: Variant) -> bool:
	return Characters.known(id) and resolve(profile).unlocked_characters.has(str(id))

static func reconcile(profile: Dictionary, result: Dictionary) -> bool:
	# A verified empty snapshot can revoke store rights. Error/timeout cannot.
	if result.get("status", "") != "verified" or not result.get("entitlements") is Dictionary:
		return false
	var snapshot: Dictionary = result.entitlements.duplicate(true)
	# Provider input is not a damaged local save. Never turn malformed values into
	# false/empty ownership through the save sanitizer. An explicit {} remains valid.
	for key in snapshot:
		if key not in ["ad_free", "growth_fund_owned", "all_heroes", "starter_pack_owned", "characters", "verified_at"]:
			return false
	for key in ["ad_free", "growth_fund_owned", "all_heroes", "starter_pack_owned"]:
		if snapshot.has(key) and not snapshot[key] is bool:
			return false
	if snapshot.has("characters"):
		if not snapshot.characters is Array:
			return false
		for id: Variant in snapshot.characters:
			if not id is String or not Characters.known(id):
				return false
	if snapshot.has("verified_at"):
		var at: Variant = snapshot.verified_at
		if not (at is int or at is float) or not is_finite(float(at)) or float(at) < 0.0 or float(at) > 4102444800.0 or floor(float(at)) != float(at):
			return false
	snapshot["verified"] = true
	profile.store = ProfileState.sanitize({"store": snapshot}).store
	return true
