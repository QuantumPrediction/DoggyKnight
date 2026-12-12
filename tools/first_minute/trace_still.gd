extends "res://tools/first_minute/trace.gd"

func _steer() -> void:
	flow.get_arena().get_player().set_move_override(Vector2.ZERO)
