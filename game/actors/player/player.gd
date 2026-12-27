class_name GoldiePlayer
extends CharacterBody2D
## 金毛騎士:A1 移動、A2 停下自動攻擊、A3 活力與受擊、A9 忠誠度與必殺技、A10 能力把戲。
##
## 合約(DEV_PLAN 4.4、4.9):
## - 根節點 CharacterBody2D,在群組 "player";take_damage(amount)、heal(amount)。
## - 數值每次都從 GameState.player_stats 讀(把戲會在關卡中改變它)。
## - 傷害 = attack_damage × (1 + GameState.next_level_bonus);受到的傷害 × damage_taken_mult。
## - 活力存在 GameState.vigor,每次改變發 vigor_changed;進場時也發一次。
## - 活力歸零:趴下睡覺(sleep 動畫 + 暈眩星星),只發一次 player_downed,之後不能操作。
## - 忠誠度:打中敵人累積,發 loyalty_changed;滿了且收到 ultimate_requested → 必殺技,發 ultimate_used。
## - 能力類把戲:進場時依 GameState.active_tricks 重建;關卡中聽 trick_chosen 多疊一層。
##
## M3 打磨(DEV_PLAN 第 15 節,數值在 data/player/feel_tuning.tres):
## - AP1 揮劍時鏡頭輕推向攻擊方向;受擊、必殺技時鏡頭震動(震動量累積)。
## - AP2 傷害數字(握手雙倍用大字 + crit 音效)、hit_burst 粒子。
## - AP3 跑步時 footstep_dust、身體前傾與上下彈;揮劍有拖尾,上下交替揮。
## - AP6 必殺技:畫面變暗、金毛舉劍、光柱、所有敵人停頓 → 斬下(ultimate_burst、大震動、heavy 震動)。
## - AP9 受擊 medium、必殺技 heavy 震動(Haptics)。
## - AP10 收到 level_completed 後停止攻擊,停下時歡呼(有 victory 動畫就用)。
## - 慢動作(打倒頭目時):動作跟著 CombatFx.time_scale 變慢。
##
## v2.4 玩法深度(DEV_PLAN 4.12、第 17 節,數值在 data/player/ability_tuning.tres、goldie_tuning.tres):
## - AV1 新能力:撲擊(停下時撲向 60 像素內的敵人再揮劍)、打滾(開始移動時翻滾無敵)、
##   裝死(每關一次活力歸零改為剩 1)、暴衝(打倒敵人後加速);進化:旋風尾、獅王吼、擊掌連打、流星撲擊。
##   進化聽 trick_evolved(或 trick_chosen 是進化 id);進場時依 GameState.active_tricks 重建。
##   能力的速度、減傷、無敵乘在金毛身上,不改 GameState.player_stats。
##   嗅嗅(sniff)的暴擊率由這裡套用(StatBlock 沒有暴擊欄位):每層 +8%,暴擊 ×1.5。
## - AV4 復活:revive() 伸懶腰醒來(星星、愛心、光圈)、短暫無敵、震開並暈眩附近敵人。

const PLAYER_GROUP: StringName = &"player"
const ENEMY_GROUP: StringName = &"enemy"
const DEFAULT_TUNING: PlayerTuning = preload("res://data/player/goldie_tuning.tres")
const DEFAULT_ABILITY_TUNING: AbilityTuning = preload("res://data/player/ability_tuning.tres")
const SPIN_VISUAL_TIME := 0.3
const HOP_TIME := 0.18
const CHEER_HOP_TIME := 0.38
const POWER_TINT := Color(1.0, 0.85, 0.4)
const TRAIL_TINT := Color(1.0, 0.97, 0.85, 0.9)
const ULT_Z := 9                          ## 必殺技時金毛升到暗幕(8)之上
const DASH_COOLDOWN := 2.2
const DASH_DURATION := 0.22
const DASH_INVULN := 0.26
const DASH_SPEED_MULT := 2.25
const DASH_ROLL_CD_REDUCTION := 0.35
const PERFECT_DODGE_LOYALTY := 12.0
const PERFECT_DODGE_COUNTER_BONUS := 0.50

@export var tuning: PlayerTuning = DEFAULT_TUNING
@export var ability_tuning: AbilityTuning = DEFAULT_ABILITY_TUNING

var loadout: HeroClassData
var character_behavior: CharacterBehavior
var _focus_elapsed: float = 0.0

var equipment_combat := EquipmentCombat.new()
var guard_chances := 0
var guard_followups := 0
var _companion_counter_pending: bool = false
var _combat_readiness_key: String = ""
var _tactics_key: String = ""
var _published_warnings := Vector2i.ZERO

var abilities: AbilitySet
var loyalty: float = 0.0
var facing: Vector2 = Vector2.RIGHT
var invuln_left: float = 0.0             ## 剩餘無敵秒數(測試可直接設為 0)
var swing_count: int = 0                 ## 揮劍次數(含揮空)
var last_swing_damage: int = 0
var last_swing_hits: int = 0
var ultimate_count: int = 0
var celebrating: bool = false            ## 過關後歡呼中(不再攻擊)
var feel: FeelTuning

var sprite: AnimatedSprite2D
var joystick: TouchJoystick

var _downed: bool = false
var _override_active: bool = false
var _override_vector: Vector2 = Vector2.ZERO
var _keyboard_wait_for_release: bool = false
var _attack_cooldown: float = 0.0
var _windup_left: float = -1.0
var _attack_target: Node2D
var _hitstop_left: float = 0.0
var _blink_left: float = 0.0
var _hurt_anim_left: float = 0.0
var _attack_anim_left: float = 0.0
var _footstep_timer: float = 0.0
var _spin_left: float = 0.0
var _hop_left: float = 0.0
var _dizzy: Node2D
var _frame_size: Vector2 = Vector2(24, 24)
var _arena_margin: Vector2 = Vector2(6, 6)
var _swing_down: bool = true
var _ult_left: float = -1.0
var _ult_overlay: ScreenTint
var _thumb_anchor := Vector2.ZERO
var _thumb_turn_left := 0.0
var _thumb_extra_used := 0.0
var _cheer_left: float = 0.0
var _cheer_count: int = 0
## Painted footfalls use ground distance. Combat continues to use the original SpriteFrames clock.
var stride_direction := Vector2.ZERO
var stride_cycle := 0.0
var stride_moving := false
var stride_settle_left := 0.0
var _stride_length := 1.0
var _run_time := 0.0  ## The existing spin uses this clock independently of the painted feet.
var _last_pickup_haptic: float = -10.0
var _spin_total: float = SPIN_VISUAL_TIME
var _was_moving: bool = false
var _pounce_left: float = -1.0
var _pounce_total: float = 0.0
var _pounce_from: Vector2 = Vector2.ZERO
var _pounce_to: Vector2 = Vector2.ZERO
var _pounce_target: Node2D
var _pounce_ability: PounceAbility
var _flop_left: float = -1.0
var _wake_left: float = -1.0
var _tornado_fx: TornadoFx
var rng := RandomNumberGenerator.new()   ## 暴擊用(測試可以設定種子)
var crit_count: int = 0                  ## 嗅嗅暴擊次數(測試與除錯用)
var play_dead_count: int = 0             ## 裝死救回的次數
var revive_count: int = 0
var wardrobe_path: String = WardrobeService.STATE_PATH
var _equipped_skin_id: String = "default"
var _skin_fx_time: float = 0.0
var companion_ult_bursts: int = 0
var dash_count: int = 0
var perfect_dodge_count: int = 0
var _dash_left: float = 0.0
var _dash_invuln_left: float = 0.0
var _dash_cooldown: float = 0.0
var _dash_dir: Vector2 = Vector2.RIGHT
var _perfect_dodge_triggered: bool = false
var _perfect_dodge_flash: float = 0.0
var _dodge_counter_left := 0.0
var _dash_bubble: SpeechBubble
var lance_pierce_hits: int = 0
var ballad_ult_heals: int = 0
var synergy_triggers: Dictionary = {}
var _elem_proc_cd: float = 0.0
var _volt_magnet_orbs: int = 0
var _sanctuary_star_hits: int = 0


func _rt_spec() -> Dictionary:
	var rt := RoundTableHeroes.active_hero()
	return RoundTableHeroes.spec(rt) if rt != &"" else {}


func _enter_tree() -> void:
	ControlsConfig.connect_dash(_on_dash_requested)


func _exit_tree() -> void:
	_end_ultimate_guide()
	ControlsConfig.disconnect_dash(_on_dash_requested)


func _ready() -> void:
	loadout = HeroClasses.get_data(GameState.hero_class)
	character_behavior = CharacterBehavior.create(self, GameState.current_character())
	sprite = $Sprite as AnimatedSprite2D
	_equipped_skin_id = WardrobeLedger.worn(GameState.current_character(), wardrobe_path)
	var frames := sprite.sprite_frames
	_stride_length = loadout.stats.move_speed * frames.get_frame_count(&"run") / frames.get_animation_speed(&"run")
	joystick = get_node_or_null(^"JoystickLayer/Joystick") as TouchJoystick
	if feel == null:
		feel = CombatFx.feel()
	add_to_group(PLAYER_GROUP)
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = Layers.PLAYER
	collision_mask = Layers.ARENA
	_frame_size = _sprite_size()
	_arena_margin = CombatMath.sprite_margin(_frame_size, tuning.body_radius)
	if joystick != null:
		joystick.configure(tuning)
	abilities = AbilitySet.new(self, ability_tuning)
	abilities.rebuild(GameState.active_tricks)
	equipment_combat.setup(GameState.run_equipment, GameState.equipment_identity())
	EventBus.companion_blocked.connect(_on_equipment_block)
	EventBus.companion_counter_granted.connect(_on_companion_counter)
	EventBus.player_combat_status_requested.connect(_refresh_combat_readiness)
	EventBus.guard_success_context_requested.connect(_observe_guard_success_context)
	EventBus.wave_cleared.connect(_on_equipment_wave)
	EventBus.trick_chosen.connect(_on_trick_chosen)
	EventBus.trick_evolved.connect(_on_trick_evolved)
	EventBus.enemy_died.connect(_on_enemy_died)
	EventBus.ultimate_requested.connect(_on_ultimate_requested)
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.leveled_up.connect(_on_leveled_up)
	EventBus.exp_collected.connect(_on_exp_collected)
	_play(&"idle")
	if GameState.vigor > GameState.player_stats.max_vigor:
		GameState.vigor = GameState.player_stats.max_vigor
	_emit_vigor()
	_emit_loyalty()
	_sync_tornado_fx()
	_publish_combat_readiness()


func _physics_process(delta: float) -> void:
	_publish_combat_readiness()
	if _downed:
		velocity = Vector2.ZERO
		return
	if EventBus.player_tactics_changed.has_connections():
		_sync_late_warnings.call_deferred()
	var ts := CombatFx.time_scale
	delta *= ts
	_dodge_counter_left = maxf(0.0, _dodge_counter_left - delta)
	_elem_proc_cd = maxf(0.0, _elem_proc_cd - delta)
	_tick_feedback(delta)
	if _ult_left >= 0.0:
		_tick_ultimate(delta)
		return
	if _flop_left >= 0.0 or _wake_left >= 0.0:
		_tick_flop_and_wake(delta)
		return
	if _hitstop_left > 0.0:
		_hitstop_left -= delta
		if _hitstop_left <= 0.0:
			sprite.speed_scale = ts
		return
	sprite.speed_scale = ts
	_dash_cooldown = maxf(0.0, _dash_cooldown - delta)
	_dash_invuln_left = maxf(0.0, _dash_invuln_left - delta)
	_perfect_dodge_flash = maxf(0.0, _perfect_dodge_flash - delta)
	var stats := GameState.player_stats
	if _dash_left > 0.0:
		_dash_left = maxf(0.0, _dash_left - delta)
		var speed_bonus := 1.0 + float(KingdomTrials.active_modifiers().get("speed_mult", 0.0)) if KingdomTrials.is_trial_active() else 1.0
		var dash_speed := stats.move_speed * abilities.speed_mult() * float(_rt_spec().get("move_speed_mult", 1.0)) * speed_bonus * DASH_SPEED_MULT
		velocity = _dash_dir * dash_speed
		var real_dash_v := velocity
		var dash_start := CombatMath.clamp_to_bounds(global_position, _arena_margin)
		velocity *= ts
		move_and_slide()
		velocity = real_dash_v
		global_position = CombatMath.clamp_to_bounds(global_position, _arena_margin)
		facing = _dash_dir
		equipment_combat.tick(delta, true)
		character_behavior.tick(delta, global_position.distance_to(dash_start) > 0.001)
		abilities.update(delta)
		_update_visuals(delta, global_position - dash_start)
		_publish_tactics()
		_skin_fx_time += delta
		queue_redraw()
		return
	var input := get_move_input()
	var moving := input != Vector2.ZERO
	var direction := input if input.is_normalized() else input.normalized()
	equipment_combat.tick(delta, moving)
	_publish_combat_readiness()
	if _pounce_left >= 0.0:
		if moving:
			_cancel_pounce()
		else:
			_tick_pounce(delta)
			abilities.update(delta)
			if absf(facing.x) > 0.05:
				sprite.flip_h = facing.x < 0.0
			return
	if moving and not _was_moving and abilities.roll.try_roll():
		_begin_roll(direction)
	_was_moving = moving
	var speed := stats.move_speed * abilities.speed_mult() * float(_rt_spec().get("move_speed_mult", 1.0))
	var target_velocity := input * speed
	var ramp_time := tuning.accel_time if moving else tuning.decel_time
	var rate := speed / maxf(ramp_time, 0.001)
	velocity = velocity.move_toward(target_velocity, rate * delta)
	var real_velocity := velocity
	# Spawning outside the arena can snap the body inwards on its first tick.
	# Only the part of the step inside the playable bounds belongs to a footfall.
	var step_start := CombatMath.clamp_to_bounds(global_position, _arena_margin)
	velocity *= ts
	move_and_slide()
	velocity = real_velocity
	global_position = CombatMath.clamp_to_bounds(global_position, _arena_margin)
	if moving:
		facing = direction
	character_behavior.tick(delta, moving and global_position.distance_to(step_start) > 0.001)
	_update_attack(delta, moving)
	abilities.update(delta)
	_update_visuals(delta, global_position - step_start)
	_publish_tactics()
	_skin_fx_time += delta
	var show_melee_ring := loadout != null and loadout.id == &"knight" and not celebrating and velocity.length() < 6.0 and _has_enemies()
	if abilities.is_zooming() or abilities.roll.is_rolling() or _equipped_skin_id != "default" or show_melee_ring or _perfect_dodge_flash > 0.0:
		queue_redraw()


# --- 合約方法 ------------------------------------------------------------------

func take_damage(amount: int, origin: Vector2 = Vector2.INF) -> void:
	if _downed or amount <= 0:
		return
	if _dash_invuln_left > 0.0:
		_trigger_perfect_dodge()
		return
	if invuln_left > 0.0 or abilities.is_invulnerable():
		return
	var final := CombatMath.damage_taken(amount, GameState.player_stats)
	var guard := abilities.damage_taken_mult()
	if guard != 1.0:
		final = maxi(1, roundi(float(final) * guard))
	if KingdomTrials.is_trial_active():
		var tmods := KingdomTrials.active_modifiers()
		var tscale := clampf(1.0 - float(tmods.get("damage_reduction", 0.0)) + float(tmods.get("damage_taken_mult", 0.0)), 0.55, 1.5)
		if not is_equal_approx(tscale, 1.0):
			final = maxi(1, roundi(float(final) * tscale))
	final = equipment_combat.incoming(final)
	final = character_behavior.incoming(final, origin)
	for companion in get_tree().get_nodes_in_group(&"companion"):
		if companion is BulldogCompanion and companion.is_protecting(global_position):
			final = companion.protect_player(global_position, final)
			break # A guard field never stacks with another companion's field.
	if equipment_combat.trigger_control():
		_push_enemies(equipment_combat.rules.control_radius, 0.0, equipment_combat.rules.control_time * float(equipment_combat.effects.get("control", 1.0)))
	_maybe_trigger_earth_thorns()
	if GameState.vigor - final <= 0 and abilities.play_dead.try_save():
		_save_by_playing_dead()
		return
	GameState.vigor = maxi(0, GameState.vigor - final)
	EventBus.player_damaged.emit(final)
	_emit_vigor()
	Sfx.play(&"hurt")
	CombatFx.spawn(self, &"hit_spark", global_position + Vector2(0, -_frame_size.y * 0.4), 0.0,
			Vector2.ONE, Color(1.0, 0.95, 0.55))
	# 可愛的受擊:頭上冒小星星、鏡頭震一下、手機 medium 震動(狗不會受傷)。
	CombatFx.particles(self, &"star_burst", global_position + Vector2(0, -_frame_size.y * 0.5))
	CombatFx.trauma(self, feel.trauma_player_hit)
	CombatFx.haptic(feel.haptic_player_hit)
	if GameState.vigor <= 0:
		_go_down()
		return
	invuln_left = tuning.invuln_time
	_blink_left = tuning.invuln_time
	_hurt_anim_left = tuning.hurt_anim_time
	_cancel_windup()


func dash_cooldown_total() -> float:
	var stacks := GameState.active_tricks.count(&"roll")
	var cd := maxf(1.0, DASH_COOLDOWN - DASH_ROLL_CD_REDUCTION * float(stacks))
	if GameState.mode == &"endless":
		cd *= float(EndlessSeason.active_mutator().get("dash_cd_mult", 1.0))
	if KingdomTrials.is_trial_active():
		cd *= float(KingdomTrials.active_modifiers().get("dodge_cd_mult", 1.0))
	return cd


func is_dashing() -> bool:
	return _dash_left > 0.0


func request_dash() -> bool:
	if not is_inside_tree() or is_queued_for_deletion() or get_tree().paused:
		return false
	if _downed or celebrating or _ult_left >= 0.0 or _flop_left >= 0.0 or _wake_left >= 0.0:
		return false
	if _dash_left > 0.0 or _dash_cooldown > 0.0:
		return false
	# Dash breaks the attacker's recoil immediately. Keep the hit enemy frozen
	# and the normal interval between attacks intact.
	_hitstop_left = 0.0
	sprite.speed_scale = CombatFx.time_scale
	_cancel_windup()
	_cancel_pounce()
	var move_in := get_move_input()
	_dash_dir = move_in.normalized() if move_in.length() > 0.1 else (facing.normalized() if facing.length() > 0.1 else Vector2.RIGHT)
	facing = _dash_dir
	_dash_left = DASH_DURATION
	_dash_invuln_left = DASH_INVULN
	_dash_cooldown = dash_cooldown_total()
	_perfect_dodge_triggered = false
	dash_count += 1
	sprite.scale = Vector2(1.18, 0.86)
	CombatFx.ring(self, global_position, 3.0, 15.0, 0.22, Color(0.76, 0.96, 1.0, 0.88), 1.4, true)
	CombatFx.sfx(&"whoosh", &"swing", -3.0)
	_publish_tactics()
	queue_redraw()
	return true


func _on_dash_requested() -> void:
	request_dash()


func _trigger_perfect_dodge() -> void:
	if _perfect_dodge_triggered:
		return
	_perfect_dodge_triggered = true
	perfect_dodge_count += 1
	_perfect_dodge_flash = 0.28
	var extra_loy := float(KingdomTrials.active_modifiers().get("perfect_dodge_loyalty", 0.0)) if KingdomTrials.is_trial_active() else 0.0
	add_loyalty(PERFECT_DODGE_LOYALTY + extra_loy)
	equipment_combat.charge(PERFECT_DODGE_COUNTER_BONUS)
	# Earned by evading an incoming hit. Gear and companion charges cannot renew it.
	if RoundTableHeroes.active_hero() == &"" and character_behavior.data.id == Characters.valid_id(loadout.id):
		_dodge_counter_left = equipment_combat.rules.synergy_window
	_publish_combat_readiness()
	CombatFx.ring(self, global_position, 4.0, 26.0, 0.34, Color("ffe38a"), 2.0, true)
	CombatFx.ring(self, global_position, 2.0, 16.0, 0.24, Color("99f3ff"), 1.2, true)
	CombatFx.light(self, global_position, 30.0, Color("99f3ff"), 0.4, 0.8)
	CombatFx.sfx(&"evolve", &"crit")
	CanineVoice.play(&"alert", &"", -5.5)
	Haptics.play_pattern(&"perfect_dodge")
	_maybe_trigger_wind_tempest_step()
	_maybe_trigger_water_renewal()
	if is_inside_tree():
		if _dash_bubble != null and is_instance_valid(_dash_bubble):
			_dash_bubble.queue_free()
		_dash_bubble = SpeechBubble.new()
		_dash_bubble.text = tr("UI_RIPOSTE_" + String(loadout.id).to_upper()) if _dodge_counter_left > 0.0 else tr("UI_PERFECT_DODGE")
		_dash_bubble.lifetime = 0.85
		_dash_bubble.position = Vector2(0, -_frame_size.y * 0.55)
		add_child(_dash_bubble)
	queue_redraw()


func heal(amount: int) -> void:
	if amount <= 0 or _downed:
		return
	GameState.vigor = mini(GameState.player_stats.max_vigor, GameState.vigor + amount)
	_emit_vigor()


func is_downed() -> bool:
	return _downed


## 叫醒睡著的金毛(AV4:B 線用零食復活時呼叫;一般重試是重新建立場地)。
## 活力回到上限的 revive_vigor_ratio(預設全滿);可愛地醒來:伸懶腰、跳起來、冒星星與愛心,
## 金色光圈把附近的敵人震開並暈眩一下;醒來後 revive_invuln_time 秒無敵(閃爍)。
## 醒來的演出(revive_wake_time 秒)期間不能動。沒有睡著時不做任何事。
func revive() -> void:
	if not _downed:
		return
	_downed = false
	revive_count += 1
	if _dizzy != null and is_instance_valid(_dizzy):
		_dizzy.queue_free()
	_dizzy = null
	if joystick != null:
		joystick.enabled = true
	var max_vigor := GameState.player_stats.max_vigor
	GameState.vigor = clampi(maxi(GameState.vigor, ceili(float(max_vigor) * tuning.revive_vigor_ratio)), 1, max_vigor)
	invuln_left = maxf(tuning.invuln_time, tuning.revive_invuln_time)
	_blink_left = 0.0
	_wake_left = maxf(0.0, tuning.revive_wake_time)
	_flop_left = -1.0
	_dash_left = 0.0
	_dash_invuln_left = 0.0
	velocity = Vector2.ZERO
	_was_moving = false
	# The equipped recovery drawings provide the rise; keep their shared foot line still.
	sprite.scale = Vector2.ONE
	sprite.position = Vector2.ZERO
	_hop_left = 0.0
	_play(&"idle")
	var head := global_position + Vector2(0, -_frame_size.y * 0.55)
	CombatFx.particles(self, &"star_burst", head, false, true)
	CombatFx.particles(self, &"sparkle", global_position, false, true)
	CombatFx.particles(self, &"heart", head, false, true)
	CombatFx.ring(self, global_position, 4.0, tuning.revive_push_radius, 0.45, Color(1.0, 0.9, 0.45, 0.95), 2.0)
	CombatFx.ring(self, global_position, 2.0, tuning.revive_push_radius * 0.6, 0.3, Color(1.0, 1.0, 0.85, 0.8), 1.0)
	# 音效 revive 由 C 線的失敗畫面在按下復活時播放,這裡不重複播。
	CombatFx.haptic(feel.haptic_player_hit)
	_push_enemies(tuning.revive_push_radius, tuning.revive_push_speed, tuning.revive_stun_time)
	_emit_vigor()
	if _wake_left <= 0.0:
		_finish_wake()


# --- 移動輸入 ------------------------------------------------------------------

## 向量的角度是移動方向，長度是要求的速度比例。
func get_move_input() -> Vector2:
	if _override_active:
		return _override_vector
	var keyboard := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var pad := _gamepad_move_vector()
	var digital := keyboard if keyboard != Vector2.ZERO else pad
	# 暫停或切換視窗後要先放開移動鍵,避免回到遊戲時意外衝進敵群。
	if _keyboard_wait_for_release:
		if digital == Vector2.ZERO:
			_keyboard_wait_for_release = false
		digital = Vector2.ZERO
	if digital != Vector2.ZERO:
		return digital
	return joystick.get_vector() if joystick != null else Vector2.ZERO


func _gamepad_move_vector() -> Vector2:
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		return Vector2.ZERO
	var dev: int = pads[0]
	var stick := Vector2(Input.get_joy_axis(dev, JOY_AXIS_LEFT_X), Input.get_joy_axis(dev, JOY_AXIS_LEFT_Y))
	if stick.length() >= 0.22:
		return stick.limit_length(1.0)
	var dpad := Vector2(
		float(Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_RIGHT)) - float(Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_LEFT)),
		float(Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_DOWN)) - float(Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_UP))
	)
	return dpad.normalized() if dpad != Vector2.ZERO else Vector2.ZERO


func _unhandled_key_input(event: InputEvent) -> void:
	if not get_tree().paused and event.is_action_pressed(&"companion_guard") and not event.is_echo():
		get_viewport().set_input_as_handled()
		EventBus.companion_guard_requested.emit()
	if not get_tree().paused and event.is_action_pressed(&"ultimate") and not event.is_echo():
		get_viewport().set_input_as_handled()
		EventBus.ultimate_requested.emit()
	var key := event as InputEventKey
	if not get_tree().paused and key != null and key.pressed and not key.echo and (key.physical_keycode == KEY_SHIFT or key.physical_keycode == KEY_E):
		if request_dash():
			get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	var pad := event as InputEventJoypadButton
	if pad == null or not pad.pressed or pad.is_echo() or get_tree().paused:
		return
	match pad.button_index:
		JOY_BUTTON_B, JOY_BUTTON_LEFT_SHOULDER:
			if request_dash():
				get_viewport().set_input_as_handled()
		JOY_BUTTON_X, JOY_BUTTON_RIGHT_SHOULDER:
			get_viewport().set_input_as_handled()
			EventBus.companion_guard_requested.emit()
		JOY_BUTTON_Y, JOY_BUTTON_A:
			get_viewport().set_input_as_handled()
			EventBus.ultimate_requested.emit()
		JOY_BUTTON_START:
			get_viewport().set_input_as_handled()
			AppLifecycle.simulate_back()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_keyboard_wait_for_release = true


## 測試與自動試玩用:用程式代替搖桿。
func set_move_override(direction: Vector2) -> void:
	_override_active = true
	_override_vector = direction.normalized() if direction.length() > 0.001 else Vector2.ZERO


func clear_move_override() -> void:
	_override_active = false
	_override_vector = Vector2.ZERO


# --- 自動攻擊(A2) --------------------------------------------------------------

func _update_attack(delta: float, moving: bool) -> void:
	_focus_elapsed = 0.0 if moving else _focus_elapsed + delta
	if loadout.id == &"archer":
		queue_redraw()
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	if moving:
		if _windup_left >= 0.0:
			# Final 35ms commit window prevents mobile thumb micro-wiggle from dropping nearly finished melee slashes.
			if loadout != null and loadout.id == &"knight" and _windup_left <= 0.035 and _is_valid_target(_attack_target):
				_swing()
			else:
				_cancel_windup()
		return
	if _windup_left >= 0.0:
		_windup_left -= delta
		if _is_valid_target(_attack_target):
			_face_toward(_attack_target.global_position)
		if _windup_left <= 0.0:
			_swing()
		return
	if _attack_cooldown <= 0.0 and not celebrating and _has_enemies():
		if loadout.id != &"knight" or not _try_pounce():
			_start_windup()


## Four painted beats driven by the attack itself, including the paused wind-up frame.
func round_table_attack_beat() -> int:
	if is_ultimate_charging():
		return 0 if _ult_left > feel.ultimate_windup * 0.5 else 1
	if _windup_left >= 0.0:
		var total := tuning.attack_windup if loadout.id == &"knight" else loadout.windup
		return 0 if _windup_left > total * 0.5 else 1
	if _attack_anim_left > 0.0:
		return 2 if _attack_anim_left > tuning.attack_anim_time * 0.5 else 3
	return -1


func _normal_attack_reach() -> float:
	return character_behavior.reach(GameState.player_stats.attack_range * float(_rt_spec().get("range_mult", 1.0)))


func _start_windup() -> void:
	# Commit only when a target is actually within reach (including its body radius).
	# Searching farther made melee spend cooldown on empty space before enemies arrived.
	_attack_target = _nearest_enemy(_normal_attack_reach())
	if _attack_target == null:
		return
	if _attack_target != null:
		_face_toward(_attack_target.global_position)
	_windup_left = tuning.attack_windup if loadout.id == &"knight" else loadout.windup
	_play(&"attack", true)
	sprite.pause()
	# 蓄力:身體壓扁、往後縮一點。
	sprite.scale = Vector2(1.12, 0.88)
	sprite.position = -facing.normalized()


func _cancel_windup() -> void:
	if _windup_left < 0.0:
		return
	_windup_left = -1.0
	_attack_target = null
	sprite.scale = Vector2.ONE
	sprite.position = Vector2.ZERO
	_play(&"idle")


func _swing() -> void:
	if character_behavior.try_attack():
		return
	if loadout.id != &"knight":
		_fire_projectile()
		return
	_windup_left = -1.0
	var stats := GameState.player_stats
	var rt := _rt_spec()
	var reach_mult := float(rt.get("range_mult", 1.0))
	var eff_range := stats.attack_range * reach_mult
	if _is_valid_target(_attack_target):
		_face_toward(_attack_target.global_position)
	_attack_target = null
	var half_angle := deg_to_rad(tuning.attack_arc_degrees) * 0.5
	var circle_cut := _dodge_counter_left > 0.0
	var hits := _enemies_in_radius(eff_range) if circle_cut else _enemies_in_sector(eff_range, half_angle)
	if circle_cut and not hits.is_empty():
		_spend_dodge_counter()
	# Sir Lancelot (Shiba Lancer): silver lance pierces aligned foes behind the primary arc.
	if bool(rt.get("pierce_line", false)):
		var dir := facing.normalized()
		var lance_len := eff_range * 1.2
		for node in get_tree().get_nodes_in_group(ENEMY_GROUP):
			var foe := node as Node2D
			if not _is_valid_target(foe) or hits.has(foe):
				continue
			var rel := foe.global_position - global_position
			var along := rel.dot(dir)
			var perp := absf(rel.cross(dir))
			if along > 0.0 and along <= lance_len + _radius_of(foe) and perp <= 14.0 + _radius_of(foe):
				hits.append(foe)
				lance_pierce_hits += 1
	var mult := abilities.on_swing_landed() if not hits.is_empty() else 1.0
	var did_crit := false
	if not hits.is_empty() and rng.randf() < crit_chance():
		var extra_cdmg := float(KingdomTrials.active_modifiers().get("crit_damage_bonus", 0.0)) if KingdomTrials.is_trial_active() else 0.0
		mult *= ability_tuning.crit_multiplier + extra_cdmg
		crit_count += 1
		did_crit = true
	if not hits.is_empty():
		mult *= _consume_attack_charge()
	if not hits.is_empty():
		mult *= character_behavior.attack_multiplier()
	if not hits.is_empty() and KingdomTrials.is_trial_active():
		var tmods := KingdomTrials.active_modifiers()
		var tmult := 1.0 + float(tmods.get("damage_mult", 0.0))
		if hits.any(func(n: Node2D) -> bool: return n is BossBase):
			tmult += float(tmods.get("boss_damage_mult", 0.0))
		mult *= tmult
	var damage := CombatMath.player_damage(stats, GameState.next_level_bonus, mult)
	swing_count += 1
	last_swing_hits = hits.size()
	last_swing_damage = damage if not hits.is_empty() else 0
	_attack_cooldown = maxf(0.0, stats.attack_interval * float(rt.get("attack_cd_mult", 1.0)) - tuning.attack_windup)

	# 揮劍:身體拉長、往前衝一點,弧光朝目標;上下交替揮,有拖尾;鏡頭輕推向攻擊方向。
	sprite.scale = Vector2(0.9, 1.1)
	sprite.position = facing.normalized() * 2.0
	sprite.play(&"attack")
	_attack_anim_left = tuning.attack_anim_time
	var power := mult > 1.0
	_swing_down = not _swing_down
	var slash_tint: Color = rt.get("accent", POWER_TINT if power else Color.WHITE) if not rt.is_empty() else (POWER_TINT if power else Color.WHITE)
	var slash := CombatFx.spawn(self, &"slash", global_position + facing.normalized() * 10.0, facing.angle(),
			Vector2.ONE * (1.35 if power else 1.0), slash_tint)
	if slash != null:
		slash.strike_role = loadout.id
		# 預設圖是一個方向的弧光(朝左時鏡像);每一下反過來一次,看起來是上下交替揮。
		slash.flip_v = (facing.x < 0.0) != _swing_down
	_spawn_trail(eff_range, power, circle_cut)
	CombatFx.nudge(self, facing, feel.swing_nudge * (1.6 if power else 1.0))
	if power:
		CombatFx.sfx(&"whoosh", &"swing")
	else:
		Sfx.play(&"swing")
	if hits.is_empty():
		return
	if power:
		CombatFx.sfx(&"crit", &"hit")
	else:
		Sfx.play(&"hit")
	var style := DamageNumber.Style.CRIT if power else DamageNumber.Style.NORMAL
	var stop := tuning.hitstop_time * (1.6 if power else 1.0)
	var primary: Node2D = hits[0]
	for enemy in hits:
		if global_position.distance_squared_to(enemy.global_position) < global_position.distance_squared_to(primary.global_position):
			primary = enemy
	var contact := primary.global_position
	var primary_id := primary.get_instance_id()
	var bursts := 0
	for enemy in hits:
		_strike(enemy, damage, tuning.knockback_speed, style, bursts < feel.hit_bursts_per_swing,
				Vector2.INF, true, circle_cut)
		bursts += 1
		if enemy.has_method(&"apply_hitstop"):
			enemy.call(&"apply_hitstop", stop)
	abilities.primary_impact(self, contact, primary_id, facing)
	character_behavior.on_contact(contact, primary_id)
	if did_crit:
		_maybe_trigger_fire_solar_flare(contact)
	if power:
		trigger_comet_quake(contact)
	add_loyalty(tuning.loyalty_per_hit * hits.size())
	_hitstop_left = stop
	sprite.speed_scale = 0.0
	if power:
		CombatFx.trauma(self, feel.trauma_player_hit * 0.6)


func _spawn_trail(attack_range: float, power: bool, circle_cut := false) -> void:
	if not is_inside_tree():
		return
	var trail := SwingTrail.new()
	trail.facing_angle = facing.angle()
	trail.arc = TAU if circle_cut else deg_to_rad(tuning.attack_arc_degrees)
	trail.inner_radius = 6.0
	trail.outer_radius = attack_range * (1.05 if power else 0.92)
	# 畫面上「由上往下」:朝右時角度增加(順時針),朝左時鏡像。
	trail.clockwise = _swing_down == (facing.x >= 0.0)
	var base_trail := TRAIL_TINT
	if _equipped_skin_id != "default":
		base_trail = Color(WardrobeService.accent_color(_equipped_skin_id), 0.92).lerp(Color.WHITE, 0.25)
	trail.color = POWER_TINT if power else base_trail
	trail.sweep_time = feel.trail_time
	trail.fade_time = feel.trail_fade_time
	CombatFx.layer_for(self).add_child(trail)
	trail.global_position = global_position + Vector2(0, -2)
	# v1.4:刀光掃過的地面亮一下(回馬圓斬在腳下,平常在前方)。
	var light_at := global_position if circle_cut else global_position + facing.normalized() * attack_range * 0.55
	CombatFx.light(self, light_at, attack_range * (1.15 if circle_cut else 0.9), trail.color, 0.3,
			0.9 if power else 0.55)


func _strike(enemy: Node2D, damage: int, knockback: float,
		style: DamageNumber.Style = DamageNumber.Style.NORMAL, burst: bool = true, contact := Vector2.INF,
		paint_impact := true, riposte := false) -> void:
	var spark_at := contact
	if spark_at == Vector2.INF:
		spark_at = enemy.global_position.move_toward(global_position, _radius_of(enemy) * 0.65)
	var body := enemy as EnemyBase
	var before := body.hp if body != null else 0
	if enemy.has_method(&"hit"):
		enemy.call(&"hit", damage, global_position, knockback, style)
	else:
		enemy.call(&"take_damage", damage)
	if riposte and is_instance_valid(body) and body.hp < before:
		GameCenterService.unlock("perfect_dodge_counter")
	if not paint_impact or (is_instance_valid(body) and body.hp >= before):
		return
	var spark := CombatFx.spawn(self, &"hit_spark", spark_at, randf() * TAU)
	if spark != null:
		spark.strike_role = loadout.id
	if burst:
		CombatFx.particles(self, &"hit_burst", spark_at)
		if style == DamageNumber.Style.CRIT:
			CombatFx.particles(self, &"star_burst", spark_at)


# --- 忠誠度與必殺技(A9、AP6) ----------------------------------------------------

func add_loyalty(amount: float) -> void:
	if _downed or amount <= 0.0:
		return
	var before := loyalty
	loyalty = minf(tuning.loyalty_max, loyalty + amount * loyalty_gain_mult())
	if loyalty != before:
		_emit_loyalty()


## 營地訓練「忠誠」帶來的忠誠度累積倍數(1 = 沒有加成)。
func loyalty_gain_mult() -> float:
	var upgrades := GameState.meta_upgrades
	var level: int = int(upgrades.get(&"loyalty", upgrades.get("loyalty", 0)))
	var season_bonus := float(EndlessSeason.active_mutator().get("loyalty_bonus", 0.0)) if GameState.mode == &"endless" else 0.0
	var kit_bonus := RoyalSynergies.FULL_KIT_LOYALTY_BONUS if RoyalSynergies.has_full_kit_seal(GameState.run_equipment, GameState.equipment_identity()) else 0.0
	var trial_bonus := float(KingdomTrials.active_modifiers().get("loyalty_mult", 0.0)) if KingdomTrials.is_trial_active() else 0.0
	return 1.0 + tuning.loyalty_meta_bonus_per_level * float(maxi(0, level)) + float(equipment_combat.effects.get("loyalty", 0.0)) + season_bonus + kit_bonus + trial_bonus


func can_use_ultimate() -> bool:
	return not _downed and _ult_left < 0.0 and loyalty >= tuning.loyalty_max


## 王者之劍:以金毛為中心的大範圍斬擊。忠誠度未滿時不做任何事,傳回 false。
## 按下時扣除忠誠度並發 ultimate_used。場地淡暗，職業筆觸在角色身邊聚集。
## 所有敵人停住;ultimate_windup 秒後斬下(ultimate_burst、大震動、heavy 震動),
## 範圍內的敵人受到攻擊力 × ultimate_damage_mult 的傷害。整段時間金毛無敵、不能移動。
func use_ultimate() -> bool:
	if not can_use_ultimate():
		return false
	loyalty = 0.0
	ultimate_count += 1
	_clear_stride()
	_cancel_windup()
	_hitstop_left = 0.0
	velocity = Vector2.ZERO
	var windup := maxf(0.0, feel.ultimate_windup)
	_thumb_anchor = joystick.aim_travel() if joystick != null else Vector2.ZERO
	_thumb_turn_left = 0.0
	_thumb_extra_used = 0.0
	_hold_ultimate(windup)
	# Below GroundFx (-10) and live enemy marks (-1), above the illustrated ground (-100).
	_ult_overlay = CombatFx.tint(self, Color(0.03, 0.0, 0.1, feel.ultimate_dark_alpha),
			maxf(feel.ultimate_dark_time, windup + 0.2), 0.08, 0.35, -12)
	if _ult_overlay != null:
		_ult_overlay.charge_role = UltimateArt.active_role()
		_ult_overlay.charge_at = global_position
		_ult_overlay.charge_facing = facing
		_ult_overlay.charge_seconds = windup
	UltimateCinema.begin(self, UltimateArt.active_role(), windup, facing)
	_update_cast_guide()
	z_index = ULT_Z
	# 舉劍:停在攻擊動畫的第一格,身體拉高。
	_play(&"attack", true)
	sprite.pause()
	sprite.scale = Vector2(0.85, 1.2)
	sprite.position = Vector2(0, -2)
	CombatFx.sfx(&"whoosh", &"swing")
	var sparks := CombatFx.particles(self, &"sparkle", global_position + Vector2(0, -_frame_size.y * 0.5), false, true)
	if sparks != null and ControlsConfig.reduce_flashes():
		sparks.hide()
	_ult_left = windup
	if windup > 0.0:
		# 蓄力:腳下的光慢慢聚起來,手上四拍漸強(斬下那一刻另有 heavy)。
		CombatFx.light(self, global_position, 34.0, Color("ffe38a"), windup + 0.22, 0.7)
		Haptics.play_pattern(&"ultimate_charge", windup / 0.32)
	_emit_loyalty()
	EventBus.ultimate_used.emit()
	_trigger_round_table_companion_rally()
	heal(roundi(GameState.player_stats.max_vigor * minf(0.15, float(equipment_combat.effects.get("ult_heal", 0.0)))))
	if windup <= 0.0:
		_ultimate_strike()
	return true


func _trigger_round_table_companion_rally() -> void:
	if not is_inside_tree():
		return
	for node in get_tree().get_nodes_in_group(&"companion"):
		var ally := node as Node2D
		if ally == null or not is_instance_valid(ally):
			continue
		companion_ult_bursts += 1
		CombatFx.ring(self, ally.global_position, 4.0, 26.0, 0.42, Color("ffe59c"), 1.6, true)
		var bubble := ally.get_node_or_null("SpeechBubble")
		if bubble != null and bubble.has_method(&"show_text"):
			bubble.call(&"show_text", "★")


## 必殺技還在蓄力(舉劍)中。
func is_ultimate_charging() -> bool:
	return _ult_left >= 0.0


func _hold_ultimate(remaining: float) -> void:
	invuln_left = maxf(invuln_left, remaining + tuning.ultimate_invuln_time)
	for node in get_tree().get_nodes_in_group(ENEMY_GROUP):
		if node.has_method(&"apply_hitstop"):
			node.call(&"apply_hitstop", remaining + feel.ultimate_freeze_after)


func _allow_thumb_turn(delta: float) -> void:
	if loadout.id == &"knight" or _override_active or joystick == null or not joystick.is_active() \
			or not joystick.get_vector().is_equal_approx(get_move_input()):
		_thumb_anchor = Vector2.ZERO
		_thumb_turn_left = 0.0
		if _thumb_extra_used > 0.0:
			_ult_left = -1.0
		return
	_thumb_turn_left = maxf(0.0, _thumb_turn_left - delta)
	var travel := joystick.aim_travel()
	if travel.distance_to(_thumb_anchor) >= feel.thumb_aim_motion_threshold:
		_thumb_anchor = travel
		_thumb_turn_left = feel.thumb_aim_settle_time
	if _ult_left >= 0.0:
		return
	var extra := minf(_thumb_turn_left, feel.thumb_aim_extra_limit - _thumb_extra_used)
	if extra <= 0.0 or _ult_left + extra < 0.0:
		return
	_ult_left += extra
	_thumb_extra_used += extra
	_hold_ultimate(_ult_left)
	if is_instance_valid(_ult_overlay):
		_ult_overlay.holding_turn = true


func _tick_ultimate(delta: float) -> void:
	velocity = Vector2.ZERO
	_ult_left -= delta
	_allow_thumb_turn(delta)
	if _ult_left >= 0.0:
		_update_cast_guide()
	# 蓄力時越舉越高、微微發抖。
	var t := 1.0 if _thumb_extra_used > 0.0 else 1.0 - clampf(_ult_left / maxf(feel.ultimate_windup, 0.001), 0.0, 1.0)
	sprite.position = Vector2(0, -2) if ControlsConfig.reduce_flashes() else Vector2(roundf(sin(t * 60.0) * 0.5), -2.0 - roundf(2.0 * t))
	if _ult_left < 0.0:
		_ultimate_strike()


func _end_ultimate_guide() -> void:
	if is_instance_valid(_ult_overlay):
		_ult_overlay.aim_loadout = null
		_ult_overlay.holding_turn = false


func _ultimate_strike() -> void:
	_ult_left = -1.0
	_end_ultimate_guide()
	character_behavior.on_ultimate()
	var ult_mult := tuning.ultimate_damage_mult
	if GameState.mode == &"endless":
		ult_mult *= float(EndlessSeason.active_mutator().get("ult_damage_mult", 1.0))
	if KingdomTrials.is_trial_active():
		var tmods := KingdomTrials.active_modifiers()
		ult_mult *= 1.0 + float(tmods.get("ult_damage_mult", 0.0))
		var t_ult_heal := int(tmods.get("ult_heal_flat", 0))
		if t_ult_heal > 0:
			heal(t_ult_heal)
	var rt := _rt_spec()
	var rt_ult_heal := int(rt.get("ult_heal", 0))
	if rt_ult_heal > 0:
		heal(rt_ult_heal)
		ballad_ult_heals += 1
		if not ControlsConfig.reduce_flashes():
			CombatFx.ring(self, global_position, 5.0, 42.0, 0.45, Color("7ad9ff"), 1.6, true)
	var damage := CombatMath.player_damage(GameState.player_stats, GameState.next_level_bonus, ult_mult)
	var targets := _enemies_in_radius(tuning.ultimate_radius)
	var burst_at := global_position
	if loadout.id != &"knight":
		burst_at = _class_ultimate()
		targets.clear()
	UltimateCinema.strike(self, burst_at, tuning.ultimate_radius if loadout.id == &"knight" else loadout.ultimate_radius)
	Sfx.play(&"ultimate")
	CanineVoice.play(&"attack", &"", -4.5)
	CombatFx.haptic(feel.haptic_ultimate)
	CombatFx.light(self, burst_at, tuning.ultimate_radius * 1.15, Color("ffd980"), 0.75, 1.0)
	if not ControlsConfig.reduce_flashes():
		CombatFx.trauma(self, feel.trauma_ultimate)
	if loadout.id == &"knight":
		UltimateImprint.place(self, UltimateArt.active_role(), global_position, tuning.ultimate_radius, facing)
		if not ControlsConfig.reduce_flashes():
			CombatFx.ring(self, global_position, 8.0, tuning.ultimate_radius, 0.4, Color("efc46ab0"), 1.5, true)
	# Keep the burst at the original point in the event sequence. Particle creation
	# shares engine randomness with pickup scatter. Only the painting and anchor vary.
	var burst := CombatFx.particles(self, &"ultimate_burst", burst_at, true, true)
	if burst != null and loadout.id != &"knight":
		burst.scale = Vector2.ONE * (0.27 if loadout.id == &"archer" else 0.52)
		burst.modulate = Color("a4d4bd") if loadout.id == &"archer" else Color("b3b3fc")
	if burst != null and ControlsConfig.reduce_flashes():
		burst.hide()
	sprite.play()
	sprite.scale = Vector2(1.2, 0.85)
	sprite.position = Vector2.ZERO
	_play(&"attack", true)
	_attack_anim_left = 0.35
	var bursts := 0
	for enemy in targets:
		_strike(enemy, damage, tuning.ultimate_knockback_speed, DamageNumber.Style.ULTIMATE,
				bursts < feel.hit_bursts_per_swing)
		bursts += 1
		if enemy.has_method(&"apply_hitstop"):
			enemy.call(&"apply_hitstop", maxf(tuning.ultimate_hitstop_time, feel.ultimate_freeze_after))
	z_index = 0


func _on_ultimate_requested() -> void:
	use_ultimate()


# --- 能力把戲的宿主方法(A10,見 trick_ability.gd) ----------------------------------

func ability_targets(radius: float) -> Array[Node2D]:
	return _enemies_in_radius(radius)


func ability_base_damage(multiplier: float) -> int:
	return CombatMath.player_damage(GameState.player_stats, GameState.next_level_bonus, multiplier)


func ability_hit(target: Node2D, damage: int, knockback: float, paint_impact := true) -> void:
	if not _is_valid_target(target):
		return
	_strike(target, damage, knockback, DamageNumber.Style.NORMAL, true, target.global_position, paint_impact)
	add_loyalty(tuning.loyalty_per_hit)


func ability_stun(target: Node2D, duration: float) -> void:
	if _is_valid_target(target) and target.has_method(&"stun"):
		target.call(&"stun", duration)


func ability_visual(kind: StringName, radius: float) -> void:
	match kind:
		&"spin":
			_spin_total = SPIN_VISUAL_TIME
			_spin_left = SPIN_VISUAL_TIME
			CombatFx.ring(self, global_position, 6.0, radius, 0.25, Color(1, 1, 1, 0.9), 2.0)
			for i in 4:
				var dir := Vector2.from_angle(TAU * float(i) / 4.0 + PI / 4.0)
				CombatFx.spawn(self, &"slash", global_position + dir * radius * 0.6, dir.angle() + PI / 2.0)
			CombatFx.sfx(&"whoosh", &"swing")
			if RoyalSynergies.has_synergy(GameState.active_tricks, &"storm_orbit"):
				_trigger_synergy_proc(&"storm_orbit", global_position, Color("76d7ff"), radius + 14.0, 0.50)
		&"bark":
			_hop_left = HOP_TIME
			CombatFx.ring(self, global_position, 4.0, radius, 0.35, Color(1.0, 0.92, 0.45, 0.9), 2.0)
			CombatFx.ring(self, global_position, 2.0, radius * 0.6, 0.25, Color(1.0, 0.92, 0.45, 0.7), 1.0)
			if RoyalSynergies.has_synergy(GameState.active_tricks, &"solar_howl"):
				_trigger_synergy_proc(&"solar_howl", global_position, Color("ffe078"), radius + 10.0, 0.58)
		&"lion_roar":
			# 獅王吼:比吠叫大一倍的三圈金色聲波、地上的震波、鏡頭震動。
			_hop_left = HOP_TIME * 1.4
			sprite.scale = Vector2(1.2, 0.85)
			# 聲波畫在地面層(角色之下),不會蓋住金毛與敵人的預警。
			CombatFx.ring(self, global_position, 6.0, radius, 0.5, Color(1.0, 0.7, 0.2, 0.95), 3.0, true)
			CombatFx.ring(self, global_position, 4.0, radius * 0.72, 0.4, Color(1.0, 0.85, 0.35, 0.85), 2.0, true)
			CombatFx.ring(self, global_position, 2.0, radius * 0.45, 0.3, Color(1.0, 0.95, 0.6, 0.8), 1.0, true)
			CombatFx.ring(self, global_position, 2.0, radius * 0.3, 0.2, Color(1.0, 0.85, 0.4, 0.35), 1.0, true, true)
			CombatFx.particles(self, &"shockwave", global_position, true, true)
			CombatFx.trauma(self, feel.trauma_player_hit * 0.8)
			CombatFx.haptic(&"medium")
			if RoyalSynergies.has_synergy(GameState.active_tricks, &"solar_howl"):
				_trigger_synergy_proc(&"solar_howl", global_position, Color("ffe078"), radius + 12.0, 0.68)
		&"tornado":
			CombatFx.ring(self, global_position, radius * 0.5, radius, 0.2, Color(0.8, 0.97, 1.0, 0.6), 1.0)
			if RoyalSynergies.has_synergy(GameState.active_tricks, &"storm_orbit"):
				_trigger_synergy_proc(&"storm_orbit", global_position, Color("76d7ff"), radius + 16.0, 0.42)
		&"meteor":
			# 流星撲擊落地:橘色衝擊閃光與圓圈、震波、塵土、鏡頭震動。
			CombatFx.ring(self, global_position, 2.0, radius, 0.18, Color(1.0, 0.55, 0.2, 0.55), 1.0, true, true)
			CombatFx.ring(self, global_position, 4.0, radius * 1.15, 0.35, Color(1.0, 0.6, 0.2, 0.95), 3.0, true)
			CombatFx.particles(self, &"shockwave", global_position, true, true)
			CombatFx.particles(self, &"footstep_dust", global_position + Vector2(-6, 4), true)
			CombatFx.particles(self, &"footstep_dust", global_position + Vector2(6, 4), true)
			CombatFx.trauma(self, feel.trauma_player_hit * 0.7)
			CombatFx.sfx(&"meteor", &"hit")
			CombatFx.haptic(&"light")


## 擊掌連打的掌印(kind = paw):飛向最近的敵人。
func ability_projectile(kind: StringName, damage: int) -> void:
	if kind != &"paw" or not is_inside_tree():
		return
	var paw := PawPrint.new()
	paw.damage = damage
	paw.speed = ability_tuning.high_five_paw_speed
	paw.search_range = ability_tuning.high_five_paw_range
	paw.lifetime = ability_tuning.high_five_paw_lifetime
	paw.shooter = self
	paw.target = _nearest_enemy(ability_tuning.high_five_paw_range)
	CombatFx.layer_for(self).add_child(paw)
	paw.launch(global_position + facing.normalized() * 8.0 + Vector2(0, -4), facing)
	CombatFx.ring(self, global_position + facing.normalized() * 8.0, 2.0, 10.0, 0.2, Color(1.0, 0.9, 0.5, 0.9), 1.0)
	CombatFx.sfx(&"high_five", &"whoosh")


## 嗅嗅(sniff)的暴擊率:每層 sniff_crit_chance(數 GameState.active_tricks)。
func crit_chance() -> float:
	var season_crit := float(EndlessSeason.active_mutator().get("crit_bonus", 0.0)) if GameState.mode == &"endless" else 0.0
	var kit_crit := RoyalSynergies.FULL_KIT_CRIT_BONUS if RoyalSynergies.has_full_kit_seal(GameState.run_equipment, GameState.equipment_identity()) else 0.0
	var trial_crit := float(KingdomTrials.active_modifiers().get("crit_bonus", 0.0)) if KingdomTrials.is_trial_active() else 0.0
	return ability_tuning.sniff_crit_chance * float(GameState.active_tricks.count(&"sniff")) + season_crit + kit_crit + trial_crit


func _on_trick_chosen(trick_id: StringName) -> void:
	if AbilitySet.is_evolution(trick_id):
		_apply_evolution(trick_id)
		return
	if abilities.add_trick(trick_id):
		# 事件加成可一次獲得多級能力,只播放一次特效。
		for i in range(abilities.stacks(trick_id), GameState.active_tricks.count(trick_id)):
			abilities.add_trick(trick_id)
		CombatFx.ring(self, global_position, 2.0, 16.0, 0.3, Color(1.0, 0.95, 0.6, 0.9), 1.0)
		_sync_tornado_fx()


func _on_trick_evolved(evolution_id: StringName) -> void:
	_apply_evolution(evolution_id)


## 進化(v2.4):換成進化把戲;角色立即亮起，合體聲和震動由 EvolutionShow 同步播放。
func _apply_evolution(evolution_id: StringName) -> void:
	if not abilities.evolve(evolution_id):
		return
	_sync_tornado_fx()
	if not is_inside_tree():
		return
	var pillar := CombatFx.particles(self, &"level_up_pillar", global_position + Vector2(0, _frame_size.y * 0.4), false, true)
	if pillar != null:
		pillar.process_mode = Node.PROCESS_MODE_ALWAYS
	CombatFx.particles(self, &"sparkle", global_position + Vector2(0, -_frame_size.y * 0.4), false, true)
	CombatFx.ring(self, global_position, 4.0, 30.0, 0.45, Color(1.0, 0.85, 0.3, 0.95), 2.0)
	CombatFx.ring(self, global_position, 2.0, 18.0, 0.3, Color(0.75, 0.95, 1.0, 0.9), 1.0)


func _on_enemy_died(_enemy_id: StringName, _position: Vector2, _exp_value: int) -> void:
	if _downed:
		return
	var was := abilities.is_zooming()
	abilities.on_kill()
	if not was and abilities.is_zooming() and is_inside_tree():
		# 暴衝開始:腳下一圈風、揚起塵土。
		CombatFx.ring(self, global_position, 3.0, 14.0, 0.25, Color(0.6, 0.95, 1.0, 0.9), 1.0, true)
		CombatFx.particles(self, &"footstep_dust", global_position + Vector2(0, _frame_size.y * 0.4), true)
		if RoyalSynergies.has_synergy(GameState.active_tricks, &"tempest_trail"):
			_trigger_synergy_proc(&"tempest_trail", global_position, Color("8df5d8"), 42.0, 0.50)


# --- v2.4 新能力的動作(撲擊、打滾、裝死、旋風) ---------------------------------------

## 停下要攻擊時:最近的敵人在撲擊範圍內(但不在身邊)就撲過去。傳回 true 表示開始撲。
func _try_pounce() -> bool:
	var ability := abilities.active_pounce()
	if ability == null or not ability.is_ready():
		return false
	var target := _nearest_enemy(ability.reach())
	if target == null:
		return false
	var offset := target.global_position - global_position
	var radius := _radius_of(target)
	var distance := offset.length() - radius
	var stop := ability_tuning.pounce_stop_distance + radius * 0.5
	var landing := CombatMath.clamp_to_bounds(target.global_position - offset.normalized() * stop, _arena_margin)
	# Auto pursuit must not spend its cooldown to carry a stationary player
	# into a visible damage mark. Ordinary in-range swings can still proceed.
	if get_tree().has_group(&"attack_warnings") and AttackTelegraph.warning_counts(
			get_tree(), landing, tuning.body_radius).x > 0:
		return false
	if not ability.try_pounce(distance):
		return false
	_begin_pounce(target, ability, landing)
	return true


func _begin_pounce(target: Node2D, ability: PounceAbility, landing: Vector2) -> void:
	_clear_stride()
	_pounce_ability = ability
	_pounce_target = target
	_pounce_from = global_position
	_pounce_to = landing
	_pounce_total = maxf(0.05, ability.dash_time())
	_pounce_left = _pounce_total
	facing = _pounce_from.direction_to(target.global_position)
	velocity = Vector2.ZERO
	invuln_left = maxf(invuln_left, _pounce_total)
	_cancel_windup()
	_play(&"run", true)
	sprite.scale = Vector2(1.2, 0.85)
	if ability is MeteorPounceAbility:
		sprite.modulate = Color(1.0, 0.75, 0.45)
	CombatFx.particles(self, &"footstep_dust", global_position + Vector2(0, _frame_size.y * 0.4), true)
	CombatFx.sfx(&"whoosh", &"swing")


func _tick_pounce(delta: float) -> void:
	velocity = Vector2.ZERO
	_pounce_left -= delta
	var t := 1.0 - clampf(_pounce_left / _pounce_total, 0.0, 1.0)
	var eased := 1.0 - (1.0 - t) * (1.0 - t)
	global_position = _pounce_from.lerp(_pounce_to, eased)
	var hop := _pounce_ability.hop_height() if _pounce_ability != null else 6.0
	sprite.position = Vector2(0, -roundf(sin(PI * t) * hop))
	sprite.scale = Vector2(0.9, 1.12) if t < 0.5 else Vector2(1.05, 0.95)
	if _pounce_left <= 0.0:
		_land_pounce()


func _land_pounce() -> void:
	_pounce_left = -1.0
	sprite.position = Vector2.ZERO
	sprite.modulate = Color.WHITE
	sprite.scale = Vector2(1.15, 0.88)
	var ability := _pounce_ability
	_pounce_ability = null
	if ability != null:
		# Cover the landing swing and the first step out. This is not a dodge.
		invuln_left = maxf(invuln_left, ability_tuning.pounce_landing_guard)
		ability.on_land()
	if RoyalSynergies.has_synergy(GameState.active_tricks, &"thunder_pounce"):
		_trigger_synergy_proc(&"thunder_pounce", global_position, Color("6fe6ff"), 44.0, 0.62)
	var target := _pounce_target
	_pounce_target = null
	if _is_valid_target(target):
		_attack_target = target
	_swing()


func _cancel_pounce() -> void:
	_pounce_left = -1.0
	_pounce_ability = null
	_pounce_target = null
	if sprite != null:
		sprite.position = Vector2.ZERO
		sprite.modulate = Color.WHITE


func is_pouncing() -> bool:
	return _pounce_left >= 0.0


func _begin_roll(direction: Vector2) -> void:
	_spin_total = abilities.roll.roll_time()
	_spin_left = _spin_total
	facing = direction
	sprite.scale = Vector2(1.1, 0.9)
	CombatFx.particles(self, &"footstep_dust", global_position + Vector2(-direction.x * 4.0, _frame_size.y * 0.4), true)
	CombatFx.sfx(&"whoosh", &"swing", -4.0)
	if RoyalSynergies.has_synergy(GameState.active_tricks, &"cyclone_counter"):
		_trigger_synergy_proc(&"cyclone_counter", global_position, Color("7ff2c9"), 38.0, 0.52)


## 裝死(play_dead):這一下本來會睡著,改為剩 1 活力。先倒下裝死一下,再跳起來(無敵、震開敵人)。
func _save_by_playing_dead() -> void:
	_dodge_counter_left = 0.0
	_clear_stride()
	var taken := maxi(0, GameState.vigor - 1)
	GameState.vigor = 1
	play_dead_count += 1
	if taken > 0:
		EventBus.player_damaged.emit(taken)
	_emit_vigor()
	_cancel_windup()
	_cancel_pounce()
	velocity = Vector2.ZERO
	_flop_left = maxf(0.0, ability_tuning.play_dead_flop_time)
	invuln_left = _flop_left + ability_tuning.play_dead_invuln
	_blink_left = 0.0
	_hurt_anim_left = 0.0
	sprite.visible = true
	_play(&"sleep", true)
	sprite.scale = Vector2(1.15, 0.85)
	Sfx.play(&"hurt")
	CombatFx.particles(self, &"star_burst", global_position + Vector2(0, -_frame_size.y * 0.5))
	CombatFx.trauma(self, feel.trauma_player_hit)
	CombatFx.haptic(feel.haptic_player_hit)


## 裝死倒下與復活醒來的演出(都不能動)。
func _tick_flop_and_wake(delta: float) -> void:
	velocity = Vector2.ZERO
	sprite.speed_scale = CombatFx.time_scale
	if _flop_left >= 0.0:
		_flop_left -= delta
		# 倒下時微微起伏,像在睡覺。
		sprite.position = Vector2(0, roundf(sin(_flop_left * 18.0) * 0.5))
		if _flop_left < 0.0:
			_flop_left = -1.0
			_blink_left = ability_tuning.play_dead_invuln
			_hop_left = HOP_TIME * 1.5
			sprite.scale = Vector2(0.85, 1.2)
			sprite.position = Vector2.ZERO
			_play(&"idle", true)
			CombatFx.particles(self, &"sparkle", global_position + Vector2(0, -_frame_size.y * 0.4), false, true)
			CombatFx.ring(self, global_position, 4.0, ability_tuning.play_dead_push_radius, 0.35, Color(0.85, 0.95, 1.0, 0.9), 2.0)
			CombatFx.sfx(&"whoosh", &"swing")
			_push_enemies(ability_tuning.play_dead_push_radius, ability_tuning.play_dead_push_speed, 0.0)
		return
	_wake_left -= delta
	sprite.scale = Vector2.ONE
	sprite.position = Vector2.ZERO
	if _wake_left < 0.0:
		_finish_wake()


func _finish_wake() -> void:
	_wake_left = -1.0
	_hop_left = 0.0
	sprite.scale = Vector2.ONE
	sprite.position = Vector2.ZERO
	_blink_left = maxf(0.0, invuln_left)
	CombatFx.particles(self, &"sparkle", global_position + Vector2(0, -_frame_size.y * 0.4), false, true)


## 正在裝死倒下,或正在醒來(不能動)。
func is_waking() -> bool:
	return _wake_left >= 0.0 or _flop_left >= 0.0


## Read-only paint clock: -1 outside the real revive, 0 asleep, 1 ready to stand.
## The renderer must never advance or prolong the existing movement/invulnerability clocks.
func illustrated_revive_phase() -> float:
	if _wake_left < 0.0:
		return -1.0
	return 1.0 - clampf(_wake_left / maxf(tuning.revive_wake_time, 0.001), 0.0, 1.0)


## 把 radius 內的敵人往外推(stun > 0 時也暈眩幾秒)。
func _push_enemies(radius: float, speed: float, stun: float) -> void:
	if not is_inside_tree():
		return
	for enemy in _enemies_in_radius(radius):
		if enemy.has_method(&"apply_knockback"):
			enemy.call(&"apply_knockback", global_position, speed)
		if stun > 0.0 and enemy.has_method(&"stun"):
			enemy.call(&"stun", stun)


## 旋風尾啟用時掛上持續的旋風畫面;停用時拿掉。
func _sync_tornado_fx() -> void:
	var want := abilities != null and abilities.tornado.is_active()
	var has := _tornado_fx != null and is_instance_valid(_tornado_fx)
	if want and not has:
		_tornado_fx = TornadoFx.new()
		_tornado_fx.ability = abilities.tornado
		_tornado_fx.radius = abilities.tornado.radius()
		add_child(_tornado_fx)
	elif not want and has:
		_tornado_fx.queue_free()
		_tornado_fx = null


# --- 慶祝與回饋 -------------------------------------------------------------------

## 過關(AP10):不再攻擊;停下時歡呼。
func celebrate() -> void:
	if _downed or celebrating:
		return
	celebrating = true
	_dodge_counter_left = 0.0
	_resolve_companion_counter(&"cancelled")
	_publish_combat_readiness()
	_cancel_windup()
	_cheer_left = 0.0
	_cheer_count = 0
	CanineVoice.play(&"cheer", &"", -4.5)
	CombatFx.particles(self, &"heart", global_position + Vector2(0, -_frame_size.y * 0.6), false, true)


## 連擊里程碑(由 ComboTracker 呼叫):金毛身邊閃一下。
func celebrate_combo(_count: int) -> void:
	CombatFx.particles(self, &"sparkle", global_position + Vector2(0, -_frame_size.y * 0.3), false, true)
	CombatFx.ring(self, global_position, 4.0, 20.0, 0.3, Color(1.0, 0.92, 0.5, 0.8), 1.0)


func _on_level_completed(_level_id: StringName) -> void:
	celebrate()


func _on_leveled_up(_new_level: int) -> void:
	if not is_inside_tree() or _downed:
		return
	# 升級時腳下升起光柱,移動與戰鬥照常。
	var fx := CombatFx.particles(self, &"level_up_pillar", global_position + Vector2(0, _frame_size.y * 0.4), false, true)
	if fx != null:
		fx.process_mode = Node.PROCESS_MODE_ALWAYS


func _on_exp_collected(_amount: int) -> void:
	# 拾取經驗珠:輕震動,但有最短間隔,不會一直嗡嗡響。
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_pickup_haptic >= feel.pickup_haptic_interval:
		_last_pickup_haptic = now
		CombatFx.haptic(feel.haptic_pickup)
	if RoyalSynergies.has_synergy(GameState.active_tricks, &"volt_magnet"):
		_volt_magnet_orbs += 1
		if _volt_magnet_orbs >= 5:
			_volt_magnet_orbs = 0
			var foe := _nearest_enemy(72.0)
			if foe != null:
				_trigger_synergy_proc(&"volt_magnet", foe.global_position, Color("85e8ff"), 26.0, 0.55)


# --- 找敵人 ---------------------------------------------------------------------

func _has_enemies() -> bool:
	for node in get_tree().get_nodes_in_group(ENEMY_GROUP):
		if _is_valid_target(node as Node2D):
			return true
	return false


func _nearest_enemy(max_distance: float, aim := Vector2.ZERO) -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	for node in get_tree().get_nodes_in_group(ENEMY_GROUP):
		var enemy := node as Node2D
		if not _is_valid_target(enemy):
			continue
		var d := global_position.distance_to(enemy.global_position) - _radius_of(enemy)
		if d > max_distance:
			continue
		if aim != Vector2.ZERO and aim.dot(global_position.direction_to(enemy.global_position)) < cos(deg_to_rad(tuning.ultimate_aim_cone_degrees)):
			continue
		# v2.6:變成石頭的石像鬼打不動,附近有別的敵人時先打別的。
		if enemy.has_method(&"is_stone") and bool(enemy.call(&"is_stone")):
			d += tuning.stone_target_penalty
		# v2.7:提燈鬼火會幫敵人回復,範圍內有它就先打它。
		if enemy.has_method(&"is_priority_target") and bool(enemy.call(&"is_priority_target")):
			d -= tuning.priority_target_bonus
		if d < best_distance:
			best = enemy
			best_distance = d
	return best


func _enemies_in_radius(radius: float) -> Array[Node2D]:
	var result: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group(ENEMY_GROUP):
		var enemy := node as Node2D
		if _is_valid_target(enemy) and global_position.distance_to(enemy.global_position) - _radius_of(enemy) <= radius:
			result.append(enemy)
	return result


func _enemies_in_sector(attack_range: float, half_angle: float) -> Array[Node2D]:
	var result: Array[Node2D] = []
	var dir := facing.normalized()
	for node in get_tree().get_nodes_in_group(ENEMY_GROUP):
		var enemy := node as Node2D
		if not _is_valid_target(enemy):
			continue
		var r := _radius_of(enemy)
		if CombatMath.in_sector(global_position, dir, enemy.global_position, attack_range + r, half_angle,
				tuning.close_hit_distance + r):
			result.append(enemy)
	return result


## 參數用 Variant:敵人可能已被釋放(場地 clear() 時);已釋放的物件傳給有物件型別的參數會出錯。
func _is_valid_target(target: Variant) -> bool:
	if not is_instance_valid(target):
		return false
	var enemy := target as Node2D
	if enemy == null or not enemy.is_inside_tree() or not enemy.is_in_group(ENEMY_GROUP):
		return false
	return not enemy.has_method(&"is_targetable") or bool(enemy.call(&"is_targetable"))


static func _radius_of(node: Node) -> float:
	var r: Variant = node.get(&"body_radius")
	return float(r) if r != null else 6.0


func _face_toward(point: Vector2) -> void:
	var dir := point - global_position
	if dir.length() > 0.5:
		facing = dir.normalized()


# --- 表現 -----------------------------------------------------------------------

func _tick_feedback(delta: float) -> void:
	if invuln_left > 0.0:
		invuln_left = maxf(0.0, invuln_left - delta)
	if _blink_left > 0.0:
		_blink_left = maxf(0.0, _blink_left - delta)
		sprite.visible = ControlsConfig.reduce_flashes() or _blink_left <= 0.0 or int(_blink_left / tuning.blink_interval) % 2 == 0
	elif not sprite.visible:
		sprite.visible = true


func _clear_stride() -> void:
	stride_direction = Vector2.ZERO
	stride_cycle = 0.0
	stride_moving = false
	stride_settle_left = 0.0


func _update_stride(step: Vector2, delta: float, running: bool, action: bool) -> void:
	if action:
		_clear_stride()
		return
	var distance := step.length()
	if distance > 0.0001:
		var direction := step / distance
		# Land on the nearest contact before changing the leading foot in a reversal.
		if not stride_moving or direction.dot(stride_direction) < -0.5:
			stride_cycle = roundf(stride_cycle * 2.0) * 0.5
		stride_cycle = fposmod(stride_cycle + distance / _stride_length, 1.0)
		stride_direction = direction
		stride_moving = true
		stride_settle_left = 0.0
	else:
		if stride_moving:
			# About one quarter of a normal stride to transfer weight to both feet.
			stride_settle_left = _stride_length / loadout.stats.move_speed * 0.25
		else:
			stride_settle_left = maxf(0.0, stride_settle_left - delta)
		stride_moving = false
		if running and stride_direction == Vector2.ZERO:
			# An actor spawned against a wall can meet the boundary on its very first step.
			stride_direction = facing


func _update_visuals(delta: float, ground_step: Vector2) -> void:
	_hurt_anim_left = maxf(0.0, _hurt_anim_left - delta)
	_attack_anim_left = maxf(0.0, _attack_anim_left - delta)
	if absf(facing.x) > 0.05:
		sprite.flip_h = facing.x < 0.0
	var running := velocity.length() > 4.0 and _hurt_anim_left <= 0.0 and _windup_left < 0.0 and _attack_anim_left <= 0.0
	var spinning := _spin_left > 0.0
	var action := _hurt_anim_left > 0.0 or _windup_left >= 0.0 or _attack_anim_left > 0.0 or spinning or celebrating
	_update_stride(ground_step, delta, running, action)
	# 蓄力時維持壓扁的姿勢,其他時候慢慢回復原狀。
	if _windup_left < 0.0:
		sprite.scale = sprite.scale.move_toward(Vector2.ONE, delta * 2.5)
		var offset := Vector2.ZERO
		if running and _hop_left <= 0.0:
			_run_time += delta
		if _hop_left > 0.0:
			_hop_left = maxf(0.0, _hop_left - delta)
			offset = Vector2(0, -3.0 * sin(PI * _hop_left / HOP_TIME))
		elif spinning and running:
			offset.y = -absf(sin(_run_time * 12.0)) * feel.run_bob
		elif stride_moving:
			# The painted airborne poses already provide lift. Ease the body through the two contacts.
			offset.y = -0.5 * feel.run_bob * pow(sin(TAU * stride_cycle), 2)
		if _hop_left > 0.0 or stride_moving or (spinning and running):
			sprite.position = offset
		else:
			sprite.position = sprite.position.move_toward(offset, delta * 30.0)
	# 跑步時身體往前傾(斜切,像素圖不會變糊)。
	var lean := 0.0
	if spinning and running:
		lean = -feel.run_lean * signf(facing.x) if absf(facing.x) > 0.05 else 0.0
	elif stride_moving:
		# Partial input leans less. A reversal keeps its weight in the direction still being travelled.
		lean = -feel.run_lean * clampf(ground_step.x / maxf(loadout.stats.move_speed * delta, 0.0001), -1.0, 1.0)
	sprite.skew = move_toward(sprite.skew, lean, delta * 3.0)
	if _spin_left > 0.0:
		_spin_left = maxf(0.0, _spin_left - delta)
		sprite.rotation = TAU * (1.0 - _spin_left / maxf(_spin_total, 0.001)) * (-1.0 if sprite.flip_h else 1.0)
	elif sprite.rotation != 0.0:
		sprite.rotation = 0.0

	if _hurt_anim_left > 0.0:
		_play(&"hurt")
	elif _windup_left >= 0.0 or _attack_anim_left > 0.0:
		pass
	elif running:
		_play(&"run")
		_footstep_timer -= delta * (2.0 if abilities.is_zooming() else 1.0)
		if _footstep_timer <= 0.0:
			_footstep_timer = tuning.footstep_interval
			if stride_moving or _spin_left > 0.0:
				CombatFx.particles(self, &"footstep_dust", global_position + Vector2(-facing.x * 3.0, _frame_size.y * 0.4), true)
				var arena := get_tree().get_first_node_in_group(CombatArena.ARENA_GROUP)
				if arena != null and arena.has_method(&"stamp_paw"):
					arena.call(&"stamp_paw", global_position, facing)
	elif celebrating:
		_cheer(delta)
	else:
		_run_time = 0.0
		_play(&"idle")


## 歡呼:有 victory 動畫就播;沒有的話原地跳一跳(每跳兩下停一下),偶爾冒愛心。
func _cheer(delta: float) -> void:
	var frames := sprite.sprite_frames
	if frames != null and frames.has_animation(&"victory"):
		_play(&"victory")
		return
	_play(&"idle")
	_cheer_left -= delta
	if _cheer_left <= 0.0:
		_cheer_count += 1
		_cheer_left = CHEER_HOP_TIME * (1.0 if _cheer_count % 3 != 0 else 2.2)
		if _cheer_count % 3 != 0:
			_hop_left = HOP_TIME * 1.3
			sprite.scale = Vector2(0.9, 1.12)
			if _cheer_count % 3 == 1:
				CombatFx.particles(self, &"heart", global_position + Vector2(0, -_frame_size.y * 0.6))


func _go_down() -> void:
	_clear_stride()
	_downed = true
	_dodge_counter_left = 0.0
	_resolve_companion_counter(&"cancelled")
	_publish_combat_readiness()
	_cancel_pounce()
	_dash_left = 0.0
	_dash_invuln_left = 0.0
	_flop_left = -1.0
	_wake_left = -1.0
	invuln_left = 0.0
	_blink_left = 0.0
	_windup_left = -1.0
	_ult_left = -1.0
	_end_ultimate_guide()
	_hitstop_left = 0.0
	z_index = 0
	velocity = Vector2.ZERO
	sprite.visible = true
	sprite.scale = Vector2.ONE
	sprite.position = Vector2.ZERO
	sprite.rotation = 0.0
	sprite.skew = 0.0
	sprite.speed_scale = 1.0
	if joystick != null:
		joystick.enabled = false
	_play(&"sleep")
	CanineVoice.play(&"sleepy", &"", -5.0)
	_dizzy = CombatFx.attach(self, &"dizzy_stars", Vector2(0, -_frame_size.y * 0.55))
	EventBus.player_downed.emit()


func _play(anim: StringName, restart: bool = false) -> void:
	var frames := sprite.sprite_frames
	if frames == null or not frames.has_animation(anim):
		return
	if sprite.animation != anim or restart:
		sprite.play(anim)
		if restart:
			sprite.set_frame_and_progress(0, 0.0)
	elif not sprite.is_playing() and frames.get_animation_loop(anim):
		sprite.play(anim)


func _sprite_size() -> Vector2:
	var frames := sprite.sprite_frames
	if frames != null and frames.has_animation(&"idle") and frames.get_frame_count(&"idle") > 0:
		return frames.get_frame_texture(&"idle", 0).get_size()
	return Vector2(24, 24)


func _emit_vigor() -> void:
	EventBus.vigor_changed.emit(GameState.vigor, GameState.player_stats.max_vigor)


func _emit_loyalty() -> void:
	EventBus.loyalty_changed.emit(loyalty, tuning.loyalty_max)


func _draw() -> void:
	# 腳下的影子,讓位置一眼看得清楚。
	var w := _frame_size.x * 0.32
	var foot := Vector2(0, _frame_size.y * 0.42)
	# Subtle melee reach ring while stationary with enemies present so players instantly read strike range.
	if loadout != null and loadout.id == &"knight" and not _downed and not celebrating and velocity.length() < 6.0 and is_inside_tree() and _has_enemies():
		var reach := character_behavior.reach(GameState.player_stats.attack_range) if character_behavior != null else GameState.player_stats.attack_range
		var in_reach := _nearest_enemy(reach) != null
		var ring_col := Color("ffe39b", 0.34 if in_reach else 0.16)
		draw_arc(foot, reach, 0.0, TAU, 32, ring_col, 1.0 if in_reach else 0.75, true)
	draw_set_transform(foot, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, w, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO)
	if not _downed and _equipped_skin_id != "default":
		_draw_wardrobe_aura(foot)
	if not _downed and _perfect_dodge_flash > 0.0:
		var ratio := clampf(_perfect_dodge_flash / 0.28, 0.0, 1.0)
		draw_arc(Vector2(0, -2), 14.0 + (1.0 - ratio) * 7.0, 0.0, TAU, 28, Color(1.0, 0.90, 0.48, 0.85 * ratio), 1.8, true)
	if loadout != null and loadout.id == &"archer" and not _downed and not celebrating and focus_fraction() > 0.02:
		draw_arc(foot, 7.0, -PI * 0.5, -PI * 0.5 + TAU * focus_fraction(), 24, loadout.accent, 1.2, true)
	# 暴衝、打滾與主動閃避:身後的速度線。
	if (abilities != null and (abilities.is_zooming() or abilities.roll.is_rolling()) or _dash_left > 0.0) and velocity.length() > 4.0:
		var back := -velocity.normalized()
		var side := Vector2(-back.y, back.x)
		var c := Color(0.84, 0.98, 1.0, 0.9) if _dash_left > 0.0 else (Color(0.75, 0.95, 1.0, 0.75) if abilities != null and abilities.is_zooming() else Color(1, 1, 1, 0.6))
		for k: int in [-1, 1]:
			var start := (back * 7.0 + side * 3.0 * float(k)).round()
			draw_line(start, start + (back * (7.0 if _dash_left > 0.0 else 5.0)).round(), c, 1.2 if _dash_left > 0.0 else 1.0)


func _draw_wardrobe_aura(foot: Vector2) -> void:
	var accent := WardrobeService.accent_color(_equipped_skin_id)
	var t := _skin_fx_time
	draw_set_transform(foot, 0.0, Vector2(1.0, 0.45))
	draw_arc(Vector2.ZERO, _frame_size.x * 0.46, 0.0, TAU, 24, Color(accent, 0.52 + 0.14 * sin(t * 3.2)), 1.2, true)
	draw_set_transform(Vector2.ZERO)
	if _equipped_skin_id == "sakura_samurai":
		for i in 5:
			var phase := fposmod(t * 0.55 + float(i) * 0.2, 1.0)
			var ang := t * 1.4 + float(i) * (TAU / 5.0)
			var px := cos(ang) * (8.0 + phase * 6.0)
			var py := foot.y - 2.0 - (1.0 - phase) * 14.0 + sin(t * 2.5 + float(i)) * 1.5
			var alpha := sin(phase * PI) * 0.88
			var p := Vector2(px, py)
			draw_circle(p, 1.35, Color(1.0, 0.72, 0.84, alpha))
			draw_circle(p + Vector2(0.8, -0.5), 0.95, Color(1.0, 0.90, 0.95, alpha * 0.9))
	elif _equipped_skin_id == "royal_coronation":
		for i in 4:
			var ang := t * 1.6 + float(i) * (TAU * 0.25)
			var px := cos(ang) * 9.5
			var py := foot.y - 6.0 - sin(ang * 0.5) * 5.0 - float(i % 2) * 3.0
			var alpha := 0.55 + 0.35 * sin(t * 4.0 + float(i) * 1.7)
			draw_circle(Vector2(px, py), 1.3, Color(1.0, 0.88, 0.44, alpha))
	elif _equipped_skin_id == "starlight_astral":
		for i in 5:
			var ang := t * 1.25 + float(i) * (TAU / 5.0)
			var px := cos(ang) * 10.5
			var py := foot.y - 7.0 + sin(ang * 2.0) * 4.5
			var pulse := 0.45 + 0.45 * sin(t * 4.5 + float(i) * 1.3)
			var c := Color(0.66, 0.88, 1.0, pulse)
			var p := Vector2(px, py)
			draw_line(p + Vector2(-2.0, 0.0), p + Vector2(2.0, 0.0), c, 0.9)
			draw_line(p + Vector2(0.0, -2.0), p + Vector2(0.0, 2.0), c, 0.9)


## The position cue has served its purpose once the hero commits the counter.
func _spend_dodge_counter() -> bool:
	if _dodge_counter_left <= 0.0:
		return false
	_dodge_counter_left = 0.0
	if is_instance_valid(_dash_bubble):
		_dash_bubble.hide()
	return true


func _fire_projectile() -> void:
	_windup_left = -1.0
	if not _is_valid_target(_attack_target):
		_attack_target = _nearest_enemy(GameState.player_stats.attack_range)
	if _attack_target == null:
		_play(&"idle")
		return
	_face_toward(_attack_target.global_position)
	_attack_target = null
	var mult := loadout.focus_mult if loadout.focus_time > 0.0 and _focus_elapsed >= loadout.focus_time else 1.0
	HeroProjectile.launch(self, facing, mult, false, _spend_dodge_counter())
	swing_count += 1
	last_swing_hits = 0
	last_swing_damage = 0
	_attack_cooldown = maxf(0.0, GameState.player_stats.attack_interval * float(_rt_spec().get("attack_cd_mult", 1.0)) - loadout.windup)
	_attack_anim_left = tuning.attack_anim_time
	sprite.play(&"attack")
	sprite.scale = Vector2(0.96, 1.04)
	Sfx.play(&"magic" if loadout.id == &"mage" else &"arrow_shot", -5.0)


func projectile_impact_damage(mult: float, is_ultimate: bool) -> int:
	if not is_ultimate:
		mult *= abilities.on_swing_landed() * _consume_attack_charge()
		if rng.randf() < crit_chance():
			mult *= ability_tuning.crit_multiplier
			crit_count += 1
	return CombatMath.player_damage(GameState.player_stats, GameState.next_level_bonus, mult)


func _ranged_ultimate_point() -> Vector2:
	var reach := GameState.player_stats.attack_range
	var stick := get_move_input()
	var aim := stick.normalized() if stick.length() >= tuning.ultimate_aim_threshold else Vector2.ZERO
	if aim != Vector2.ZERO and loadout.id == &"archer":
		return global_position + aim * reach
	var target := _nearest_enemy(reach, aim)
	if target != null:
		return target.global_position
	if loadout.id == &"mage":
		return CombatMath.clamp_to_arena(global_position + aim * reach, 0.0)
	return global_position + facing.normalized() * reach


func _update_cast_guide() -> void:
	if loadout.id == &"knight" or not is_instance_valid(_ult_overlay):
		return
	var point := _ranged_ultimate_point()
	var direction := global_position.direction_to(point)
	_ult_overlay.aim_point = point
	_ult_overlay.charge_facing = direction if direction != Vector2.ZERO else facing
	_ult_overlay.aim_loadout = loadout
	_ult_overlay.aim_reach = GameState.player_stats.attack_range


func _class_ultimate() -> Vector2:
	var center := _ranged_ultimate_point()
	_face_toward(center)
	var season_ult := float(EndlessSeason.active_mutator().get("ult_damage_mult", 1.0)) if GameState.mode == &"endless" else 1.0
	if loadout.id == &"archer":
		UltimateImprint.place(self, UltimateArt.active_role(), global_position, 23.0, facing)
		for i in loadout.ultimate_projectiles:
			var angle := loadout.ultimate_arrow_angle(i)
			HeroProjectile.launch(self, facing.rotated(angle), loadout.ultimate_mult * season_ult, true)
		return global_position
	var damage := projectile_impact_damage(loadout.ultimate_mult * season_ult, true)
	if not ControlsConfig.reduce_flashes():
		CombatFx.ring(self, center, 6.0, loadout.ultimate_radius, 0.5, loadout.accent, 1.5, true)
	UltimateImprint.place(self, UltimateArt.active_role(), center, loadout.ultimate_radius, facing)
	for enemy in get_tree().get_nodes_in_group(ENEMY_GROUP):
		if _is_valid_target(enemy) and center.distance_to(enemy.global_position) - _radius_of(enemy) <= loadout.ultimate_radius:
			_strike(enemy, damage, tuning.ultimate_knockback_speed * 0.5, DamageNumber.Style.ULTIMATE)
	return center


func focus_fraction() -> float:
	return clampf(_focus_elapsed / loadout.focus_time, 0.0, 1.0) if loadout.focus_time > 0.0 else 0.0


func _on_equipment_block(at: Vector2) -> void:
	if _downed or celebrating or global_position.distance_to(at) > equipment_combat.rules.synergy_radius:
		return
	if equipment_combat.companion_block():
		CombatFx.ring(self, global_position, 3.0, 20.0, 0.3, Color("edce75"), 1.5)
		Sfx.play(&"pickup", -6.0)

func _on_equipment_wave(_index: int) -> void:
	heal(roundi(GameState.player_stats.max_vigor * minf(0.08, float(equipment_combat.effects.get("wave_heal", 0.0)))))
	if KingdomTrials.is_trial_active():
		var flat := int(KingdomTrials.active_modifiers().get("wave_heal_flat", 0))
		if flat > 0:
			heal(flat)


func _on_companion_counter(bonus: float) -> void:
	if not _downed and not celebrating:
		guard_chances += 1
		equipment_combat.charge(bonus) # Strongest charge wins; fire/wind/pack cannot multiply it.
		_companion_counter_pending = true
		_publish_combat_readiness()
		CombatFx.ring(self, global_position, 3.0, 18.0, 0.3, Color("edce75"), 1.5)
		CombatFx.light(self, global_position, 26.0, Color("edce75"), 0.4, 0.7)
		Haptics.play_pattern(&"guard_counter")


# Charge feedback uses the same combat clock and consumption points as damage.
func _consume_attack_charge() -> float:
	var charged := equipment_combat.charged_left > 0.0
	var multiplier := equipment_combat.consume_attack()
	_resolve_companion_counter(&"used" if charged else &"expired")
	_publish_combat_readiness()
	return multiplier


func _resolve_companion_counter(result: StringName) -> void:
	if not _companion_counter_pending:
		return
	_companion_counter_pending = false
	if result == &"used":
		guard_followups += 1
	EventBus.companion_counter_resolved.emit(result)


func _refresh_combat_readiness() -> void:
	_combat_readiness_key = ""
	_tactics_key = ""
	_publish_combat_readiness()


func _publish_combat_readiness() -> void:
	# Detached previous-stage actors can await queue_free while new HUDs request state.
	if not is_inside_tree() or is_queued_for_deletion():
		return
	_publish_tactics()
	if _companion_counter_pending and equipment_combat.charged_left <= 0.0:
		_resolve_companion_counter(&"expired")
	var state: StringName = &"idle"
	var remaining := equipment_combat.charged_left
	var bonus := equipment_combat.charge_bonus
	if _downed or celebrating:
		state = &"unavailable"
		remaining = 0.0
		bonus = 0.0
	elif remaining > 0.0:
		if _ult_left >= 0.0 or _hitstop_left > 0.0 or _flop_left >= 0.0 or _wake_left >= 0.0:
			state = &"busy"
		elif get_move_input() != Vector2.ZERO:
			state = &"moving" if _nearest_enemy(_normal_attack_reach()) != null else &"out_of_range"
		elif _windup_left >= 0.0:
			state = &"windup"
		elif _attack_cooldown > 0.0:
			state = &"recovering"
		elif _nearest_enemy(_normal_attack_reach()) == null:
			state = &"out_of_range"
		else:
			state = &"ready"
	var key := "%s:%d:%d" % [state, ceili(remaining * 10.0), roundi(bonus * 100.0)]
	if key != _combat_readiness_key:
		_combat_readiness_key = key
		EventBus.player_combat_readiness.emit(state, remaining, bonus)


## Read-only combat snapshot; shared by the HUD and behavioural regression checks.
func tactics_status() -> Dictionary:
	var phase: StringName = &"ready"
	var busy := _ult_left >= 0.0 or _hitstop_left > 0.0 or _flop_left >= 0.0 or _wake_left >= 0.0 or _pounce_left >= 0.0
	var moving := get_move_input() != Vector2.ZERO
	var counter_left := equipment_combat.charged_left if _companion_counter_pending else 0.0
	if _downed or celebrating:
		phase = &"unavailable"
	elif busy:
		phase = &"busy"
	elif moving:
		phase = &"moving"
	elif _windup_left >= 0.0:
		phase = &"windup"
	elif _attack_cooldown > 0.0:
		phase = &"recovering"
	elif _nearest_enemy(_normal_attack_reach()) == null:
		phase = &"out_of_range" if _has_enemies() else &"waiting"
	var roll := abilities.roll
	var roll_state: StringName = &"absent"
	if roll.is_active():
		roll_state = &"rolling" if roll.is_rolling() else (&"cooldown" if roll.cooldown_left > 0.0 else (&"busy" if busy else (&"moving" if moving else &"ready")))
	var fraction := 0.0 if moving or phase == &"unavailable" else focus_fraction()
	var warnings := Vector2i.ZERO
	if phase != &"unavailable" and is_inside_tree() and not is_queued_for_deletion():
		warnings = AttackTelegraph.warning_counts(get_tree(), global_position, tuning.body_radius)

	return {"counter_key": _counter_instruction(phase, warnings.x) if counter_left > 0.0 else "", "counter_left": counter_left, "counter_window": equipment_combat.rules.synergy_window,
		"hero": loadout.id, "phase": phase, "focus": fraction,
		"character": character_behavior.status() if character_behavior != null else {},
		"warning_count": warnings.x, "locked_warning_count": warnings.y,
		"focus_bonus": loadout.focus_mult, "focus_seconds": loadout.focus_time,
		"roll": roll_state, "roll_left": roll.cooldown_left, "roll_total": roll.cooldown(),
		"roll_active_left": roll.roll_left, "roll_duration": roll.roll_time(),
		"dash_left": maxf(0.0, _dash_cooldown), "dash_total": dash_cooldown_total(), "dash_active": _dash_left > 0.0,
		"attack_left": maxf(0.0, _attack_cooldown), "attack_total": maxf(0.001, GameState.player_stats.attack_interval - loadout.windup)}


# Instructions use the same reach, target radius and exclusions as ordinary windup.
func _counter_instruction(phase: StringName, warnings: int) -> String:
	if warnings > 0 or _dash_left > 0.0 or abilities.roll.is_rolling():
		return ""
	match phase:
		&"out_of_range": return "UI_COUNTER_APPROACH"
		&"ready", &"windup": return "UI_COUNTER_STRIKING"
		&"moving", &"recovering":
			if _nearest_enemy(_normal_attack_reach()) == null:
				return "UI_COUNTER_APPROACH" if _has_enemies() else ""
			if _attack_cooldown > 0.0:
				return "UI_COUNTER_RECOVER"
			return "UI_COUNTER_STOP"
	return ""


## A padded visibility check for one optional card. It does not advance combat
## or change the separate, body-only threat count used by the tactical HUD.
func _observe_guard_success_context(warning_padding: float) -> void:
	if not is_inside_tree() or is_queued_for_deletion() or _downed or celebrating:
		return
	var nearby := AttackTelegraph.warning_counts(get_tree(), global_position,
			tuning.body_radius + maxf(0.0, warning_padding)).x > 0
	EventBus.guard_success_context_observed.emit(nearby, joystick != null and joystick.is_active())


# Enemy AI can create, lock or cancel a mark after the player's physics update.
# Refresh the readout before drawing, without resolving counters or ticking combat.
func _sync_late_warnings() -> void:
	if not is_inside_tree() or is_queued_for_deletion() or _downed or celebrating:
		return
	if _published_warnings == Vector2i.ZERO and not get_tree().has_group(&"attack_warnings"):
		return
	if _published_warnings != AttackTelegraph.warning_counts(get_tree(), global_position, tuning.body_radius):
		_publish_tactics()


func _publish_tactics() -> void:
	if not is_inside_tree() or is_queued_for_deletion() or abilities == null or loadout == null:
		return
	var status := tactics_status()
	_published_warnings = Vector2i(status.warning_count, status.locked_warning_count)
	var key := "%s:%s:%d:%s:%d:%d:%d:%s:%d:%d:%d:%s" % [status.hero, status.phase, roundi(float(status.focus) * 20.0),
		status.roll, ceili(float(status.roll_left) * 10.0), ceili(float(status.roll_active_left) * 10.0), ceili(float(status.attack_left) * 10.0), float(status.focus) >= 1.0,
		status.warning_count, status.locked_warning_count, ceili(float(status.dash_left) * 10.0), bool(status.dash_active)]
	if status.counter_key != "":
		key += ":%s:%d" % [status.counter_key, ceili(float(status.counter_left) * 10.0)]
	var character: Dictionary = status.get("character", {})
	if not character.is_empty():
		key += ":%s:%d" % [character.key, roundi(float(character.fraction) * 20.0)]
	if key != _tactics_key:
		_tactics_key = key
		EventBus.player_tactics_changed.emit(status)


# --- v1.2 Royal Synergies & Elemental Resonance Combat Procs ---

func _record_synergy(id: StringName) -> void:
	synergy_triggers[id] = int(synergy_triggers.get(id, 0)) + 1
	GameCenterService.unlock("synergy_spark")
	KingdomTrials.record_discovered_synergy(id)


func _trigger_synergy_proc(id: StringName, origin: Vector2, color: Color, radius: float, dmg_mult: float) -> void:
	if _downed or not is_inside_tree():
		return
	var syn_scale := 1.0 + (float(KingdomTrials.active_modifiers().get("synergy_mult", 0.0)) if KingdomTrials.is_trial_active() else 0.0)
	var dmg := ability_base_damage(dmg_mult * syn_scale)
	var hit_any := false
	for node in get_tree().get_nodes_in_group(ENEMY_GROUP):
		var enemy := node as Node2D
		if _is_valid_target(enemy) and origin.distance_to(enemy.global_position) - _radius_of(enemy) <= radius:
			ability_hit(enemy, dmg, 0.0, false)
			hit_any = true
	if hit_any or id == &"cyclone_counter" or id == &"tempest_trail":
		_record_synergy(id)
		if not ControlsConfig.reduce_flashes():
			CombatFx.ring(self, origin, 4.0, radius, 0.30, color, 1.6, true)


func trigger_comet_quake(contact: Vector2) -> void:
	if RoyalSynergies.has_synergy(GameState.active_tricks, &"comet_quake"):
		_trigger_synergy_proc(&"comet_quake", contact, Color("ffba6b"), 32.0, 0.55)


func trigger_sanctuary_star() -> void:
	_sanctuary_star_hits += 1
	if _sanctuary_star_hits >= 3:
		_sanctuary_star_hits = 0
		heal(2)
		_record_synergy(&"sanctuary_star")
		if not ControlsConfig.reduce_flashes():
			CombatFx.ring(self, global_position, 3.0, 22.0, 0.32, Color("ffd980"), 1.3, true)


func trigger_tailwind_blessing() -> void:
	add_loyalty(3.0)
	_record_synergy(&"tailwind_blessing")


func _maybe_trigger_earth_thorns() -> void:
	var proc := RoyalSynergies.active_element_proc(GameState.run_equipment, GameState.equipment_identity())
	var thorns_flat := int(KingdomTrials.active_modifiers().get("thorns_flat", 0)) if KingdomTrials.is_trial_active() else 0
	if proc.get("element", "") != "earth" and thorns_flat <= 0:
		return
	if _elem_proc_cd > 0.0 or not is_inside_tree():
		return
	_elem_proc_cd = float(proc.get("cooldown", 2.0))
	var radius := float(proc.get("radius", 42.0))
	var dmg := maxi(thorns_flat, ability_base_damage(float(proc.get("damage_mult", 0.55))) if proc.get("element", "") == "earth" else thorns_flat)
	for enemy in _enemies_in_radius(radius):
		ability_hit(enemy, dmg, 40.0, false)
	if proc.get("element", "") == "earth":
		synergy_triggers[&"bastion_thorns"] = int(synergy_triggers.get(&"bastion_thorns", 0)) + 1
	if not ControlsConfig.reduce_flashes():
		CombatFx.ring(self, global_position, 5.0, radius, 0.32, Color("d4a46a"), 1.8, true)


func _maybe_trigger_water_renewal() -> void:
	var proc := RoyalSynergies.active_element_proc(GameState.run_equipment, GameState.equipment_identity())
	if proc.get("element", "") != "water":
		return
	var amount := maxi(1, roundi(float(GameState.player_stats.max_vigor) * float(proc.get("heal_ratio", 0.04))))
	heal(amount)
	synergy_triggers[&"tidal_renewal"] = int(synergy_triggers.get(&"tidal_renewal", 0)) + 1
	if is_inside_tree() and not ControlsConfig.reduce_flashes():
		CombatFx.ring(self, global_position, 4.0, float(proc.get("radius", 40.0)), 0.36, Color("7ad7ff"), 1.5, true)


func _maybe_trigger_fire_solar_flare(at: Vector2) -> void:
	var proc := RoyalSynergies.active_element_proc(GameState.run_equipment, GameState.equipment_identity())
	if proc.get("element", "") != "fire" or _elem_proc_cd > 0.0 or not is_inside_tree():
		return
	_elem_proc_cd = float(proc.get("cooldown", 1.6))
	var radius := float(proc.get("radius", 34.0))
	var dmg := ability_base_damage(float(proc.get("damage_mult", 0.45)))
	for node in get_tree().get_nodes_in_group(ENEMY_GROUP):
		var enemy := node as Node2D
		if _is_valid_target(enemy) and at.distance_to(enemy.global_position) - _radius_of(enemy) <= radius:
			ability_hit(enemy, dmg, 0.0, false)
	synergy_triggers[&"solar_flare"] = int(synergy_triggers.get(&"solar_flare", 0)) + 1
	if not ControlsConfig.reduce_flashes():
		CombatFx.ring(self, at, 3.0, radius, 0.28, Color("ff8c52"), 1.7, true)


func _maybe_trigger_wind_tempest_step() -> void:
	var proc := RoyalSynergies.active_element_proc(GameState.run_equipment, GameState.equipment_identity())
	if proc.get("element", "") != "wind":
		return
	_dash_cooldown *= (1.0 - float(proc.get("dash_cd_refund", 0.45)))
	var radius := float(proc.get("radius", 42.0))
	var dmg := ability_base_damage(float(proc.get("damage_mult", 0.40)))
	for enemy in _enemies_in_radius(radius):
		ability_hit(enemy, dmg, 55.0, false)
	synergy_triggers[&"tempest_step"] = int(synergy_triggers.get(&"tempest_step", 0)) + 1
	if is_inside_tree() and not ControlsConfig.reduce_flashes():
		CombatFx.ring(self, global_position, 4.0, radius, 0.30, Color("82f2ce"), 1.6, true)
