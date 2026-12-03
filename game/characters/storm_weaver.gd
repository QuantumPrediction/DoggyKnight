extends CharacterBehavior
var charge: float = 0.0
var chains: int = 0

func tick(delta: float, moving: bool) -> void:
	if moving:
		charge = minf(float(data.tuning.charge_time), charge + delta)

func on_contact(at: Vector2, primary_id: int) -> void:
	if charge < float(data.tuning.charge_time):
		return
	charge = 0.0
	chains += 1
	var visited: Array[int] = [primary_id]
	var origin := at
	for step in int(data.tuning.chain_count):
		var nearest: Node2D
		var distance := float(data.tuning.chain_radius)
		for node in host.get_tree().get_nodes_in_group(&"enemy"):
			if host._is_valid_target(node) and not visited.has(node.get_instance_id()):
				var d := origin.distance_to(node.global_position)
				if d < distance:
					nearest = node
					distance = d
		if nearest == null:
			break
		visited.append(nearest.get_instance_id())
		origin = nearest.global_position
		host.ability_hit(nearest, host.ability_base_damage(float(data.tuning.chain_multiplier)), 20.0)
		paint(origin, 20.0)

func on_ultimate() -> void:
	charge = float(data.tuning.charge_time)
	paint(host.global_position, 48.0)

func status() -> Dictionary:
	var fraction := clampf(charge / float(data.tuning.charge_time), 0.0, 1.0)
	return {"key": "UI_CHAR_STORM_READY" if fraction >= 1.0 else "UI_CHAR_STORM_CHARGE", "fraction": fraction}
