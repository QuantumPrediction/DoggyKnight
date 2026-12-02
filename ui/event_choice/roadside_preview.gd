extends RefCounted
## Only the active encounter has authority to predict an offered card.
## Other EventBus callers may provide display fields without mechanical details.


static func source_option(event: LevelEvent, index: int, offered: Dictionary) -> EventOption:
	if event == null:
		return null
	var option := event.get_option(index)
	return option if option != null and option.to_offer() == offered else null


static func route_starter(option: EventOption, deck: TrickDeck) -> String:
	if option == null or deck == null or not option.effects.has("route"):
		return ""
	var route := BuildRoutes.get_route(StringName(option.effects.route))
	if route == null:
		return ""
	var starter := TrickDeck.load_trick(route.starter)
	if starter == null:
		return ""
	var name := String(TranslationServer.translate(starter.display_name))
	var owned := GameState.active_tricks
	var current := owned.count(route.starter)
	if deck.is_maxed(route.starter, owned):
		return "%s · %s" % [name, TranslationServer.translate("TRAINING_MAX")]
	if starter.evolves_into != &"" and owned.has(starter.evolves_into):
		return "%s · %s" % [TranslationServer.translate("UI_TRICK_EVOLVE").trim_suffix("！"), TranslationServer.translate(EvolutionInfo.name_key(starter.evolves_into))]
	var granted := int(deck.available(owned).has(starter.id))
	return "%s　%d→%d" % [name, current, current + granted]


static func vigor_after(option: EventOption) -> String:
	if option == null or GameState.player_stats == null:
		return ""
	var effects := option.effects
	var modifiers: Dictionary = effects.get("stats", {})
	var has_cap := modifiers.has("max_vigor")
	if not has_cap and not effects.has("vigor_keep_ratio") and not effects.has("heal_ratio"):
		return ""
	var maximum := GameState.player_stats.max_vigor
	# Reuse the game's additive integer rounding and cap floor on a scratch copy.
	if has_cap:
		var preview := GameState.player_stats.duplicate() as StatBlock
		TrickDeck.apply_modifiers(preview, GameState.base_stats(), {"max_vigor": modifiers["max_vigor"]})
		maximum = preview.max_vigor
	var vigor := mini(maximum, GameState.vigor)
	if effects.has("vigor_keep_ratio"):
		vigor = maxi(1, roundi(vigor * clampf(float(effects.vigor_keep_ratio), 0.0, 1.0)))
	if effects.has("heal_ratio"):
		if vigor == maximum and not has_cap and not effects.has("vigor_keep_ratio"):
			return TranslationServer.translate("UI_FIELD_VIGOR_FULL") % [maximum, maximum]
		vigor = mini(maximum, vigor + ceili(maximum * maxf(0.0, float(effects.heal_ratio))))
	return TranslationServer.translate("UI_FIELD_VIGOR_AFTER") % [vigor, maximum]
