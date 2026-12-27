extends MordredBoss
## Only the ally's impact can chip the scabbard. The hero draws its guard from the other side.
@export var flank_reach: float
@export var flank_angle_degrees: float
@export var flank_shield_bonus: float
var _cue: BossCounterSign
var _feedback_left := 0.0

func _on_ready() -> void:
	super()
	_cue = BossCounterSign.attach(self, StoryArt.cell("fieldcraft/chapters_and_threats", 2, 1, 3, 3))

func _flanks(from: Vector2) -> bool:
	var hero := arena.get_player() as GoldiePlayer if arena != null and arena.has_method(&"get_player") else null
	if not is_instance_valid(hero) or hero.is_downed():
		return false
	var hero_offset := hero.global_position - global_position
	var impact := from - global_position
	return hero_offset.length() >= body_radius and hero_offset.length() <= flank_reach and impact.length() >= 1.0 and absf(hero_offset.angle_to(impact)) >= deg_to_rad(flank_angle_degrees)

func hit(amount: int, from_position: Vector2, knockback_speed: float, style: DamageNumber.Style = DamageNumber.Style.NORMAL) -> void:
	var flank := not duel and shield_up and state == State.ACTIVE and not is_invulnerable() and amount > 0 and style == DamageNumber.Style.ALLY and _flanks(from_position)
	if flank:
		amount += roundi(amount * flank_shield_bonus)
	super(amount, from_position, knockback_speed, style)
	if flank:
		_end_shield_call()
		if not shield_up and is_break_stunned():
			offer_riposte(_phase_left)
		_feedback_left = 0.65
		_cue.mark(global_position, body_radius + 3, &"BOSS_FLANK_CHIP" if shield_up else &"BOSS_FLANK_BREAK", true)

func _tick_boss(delta: float) -> bool:
	var busy := super(delta)
	if duel or defeated:
		return busy
	_feedback_left = maxf(0.0, _feedback_left - delta)
	if _feedback_left > 0.0:
		return busy
	if not shield_up or is_instance_valid(_shield_call):
		_cue.clear()
		return busy
	var nearest: Node2D
	var best := INF
	for node in get_tree().get_nodes_in_group(COMPANION_GROUP):
		var ally := node as Node2D
		if not _is_valid_victim(ally) or (ally.has_method(&"is_dazed") and ally.call(&"is_dazed")):
			continue
		var distance := ally.global_position.distance_squared_to(global_position)
		if distance < best and distance >= 1.0:
			nearest = ally
			best = distance
	if nearest != null:
		var direction := nearest.global_position.direction_to(global_position)
		var point := CombatMath.clamp_to_arena(global_position + direction * flank_reach * 0.65, 6.0)
		_cue.mark(point, 7.0, &"BOSS_FLANK_STAND")
	else:
		_cue.clear()
	return busy

func _on_defeat_started() -> void:
	_cue.clear()
	super()
