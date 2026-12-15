class_name OfferValue
extends RefCounted
## Read-only previews. Prices are catalogue cents, never a live quote.

static func roster(profile: Dictionary) -> Dictionary:
	var rights := EntitlementResolver.resolve(profile)
	var missing: Array[String] = []
	var total := 0
	var complete := true
	var needs_fund := false
	for hero in Characters.IDS:
		if String(hero) in rights.unlocked_characters:
			continue
		missing.append(String(hero))
		var item := CommerceCatalog.product("hero_" + String(hero))
		if hero == &"dawn_knight":
			# Dawn has no individual SKU. Never quote the fund as a single hero.
			item = CommerceCatalog.product("growth_fund")
			needs_fund = true
		if int(item.get("usd_cents", 0)) <= 0:
			complete = false
		total += int(item.get("usd_cents", 0))
	var price := int(CommerceCatalog.product("all_heroes").usd_cents)
	return {"missing": missing, "includes_fund": needs_fund, "comparable": complete,
			"alternative": total, "bundle": price,
			"prefer_separate": not missing.is_empty() and complete and total <= price}


static func free_gap(profile: Dictionary, wallet: Dictionary, id: StringName) -> Dictionary:
	var hero := Characters.get_data(id)
	if hero.access != &"earned" or EntitlementResolver.owns(profile, id):
		return {}
	return {"coins": maxi(0, hero.coins - int(wallet.coins)),
			"shards": maxi(0, hero.shards - int(profile.hero_shards))}


static func fund(profile: Dictionary, wallet: Dictionary) -> Dictionary:
	var rows := {}
	for key in ["ready", "later", "claimed"]:
		rows[key] = {"count": 0, "gems": 0, "items": 0, "shards": 0}
	for milestone in CommerceCatalog.RULES.milestones:
		var status := "later"
		if profile.reward_grants.has("growth:" + milestone.stage):
			status = "claimed"
		elif profile.journey.seen_stages.has(milestone.stage):
			status = "ready"
		var row: Dictionary = rows[status]
		row.count += 1
		row.gems += int(milestone.gems)
		if milestone.has("item") and status != "claimed":
			var reward := PurchaseGrants.preview_reward(wallet, milestone)
			row.items += int(not reward.item.is_empty())
			row.shards += int(reward.shards)
	return rows


static func pass_track(status: Dictionary, golden: bool) -> Dictionary:
	var claimed: Array = status.golden_claimed if golden else status.free_claimed
	var result := {"ready": 0, "later": 0, "claimed": 0, "ready_count": 0, "total": 0}
	for i in range(1, KnightPass.MAX_TIER + 1):
		var reward := KnightPass.golden_reward_for_tier(i) if golden else KnightPass.free_reward_for_tier(i)
		result.total += int(reward.gems)
		if i > int(status.tier):
			result.later += int(reward.gems)
		elif i in claimed:
			result.claimed += int(reward.gems)
		else:
			result.ready_count += 1
			result.ready += int(reward.gems)
	return result
