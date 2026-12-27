class_name ConversionAdvisor
extends RefCounted
## Single Source of Truth for stage power readiness, chapter counter-hero tactics,
## and earned-unclaimed piggy-bank valuation (Growth Fund & Knight's Pass).
## Pure read-only calculations; never mutates saves or triggers live payments.

const CHAPTER_COUNTERS: Dictionary = {
	1: {
		"hero": &"golden_knight",
		"practice": &"",
		"shop_group": "featured",
		"reason_key": "UI_ADVISOR_CH1_REASON",
		"cta_key": "UI_ADVISOR_CTA_STARTER",
	},
	2: {
		"hero": &"shield_warden",
		"practice": &"shield_warden",
		"shop_group": "heroes",
		"reason_key": "UI_ADVISOR_CH2_REASON",
		"cta_key": "UI_ADVISOR_CTA_PRACTICE_SHIELD",
	},
	3: {
		"hero": &"storm_weaver",
		"practice": &"storm_weaver",
		"shop_group": "heroes",
		"reason_key": "UI_ADVISOR_CH3_REASON",
		"cta_key": "UI_ADVISOR_CTA_PRACTICE_STORM",
	},
	4: {
		"hero": &"tristan_corgi",
		"practice": &"",
		"shop_group": "growth",
		"reason_key": "UI_ADVISOR_CH4_REASON",
		"cta_key": "UI_ADVISOR_CTA_GROWTH",
	},
	5: {
		"hero": &"dawn_knight",
		"practice": &"",
		"shop_group": "heroes",
		"reason_key": "UI_ADVISOR_CH5_REASON",
		"cta_key": "UI_ADVISOR_CTA_HEROES",
	},
	6: {
		"hero": &"dawn_knight",
		"practice": &"",
		"shop_group": "growth",
		"reason_key": "UI_ADVISOR_CH6_REASON",
		"cta_key": "UI_ADVISOR_CTA_ARMORY",
	},
}

const HERO_POWER_BONUS := {
	&"golden_knight": 0,
	&"moon_sage": 25,
	&"forest_ranger": 30,
	&"shield_warden": 135,
	&"storm_weaver": 145,
	&"dawn_knight": 180,
	&"lancelot_shiba": 115,
	&"tristan_corgi": 125,
}


static func chapter_counter(chapter: int) -> Dictionary:
	var clamped := clampi(chapter, 1, GameState.CHAPTER_COUNT)
	return (CHAPTER_COUNTERS.get(clamped, CHAPTER_COUNTERS[1]) as Dictionary).duplicate(true)


## Estimates current hero combat readiness from base class, permanent training,
## equipped gear + elemental resonance + 4-slot seal, and hero mastery/identity.
static func player_power(profile: Dictionary, equipment: Dictionary, meta_upgrades: Dictionary, hero_id: StringName = &"") -> int:
	var active_rt := RoundTableHeroes.active_hero()
	var effective_id: StringName = hero_id
	if effective_id == &"":
		effective_id = active_rt if active_rt != &"" else Characters.valid_id(GameState.character_id)
	var equip_key := Characters.equipment_key(effective_id) if Characters.known(effective_id) else "knight"
	var base := 220.0
	base += float(HERO_POWER_BONUS.get(effective_id, 0))
	var train_pts := 0
	for k in meta_upgrades:
		train_pts += maxi(0, int(meta_upgrades[k]))
	base += float(train_pts) * 28.0
	var gear := EquipmentInventory.bonuses(equipment, equip_key)
	var mods: Dictionary = gear.get("mods", {})
	var atk_mult := 1.0 + float(mods.get("attack_damage", 0.0))
	var vig_mult := 1.0 + float(mods.get("max_vigor", 0.0))
	var spd_mult := 1.0 + float(mods.get("move_speed", 0.0)) * 0.5
	var cd_mult := 1.0 / maxf(0.55, 1.0 - float(mods.get("attack_cooldown_reduction", 0.0)))
	var gear_score := (atk_mult * 0.45 + vig_mult * 0.30 + cd_mult * 0.15 + spd_mult * 0.10)
	var power := base * gear_score
	var elem_proc := RoyalSynergies.active_element_proc(equipment, equip_key)
	if not elem_proc.is_empty():
		power += 95.0
	if RoyalSynergies.has_full_kit_seal(equipment, equip_key):
		power += 110.0
	var mastery := int(profile.get("hero_mastery", {}).get(String(effective_id), 0))
	power += float(mastery) * 18.0
	return maxi(100, roundi(power))


## Calibrates target readiness directly from DifficultyScaling SSOT so Ch.1 stays
## welcoming and Ch.2-Ch.6 reflect the real enemy HP/damage ramp.
static func recommended_power(chapter: int, level_index: int, difficulty: StringName = &"normal") -> int:
	var scaling := DifficultyScaling.get_default()
	var ch := clampi(chapter, 1, GameState.CHAPTER_COUNT)
	var idx := clampi(level_index, 0, 5)
	var hp_m := scaling.chapter_hp(ch) * scaling.hp_ramp_by_level[mini(idx, scaling.hp_ramp_by_level.size() - 1)]
	var dmg_m := scaling.chapter_damage(ch) * scaling.damage_ramp_by_level[mini(idx, scaling.damage_ramp_by_level.size() - 1)]
	var combined := sqrt(hp_m * dmg_m)
	var target := 200.0 * pow(combined, 1.32)
	if difficulty == &"hard":
		target *= 1.55
	return maxi(180, roundi(target / 10.0) * 10)


## Summarizes earned-but-unclaimed value waiting inside Growth Fund & Golden Pass.
static func piggy_bank_summary(profile: Dictionary, wallet: Dictionary, pass_state_path: String = KnightPass.STATE_PATH) -> Dictionary:
	var fund_rows := OfferValue.fund(profile, wallet)
	var fund_ready: Dictionary = fund_rows.get("ready", {"count": 0, "gems": 0, "items": 0})
	var fund_owned: bool = bool(EntitlementResolver.resolve(profile).get("growth_fund_owned", false))
	var pass_st := KnightPass.pass_status(pass_state_path)
	var pass_golden := OfferValue.pass_track(pass_st, true)
	var pass_owned: bool = bool(pass_st.get("golden_unlocked", false))
	var locked_fund_gems := 0 if fund_owned or EntitlementResolver.offline_ios() else int(fund_ready.get("gems", 0))
	var locked_pass_gems := 0 if pass_owned else int(pass_golden.get("ready", 0))
	var starter_owned := CommerceCatalog.owned(profile, CommerceCatalog.product("starter_pack"))
	var starter_ready := not EntitlementResolver.offline_ios() and CommerceCatalog.starter_eligible(profile) and not starter_owned
	return {
		"fund_owned": fund_owned,
		"fund_ready_count": int(fund_ready.get("count", 0)),
		"fund_ready_gems": int(fund_ready.get("gems", 0)),
		"fund_ready_items": int(fund_ready.get("items", 0)),
		"locked_fund_gems": locked_fund_gems,
		"pass_owned": pass_owned,
		"pass_ready_gems": int(pass_golden.get("ready", 0)),
		"pass_ready_count": int(pass_golden.get("ready_count", 0)),
		"locked_pass_gems": locked_pass_gems,
		"total_locked_ready_gems": locked_fund_gems + locked_pass_gems,
		"starter_ready": starter_ready,
	}


## Produces a single non-intrusive, honest tactical prescription for the Recovery screen.
## Never nags during Ch.1 opening rooms (1-1..1-3) or Endless/Trial modes.
static func defeat_prescription(result: Dictionary, profile: Dictionary, wallet: Dictionary, meta_upgrades: Dictionary, hero_id: StringName = &"", pass_state_path: String = KnightPass.STATE_PATH) -> Dictionary:
	var mode := StringName(result.get("mode", &"story"))
	var ch := int(result.get("chapter", 0))
	if mode != &"story" or ch < 1:
		return {}
	var lvl_idx := int(result.get("level_index", 0))
	var diff := StringName(result.get("difficulty", &"normal"))
	var cur := player_power(profile, wallet, meta_upgrades, hero_id)
	var rec := recommended_power(ch, lvl_idx, diff)
	var ratio_pct := clampi(roundi(float(cur) / maxf(1.0, float(rec)) * 100.0), 10, 200)
	var piggy := piggy_bank_summary(profile, wallet, pass_state_path)
	var spec := chapter_counter(ch)
	var counter_hero: StringName = spec.hero
	var owns_counter := EntitlementResolver.owns(profile, counter_hero) if Characters.known(counter_hero) else RoundTableHeroes.is_unlocked(counter_hero, GameState.chapters_cleared)

	var action_kind: StringName = &""
	var target_id: StringName = &""
	var reason := ""
	var cta := ""

	# Ch.1 rooms 1-1..1-3: zero shop nudge, show power meter only.
	if ch == 1 and lvl_idx < 3:
		action_kind = &""
	elif ch == 1 and bool(piggy.starter_ready):
		action_kind = &"shop"
		target_id = &"featured"
		reason = TranslationServer.translate(spec.reason_key)
		cta = TranslationServer.translate(spec.cta_key)
	elif spec.practice != &"" and not owns_counter:
		# Ch.2 (Shield Warden) & Ch.3 (Storm Weaver): Try-Before-You-Buy 45s drill!
		action_kind = &"practice"
		target_id = spec.practice
		reason = TranslationServer.translate(spec.reason_key)
		cta = TranslationServer.translate(spec.cta_key)
	elif int(piggy.locked_fund_gems) >= 180:
		# High sunk-value Growth Fund moment: player already earned >= 180 gems!
		action_kind = &"shop"
		target_id = &"growth"
		reason = TranslationServer.translate("UI_ADVISOR_FUND_READY_REASON") % int(piggy.locked_fund_gems)
		cta = TranslationServer.translate("UI_ADVISOR_CTA_FUND_CLAIM") % int(piggy.locked_fund_gems)
	elif ch == 5 and not owns_counter and not EntitlementResolver.offline_ios():
		action_kind = &"shop"
		target_id = &"heroes"
		reason = TranslationServer.translate(spec.reason_key)
		cta = TranslationServer.translate(spec.cta_key)
	elif ratio_pct < 92:
		action_kind = &"armory"
		target_id = &"armory"
		reason = TranslationServer.translate("UI_ADVISOR_ARMORY_REASON")
		cta = TranslationServer.translate("UI_ADVISOR_CTA_ARMORY")

	return {
		"chapter": ch,
		"player_power": cur,
		"recommended_power": rec,
		"ratio_pct": ratio_pct,
		"counter_hero": counter_hero,
		"owns_counter": owns_counter,
		"action_kind": action_kind,
		"target_id": target_id,
		"reason": reason,
		"cta": cta,
		"locked_fund_gems": int(piggy.locked_fund_gems),
	}
