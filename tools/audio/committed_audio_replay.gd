extends "res://tests/integration/scarecrow_window_probe.gd"
## Passive first-chapter seed replay. Existing observer writes melee and damage traces.
## This observer adds bow tracking, arrow releases, actual Sfx voice starts and a
## digest over every physics tick in 1-4, including ticks without a melee warning.

var _bow_states: Dictionary = {}
var _bow_events: Array[Dictionary] = []
var _melee_events: Array[Dictionary] = []
var _cue_events: Array[Dictionary] = []
var _all_ticks: int = 0
var _positions := HashingContext.new()


func _ready() -> void:
	_positions.start(HashingContext.HASH_SHA256)
	get_tree().node_added.connect(_watch_actor)
	if Sfx.has_signal(&"attack_cue_played"):
		Sfx.connect(&"attack_cue_played", _cue_played)
	super()


func _attack_id(enemy: EnemyBase) -> String:
	if enemy is ArcherEnemy:
		return "%d.%d" % [enemy.rng_seed_override, (enemy as ArcherEnemy).aims_started]
	return _key(enemy as ScarecrowEnemy)


func _watch_actor(node: Node) -> void:
	if node is ScarecrowEnemy:
		var soldier := node as ScarecrowEnemy
		soldier.warning_committed.connect(_record_swing.bind(soldier, "commit"))
		soldier.swing_resolving.connect(_record_swing.bind(soldier, "swing"))
	if not node is EnemyProjectile or not _in_trial():
		return
	var arrow := node as EnemyProjectile
	var bow := arrow.shooter as ArcherEnemy
	if bow != null:
		var id := _attack_id(bow)
		_bow_events.append({"t": _tick(), "id": id, "phase": "release", "direction": _point(arrow.direction)})
		_bow_states.erase(id)


func _listener_state(player: GoldiePlayer) -> String:
	if player.is_downed():
		return "downed"
	if player.celebrating:
		return "celebrating"
	if get_tree().paused:
		return "paused"
	return "active"


func _record_swing(mark: AttackTelegraph, soldier: ScarecrowEnemy, stage: String) -> void:
	if not _in_trial():
		return
	var player := _player()
	if player != null:
		_melee_events.append({"t": _tick(), "id": _attack_id(soldier), "enemy": soldier.data.id, "phase": stage,
			"listener": _listener_state(player), "aimed_at_hero": soldier.target == player, "near_hero": mark.overlaps_body(player.global_position, player.tuning.body_radius * 2.0)})


func _cue_played(id: StringName, source: Node2D) -> void:
	if _in_trial() and (source is ScarecrowEnemy or source is ArcherEnemy):
		_cue_events.append({"t": _tick(), "cue": id, "id": _attack_id(source as EnemyBase), "enemy": (source as EnemyBase).data.id})


func _physics_process(delta: float) -> void:
	super(delta)
	if not _in_trial():
		return
	var player := _player()
	if player == null:
		return
	var actors: Array = []
	var aiming: Dictionary = {}
	for node in get_tree().get_nodes_in_group(&"enemy"):
		var enemy := node as EnemyBase
		if enemy == null or enemy.data == null:
			continue
		var row := [enemy.data.id, enemy.rng_seed_override, _point(enemy.global_position), _point(enemy.velocity), enemy.state, enemy.hp]
		var bow := enemy as ArcherEnemy
		if bow != null:
			row.append_array([bow.phase, bow.aims_started, bow.shots_fired])
		elif enemy is ScarecrowEnemy:
			var soldier := enemy as ScarecrowEnemy
			row.append_array([soldier.phase, soldier.attacks_started])
		var mark := enemy._telegraph
		if is_instance_valid(mark) and mark.is_visible_damage_warning():
			row.append([mark.shape, _point(mark.global_position), _point(mark.direction), mark.progress, mark.aim_locked])
			if bow != null and bow.phase == ArcherEnemy.Phase.AIM:
				var id := _attack_id(bow)
				var phase := "locked" if mark.aim_locked else "tracking"
				aiming[id] = phase
				if _bow_states.get(id, "") != phase:
					_bow_events.append({"t": _tick(), "id": id, "phase": phase, "direction": _point(mark.direction),
						"listener": _listener_state(player), "aimed_at_hero": bow.target == player, "near_hero": mark.overlaps_body(player.global_position, player.tuning.body_radius * 2.0)})
		actors.append(row)
	for id in _bow_states:
		if not aiming.has(id):
			_bow_events.append({"t": _tick(), "id": id, "phase": "lost"})
	_bow_states = aiming
	var arrows: Array = []
	for node in get_tree().get_nodes_in_group(EnemyProjectile.GROUP):
		var arrow := node as EnemyProjectile
		if arrow != null:
			arrows.append([_point(arrow.global_position), _point(arrow.direction), arrow.damage, arrow.state, arrow.hits])
	var frame := [_tick(), _point(player.global_position), _point(player.velocity), GameState.vigor, actors, arrows]
	_positions.update((JSON.stringify(frame, "", false, true) + "\n").to_utf8_buffer())
	_all_ticks += 1


func _write_report(finished: bool) -> bool:
	var result := super(finished)
	var output := FileAccess.open(report_path + ".cues.json", FileAccess.WRITE)
	if output == null:
		push_error("Cannot write combat sound replay: " + report_path)
		return false
	output.store_string(JSON.stringify({"room": "1-4", "ticks": _all_ticks, "physics_sha256": _positions.finish().hex_encode(),
		"bow": _bow_events, "melee": _melee_events, "played": _cue_events}, "\t") + "\n")
	return result
