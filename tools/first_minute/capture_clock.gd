extends RefCounted
## Match the playthrough bot's seed-7 spawn order. A default EnemyBase seed uses
## an instance ID, which can change between two equally seeded render processes.
var _enemies := 0
var _heroes := 0


func start(tree: SceneTree) -> void:
	seed(7)
	tree.node_added.connect(_seed_actor)


func _seed_actor(node: Node) -> void:
	if node is EnemyBase:
		_enemies += 1
		node.rng_seed_override = 10007 + _enemies * 97
	elif node is GoldiePlayer:
		_heroes += 1
		node.rng.seed = 107 + _heroes


func finish(tree: SceneTree, flow: Node) -> void:
	tree.node_added.disconnect(_seed_actor)
	flow.queue_free()
	Sfx.stop_all()
	Music.stop(0.0)
	# The dummy mixer still runs in wall time during accelerated fixed-step tests.
	for i in 6:
		await tree.process_frame
		OS.delay_msec(25)
