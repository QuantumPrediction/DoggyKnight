class_name CharacterData
extends Resource
## Identity is independent of the three weapon archetypes.
@export var id: StringName
@export var archetype: StringName = &"knight"
@export var name_key: String
@export var description_key: String
@export var tactic_key: String
@export var ultimate_key: String
@export var access: StringName = &"starter"
@export var coins: int = 0
@export var shards: int = 0
@export var behavior: StringName = &""
@export var tuning: Dictionary = {}
@export var accent: Color = Color("e7c273")
@export var motion_soles: Array[float] = []
@export var lore_key: String = ""
