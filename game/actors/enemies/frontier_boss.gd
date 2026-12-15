class_name FrontierBoss
extends BossBase
## 「邊境討伐」四隻頭目(鴉王、月狼王、水母女皇、蒼焰蜥王)的共同骨架。
##
## 節奏固定:出場 → 走位 → 預警 → 出招 → 喘息 → 走位……;半血時怒吼(無敵),之後換成第二階段的招式表。
## 招式按表輪流出,不是亂數抽,所以玩家可以記住順序;每一招都有預警圖形,預警填滿才出手。
## 子類別只需要回答三件事:招式表(_move_cycle)、這一招怎樣預警(_prepare)、預警結束時怎樣出手(_release)。
## 共同的頭目行為(血條、第二階段、倒下演出、召喚)在 BossBase;數值在場景的屬性欄與 data/enemies/*.tres。
##
## 倒下:化成一陣光點與碎片跑掉(可愛表現,不是受傷);叫來的小怪一起散掉。

enum Mode { INTRO, ROAM, TELL, ACT, REST, ROAR }

@export_group("節奏")
@export var intro_time: float = 0.9
@export var first_move_time: float = 1.1         ## 開打後過多久出第一招
@export var move_interval: float = 1.5           ## 兩招之間的走位秒數(× 難度)
@export var rest_time: float = 0.8               ## 出招後的喘息秒數(× 難度),這時是反擊的空檔
@export var roar_time: float = 1.0               ## 半血怒吼秒數(無敵)
@export_group("走位")
@export var keep_min: float = 44.0               ## 離目標比這個近就退開
@export var keep_max: float = 78.0               ## 離目標比這個遠就靠近
@export var strafe_mult: float = 0.55            ## 在距離內繞圈時的速度倍數
@export var hover_height: float = 0.0            ## 身體離地多高(水母);影子留在地上
@export var art_lift: float = 0.0                ## 圖往上抬多少,讓判定圈落在身體中間(腳底在圓心下方約 28)
@export_group("演出")
@export var aura_color: Color = Color(1, 1, 1)   ## 怒吼的光圈、第二階段的光、倒下時的光點
@export var scatter_kind: BitsScatter.Kind = BitsScatter.Kind.MIST
@export var scatter_colors: Array[Color] = [Color(1, 1, 1, 0.9)]
@export var roar_sfx: StringName = &"boss_roar"

var mode: Mode = Mode.INTRO
var move: StringName = &""                       ## 正在預警或出手的招式
var moves_done: int = 0

var _mode_left: float = 0.0
var _tell_total: float = 1.0
var _cycle_index: int = 0
var _steps_left: int = 0                         ## 連續技還剩幾下(每一下各有自己的預警)
var _marks: Array[AttackTelegraph] = []
var _hazards: Array[Node] = []                   ## 已經丟出去、還沒落地的東西(倒下時一起消失)
var _strafe_sign: float = 1.0
var _strafe_left: float = 0.0
var _ring_left: float = 0.0
# 衝撞(多隻頭目共用):沿預警線衝過去,身體碰到的角色受傷一次。
var _dash_dir: Vector2 = Vector2.RIGHT
var _dash_length: float = 0.0
var _dash_done: float = 0.0
var _dash_speed: float = 160.0
var _dash_width: float = 18.0
var _dash_damage: int = 0
var _dash_hit: Array[Node2D] = []


func _on_ready() -> void:
	if hover_height > 0.0:
		# 影子(BossPresence)認這兩個記號:身體飄起來,影子留在地面線上。
		set_meta(&"hover_height", hover_height)
		set_meta(&"art_lift", art_lift)
	if art_lift + hover_height > 0.0:
		_sprite_base_offset = Vector2(0, -art_lift - hover_height)
		if sprite != null:
			sprite.position = _sprite_base_offset


func _on_activated() -> void:
	super()
	mode = Mode.INTRO
	_mode_left = intro_time
	anim_state = &"attack"
	_roar(CombatFx.feel().trauma_boss_roar * 0.5)


func _is_enraging() -> bool:
	return mode == Mode.ROAR


func _ai(delta: float) -> void:
	if hover_height > 0.0 and sprite != null and mode != Mode.ROAR:
		_sprite_base_offset = Vector2(0, -art_lift - hover_height + sin(_age * 2.2) * 1.5)
		sprite.position = _sprite_base_offset
	_mode_left -= delta
	match mode:
		Mode.INTRO:
			desired_velocity = Vector2.ZERO
			if _mode_left <= 0.0:
				_go_roam(first_move_time)
		Mode.ROAM:
			_roam(delta)
			if _mode_left <= 0.0 and target != null:
				_begin_move(_next_move())
		Mode.TELL:
			desired_velocity = Vector2.ZERO
			anim_state = &"attack"
			var p := 1.0 - _mode_left / maxf(_tell_total, 0.001)
			for mark in _marks:
				if is_instance_valid(mark):
					mark.progress = p
			_tick_tell(delta, p)
			if _mode_left <= 0.0:
				_clear_marks()
				mode = Mode.ACT
				_mode_left = 0.0
				_release(move)
		Mode.ACT:
			if _tick_act(delta):
				_after_step()
		Mode.REST:
			desired_velocity = Vector2.ZERO
			anim_state = &"idle"
			if _mode_left <= 0.0:
				_go_roam(rest(move_interval))
		Mode.ROAR:
			desired_velocity = Vector2.ZERO
			anim_state = &"attack"
			if sprite != null:
				sprite.position = _sprite_base_offset + Vector2(sin(_mode_left * 70.0), 0).round()
			_ring_left -= delta
			if _ring_left <= 0.0:
				_ring_left = 0.3
				CombatFx.ring(self, global_position, 8.0, 46.0, 0.4, Color(aura_color, 0.75), 2.0)
			if _mode_left <= 0.0:
				if sprite != null:
					sprite.position = _sprite_base_offset
				_go_roam(rest(move_interval) * 0.6)


# --- 子類別要回答的三件事 ---------------------------------------------------------

## 這個階段的招式表(輪流出)。
func _move_cycle() -> Array[StringName]:
	return []


## 擺出預警(用 _add_mark),傳回預警秒數(還沒乘難度與階段)。連續技在這裡設定 _steps_left。
func _prepare(_move: StringName) -> float:
	return 0.8


## 預警填滿的那一刻:打人、丟東西,或用 _start_dash() 開始衝撞。
func _release(_move: StringName) -> void:
	pass


## 預警期間每一格(例如讓預警線跟著目標轉)。
func _tick_tell(_delta: float, _progress: float) -> void:
	pass


## 連續技的下一下:預設重新預警同一招。子類別可以改招。
func _prepare_next_step(current: StringName) -> float:
	return _prepare(current)


## 這一招放完後的喘息秒數(還沒乘難度)。
func _recover_time(_move: StringName) -> float:
	return rest_time


# --- 流程 -----------------------------------------------------------------------

func _go_roam(seconds: float) -> void:
	mode = Mode.ROAM
	move = &""
	_mode_left = seconds
	_steps_left = 0


func _next_move() -> StringName:
	var cycle := _move_cycle()
	if cycle.is_empty():
		return &""
	var picked: StringName = cycle[_cycle_index % cycle.size()]
	_cycle_index += 1
	return picked


func _begin_move(next: StringName) -> void:
	if next == &"":
		_go_roam(rest(move_interval))
		return
	_clear_marks()
	move = next
	moves_done += 1
	_steps_left = 0
	_enter_tell(_prepare(next))


func _enter_tell(base_seconds: float) -> void:
	mode = Mode.TELL
	_tell_total = _tell_time(base_seconds)
	_mode_left = _tell_total
	desired_velocity = Vector2.ZERO
	_play(&"attack", true)
	CombatFx.sfx(&"boss_warning", &"", -8.0)


func _after_step() -> void:
	if _steps_left > 0 and target != null:
		_steps_left -= 1
		_enter_tell(_prepare_next_step(move))
		return
	mode = Mode.REST
	_mode_left = rest(_recover_time(move))
	desired_velocity = Vector2.ZERO


## 出手中。傳回 true = 這一下結束。預設只處理衝撞;沒有衝撞的招式立刻結束。
func _tick_act(delta: float) -> bool:
	if _dash_length <= 0.0:
		desired_velocity = Vector2.ZERO
		return true
	var speed := scaled_speed(_dash_speed) * _speed_mult()
	desired_velocity = _dash_dir * speed
	anim_state = &"run"
	_dash_done += speed * delta
	for victim in victims():
		if not _dash_hit.has(victim) and global_position.distance_to(victim.global_position) <= _dash_width * 0.5 + radius_of(victim):
			_dash_hit.append(victim)
			CombatMath.deliver_damage(victim, _dash_damage, global_position)
	_tick_dash(delta)
	if _dash_done >= _dash_length or get_slide_collision_count() > 0:
		_dash_length = 0.0
		desired_velocity = Vector2.ZERO
		return true
	return false


## 衝撞途中每一格(例如沿路留下火苗)。
func _tick_dash(_delta: float) -> void:
	pass


# --- 走位 -----------------------------------------------------------------------

func _roam(delta: float) -> void:
	if target == null:
		desired_velocity = Vector2.ZERO
		anim_state = &"idle"
		return
	var to_target := target.global_position - global_position
	var dist := to_target.length()
	var toward := to_target / dist if dist > 0.5 else Vector2.DOWN
	if absf(toward.x) > 0.05:
		facing = Vector2(signf(toward.x), 0)
	_strafe_left -= delta
	if _strafe_left <= 0.0:
		_strafe_left = rng.randf_range(1.2, 2.2)
		_strafe_sign = -_strafe_sign
	var speed := data.move_speed * _speed_mult()
	if dist > keep_max:
		desired_velocity = toward * speed
	elif dist < keep_min:
		desired_velocity = -toward * speed * 0.8
	else:
		desired_velocity = toward.orthogonal() * _strafe_sign * speed * strafe_mult
	anim_state = &"run"


# --- 預警與出手的工具 --------------------------------------------------------------

func _add_mark(mark: AttackTelegraph, at: Vector2 = Vector2.INF) -> AttackTelegraph:
	add_child(mark)
	if at != Vector2.INF:
		mark.global_position = at
	_marks.append(mark)
	return mark


func _clear_marks() -> void:
	for mark in _marks:
		if is_instance_valid(mark):
			mark.queue_free()
	_marks.clear()


func _track(hazard: Node) -> void:
	if hazard != null:
		_hazards.append(hazard)


## 從自己到場地邊緣、沿 dir 最遠 max_length 的長度。
func _reach(dir: Vector2, max_length: float, margin: float = 2.0) -> float:
	return minf(max_length, CombatMath.distance_to_rect_edge(global_position, dir, Layout.ARENA_RECT.grow(-margin)))


## 朝目標的方向;沒有目標時沿著臉朝的方向。
func _aim() -> Vector2:
	if target != null:
		var to_target := target.global_position - global_position
		if to_target.length() > 0.5:
			return to_target.normalized()
	return facing if facing.length() > 0.1 else Vector2.DOWN


func _face(dir: Vector2) -> void:
	if absf(dir.x) > 0.05:
		facing = Vector2(signf(dir.x), 0)


## 沿一條線打一次(身體中心離線 width/2 以內的角色)。傳回打中幾個。
func _strike_line(from: Vector2, dir: Vector2, length: float, width: float, damage: int) -> int:
	var hits := 0
	var end := from + dir * length
	for victim in victims():
		if EnemyProjectile.segment_distance(from, end, victim.global_position) <= width * 0.5 + radius_of(victim):
			CombatMath.deliver_damage(victim, damage, from)
			hits += 1
	return hits


func _start_dash(dir: Vector2, length: float, speed: float, width: float, damage: int) -> void:
	_dash_dir = dir
	_dash_length = maxf(1.0, length)
	_dash_done = 0.0
	_dash_speed = speed
	_dash_width = width
	_dash_damage = damage
	_dash_hit.clear()
	_face(dir)
	CombatFx.sfx(&"whoosh", &"swing", -5.0)


func _roar(trauma_amount: float) -> void:
	CombatFx.sfx(roar_sfx, &"boss_roar")
	CombatFx.trauma(self, trauma_amount)
	CombatFx.ring(self, global_position, 6.0, 44.0, 0.45, Color(aura_color, 0.85), 2.0)


# --- 第二階段、打斷、倒下 -----------------------------------------------------------

func _enter_phase_two() -> void:
	_cancel_attack()
	mode = Mode.ROAR
	_mode_left = roar_time
	_ring_left = 0.0
	_cycle_index = 0
	_hitstop_left = 0.0
	set_glow(aura_color, 0.3)
	_roar(CombatFx.feel().trauma_boss_roar)
	CombatFx.haptic(CombatFx.feel().haptic_boss_slam)
	CombatFx.particles(self, &"shockwave", global_position, true, true)


func _tick_boss(_delta: float) -> bool:
	if boss_phase >= 2:
		var pulse := 0.5 + 0.5 * sin(_age * 5.0)
		set_glow(aura_color, 0.07 + 0.07 * pulse + (0.2 if mode == Mode.ROAR else 0.0))
	return false


func _cancel_attack() -> void:
	super()
	_clear_marks()
	_dash_length = 0.0
	_steps_left = 0
	if mode == Mode.TELL or mode == Mode.ACT:
		mode = Mode.REST
		_mode_left = rest(rest_time)
		desired_velocity = Vector2.ZERO


func _is_committed() -> bool:
	return mode == Mode.TELL or mode == Mode.ACT or mode == Mode.ROAR or mode == Mode.INTRO


func _uses_separation() -> bool:
	return mode == Mode.ROAM or mode == Mode.REST


func _fizzle_hazards() -> void:
	for hazard in _hazards:
		if is_instance_valid(hazard):
			if hazard.has_method(&"fizzle"):
				hazard.call(&"fizzle")
			elif hazard.has_method(&"cancel"):
				hazard.call(&"cancel")
	_hazards.clear()


func _on_defeat_started() -> void:
	_clear_marks()
	_fizzle_hazards()
	_dash_length = 0.0
	_play(&"hurt", true)


func _on_died() -> void:
	if sprite != null:
		sprite.visible = false
	queue_redraw()
	_death_left = minf(_death_left, 0.05)
	_fizzle_hazards()
	BitsScatter.burst(self, global_position + Vector2(0, -12) + _sprite_base_offset, scatter_kind, scatter_colors, 22)
	CombatFx.particles(self, &"star_burst", global_position + Vector2(0, -10), false, true)
	CombatFx.ring(self, global_position, 4.0, 44.0, 0.45, Color(aura_color, 0.9), 2.0)
	CombatFx.trauma(self, CombatFx.feel().trauma_boss_defeat * 0.4)
	_drop_summons()
