class_name PurchaseGrants
extends RefCounted

static func apply(snapshot: Dictionary, receipt: Dictionary) -> Dictionary:
	var id: Variant = receipt.get("transaction_id", "")
	var product_id := str(receipt.get("product_id", ""))
	var entry := CommerceCatalog.product(product_id)
	if str(receipt.get("status", "")) != "verified" or not CommerceState.valid_transaction_id(id) or entry.is_empty():
		return {"ok": false, "reason": "invalid_receipt"}
	var profile: Dictionary = snapshot.profile
	var transactions: Dictionary = profile.commerce.transactions
	if transactions.has(id):
		return {"ok": transactions[id] == product_id, "reason": "duplicate" if transactions[id] == product_id else "invalid_receipt", "duplicate": true}
	if entry.kind == "starter" and not CommerceCatalog.starter_eligible(profile):
		return {"ok": false, "reason": "not_eligible"}
	var reward := {"coins": 0, "gems": 0, "shards": 0, "item": ""}
	# A provider-confirmed receipt must be paired with a complete verified rights snapshot.
	if not EntitlementResolver.reconcile(profile, receipt):
		return {"ok": false, "reason": "invalid_receipt"}
	var rights: Dictionary = profile.store
	var confirmed: bool = entry.kind == "currency"
	match entry.kind:
		"starter": confirmed = rights.starter_pack_owned
		"ad_free": confirmed = rights.ad_free
		"hero": confirmed = rights.characters.has(entry.character)
		"bundle": confirmed = rights.all_heroes
		"fund": confirmed = rights.growth_fund_owned
	if not confirmed:
		return {"ok": false, "reason": "invalid_receipt"}
	if entry.kind == "currency" or (entry.kind == "starter" and not profile.reward_grants.has("starter_pack")):
		var granted := add_reward(snapshot.equipment, entry)
		if not granted.ok:
			return granted
		reward = granted.reward
		if entry.kind == "starter":
			GrantLedger.claim_once(profile, "starter_pack")
	var fund := grant_growth(snapshot)
	if not fund.ok:
		return fund
	transactions[id] = product_id
	profile.commerce.last_receipt = reward.duplicate(true)
	profile.commerce.last_receipt.merge({"transaction_id": id, "product_id": product_id})
	return {"ok": true, "receipt": profile.commerce.last_receipt.duplicate(true), "fund_rewards": fund.rewards}

static func preview_reward(wallet: Dictionary, entry: Dictionary) -> Dictionary:
	var reward := {"coins": int(entry.get("coins", 0)), "gems": int(entry.get("gems", 0)), "shards": 0, "item": ""}
	var item_id := str(entry.get("item", ""))
	if not item_id.is_empty():
		if EquipmentInventory.item(item_id).is_empty():
			return {"ok": false, "reason": "invalid_product"}
		if wallet.owned.has(item_id):
			reward.shards = CommerceCatalog.RULES.duplicate_gear_shards
		else:
			reward.item = item_id
	return reward

static func add_reward(wallet: Dictionary, entry: Dictionary) -> Dictionary:
	var reward := preview_reward(wallet, entry)
	if reward.has("reason"):
		return reward
	# Do not silently truncate a paid reward at the wallet cap.
	for key in ["coins", "gems", "shards"]:
		if int(wallet[key]) + int(reward[key]) > EquipmentInventory.LIMIT:
			return {"ok": false, "reason": "wallet_full"}
	for key in ["coins", "gems", "shards"]:
		wallet[key] += int(reward[key])
	if not reward.item.is_empty():
		wallet.owned[reward.item] = 1
	return {"ok": true, "reward": reward}

static func grant_growth(snapshot: Dictionary) -> Dictionary:
	var profile: Dictionary = snapshot.profile
	var rewards: Array[Dictionary] = []
	if not EntitlementResolver.resolve(profile).growth_fund_owned:
		return {"ok": true, "rewards": rewards}
	for milestone in CommerceCatalog.RULES.milestones:
		var key: String = "growth:" + milestone.stage
		if not profile.journey.seen_stages.has(milestone.stage) or profile.reward_grants.has(key):
			continue
		var result := add_reward(snapshot.equipment, milestone)
		if not result.ok:
			return result
		GrantLedger.claim_once(profile, key)
		if not profile.growth_fund_milestones.has(milestone.stage):
			profile.growth_fund_milestones.append(milestone.stage)
		rewards.append({"stage": milestone.stage, "reward": result.reward})
	return {"ok": true, "rewards": rewards}
