extends KrakenBoss
## A landed tentacle can catch the mooring. Its own damage check runs first.
@export var mooring_radius: float
@export var caption_y: float
@export var snag_recovery_bonus: float
var _mooring := Layout.ARENA_RECT.get_center()
var _cue: BossCounterSign
var _watched: TentacleSlam
var _bait: GoldiePlayer

func _on_ready() -> void:
	super()
	_cue = BossCounterSign.attach(self, StoryArt.cell("fieldcraft/insignia", 2, 2))
	_cue.caption_y = caption_y

func _on_activated() -> void:
	super()
	_cue.mark(_mooring, mooring_radius, &"BOSS_REEF_LURE")

func _strike_tentacle(second: bool) -> void:
	super(second)
	if _slams.is_empty():
		return
	_watched = _slams.back()
	_bait = target as GoldiePlayer
	var aligned := is_instance_valid(_bait) and _watched.covers(_mooring, mooring_radius)
	_cue.mark(_mooring, mooring_radius, &"BOSS_REEF_LEAVE" if aligned else &"BOSS_REEF_LURE")
	if aligned:
		_watched.landed.connect(_on_landed, CONNECT_ONE_SHOT)

func _on_landed(slam: TentacleSlam) -> void:
	if not is_instance_valid(_bait) or _bait.is_downed() or defeated or phase != Phase.TENTACLE or slam != _watched:
		return
	if slam.covers(_bait.global_position, radius_of(_bait)):
		return
	_tentacles_left = 0
	_start_recover(tentacle_recover + snag_recovery_bonus)
	offer_riposte(_phase_left)
	_cue.mark(_mooring, mooring_radius, &"BOSS_REEF_OPEN", true)

func _start_recover(seconds: float) -> void:
	super(seconds)
	_watched = null
	_bait = null
	_cue.clear()

func _go_idle() -> void:
	super()
	_cue.mark(_mooring, mooring_radius, &"BOSS_REEF_LURE")

func _cancel_attack() -> void:
	super()
	_watched = null
	_bait = null
	_cue.clear()

func _on_defeat_started() -> void:
	_watched = null
	_bait = null
	_cue.clear()
	super()

func _begin_tell(next: Phase, base: float, anim: StringName) -> void:
	super(next, base, anim)
	_cue.clear()

func _draw_under() -> void:
	super()
	if defeated:
		return
	# A fixed timber post makes the target readable between casts, including when the ring is hidden.
	var foot := to_local(_mooring)
	draw_line(foot + Vector2(-5, 1), foot + Vector2(5, 1), Color("463634"), 3.5, true)
	draw_line(foot + Vector2(0, -9), foot, Color("493732"), 6.5, true)
	draw_line(foot + Vector2(-1, -8), foot - Vector2(1, 0), Color("af7c4e"), 3.0, true)
	draw_line(foot + Vector2(-3, -6), foot + Vector2(3, -5), Color("f5d79a"), 1.5, true)
	draw_line(foot + Vector2(-3, -4), foot + Vector2(3, -3), Color("ddbf87"), 1.5, true)
	draw_line(foot + Vector2(-4, -9), foot + Vector2(4, -9), Color("e3ae69"), 2.2, true)
