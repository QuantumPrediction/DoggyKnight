class_name RoyalSynergies
extends RefCounted
## Single Source of Truth (SSOT) for v1.2 Build Depth:
## - 10 Cross-Trick & Tri-Force Live Combat Synergies (combined with 3 Technique Pairs = 13 total synergies!)
## - 4 Elemental Resonance Combat Procs + 4-Slot Grand Knight's Seal (zero mutation of EquipmentInventory.bonuses())
## - 18 Royal Codex Relics (offered in Daily Seeded Runs, 6-Boss Rush shrines, and browsable in Journey Codex)

const CROSS_SYNERGIES: Array[Dictionary] = [
	{
		"id": &"thunder_pounce",
		"requires": [&"arc_rune", &"pounce"],
		"alt_second": &"meteor_pounce",
		"title_key": "SYN_THUNDER_POUNCE_NAME",
		"desc_key": "SYN_THUNDER_POUNCE_DESC",
		"color": Color("6fe6ff"),
		"vfx": "lightning",
	},
	{
		"id": &"solar_howl",
		"requires": [&"starfall", &"bark"],
		"alt_second": &"lion_roar",
		"title_key": "SYN_SOLAR_HOWL_NAME",
		"desc_key": "SYN_SOLAR_HOWL_DESC",
		"color": Color("ffe078"),
		"vfx": "comet",
	},
	{
		"id": &"cyclone_counter",
		"requires": [&"gale_disc", &"roll"],
		"alt_second": &"",
		"title_key": "SYN_CYCLONE_COUNTER_NAME",
		"desc_key": "SYN_CYCLONE_COUNTER_DESC",
		"color": Color("7ff2c9"),
		"vfx": "gale",
	},
	{
		"id": &"storm_orbit",
		"requires": [&"arc_rune", &"spin"],
		"alt_second": &"tornado_tail",
		"title_key": "SYN_STORM_ORBIT_NAME",
		"desc_key": "SYN_STORM_ORBIT_DESC",
		"color": Color("76d7ff"),
		"vfx": "lightning",
	},
	{
		"id": &"comet_quake",
		"requires": [&"starfall", &"shake"],
		"alt_second": &"high_five",
		"title_key": "SYN_COMET_QUAKE_NAME",
		"desc_key": "SYN_COMET_QUAKE_DESC",
		"color": Color("ffba6b"),
		"vfx": "comet",
	},
	{
		"id": &"tempest_trail",
		"requires": [&"gale_disc", &"zoomies"],
		"alt_second": &"meteor_pounce",
		"title_key": "SYN_TEMPEST_TRAIL_NAME",
		"desc_key": "SYN_TEMPEST_TRAIL_DESC",
		"color": Color("8df5d8"),
		"vfx": "gale",
	},
	{
		"id": &"volt_magnet",
		"requires": [&"arc_rune", &"fetch"],
		"alt_second": &"high_five",
		"title_key": "SYN_VOLT_MAGNET_NAME",
		"desc_key": "SYN_VOLT_MAGNET_DESC",
		"color": Color("85e8ff"),
		"vfx": "lightning",
	},
	{
		"id": &"sanctuary_star",
		"requires": [&"starfall", &"sit"],
		"alt_second": &"lion_roar",
		"title_key": "SYN_SANCTUARY_STAR_NAME",
		"desc_key": "SYN_SANCTUARY_STAR_DESC",
		"color": Color("ffd980"),
		"vfx": "comet",
	},
	{
		"id": &"tailwind_blessing",
		"requires": [&"gale_disc", &"wag"],
		"alt_second": &"tornado_tail",
		"title_key": "SYN_TAILWIND_BLESSING_NAME",
		"desc_key": "SYN_TAILWIND_BLESSING_DESC",
		"color": Color("a2f7db"),
		"vfx": "gale",
	},
	{
		"id": &"avalon_overdrive",
		"requires": [&"arc_rune", &"starfall", &"gale_disc"],
		"alt_second": &"",
		"title_key": "SYN_AVALON_OVERDRIVE_NAME",
		"desc_key": "SYN_AVALON_OVERDRIVE_DESC",
		"color": Color("fff099"),
		"vfx": "slash",
	},
]

const ELEMENT_PROCS: Dictionary = {
	"earth": {
		"id": &"bastion_thorns",
		"title_key": "ELEM_PROC_EARTH_NAME",
		"desc_key": "ELEM_PROC_EARTH_DESC",
		"color": Color("d4a46a"),
		"radius": 44.0,
		"damage_mult": 0.55,
		"cooldown": 2.4,
	},
	"water": {
		"id": &"tidal_renewal",
		"title_key": "ELEM_PROC_WATER_NAME",
		"desc_key": "ELEM_PROC_WATER_DESC",
		"color": Color("7ad7ff"),
		"heal_ratio": 0.04,
		"radius": 40.0,
	},
	"fire": {
		"id": &"solar_flare",
		"title_key": "ELEM_PROC_FIRE_NAME",
		"desc_key": "ELEM_PROC_FIRE_DESC",
		"color": Color("ff8c52"),
		"radius": 34.0,
		"damage_mult": 0.45,
		"cooldown": 1.6,
	},
	"wind": {
		"id": &"tempest_step",
		"title_key": "ELEM_PROC_WIND_NAME",
		"desc_key": "ELEM_PROC_WIND_DESC",
		"color": Color("82f2ce"),
		"dash_cd_refund": 0.45,
		"radius": 42.0,
		"damage_mult": 0.40,
	},
}

## 18 Royal Codex Relics (build-defining blessings for Daily Trials, 6-Boss Rush, & Codex mastery).
const RELICS: Array[Dictionary] = [
	{"id": &"excalibur_shard", "tag": "offense", "name_key": "RELIC_EXCALIBUR_SHARD_NAME", "desc_key": "RELIC_EXCALIBUR_SHARD_DESC", "damage_mult": 0.14},
	{"id": &"round_table_crest", "tag": "loyalty", "name_key": "RELIC_ROUND_TABLE_CREST_NAME", "desc_key": "RELIC_ROUND_TABLE_CREST_DESC", "loyalty_mult": 0.22},
	{"id": &"merlin_astrolabe", "tag": "arcane", "name_key": "RELIC_MERLIN_ASTROLABE_NAME", "desc_key": "RELIC_MERLIN_ASTROLABE_DESC", "synergy_mult": 0.28},
	{"id": &"avalon_apple", "tag": "sustain", "name_key": "RELIC_AVALON_APPLE_NAME", "desc_key": "RELIC_AVALON_APPLE_DESC", "wave_heal_flat": 6},
	{"id": &"corgi_lute_pick", "tag": "tempo", "name_key": "RELIC_CORGI_LUTE_PICK_NAME", "desc_key": "RELIC_CORGI_LUTE_PICK_DESC", "crit_bonus": 0.12},
	{"id": &"shiba_war_banner", "tag": "offense", "name_key": "RELIC_SHIBA_WAR_BANNER_NAME", "desc_key": "RELIC_SHIBA_WAR_BANNER_DESC", "boss_damage_mult": 0.18},
	{"id": &"bulldog_iron_collar", "tag": "defense", "name_key": "RELIC_BULLDOG_COLLAR_NAME", "desc_key": "RELIC_BULLDOG_COLLAR_DESC", "thorns_flat": 8},
	{"id": &"lady_lake_mirror", "tag": "arcane", "name_key": "RELIC_LAKE_MIRROR_NAME", "desc_key": "RELIC_LAKE_MIRROR_DESC", "dodge_cd_mult": 0.80},
	{"id": &"sunlit_wheat_sheaf", "tag": "sustain", "name_key": "RELIC_WHEAT_SHEAF_NAME", "desc_key": "RELIC_WHEAT_SHEAF_DESC", "ult_heal_flat": 8},
	{"id": &"green_chapel_moss", "tag": "defense", "name_key": "RELIC_CHAPEL_MOSS_NAME", "desc_key": "RELIC_CHAPEL_MOSS_DESC", "damage_reduction": 0.10},
	{"id": &"kraken_pearl", "tag": "tempo", "name_key": "RELIC_KRAKEN_PEARL_NAME", "desc_key": "RELIC_KRAKEN_PEARL_DESC", "speed_mult": 0.12},
	{"id": &"twin_dragon_scale", "tag": "offense", "name_key": "RELIC_DRAGON_SCALE_NAME", "desc_key": "RELIC_DRAGON_SCALE_DESC", "ult_damage_mult": 0.25},
	{"id": &"camelot_hearth_coal", "tag": "offense", "name_key": "RELIC_HEARTH_COAL_NAME", "desc_key": "RELIC_HEARTH_COAL_DESC", "crit_damage_bonus": 0.25},
	{"id": &"starlit_feather", "tag": "tempo", "name_key": "RELIC_STARLIT_FEATHER_NAME", "desc_key": "RELIC_STARLIT_FEATHER_DESC", "perfect_dodge_loyalty": 8.0},
	{"id": &"gawain_sun_brooch", "tag": "offense", "name_key": "RELIC_GAWAIN_BROOCH_NAME", "desc_key": "RELIC_GAWAIN_BROOCH_DESC", "opening_burst": 0.20},
	{"id": &"misty_lantern", "tag": "arcane", "name_key": "RELIC_MISTY_LANTERN_NAME", "desc_key": "RELIC_MISTY_LANTERN_DESC", "synergy_mult": 0.20, "crit_bonus": 0.06},
	{"id": &"golden_paw_charm", "tag": "loyalty", "name_key": "RELIC_PAW_CHARM_NAME", "desc_key": "RELIC_PAW_CHARM_DESC", "loyalty_mult": 0.16, "speed_mult": 0.06},
	{"id": &"crown_of_camelot", "tag": "royal", "name_key": "RELIC_CAMELOT_CROWN_NAME", "desc_key": "RELIC_CAMELOT_CROWN_DESC", "damage_mult": 0.10, "ult_damage_mult": 0.18, "damage_reduction": 0.06},
]

const FULL_KIT_LOYALTY_BONUS: float = 0.08
const FULL_KIT_CRIT_BONUS: float = 0.05


static func active_cross_synergies(tricks: Array) -> Array[StringName]:
	var out: Array[StringName] = []
	for spec in CROSS_SYNERGIES:
		var req: Array = spec.requires
		var alt: StringName = spec.alt_second
		var matched := true
		for i in req.size():
			var need: StringName = req[i]
			var has_need := tricks.has(need)
			if not has_need and i == 1 and alt != &"":
				has_need = tricks.has(alt)
			if not has_need:
				matched = false
				break
		if matched:
			out.append(spec.id)
	return out


static func has_synergy(tricks: Array, synergy_id: StringName) -> bool:
	return active_cross_synergies(tricks).has(synergy_id)


static func synergy_spec(synergy_id: StringName) -> Dictionary:
	for spec in CROSS_SYNERGIES:
		if spec.id == synergy_id:
			return spec
	return {}


static func total_synergy_count() -> int:
	return AttackTechniques.PAIR_IDS.size() + CROSS_SYNERGIES.size()


static func equipped_slot_count(profile: Dictionary, hero: String) -> int:
	var clean := EquipmentInventory.sanitize(profile)
	var slots: Dictionary = clean.loadouts.get(hero, {})
	return slots.size()


static func has_full_kit_seal(profile: Dictionary, hero: String) -> bool:
	return equipped_slot_count(profile, hero) >= EquipmentInventory.SLOTS.size()


static func active_element_proc(profile: Dictionary, hero: String) -> Dictionary:
	var elem := EquipmentInventory.resonance(profile, hero)
	if elem.is_empty() or not ELEMENT_PROCS.has(elem):
		return {}
	var out: Dictionary = (ELEMENT_PROCS[elem] as Dictionary).duplicate(true)
	out["element"] = elem
	return out


static func relic_by_id(relic_id: StringName) -> Dictionary:
	for r in RELICS:
		if r.id == relic_id:
			return r
	return {}


static func aggregate_relic_bonuses(relic_ids: Array) -> Dictionary:
	var out := {
		"damage_mult": 0.0,
		"loyalty_mult": 0.0,
		"synergy_mult": 0.0,
		"crit_bonus": 0.0,
		"crit_damage_bonus": 0.0,
		"boss_damage_mult": 0.0,
		"ult_damage_mult": 0.0,
		"speed_mult": 0.0,
		"damage_reduction": 0.0,
		"wave_heal_flat": 0,
		"ult_heal_flat": 0,
		"thorns_flat": 0,
		"dodge_cd_mult": 1.0,
		"perfect_dodge_loyalty": 0.0,
		"opening_burst": 0.0,
	}
	for raw_id in relic_ids:
		var r := relic_by_id(StringName(raw_id))
		if r.is_empty():
			continue
		for fk in ["damage_mult", "loyalty_mult", "synergy_mult", "crit_bonus", "crit_damage_bonus",
				"boss_damage_mult", "ult_damage_mult", "speed_mult", "damage_reduction",
				"perfect_dodge_loyalty", "opening_burst"]:
			if r.has(fk):
				out[fk] = float(out[fk]) + float(r[fk])
		for ik in ["wave_heal_flat", "ult_heal_flat", "thorns_flat"]:
			if r.has(ik):
				out[ik] = int(out[ik]) + int(r[ik])
		if r.has("dodge_cd_mult"):
			out["dodge_cd_mult"] = float(out["dodge_cd_mult"]) * float(r["dodge_cd_mult"])
	out["damage_reduction"] = minf(0.40, float(out["damage_reduction"]))
	out["dodge_cd_mult"] = maxf(0.55, float(out["dodge_cd_mult"]))
	return out
