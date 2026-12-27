extends DragonBoss
## Once per breath, a clean sidestep can turn the locked cone onto the other dragon.
var _cue: BossCounterSign
var _bait: GoldiePlayer
var _crossed := false

func _on_ready() -> void:
	super()
	_cue = BossCounterSign.attach(self, StoryArt.cell("fieldcraft/chapters_and_threats", 1, 1, 3, 3))

func _start_breath_tell() -> void:
	super()
	_crossed = false
	_bait = target as GoldiePlayer
	if is_instance_valid(_bait) and not breath_reaches(_bait):
		_bait = null
	_show_partner()

func _show_partner() -> void:
	if not is_instance_valid(_bait) or _bait.is_downed() or not partner_active():
		_cue.clear()
		return
	var copy := &"BOSS_TWIN_LEAVE" if breath_reaches(partner) else &"BOSS_TWIN_LURE"
	_cue.mark(partner.global_position, partner.body_radius + 3, copy)

func _ai(delta: float) -> void:
	super(delta)
	if phase == Phase.BREATH_TELL:
		_show_partner()

func _breathe_hits() -> void:
	super()
	if _crossed or not is_instance_valid(_bait) or _bait.is_downed() or _breath_hit.has(_bait):
		return
	if not partner_active() or not partner.is_targetable() or not breath_reaches(partner):
		return
	_crossed = true
	var at := partner.global_position
	partner.take_damage(scaled_damage(breath_damage))
	partner.offer_riposte(_phase_left + _rest_time(breath_recover))
	_cue.mark(at, body_radius + 3, &"BOSS_TWIN_STEAM", true)
	CombatFx.particles(self, &"dust", at, true)

func _start_recover(seconds: float) -> void:
	super(seconds)
	if not _crossed:
		_cue.clear()

func _go_idle() -> void:
	super()
	_cue.clear()

func _cancel_attack() -> void:
	super()
	_bait = null
	_cue.clear()

func _on_defeat_started() -> void:
	_cue.clear()
	super()
