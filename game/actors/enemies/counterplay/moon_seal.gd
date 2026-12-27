extends MorganaBoss
## The abandoned seal can be occupied at the instant the real teleport lands.
@export var seal_radius: float
@export var seal_recovery_bonus: float
var _cue: BossCounterSign
var _seal_at: Vector2
var _reader: GoldiePlayer

func _on_ready() -> void:
	super()
	_cue = BossCounterSign.attach(self, BestiaryArt.subject("relics", &"moonstar"))

func _start_teleport() -> void:
	super()
	_reader = target as GoldiePlayer
	_seal_at = global_position
	# A short hop can overlap its own seal near a wall. Never invite the hero into the blast.
	if not is_instance_valid(_reader) or _reader.is_downed() or _seal_at.distance_to(_teleport_to) <= seal_radius + teleport_radius + 2.0:
		_reader = null
		_cue.clear()
		return
	_cue.mark(_seal_at, seal_radius, &"BOSS_SEAL_STEP")

func _arrive() -> void:
	var sealed := is_instance_valid(_reader) and not _reader.is_downed() and _reader.global_position.distance_to(_seal_at) <= seal_radius
	if sealed:
		sealed = _reader.global_position.distance_to(_teleport_to) > teleport_radius + 2.0
	super()
	_reader = null
	if sealed:
		_phase_left += rest(seal_recovery_bonus)
		offer_riposte(_phase_left)
		_cue.mark(global_position, body_radius + 4, &"BOSS_SEAL_OPEN", true)
	else:
		_cue.clear()

func _go_idle() -> void:
	super()
	_cue.clear()

func _cancel_attack() -> void:
	_reader = null
	_cue.clear()
	super()

func _on_defeat_started() -> void:
	_cue.clear()
	super()
