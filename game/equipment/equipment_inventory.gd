class_name EquipmentInventory
extends RefCounted
## Offline prototype economy. Currency grants from real payments are deliberately absent.
const RULES: EquipmentRules = preload("res://data/equipment/catalog.tres")
const SLOTS: Array[String] = ["weapon", "armor", "treasure_a", "treasure_b"]
const HEROES: Array[String] = ["knight", "mage", "archer", "shield_warden", "storm_weaver", "dawn_knight"]
const ELEMENTS: Array[String] = ["earth", "water", "fire", "wind"]
const LIMIT: int = 9999999
const FORGE_INTERVAL := 10
const FORGE_VERSION := 1

# The shipped catalog is shared by combat and the armory. Only index definitions;
# player ownership, attunements and upgrade levels can change on every transaction.
static var _items_by_id: Dictionary = {}

static func item(id: String) -> Dictionary:
	if _items_by_id.is_empty():
		for entry in RULES.items:
			_items_by_id[entry.id] = entry
	return _items_by_id.get(id, {})

static func display_name(id: String) -> String:
	var key := "EQUIP_" + id.to_upper()
	var translated := String(TranslationServer.translate(key))
	if translated != key and not translated.is_empty():
		return translated
	return str(item(id).get("name", id))

static func cap(entry: Dictionary) -> int:
	return 5 if entry.get("quality", "common") == "common" else 9

static func defaults() -> Dictionary:
	return {"coins": RULES.starting_coins, "gems": 0, "shards": 0, "owned": {}, "elements": {},
		"loadouts": {}, "boss_misses": 0, "first_boss": {}, "reward_serial": 0, "last_reward": {},
		"forge": {"version": FORGE_VERSION, "position": 0, "rng": ""}}

static func number(value: Variant, fallback: int = 0, maximum: int = LIMIT) -> int:
	if not (value is int or value is float) or not is_finite(float(value)):
		return fallback
	return clampi(int(value), 0, maximum)

# A missing block in a v13 save predates independent pity. Never re-derive
# progress from ordinary rewards once a versioned block has been written.
static func valid_forge(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	var version: Variant = value.get("version")
	if not (version is int or version is float) or version != FORGE_VERSION:
		return false
	var pos: Variant = value.get("position")
	if not (pos is int or pos is float) or not is_finite(pos) or pos < 0 or pos >= FORGE_INTERVAL or pos != int(pos):
		return false
	var state: Variant = value.get("rng")
	return state is String and (state == "" or (state.is_valid_int() and str(int(state)) == state))


static func sanitize(raw: Variant, save_version: int = 0) -> Dictionary:
	var result := defaults()
	if not raw is Dictionary:
		return result
	for key in ["coins", "gems", "shards", "boss_misses", "reward_serial"]:
		result[key] = number(raw.get(key, result[key]))
	if raw.has("forge"):
		if valid_forge(raw.forge):
			result.forge.position = int(raw.forge.position)
			result.forge.rng = raw.forge.rng
		else:
			# Deny a write or exchange instead of resetting a damaged/newer block.
			result.forge = {}
	elif save_version == 13:
		result.forge.position = result.reward_serial % FORGE_INTERVAL
	result.boss_misses = mini(result.boss_misses, RULES.boss_pity - 1)
	var owned: Variant = raw.get("owned", {})
	if owned is Dictionary:
		for id in owned:
			var entry := item(str(id))
			if not entry.is_empty() and number(owned[id]) > 0:
				result.owned[str(id)] = mini(number(owned[id]), cap(entry))
	for id: String in result.owned:
		var element := element_of(raw, id)
		if element != "":
			result.elements[id] = element
	var presets: Variant = raw.get("loadouts", {})
	if presets is Dictionary:
		for hero in HEROES:
			var slots: Variant = presets.get(hero, {})
			if not slots is Dictionary:
				continue
			var selected: Array[String] = []
			result.loadouts[hero] = {}
			for slot in SLOTS:
				var id := str(slots.get(slot, ""))
				if result.owned.has(id) and fits(item(id), hero, slot) and not selected.has(id):
					result.loadouts[hero][slot] = id
					selected.append(id)
	var first: Variant = raw.get("first_boss", {})
	if first is Dictionary:
		for chapter in range(1, GameState.CHAPTER_COUNT + 1):
			if first.get(str(chapter), false) == true:
				result.first_boss[str(chapter)] = true
	# Only curated reward text; no arbitrary freeform data is persisted.
	var last: Variant = raw.get("last_reward", {})
	if last is Dictionary:
		result.last_reward = {"coins": number(last.get("coins", 0)), "gems": number(last.get("gems", 0)),
			"shards": number(last.get("shards", 0)), "item": str(last.get("item", "")) if not item(str(last.get("item", ""))).is_empty() else "",
			"duplicate": last.get("duplicate", false) == true}
	return result

static func fits(entry: Dictionary, hero: String, slot: String) -> bool:
	if entry.is_empty() or not HEROES.has(hero) or not SLOTS.has(slot):
		return false
	return (entry.hero == "all" or entry.hero == String(Characters.archetype(hero))) and (entry.slot == slot or (entry.slot == "treasure" and slot.begins_with("treasure_")))

static func element_of(profile: Dictionary, id: String) -> String:
	var entry := item(id)
	if entry.get("slot", "") not in ["weapon", "armor"]:
		return ""
	var selected: Variant = profile.get("elements", {})
	if selected is Dictionary:
		var value: Variant = selected.get(id, "")
		if (value is String or value is StringName) and ELEMENTS.has(String(value)):
			return String(value)
	var fallback := str(entry.get("element", ""))
	return fallback if ELEMENTS.has(fallback) else ""

static func resonance(profile: Dictionary, hero: String) -> String:
	return _loadout_resonance(loadout(profile, hero), hero)

static func _loadout_resonance(clean: Dictionary, hero: String) -> String:
	var slots: Dictionary = clean.loadouts.get(hero, {})
	var weapon := element_of(clean, str(slots.get("weapon", "")))
	var armor := element_of(clean, str(slots.get("armor", "")))
	return weapon if weapon != "" and weapon == armor else ""

static func element_name(element: String) -> String:
	if not element.is_empty():
		var key := "EQUIP_ELEM_" + element.to_upper()
		var translated := String(TranslationServer.translate(key))
		if translated != key and not translated.is_empty():
			return translated
	var none_tr := String(TranslationServer.translate("EQUIP_ELEM_NONE"))
	var fallback := none_tr if none_tr != "EQUIP_ELEM_NONE" and not none_tr.is_empty() else "無"
	return str(RULES.elements.get(element, {}).get("name", fallback))

static func transact(profile: Dictionary, action: String, id: String, hero: String, slot: String = "", currency: String = "coins", unlocked: int = 1) -> Dictionary:
	var entry := item(id)
	if entry.is_empty() or not HEROES.has(hero):
		return {"ok": false, "message": _tr_or("EQUIP_TX_NOT_FOUND", "找不到裝備。")}
	var level := int(profile.owned.get(id, 0))
	match action:
		"buy":
			if level > 0:
				return {"ok": false, "message": _tr_or("EQUIP_TX_ALREADY_OWNED", "已收藏，請使用鍛造升級。")}
			if int(entry.chapter) > unlocked:
				return {"ok": false, "message": _tr_or("EQUIP_TX_CHAPTER_LOCK", "抵達第 %d 章後開放購買。") % int(entry.chapter)}
			if not ["coins", "gems"].has(currency) or (currency == "gems" and entry.quality != "epic"):
				return {"ok": false, "message": _tr_or("EQUIP_TX_BAD_CURRENCY", "此付款方式不可用。")}
			var cost := int(entry.get(currency, 0))
			if cost <= 0 or int(profile[currency]) < cost:
				return {"ok": false, "message": _tr_or("EQUIP_TX_INSUFFICIENT", "餘額不足；可繼續冒險收集。")}
			profile[currency] -= cost
			profile.owned[id] = 1
			if element_of(profile, id) != "":
				profile.elements[id] = element_of(profile, id)
		"upgrade":
			if level <= 0 or level >= cap(entry):
				return {"ok": false, "message": _tr_or("EQUIP_TX_CANT_UPGRADE", "尚未收藏或已達最高等級。")}
			var cost := upgrade_cost(entry, level)
			if int(profile.coins) < int(cost.coins) or int(profile.shards) < int(cost.shards):
				return {"ok": false, "message": _tr_or("EQUIP_TX_FORGE_SHORT", "金幣或星鐵不足；升級不會失敗。")}
			profile.coins -= int(cost.coins)
			profile.shards -= int(cost.shards)
			profile.owned[id] = level + 1
		"equip":
			if level <= 0 or not fits(entry, hero, slot):
				return {"ok": false, "message": _tr_or("EQUIP_TX_CANT_EQUIP", "此職業或欄位無法裝備。")}
			if not profile.loadouts.has(hero):
				profile.loadouts[hero] = {}
			for other in SLOTS:
				if other != slot and profile.loadouts[hero].get(other, "") == id:
					profile.loadouts[hero].erase(other)
			profile.loadouts[hero][slot] = id
		"unequip":
			if profile.loadouts.has(hero) and profile.loadouts[hero].get(slot, "") == id:
				profile.loadouts[hero].erase(slot)
			else:
				return {"ok": false, "message": _tr_or("EQUIP_TX_NOT_EQUIPPED", "此欄位未裝備這件物品。")}
		"attune":
			# For this action slot is the requested element, never a loadout slot.
			if level <= 0 or entry.slot not in ["weapon", "armor"] or not ELEMENTS.has(slot) or not fits(entry, hero, entry.slot):
				return {"ok": false, "message": _tr_or("EQUIP_TX_CANT_ATTUNE", "只能為已收藏、此職業可用的武器或護甲刻印。")}
			if not profile.get("elements", {}) is Dictionary:
				return {"ok": false, "message": _tr_or("EQUIP_TX_BAD_DATA", "裝備資料無效，請重新讀檔。")}
			if not profile.has("elements"):
				profile.elements = {}
			profile.elements[id] = slot
		_:
			return {"ok": false, "message": _tr_or("EQUIP_TX_INVALID", "無效操作。")}
	var done_label: String = {
		"buy": _tr_or("EQUIP_TX_DONE_BUY", "已收藏"),
		"upgrade": _tr_or("EQUIP_TX_DONE_UPGRADE", "升級完成"),
		"equip": _tr_or("EQUIP_TX_DONE_EQUIP", "配裝已儲存"),
		"unequip": _tr_or("EQUIP_TX_DONE_UNEQUIP", "已卸下"),
		"attune": _tr_or("EQUIP_TX_DONE_ATTUNE", "%s刻印已儲存") % element_name(slot),
	}[action]
	return {"ok": true, "message": _tr_or("EQUIP_TX_DONE_FMT", "%s：%s") % [display_name(id), done_label]}

static func upgrade_cost(entry: Dictionary, level: int) -> Dictionary:
	if level < 1 or level >= cap(entry):
		return {"coins": -1, "shards": -1}
	return {"coins": RULES.common_costs[level - 1] if entry.quality == "common" else RULES.epic_costs[level - 1],
		"shards": 0 if entry.quality == "common" else RULES.epic_shards[level - 1]}

static func loadout(profile: Dictionary, hero: String) -> Dictionary:
	var out := {"owned": {}, "elements": {}, "loadouts": {hero: {}}}
	var clean := sanitize(profile)
	for slot in clean.loadouts.get(hero, {}):
		var id: String = clean.loadouts[hero][slot]
		out.owned[id] = clean.owned[id]
		out.loadouts[hero][slot] = id
		if clean.elements.has(id):
			out.elements[id] = clean.elements[id]
	return out

static func bonuses(profile: Dictionary, hero: String) -> Dictionary:
	return bonuses_from_sanitized(sanitize(profile), hero)

## Callers that already normalized a preview can reuse it for both stats and effects.
static func bonuses_from_sanitized(clean: Dictionary, hero: String) -> Dictionary:
	var mods := {}
	var effects := {}
	var sets := {}
	var slots: Dictionary = clean.loadouts.get(hero, {})
	for slot: String in slots:
		var id: String = slots[slot]
		var entry := item(id)
		var level := int(clean.owned[id])
		var item_mods := item_modifiers(entry, level)
		for key: String in item_mods:
			mods[key] = float(mods.get(key, 0.0)) + float(item_mods[key])
		for key: String in entry.effects:
			effects[key] = float(effects.get(key, 0.0)) + float(entry.effects[key]) * effect_multiplier(level)
		sets[entry.group] = int(sets.get(entry.group, 0)) + 1
		var element := element_of(clean, id)
		if element != "":
			_add_element_bonus(mods, effects, RULES.elements[element][entry.slot])
	for group: String in sets:
		if int(sets[group]) >= 2:
			for key: String in RULES.set_bonuses.get(group, {}):
				mods[key] = float(mods.get(key, 0.0)) + float(RULES.set_bonuses[group][key])
	var active := _loadout_resonance(clean, hero)
	if active != "":
		_add_element_bonus(mods, effects, RULES.elements[active].resonance)
	for key: String in RULES.effect_caps:
		if effects.has(key):
			effects[key] = minf(float(effects[key]), float(RULES.effect_caps[key]))
	return {"mods": mods, "effects": effects, "sets": sets, "resonance": active}

static func _add_element_bonus(mods: Dictionary, effects: Dictionary, bonus: Dictionary) -> void:
	for key: String in bonus.get("mods", {}):
		mods[key] = float(mods.get(key, 0.0)) + float(bonus.mods[key])
	for key: String in bonus.get("effects", {}):
		effects[key] = float(effects.get(key, 0.0)) + float(bonus.effects[key])

static func item_modifiers(entry: Dictionary, level: int) -> Dictionary:
	var bounded := clampi(level, 1, cap(entry))
	var growth := RULES.common_growth if entry.quality == "common" else RULES.epic_growth
	var result := {}
	for key: String in entry.mods:
		result[key] = float(entry.mods[key]) * (1.0 + growth * (bounded - 1))
	# Forging cadence is additive to the class base, never compounded per purchase.
	for key: String in entry.get("per_level_mods", {}):
		result[key] = float(result.get(key, 0.0)) + float(entry.per_level_mods[key]) * (bounded - 1)
	return result

static func effect_multiplier(level: int) -> float:
	# Preserve Lv.1/3/6/9 balance while giving intermediate forging levels a gain.
	var bounded := clampi(level, RULES.effect_levels[0], RULES.effect_levels[-1])
	for i in range(1, RULES.effect_levels.size()):
		if bounded <= RULES.effect_levels[i]:
			var fraction := float(bounded - RULES.effect_levels[i - 1]) / float(RULES.effect_levels[i] - RULES.effect_levels[i - 1])
			return lerpf(RULES.effect_steps[i - 1], RULES.effect_steps[i], fraction)
	return RULES.effect_steps[-1]

static func reward_clear(profile: Dictionary, chapter: int, boss: bool, hard: bool, rng: RandomNumberGenerator) -> Dictionary:
	var reward := {"coins": RULES.boss_coins if boss else RULES.level_coins, "gems": 0, "shards": 0, "item": "", "duplicate": false}
	if hard:
		reward.coins = roundi(float(reward.coins) * RULES.hard_coin_mult)
	if boss:
		reward.shards = RULES.boss_shards
		if not profile.first_boss.has(str(chapter)):
			profile.first_boss[str(chapter)] = true
			reward.gems = RULES.first_clear_gems
		var pool: Array[String] = []
		for entry in RULES.items:
			if entry.quality == "epic" and int(entry.chapter) <= chapter:
				pool.append(entry.id)
		# The fifth boss clear since the last epic is guaranteed. Exact item remains uniform.
		var success := rng.randf() < RULES.boss_drop_chance or int(profile.boss_misses) >= RULES.boss_pity - 1
		if success and not pool.is_empty():
			var id := pool[rng.randi_range(0, pool.size() - 1)]
			reward.item = id
			if profile.owned.has(id):
				reward.duplicate = true
				reward.shards += RULES.duplicate_shards
			else:
				profile.owned[id] = 1
			profile.boss_misses = 0
		else:
			profile.boss_misses = mini(int(profile.boss_misses) + 1, RULES.boss_pity - 1)
	for key in ["coins", "gems", "shards"]:
		var current := int(profile[key])
		profile[key] = mini(LIMIT, current + int(reward[key]))
		reward[key] = maxi(0, int(profile[key]) - current)
	profile.reward_serial += 1
	profile.last_reward = reward.duplicate(true)
	return reward

static func _tr_or(key: String, fallback: String) -> String:
	var translated := String(TranslationServer.translate(key))
	return translated if translated != key and not translated.is_empty() else fallback

static func reward_text(reward: Dictionary) -> String:
	var sep := "　" if TranslationServer.get_locale().begins_with("zh") else " · "
	var message := _tr_or("EQUIP_REWARD_COINS", "金幣 +%d") % int(reward.get("coins", 0))
	if int(reward.get("shards", 0)) > 0:
		message += sep + (_tr_or("EQUIP_REWARD_SHARDS", "星鐵 +%d") % int(reward.shards))
	if int(reward.get("gems", 0)) > 0:
		message += sep + (_tr_or("EQUIP_REWARD_GEMS", "寶石 +%d") % int(reward.gems))
	var entry := item(str(reward.get("item", "")))
	if not entry.is_empty():
		var caption := _tr_or("EQUIP_REWARD_NEW", "（新收藏）")
		if reward.get("duplicate", false):
			caption = _tr_or("EQUIP_REWARD_DUP_SHARDS", "（重複收藏 → 星鐵）") if int(reward.get("shards", 0)) > 0 else _tr_or("EQUIP_REWARD_DUP_FULL", "（重複收藏，星鐵已滿）")
		var gap := "" if TranslationServer.get_locale().begins_with("zh") else " "
		message += "\n%s%s%s" % [display_name(str(entry.id)), gap, caption]
	return message


static func effect_text(entry: Dictionary, level: int) -> String:
	var parts: Array[String] = []
	for key: String in entry.effects:
		var value := float(entry.effects[key]) * effect_multiplier(level)
		match key:
			"counter": parts.append(_tr_or("EQUIP_FX_COUNTER", "反擊 +%.1f%%") % (value * 100))
			"splash": parts.append(_tr_or("EQUIP_FX_SPLASH", "爆炸半徑 +%.1f") % value)
			"pierce": parts.append(_tr_or("EQUIP_FX_PIERCE", "貫穿 +%d") % roundi(value))
			"guard": parts.append(_tr_or("EQUIP_FX_GUARD", "護盾減傷 %.1f%%") % (minf(.6, value) * 100))
			"ambush": parts.append(_tr_or("EQUIP_FX_AMBUSH", "蓄勢 +%.1f%%") % (value * 100))
			"loyalty": parts.append(_tr_or("EQUIP_FX_LOYALTY", "忠誠 +%.1f%%") % (value * 100))
			"pack": parts.append(_tr_or("EQUIP_FX_PACK", "連攜 +%.1f%%") % (value * 100))
			"wave_heal": parts.append(_tr_or("EQUIP_FX_WAVE_HEAL", "清波治療 %.1f%%") % (minf(.08, value) * 100))
			"control": parts.append(_tr_or("EQUIP_FX_CONTROL", "震懾 %.2f 秒") % (RULES.control_time * value))
			"ult_heal": parts.append(_tr_or("EQUIP_FX_ULT_HEAL", "必殺治療 %.1f%%") % (minf(.15, value) * 100))
	var joiner := "／" if TranslationServer.get_locale().begins_with("zh") else " / "
	return joiner.join(parts)
