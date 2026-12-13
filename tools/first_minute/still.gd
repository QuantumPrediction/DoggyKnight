extends "res://tests/integration/opening_pace_probe.gd"

func _steer() -> void:
	flow.get_arena().get_player().set_move_override(Vector2.ZERO)
