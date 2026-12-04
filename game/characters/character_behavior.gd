class_name CharacterBehavior
extends RefCounted
var host: GoldiePlayer
var data: CharacterData

static func create(player: GoldiePlayer, id: StringName) -> CharacterBehavior:
	var spec := Characters.get_data(id)
	var behavior := CharacterBehavior.new()
	if spec.behavior != &"":
		behavior = load("res://game/characters/%s.gd" % spec.behavior).new() as CharacterBehavior
	behavior.host = player
	behavior.data = spec
	return behavior

func tick(_delta: float, _moving: bool) -> void:
	pass

func incoming(amount: int, _origin: Vector2) -> int:
	return amount

func attack_multiplier() -> float:
	return 1.0

func on_contact(_at: Vector2, _primary_id: int) -> void:
	pass

func on_ultimate() -> void:
	pass

func reach(base: float) -> float:
	return base

func try_attack() -> bool:
	return false

func status() -> Dictionary:
	return {}

func paint(at: Vector2, size: float = 24.0) -> void:
	CharacterFlash.place(host, data.id, at, size)
