extends CharacterBehavior
var charge: float = 0.0
var chains: int = 0

func tick(delta: float, moving: bool) -> void:
	if moving:
		charge = minf(float(data.tuning.charge_time), charge + delta)

func spend_charge() -> bool:
	if charge < float(data.tuning.charge_time):
		return false
	charge = 0.0
	chains += 1
	return true

# Rebuild candidates after each hit. The previous target may now be gone.
# Keys are local IDs and values are positions. Keep first-in-order tie breaking.
func next_link(origin: Vector2, positions: Dictionary) -> int:
	var nearest := -1
	var distance := float(data.tuning.chain_radius)
	for id: int in positions:
		var d := origin.distance_to(positions[id])
		if d < distance:
			nearest = id
			distance = d
	return nearest

func on_contact(at: Vector2, primary_id: int) -> void:
	if not spend_charge():
		return
	var visited: Array[int] = [primary_id]
	var origin := at
	for step in int(data.tuning.chain_count):
		var positions := {}
		for node in host.get_tree().get_nodes_in_group(&"enemy"):
			if host._is_valid_target(node) and not visited.has(node.get_instance_id()):
				positions[node.get_instance_id()] = node.global_position
		var target_id := next_link(origin, positions)
		if target_id == -1:
			break
		visited.append(target_id)
		origin = positions[target_id]
		host.ability_hit(instance_from_id(target_id) as Node2D, host.ability_base_damage(float(data.tuning.chain_multiplier)), 20.0)
		paint(origin, 20.0)

func on_ultimate() -> void:
	charge = float(data.tuning.charge_time)
	paint(host.global_position, 48.0)

func status() -> Dictionary:
	var fraction := clampf(charge / float(data.tuning.charge_time), 0.0, 1.0)
	return {"key": "UI_CHAR_STORM_READY" if fraction >= 1.0 else "UI_CHAR_STORM_CHARGE", "fraction": fraction}
