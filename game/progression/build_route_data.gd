class_name BuildRouteData
extends Resource
## A run-only starting direction. Tuning is stored in data/routes/*.tres.
@export var id: StringName
@export var hero: StringName
@export var title: String
@export var description: String
@export var starter: StringName
@export var preferred: Array[StringName] = []
@export var techniques: Array[StringName] = []
@export var modifiers: Dictionary = {}


## Use the actual recipe for both the route preview and the automatic grant.
func signature_source() -> TrickData:
	for key in preferred:
		var skill := TrickDeck.load_trick(key)
		if skill != null and skill.evolves_into != &"" and preferred.has(skill.evolution_partner):
			return skill
	return null


func signature_evolution() -> StringName:
	var source := signature_source()
	return source.evolves_into if source != null else &""
