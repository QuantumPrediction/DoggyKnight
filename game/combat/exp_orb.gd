class_name ExpOrb
extends Node2D
## 經驗珠(A7)。敵人倒下時彈出來,金毛靠近(GameState.player_stats.pickup_radius,每格即時讀取)
## 就被吸過去;碰到時發 EventBus.exp_collected(原始值),播 pickup 音效。exp_mult 由 B 線套用。
## 場上沒有敵人一小段時間後,所有經驗珠自動飛向金毛(不必在清場後到處撿)。
## M3 打磨:被吸過去時拖著一條發光的尾巴;慢動作時跟著變慢。

const GROUP: StringName = &"exp_orb"
const PLAYER_GROUP: StringName = &"player"
const TRAIL_POINTS := 5
const TRAIL_COLOR := Color(0.75, 1.0, 0.8)

@export var value: int = 1:
	set(amount):
		value = amount
		if is_node_ready():
			_paint_pickup()
@export var pop_time: float = 0.25               ## 彈出動作的秒數(這段時間不能撿)
@export var pop_distance_min: float = 5.0
@export var pop_distance_max: float = 12.0
@export var pop_height: float = 6.0
@export var magnet_accel: float = 420.0
@export var magnet_max_speed: float = 170.0
@export var collect_distance: float = 5.0
@export var auto_collect_delay: float = 0.8      ## 場上沒有敵人多久後自動吸過去;< 0 關閉

var collected: bool = false
var trail_color: Color = TRAIL_COLOR

var _pop_left: float = 0.0
var _pop_from: Vector2 = Vector2.ZERO
var _pop_to: Vector2 = Vector2.ZERO
var _magnet: bool = false
var _speed: float = 0.0
var _age: float = 0.0
var _no_enemy_time: float = 0.0
var _trail: PackedVector2Array = PackedVector2Array()
var _is_snack := false
var _side := 8.0
@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group(GROUP)
	_prepare_pickup(false)

func _prepare_pickup(is_snack: bool) -> void:
	_is_snack = is_snack
	if not is_snack:
		_age = randf() * TAU
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_paint_pickup()

func _paint_pickup() -> void:
	_sprite.texture = BestiaryArt.provision(_is_snack, value)
	_side = 8.5 if value < 2 else (10.5 if value < 5 else 13.0)
	_sprite.scale = Vector2.ONE * _side / _sprite.texture.get_width()
	queue_redraw()


## 從 from 彈到附近隨機一點(仍在戰鬥區內)。
func pop_from(from: Vector2) -> void:
	_pop_from = from
	var dir := Vector2.from_angle(randf() * TAU)
	_pop_to = CombatMath.clamp_to_arena(from + dir * randf_range(pop_distance_min, pop_distance_max), 4.0)
	_pop_left = pop_time
	global_position = from


func is_popping() -> bool:
	return _pop_left > 0.0


func _physics_process(delta: float) -> void:
	if collected:
		return
	delta *= CombatFx.time_scale
	_age += delta
	queue_redraw()
	if _pop_left > 0.0:
		_pop_left = maxf(0.0, _pop_left - delta)
		var t := 1.0 - _pop_left / maxf(pop_time, 0.001)
		global_position = _pop_from.lerp(_pop_to, t)
		_sprite.position.y = -sin(PI * t) * pop_height
		_sprite.rotation = sin(PI * t) * signf(_pop_to.x - _pop_from.x) * (0.3 if _is_snack else 0.18)
		return
	_sprite.position.y = -0.8 if _is_snack else -1.7 - sin(_age * 2.8) * 0.65
	_sprite.rotation = 0.0
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if player == null or (player.has_method(&"is_downed") and bool(player.call(&"is_downed"))):
		return
	var to_player := player.global_position - global_position
	var dist := to_player.length()
	if not _magnet and dist <= GameState.player_stats.pickup_radius:
		_magnet = true
	if not _magnet and auto_collect_delay >= 0.0:
		_no_enemy_time = _no_enemy_time + delta if not get_tree().has_group(&"enemy") else 0.0
		if _no_enemy_time >= auto_collect_delay:
			_magnet = true
	if not _magnet:
		return
	_sprite.rotation = clampf(to_player.normalized().x * 0.36, -0.36, 0.36)
	_speed = minf(magnet_max_speed, _speed + magnet_accel * delta)
	var step := _speed * delta
	if dist <= collect_distance or step >= dist:
		collect()
		return
	_trail.append(global_position)
	if _trail.size() > TRAIL_POINTS:
		_trail.remove_at(0)
	global_position += to_player / dist * step
	queue_redraw()


func _draw() -> void:
	var lift := clampf(-_sprite.position.y / maxf(pop_height, 1.0), 0.0, 1.0)
	draw_set_transform(Vector2(0, 1.0), 0, Vector2(1, 0.38))
	draw_circle(Vector2.ZERO, _side * lerpf(0.37, 0.23, lift), Color(0.16, 0.12, 0.08, lerpf(0.33, 0.13, lift)), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	if _trail.size() < 2:
		return
	var previous := to_local(_trail[0]) + _sprite.position
	for i in range(1, _trail.size()+1):
		var weight := float(i) / _trail.size()
		var point := _sprite.position if i == _trail.size() else to_local(_trail[i]) + _sprite.position
		if point.distance_squared_to(previous) > 0.01:
			draw_line(previous, point, Color(trail_color, weight * 0.72), 0.45 + weight * 0.8, true)
		previous = point


func collect() -> void:
	if collected:
		return
	collected = true
	remove_from_group(GROUP)
	EventBus.exp_collected.emit(value)
	Sfx.play_pickup_cascade()
	PickupImpression.leave(self, false)
	queue_free()
