extends "res://tools/ultimate_scene_probe.gd"
var loot_rows: Array = []
var spawn_events: Array = []


func _seed_node(node: Node) -> void:
	super(node)
	if tick < CAST:
		return
	var script := node.get_script() as Script
	if node is ExpOrb or node is DamageNumber or node is CPUParticles2D or node is ScreenTint or node is RingFx or node is HeroProjectile:
		spawn_events.append([tick - CAST, node.get_class(), script.resource_path if script else "", node.scene_file_path,
				node.style if node is DamageNumber else null, node.value if node is DamageNumber else null])


func _trace_tick() -> void:
	super()
	var orbs := []
	for orb in get_tree().get_nodes_in_group(&"exp_orb"):
		orbs.append([orb.value, _xy(orb.global_position), _xy(orb._pop_to), snappedf(orb._age, .00001), orb.collected])
	loot_rows.append([tick - CAST, orbs])
	if tick == END:
		_write("loot.json", {"orbs":loot_rows, "spawned":spawn_events})
