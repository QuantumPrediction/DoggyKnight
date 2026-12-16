class_name JellyfishQueenBoss
extends FrontierBoss
## 邊境討伐第三關:水母女皇。飄在半空、移動很慢,打法是「看地上的圖形找空位」。
## - 雷鏈(cross):以自己為中心拉出十字形的四條線,然後沿線放電。第二階段接著再放一次斜的(X 形)。
## - 泡泡雨(rain):朝目標附近拋出幾顆泡泡,每顆落點都有預警圈。
## - 電場(field):以自己為中心的圓形預警後放電;第二階段再放一圈更大的。貼身打牠時要記得退開。
## 數值在場景的屬性欄與 data/enemies/jellyfish_queen.tres。

const BUBBLE: ProjectileData = preload("res://data/enemies/projectiles/bubble.tres")

@export_group("雷鏈")
@export var cross_telegraph: float = 0.95
@export var cross_again_telegraph: float = 0.6
@export var cross_length: float = 130.0
@export var cross_width: float = 14.0
@export var cross_damage: int = 12
@export_group("泡泡雨")
@export var rain_cast: float = 0.55                ## 抬手的秒數;每顆泡泡另有自己的落點預警
@export var rain_count: int = 4
@export var rain_count_phase2: int = 6
@export var rain_spread: float = 34.0
@export var rain_stagger: float = 0.14
@export var rain_arc: float = 44.0
@export var bubble: ProjectileData = BUBBLE
@export_group("電場")
@export var field_telegraph: float = 0.9
@export var field_again_telegraph: float = 0.6
@export var field_radius: float = 38.0
@export var field_radius_phase2: float = 58.0
@export var field_damage: int = 12

var _cross_turn: float = 0.0
var _field_now: float = 38.0
var _first_step := true


func _move_cycle() -> Array[StringName]:
	if boss_phase >= 2:
		return [&"cross", &"rain", &"field", &"rain"]
	return [&"cross", &"rain", &"field", &"cross"]


func _begin_move(next: StringName) -> void:
	_first_step = true
	_cross_turn = 0.0
	_field_now = field_radius
	super(next)


func _prepare(next: StringName) -> float:
	_face(_aim())
	var first := _first_step
	_first_step = false
	match next:
		&"cross":
			if first and boss_phase >= 2:
				_steps_left = 1
			elif not first:
				_cross_turn = PI * 0.25
			for i in 4:
				var dir := Vector2.from_angle(_cross_turn + PI * 0.5 * float(i))
				_add_mark(AttackTelegraph.make_line(dir, _reach(dir, cross_length), cross_width))
			return cross_telegraph if first else cross_again_telegraph
		&"rain":
			if target == null:
				return rain_cast
			var count := rain_count_phase2 if boss_phase >= 2 else rain_count
			var damage := scaled_damage(bubble.damage) if bubble.damage > 0 else data.contact_damage
			var wait := _tell_time(rain_cast)
			for i in count:
				var around := Vector2.from_angle(TAU * float(i) / float(maxi(1, count - 1)) + _age) * rain_spread
				var at := CombatMath.clamp_to_arena(target.global_position + (around if i > 0 else Vector2.ZERO), 8.0)
				_track(LobbedShot.lob(self, bubble, global_position + Vector2(0, -hover_height - 6.0), at, damage,
						wait + rain_stagger * float(i), 0.6, projectile_speed_mult(), rain_arc))
			CombatFx.sfx(&"bubble", &"magic", -4.0)
			return rain_cast
		&"field":
			if first and boss_phase >= 2:
				_steps_left = 1
			elif not first:
				_field_now = field_radius_phase2
			_add_mark(AttackTelegraph.make_circle(_field_now))
			return field_telegraph if first else field_again_telegraph
	return 0.8


func _release(current: StringName) -> void:
	match current:
		&"cross":
			var damage := scaled_damage(cross_damage)
			for i in 4:
				var dir := Vector2.from_angle(_cross_turn + PI * 0.5 * float(i))
				var length := _reach(dir, cross_length)
				_strike_line(global_position, dir, length, cross_width, damage)
				BoltLineFx.strike(self, global_position, dir, length, aura_color)
			CombatFx.trauma(self, 0.2)
			CombatFx.sfx(&"zap", &"magic", -3.0)
		&"field":
			hit_victims_in_circle(global_position, _field_now, scaled_damage(field_damage))
			ZapFx.zap(self, global_position, _field_now)
			CombatFx.ring(self, global_position, 4.0, _field_now + 2.0, 0.25, Color(aura_color, 0.95), 2.0)
			CombatFx.sfx(&"zap", &"magic", -3.0)


func _recover_time(current: StringName) -> float:
	return rest_time * (0.6 if current == &"rain" else 1.2)
