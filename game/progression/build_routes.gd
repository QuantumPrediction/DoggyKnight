class_name BuildRoutes
extends RefCounted

const IDS: Array[StringName] = [&"bulwark", &"vanguard", &"spellweaver", &"mistwalker", &"marksman", &"outrider"]

static func get_route(id: StringName) -> BuildRouteData:
	if not IDS.has(id):
		return null
	return load("res://data/routes/%s.tres" % id) as BuildRouteData

static func valid_id(value: Variant, hero: StringName = &"") -> StringName:
	if not value is String and not value is StringName:
		return &""
	var route := get_route(StringName(value))
	return route.id if route != null and (hero == &"" or route.hero == hero) else &""

static func is_route_event(id: StringName) -> bool:
	return id in [&"route_knight", &"route_mage", &"route_archer"]

static func event_for(hero: StringName) -> LevelEvent:
	hero = HeroClasses.valid_id(hero)
	var event := LevelEvent.new()
	event.id = StringName("route_%s" % HeroClasses.valid_id(hero))
	event.title = "UI_ROUTE_TITLE"
	for id in IDS:
		var route := get_route(id)
		if route.hero != hero:
			continue
		var option := EventOption.new()
		option.title = route.title
		option.desc = route.description
		var starter := TrickDeck.load_trick(route.starter)
		if starter != null and starter.icon != null:
			option.icon = starter.display_icon().resource_path
		option.tone = "route"
		option.effects = {"route": String(route.id)}
		event.options.append(option)
	return event

static func encounter_for(level_id: StringName) -> LevelEvent:
	return (load("res://data/routes/first_chapter_events.tres") as LevelEventTable).event_for_level(level_id)

static func event_title(id: StringName) -> String:
	if is_route_event(id):
		return "UI_ROUTE_TITLE"
	var table := load("res://data/routes/first_chapter_events.tres") as LevelEventTable
	var event := table.get_event(id)
	if event == null:
		event = LevelEventTable.load_default().get_event(id)
	return event.title if event != null else "UI_EVENT_TITLE"

## One ordinary reward per draw. Keep the seeded draws and every earned evolution;
## steer only the first ordinary slot until the chosen style has its signature pair.
static func guide_offer(offer: Array[TrickData], deck: TrickDeck, owned: Array, id: StringName,
		from_level: bool = false) -> Array[TrickData]:
	var route := get_route(id)
	if route == null or offer.is_empty():
		return offer
	for trick in offer:
		if trick.is_evolution:
			return offer
	var target := _next_step(route, deck, owned, from_level)
	if target == null or target == offer[0]:
		return offer
	var result: Array[TrickData] = offer.duplicate()
	var slot := result.find(target)
	if slot < 0:
		slot = result.size() - 1
	result[slot] = result[0]
	result[0] = target
	return result


## The player's real inventory is the cursor. Chests, extra levels, reloads and
## retries advance the same recipe without another unlock or checkpoint field.
static func _next_step(route: BuildRouteData, deck: TrickDeck, owned: Array, from_level: bool) -> TrickData:
	var available := deck.available(owned)
	if not owned.has(route.starter) and available.has(route.starter):
		return deck.get_trick(route.starter)
	# New chapters get a visible attack on the first level-up. 1-1 has its own lesson.
	if from_level and not route.techniques.is_empty() and not owned.any(AttackTechniques.IDS.has):
		if available.has(route.techniques[0]):
			return deck.get_trick(route.techniques[0])
	var source := route.signature_source()
	if source != null and deck.has_trick(source.id) and deck.has_trick(source.evolution_partner) \
			and deck.has_trick(source.evolves_into):
		if available.has(source.id):
			return deck.get_trick(source.id)
		if available.has(source.evolution_partner) and not owned.has(source.evolution_partner):
			return deck.get_trick(source.evolution_partner)
	# One rank of each combo partner, then one extra rank of the signature
	# technique. Leave the rest of the weighted draw intact.
	for technique in route.techniques:
		if not owned.has(technique) and available.has(technique):
			return deck.get_trick(technique)
	if not route.techniques.is_empty():
		var focus := route.techniques[0]
		if TrickDeck.count_in(owned, focus) == 1 and available.has(focus):
			return deck.get_trick(focus)
	# Chain and disc both exclude the primary target. Once their identity
	# is established, secure a single-target follow-up against lone bosses.
	if route.techniques.has(&"arc_rune") and route.techniques.has(&"gale_disc") \
			and not owned.has(&"starfall") and available.has(&"starfall"):
		return deck.get_trick(&"starfall")
	return null
