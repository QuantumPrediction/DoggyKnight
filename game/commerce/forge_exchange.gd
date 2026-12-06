class_name ForgeExchange
extends RefCounted
## Authoritative in-game gem and hero-shard sink (Royal Forge Chests & supply exchanges).
## Breaks the 1,500-gem ceiling and dead hero-shard surplus using existing v13 save fields.

const PITY_INTERVAL: int = 10
const DUPLICATE_EPIC_SHARDS: int = 35
const DUPLICATE_EPIC_COINS: int = 250

const OFFERS: Array[Dictionary] = [
	{
		"id": "forge_chest_1",
		"kind": "chest",
		"pulls": 1,
		"currency": "gems",
		"cost": 40,
		"title": "UI_FORGE_CHEST_1",
		"detail": "UI_FORGE_CHEST_1_DETAIL",
		"badge": "UI_FORGE_BADGE_PITY",
	},
	{
		"id": "forge_chest_10",
		"kind": "chest",
		"pulls": 10,
		"currency": "gems",
		"cost": 360,
		"title": "UI_FORGE_CHEST_10",
		"detail": "UI_FORGE_CHEST_10_DETAIL",
		"badge": "UI_FORGE_BADGE_TEN",
	},
	{
		"id": "star_iron_crate",
		"kind": "convert",
		"currency": "gems",
		"cost": 50,
		"shards": 18,
		"coins": 0,
		"title": "UI_FORGE_SHARD_CRATE",
		"detail": "UI_FORGE_SHARD_CRATE_DETAIL",
		"badge": "UI_FORGE_BADGE_DIRECT",
	},
	{
		"id": "royal_coin_pouch",
		"kind": "convert",
		"currency": "gems",
		"cost": 40,
		"shards": 0,
		"coins": 600,
		"title": "UI_FORGE_COIN_POUCH",
		"detail": "UI_FORGE_COIN_POUCH_DETAIL",
		"badge": "UI_FORGE_BADGE_DIRECT",
	},
	{
		"id": "shard_refine",
		"kind": "refine",
		"currency": "hero_shards",
		"cost": 10,
		"shards": 8,
		"coins": 0,
		"title": "UI_FORGE_SHARD_REFINE",
		"detail": "UI_FORGE_SHARD_REFINE_DETAIL",
		"badge": "UI_FORGE_BADGE_SURPLUS",
	},
]


static func offer(id: String) -> Dictionary:
	for entry in OFFERS:
		if entry.id == id:
			return entry.duplicate(true)
	return {}


static func pulls_to_pity(equipment: Dictionary) -> int:
	var serial := maxi(0, int(equipment.get("reward_serial", 0)))
	var rem := PITY_INTERVAL - (serial % PITY_INTERVAL)
	return rem if rem > 0 else PITY_INTERVAL


static func can_afford(snapshot: Dictionary, id: String) -> bool:
	var entry := offer(id)
	if entry.is_empty():
		return false
	var equipment: Dictionary = snapshot.get("equipment", {})
	var profile: Dictionary = snapshot.get("profile", {})
	if entry.currency == "gems":
		return int(equipment.get("gems", 0)) >= int(entry.cost)
	if entry.currency == "hero_shards":
		return int(profile.get("hero_shards", 0)) >= int(entry.cost)
	return false


static func transact(snapshot: Dictionary, id: String) -> Dictionary:
	var entry := offer(id)
	if entry.is_empty():
		return {"ok": false, "reason": "invalid_product"}
	var equipment: Dictionary = snapshot.get("equipment", {})
	var profile: Dictionary = snapshot.get("profile", {})
	if equipment.is_empty() or profile.is_empty():
		return {"ok": false, "reason": "invalid_product"}
	if not can_afford(snapshot, id):
		return {"ok": false, "reason": "insufficient_balance"}
	match entry.kind:
		"convert":
			return _apply_convert(equipment, entry)
		"refine":
			return _apply_refine(profile, equipment, entry)
		"chest":
			return _apply_chest(equipment, entry)
	return {"ok": false, "reason": "invalid_product"}


static func _apply_convert(equipment: Dictionary, entry: Dictionary) -> Dictionary:
	var add_shards := int(entry.get("shards", 0))
	var add_coins := int(entry.get("coins", 0))
	if int(equipment.shards) + add_shards > EquipmentInventory.LIMIT or int(equipment.coins) + add_coins > EquipmentInventory.LIMIT:
		return {"ok": false, "reason": "wallet_full"}
	equipment.gems = int(equipment.gems) - int(entry.cost)
	equipment.shards = int(equipment.shards) + add_shards
	equipment.coins = int(equipment.coins) + add_coins
	return {
		"ok": true,
		"offer_id": entry.id,
		"coins": add_coins,
		"shards": add_shards,
		"items": [],
		"epic_hits": 0,
	}


static func _apply_refine(profile: Dictionary, equipment: Dictionary, entry: Dictionary) -> Dictionary:
	var add_shards := int(entry.get("shards", 0))
	if int(equipment.shards) + add_shards > EquipmentInventory.LIMIT:
		return {"ok": false, "reason": "wallet_full"}
	profile.hero_shards = int(profile.hero_shards) - int(entry.cost)
	equipment.shards = int(equipment.shards) + add_shards
	return {
		"ok": true,
		"offer_id": entry.id,
		"coins": 0,
		"shards": add_shards,
		"items": [],
		"epic_hits": 0,
	}


static func _apply_chest(equipment: Dictionary, entry: Dictionary) -> Dictionary:
	var pulls := int(entry.get("pulls", 1))
	var epics := _epic_pool()
	var serial := maxi(0, int(equipment.get("reward_serial", 0)))
	var total_coins := 0
	var total_shards := 0
	var new_items: Array[String] = []
	var owned_copy: Dictionary = equipment.owned.duplicate()
	var epic_hits := 0
	for _i in pulls:
		serial += 1
		var is_pity := (serial % PITY_INTERVAL) == 0
		var rng := RandomNumberGenerator.new()
		rng.seed = int(serial * 2654435761 + 97)
		var is_epic := is_pity or rng.randf() < 0.20
		if is_epic and not epics.is_empty():
			epic_hits += 1
			var unowned := epics.filter(func(e: Dictionary) -> bool: return not owned_copy.has(e.id))
			var chosen: Dictionary = unowned[rng.randi_range(0, unowned.size() - 1)] if not unowned.is_empty() else epics[rng.randi_range(0, epics.size() - 1)]
			if not owned_copy.has(chosen.id):
				owned_copy[chosen.id] = 1
				new_items.append(str(chosen.id))
				total_shards += 12
				total_coins += 180
			else:
				total_shards += DUPLICATE_EPIC_SHARDS
				total_coins += DUPLICATE_EPIC_COINS
		else:
			total_shards += 16 + rng.randi_range(0, 8)
			total_coins += 240 + rng.randi_range(0, 120)
	if int(equipment.shards) + total_shards > EquipmentInventory.LIMIT or int(equipment.coins) + total_coins > EquipmentInventory.LIMIT:
		return {"ok": false, "reason": "wallet_full"}
	equipment.gems = int(equipment.gems) - int(entry.cost)
	equipment.reward_serial = serial
	equipment.shards = int(equipment.shards) + total_shards
	equipment.coins = int(equipment.coins) + total_coins
	for item_id in new_items:
		equipment.owned[item_id] = 1
		var el := EquipmentInventory.element_of(equipment, item_id)
		if el != "":
			equipment.elements[item_id] = el
	return {
		"ok": true,
		"offer_id": entry.id,
		"coins": total_coins,
		"shards": total_shards,
		"items": new_items,
		"epic_hits": epic_hits,
		"pulls": pulls,
	}


static func _epic_pool() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry in EquipmentInventory.RULES.items:
		if str(entry.get("quality", "")) == "epic":
			out.append(entry)
	return out
