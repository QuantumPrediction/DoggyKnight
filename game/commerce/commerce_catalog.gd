class_name CommerceCatalog
extends RefCounted
const RULES: CommerceRules = preload("res://data/commerce/catalog.tres")

static func product(id: String) -> Dictionary:
	for entry in RULES.products:
		if entry.id == id:
			return entry.duplicate(true)
	return {}

static func title(entry: Dictionary) -> String:
	if entry.get("kind") == "hero":
		return Characters.display_name(entry.character)
	var copy := String(TranslationServer.translate(entry.get("title", "")))
	return copy % int(entry.gems) if entry.get("kind") == "currency" else copy

static func starter_eligible(profile: Dictionary) -> bool:
	var seen: Array = profile.journey.seen_stages
	return seen.has("1-1") or seen.has("1-4") or seen.has("1-6")

static func owned(profile: Dictionary, entry: Dictionary) -> bool:
	var ent := EntitlementResolver.resolve(profile)
	match entry.get("kind", ""):
		"starter": return ent.starter_pack_claimed or profile.store.get("starter_pack_owned", false)
		"ad_free": return ent.ad_free
		"hero": return EntitlementResolver.owns(profile, entry.character)
		"bundle": return ent.unlocked_characters.size() == Characters.IDS.size()
		"fund": return ent.growth_fund_owned
	return false

static func reward_copy(reward: Dictionary) -> String:
	var pieces: Array[String] = []
	for key in ["coins", "gems", "shards"]:
		if int(reward.get(key, 0)) > 0:
			pieces.append(String(TranslationServer.translate("UI_SHOP_REWARD_" + key.to_upper())) % int(reward[key]))
	var item_id := str(reward.get("item", ""))
	if not item_id.is_empty():
		pieces.append(str(EquipmentInventory.item(item_id).get("name", item_id)))
	return " · ".join(pieces)
