extends RefCounted
## Read the same ability methods and evolution deck as the next real choice.
const TUNING: AbilityTuning = preload("res://data/player/ability_tuning.tres")


static func description(trick: TrickData, current: int, target: int) -> String:
	var note: String
	var ability: TrickAbility
	match trick.id:
		&"spin":
			var spin := SpinAbility.new(null, TUNING)
			note = TranslationServer.translate("UI_FIELD_SPIN_SWEEP") % _span(spin.radius, current, target, spin)
			ability = spin
		&"bark":
			var bark := BarkAbility.new(null, TUNING)
			note = TranslationServer.translate("UI_FIELD_BARK_STUN") % _span(bark.stun_time, current, target, bark)
			ability = bark
		&"roll":
			var roll := RollAbility.new(null, TUNING)
			note = TranslationServer.translate("UI_FIELD_ROLL_SAFE") % _span(roll.roll_time, current, target, roll)
			ability = roll
		_:
			return AttackTechniques.card_description(trick, GameState.active_tricks)
	return note + "\n" + TranslationServer.translate("UI_FIELD_RECHARGE") % _span(Callable(ability, &"cooldown"), current, target, ability)


static func _span(measure: Callable, current: int, target: int, ability: TrickAbility) -> String:
	ability.stacks = target
	var next := _number(float(measure.call()))
	if current == 0:
		return next
	ability.stacks = current
	return "%s→%s" % [_number(float(measure.call())), next]


static func _number(value: float) -> String:
	var number := String.num(value, 2)
	return number.rstrip("0").rstrip(".") if "." in number else number


static func recipe(trick: TrickData, target: int, deck: TrickDeck) -> String:
	if trick.is_evolution:
		return TranslationServer.translate("UI_FIELD_RECIPE_FUSE")
	if trick.evolves_into == &"" or trick.evolution_partner == &"":
		return ""
	var partner := TrickDeck.load_trick(trick.evolution_partner)
	if partner == null or (deck != null and not deck.has_trick(partner.id)):
		return ""
	if partner.id == &"pounce" and GameState.hero_class != &"knight":
		return ""
	var partner_count := GameState.active_tricks.count(partner.id)
	var ready := (trick.max_level > 0 and target >= trick.max_level and partner_count >= 1) or (partner.max_level > 0 and partner_count >= partner.max_level)
	if ready:
		return TranslationServer.translate("UI_FIELD_RECIPE_READY") % TranslationServer.translate(EvolutionInfo.name_key(trick.evolves_into))
	return TranslationServer.translate("UI_FIELD_RECIPE_HINT") % TranslationServer.translate(partner.display_name)
