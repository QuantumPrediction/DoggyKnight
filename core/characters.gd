class_name Characters
extends RefCounted
const IDS: Array[StringName] = [&"golden_knight", &"moon_sage", &"forest_ranger", &"shield_warden", &"storm_weaver", &"dawn_knight"]
const LEGACY := {"knight": "golden_knight", "mage": "moon_sage", "archer": "forest_ranger"}
static var _data: Dictionary = {}

static func known(value: Variant) -> bool:
	return (value is String or value is StringName) and IDS.has(StringName(value))

static func valid_id(value: Variant) -> StringName:
	if known(value):
		return StringName(value)
	return StringName(LEGACY.get(str(value), "golden_knight"))

static func get_data(value: Variant) -> CharacterData:
	var id := valid_id(value)
	if not _data.has(id):
		_data[id] = load("res://data/player/characters/%s.tres" % id)
	return _data[id] as CharacterData

static func archetype(value: Variant) -> StringName:
	return get_data(value).archetype

static func equipment_key(value: Variant) -> String:
	# Keep the three old preset keys; new identities have separate presets.
	var id := valid_id(value)
	return String(archetype(id)) if IDS.find(id) < 3 else String(id)

static func display_name(value: Variant) -> String:
	return TranslationServer.translate(get_data(value).name_key)

static func tactic(value: Variant) -> String:
	var data := get_data(value)
	var copy := TranslationServer.translate(data.tactic_key)
	return copy.format(data.tuning)

static func ultimate_name(value: Variant) -> String:
	var data := get_data(value)
	var key := data.ultimate_key if data.ultimate_key != "" else HeroClasses.get_data(data.archetype).ultimate_name
	return TranslationServer.translate(key)
