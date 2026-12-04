class_name GrantLedger
extends RefCounted
static func claim_once(profile: Dictionary, grant_id: String) -> bool:
	if (grant_id != "starter_pack" and not grant_id.begins_with("growth:")) or grant_id.length() > 80 or profile.reward_grants.has(grant_id):
		return false
	profile.reward_grants[grant_id] = true
	return true
