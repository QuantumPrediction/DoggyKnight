class_name CrowKingBoss
extends FrontierBoss
## 邊境討伐第一關:鴉王。會飛的頭目,打法是「看線、看扇形、清小鴉」。
## - 俯衝(dive):朝目標拉一條紅線,預警填滿後沿線衝過去。第二階段連衝兩次,第二次重新瞄準。
## - 羽刃扇(fan):朝目標張開扇形預警,然後射出一排羽箭(用弓兵的箭那一張圖;鬥牛犬舉盾擋得住)。
## - 呼喚(call):在兩側叫出小烏鴉;場上的小烏鴉夠多時改出羽刃扇。
## 數值在場景的屬性欄與 data/enemies/crow_king.tres;共同的節奏在 FrontierBoss。

const FEATHER: ProjectileData = preload("res://data/enemies/projectiles/arrow.tres")

@export_group("俯衝")
@export var dive_telegraph: float = 0.85
@export var dive_again_telegraph: float = 0.55     ## 第二階段第二次俯衝的預警
@export var dive_length: float = 190.0
@export var dive_width: float = 20.0
@export var dive_speed: float = 235.0
@export var dive_damage: int = 12
@export_group("羽刃扇")
@export var fan_telegraph: float = 0.8
@export var fan_count: int = 5
@export var fan_count_phase2: int = 7
@export var fan_spread_deg: float = 56.0
@export var fan_reach: float = 96.0                ## 扇形預警的半徑(羽刃會飛得更遠)
@export var feather: ProjectileData = FEATHER
@export var feather_damage: int = 9
@export var feather_speed_mult: float = 1.07      ## 比弓兵的箭快一點
@export var feather_range: float = 190.0
@export_group("呼喚")
@export var call_telegraph: float = 1.0
@export var summon_enemy: StringName = &"crow"
@export var summon_count: int = 2
@export var summon_offset: float = 46.0
@export var max_summons_alive: int = 3

var _aim_dir: Vector2 = Vector2.DOWN
var _aim_length: float = 100.0
var _call_points: Array[Vector2] = []
var _first_dive := true


func _move_cycle() -> Array[StringName]:
	if boss_phase >= 2:
		return [&"dive", &"fan", &"call", &"dive", &"fan"]
	return [&"dive", &"fan", &"dive", &"call"]


func _begin_move(next: StringName) -> void:
	# 小烏鴉還很多就不再叫,改出羽刃扇。
	if next == &"call" and alive_summons() >= max_summons_alive:
		next = &"fan"
	_first_dive = true
	super(next)


func _prepare(next: StringName) -> float:
	_aim_dir = _aim()
	_face(_aim_dir)
	match next:
		&"dive":
			if _first_dive and boss_phase >= 2:
				_steps_left = 1
			_aim_length = _reach(_aim_dir, dive_length, 8.0)
			_add_mark(AttackTelegraph.make_line(_aim_dir, _aim_length, dive_width))
			var seconds := dive_telegraph if _first_dive else dive_again_telegraph
			_first_dive = false
			return seconds
		&"fan":
			_add_mark(AttackTelegraph.make_sector(fan_reach, _aim_dir, deg_to_rad(fan_spread_deg * 0.5 + 6.0)))
			return fan_telegraph
		&"call":
			_call_points.clear()
			for i in summon_count:
				var side := -1.0 if i % 2 == 0 else 1.0
				_call_points.append(CombatMath.clamp_to_arena(global_position + Vector2(side * summon_offset, -6.0), 10.0))
			for point in _call_points:
				_add_mark(AttackTelegraph.make_arrival_circle(8.0, AttackTelegraph.MAGIC), point)
			return call_telegraph
	return 0.8


func _release(current: StringName) -> void:
	match current:
		&"dive":
			_start_dash(_aim_dir, _aim_length, dive_speed, dive_width, scaled_damage(dive_damage))
			CombatFx.sfx(&"crow_caw", &"whoosh", -4.0)
		&"fan":
			var count := fan_count_phase2 if boss_phase >= 2 else fan_count
			var damage := scaled_damage(feather_damage)
			var spread := deg_to_rad(fan_spread_deg)
			for i in count:
				var t := float(i) / float(maxi(1, count - 1)) - 0.5
				var dir := _aim_dir.rotated(spread * t)
				EnemyProjectile.launch(self, feather, global_position + dir * 10.0, dir,
						EnemyProjectile.travel_length(global_position, dir, feather_range), damage, projectile_speed_mult() * feather_speed_mult, self)
			CombatFx.sfx(&"whoosh", &"swing", -3.0)
		&"call":
			summon_at(summon_enemy, _call_points)
			CombatFx.sfx(&"crow_caw", &"boss_roar", -4.0)


func _recover_time(current: StringName) -> float:
	return rest_time * (1.25 if current == &"dive" else 0.8)
