class_name EntitlementResolver
extends RefCounted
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
	return {"ad_free": p.store.ad_free, "unlocked_characters": unlocked,
		"growth_fund_owned": p.store.growth_fund_owned, "starter_pack_claimed": p.reward_grants.has("starter_pack") or p.store.starter_pack_owned}

static func owns(profile: Dictionary, id: Variant) -> bool:
	return Characters.known(id) and resolve(profile).unlocked_characters.has(str(id))

static func reconcile(profile: Dictionary, result: Dictionary) -> bool:
	# A verified empty snapshot can revoke store rights. Error/timeout cannot.
	if result.get("status", "") != "verified" or not result.get("entitlements") is Dictionary:
		return false
	var snapshot: Dictionary = result.entitlements.duplicate(true)
	snapshot["verified"] = true
	profile.store = ProfileState.sanitize({"store": snapshot}).store
	return true
