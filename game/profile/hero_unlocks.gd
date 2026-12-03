class_name HeroUnlocks
extends RefCounted
static func purchase(profile: Dictionary, equipment: Dictionary, id: Variant, currency: String) -> Dictionary:
	if not Characters.known(id):
		return {"ok": false, "reason": "invalid"}
	if EntitlementResolver.owns(profile, id):
		return {"ok": false, "reason": "owned"}
	var data := Characters.get_data(id)
	if data.access != &"earned" or currency not in ["coins", "hero_shards"]:
		return {"ok": false, "reason": "unavailable"}
	var cost := data.coins if currency == "coins" else data.shards
	var wallet := equipment if currency == "coins" else profile
	if cost <= 0 or int(wallet.get(currency, 0)) < cost:
		return {"ok": false, "reason": "insufficient"}
	wallet[currency] -= cost
	profile.ownership.earned.append(str(id))
	return {"ok": true, "cost": cost, "balance": wallet[currency], "currency": currency, "character_id": str(id)}
