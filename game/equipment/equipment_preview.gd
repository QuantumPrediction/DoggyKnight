class_name EquipmentPreview
extends RefCounted
## Read-only departure comparisons. Uses the production modifier and training rules.
## Temporary tricks, camp buffs, crits and triggered effects are deliberately excluded.
const STAT_KEYS: Array[String] = ["attack_damage", "attack_interval", "attack_range", "max_vigor", "move_speed", "damage_taken_mult", "pickup_radius", "exp_mult"]
const CURVE: DifficultyData = preload("res://game/progression/difficulty.tres")

static func stats(profile: Dictionary, hero: String) -> StatBlock:
	return _stats_with_bonuses(hero, EquipmentInventory.bonuses(profile, hero))

static func _stats_with_bonuses(hero: String, bonuses: Dictionary) -> StatBlock:
	var base := HeroClasses.get_data(Characters.archetype(hero)).stats
	var result := base.duplicate() as StatBlock
	var training := MetaUpgradeTable.load_default()
	if training != null:
		training.apply_to(result, base)
	TrickDeck.apply_modifiers(result, base, bonuses.mods, CURVE.min_damage_taken_mult)
	return result

static func candidate(profile: Dictionary, hero: String, id: String, slot: String, level: int = 0) -> Dictionary:
	var out := EquipmentInventory.sanitize(profile)
	_equip_candidate(out, hero, id, slot, level)
	return out

static func _equip_candidate(out: Dictionary, hero: String, id: String, slot: String, level: int) -> void:
	var entry := EquipmentInventory.item(id)
	if not EquipmentInventory.fits(entry, hero, slot):
		return
	out.owned[id] = clampi(level if level > 0 else int(out.owned.get(id, 1)), 1, EquipmentInventory.cap(entry))
	EquipmentInventory.transact(out, "equip", id, hero, slot)

static func compare(profile: Dictionary, hero: String, id: String, slot: String, upgrade: bool = false) -> Dictionary:
	var entry := EquipmentInventory.item(id)
	if not EquipmentInventory.fits(entry, hero, slot):
		return {}
	var before := EquipmentInventory.sanitize(profile)
	var level := maxi(1, int(before.owned.get(id, 0)))
	if upgrade:
		_equip_candidate(before, hero, id, slot, level)
	var after := before.duplicate(true)
	if upgrade:
		after.owned[id] = mini(level + 1, EquipmentInventory.cap(entry))
	else:
		_equip_candidate(after, hero, id, slot, level)
	return _compare_clean(before, after, hero)

static func compare_element(profile: Dictionary, hero: String, id: String, element: String) -> Dictionary:
	var entry := EquipmentInventory.item(id)
	if entry.get("slot", "") not in ["weapon", "armor"] or not EquipmentInventory.ELEMENTS.has(element) or not EquipmentInventory.fits(entry, hero, entry.slot):
		return {}
	var before := candidate(profile, hero, id, entry.slot)
	var after := before.duplicate(true)
	if not EquipmentInventory.transact(after, "attune", id, hero, element).ok:
		return {}
	return _compare_clean(before, after, hero)

static func compare_loadouts(before: Dictionary, after: Dictionary, hero: String) -> Dictionary:
	return _compare_clean(EquipmentInventory.sanitize(before), EquipmentInventory.sanitize(after), hero)

static func _compare_clean(before: Dictionary, after: Dictionary, hero: String) -> Dictionary:
	var before_bonuses := EquipmentInventory.bonuses_from_sanitized(before, hero)
	var after_bonuses := EquipmentInventory.bonuses_from_sanitized(after, hero)
	return {"before": _stats_with_bonuses(hero, before_bonuses), "after": _stats_with_bonuses(hero, after_bonuses),
		"before_bonuses": before_bonuses, "after_bonuses": after_bonuses}
