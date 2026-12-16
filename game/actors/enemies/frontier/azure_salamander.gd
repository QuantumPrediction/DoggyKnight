class_name AzureSalamanderBoss
extends FrontierBoss
## 邊境討伐第四關:蒼焰蜥王。四關裡最兇的一隻,打法是「繞到牠側面,別站在牠正前方」。
## - 蒼焰吐息(breath):朝目標張開扇形預警,然後噴出藍色火焰。第二階段噴完馬上重新瞄準再噴一次。
## - 蒼焰隕落(meteor):目標附近落下好幾團藍火,每個落點都有預警圈,一個接一個填滿。
## - 衝撞(charge):朝目標拉一條長紅線衝過去。第二階段衝過的路上還會竄出藍火。
## 數值在場景的屬性欄與 data/enemies/azure_salamander.tres。

@export_group("蒼焰吐息")
@export var breath_telegraph: float = 0.9
@export var breath_again_telegraph: float = 0.55
@export var breath_radius: float = 68.0
@export var breath_half_angle_deg: float = 30.0
@export var breath_time: float = 0.45
@export var breath_damage: int = 13
@export_group("蒼焰隕落")
@export var meteor_cast: float = 0.5
@export var meteor_count: int = 5
@export var meteor_count_phase2: int = 7
@export var meteor_radius: float = 13.0
@export var meteor_spread: float = 36.0
@export var meteor_telegraph: float = 0.9
@export var meteor_stagger: float = 0.18
@export var meteor_damage: int = 12
@export_group("衝撞")
@export var charge_telegraph: float = 0.95
@export var charge_length: float = 170.0
@export var charge_width: float = 24.0
@export var charge_speed: float = 215.0
@export var charge_damage: int = 14
@export var trail_flames: int = 3                  ## 第二階段衝撞路上竄出的藍火數目
@export var trail_telegraph: float = 0.7

var _aim_dir: Vector2 = Vector2.DOWN
var _aim_length: float = 100.0
var _first_breath := true
var _charge_from: Vector2 = Vector2.ZERO


func _move_cycle() -> Array[StringName]:
	if boss_phase >= 2:
		return [&"breath", &"charge", &"meteor", &"breath", &"charge"]
	return [&"breath", &"meteor", &"charge", &"breath"]


func _begin_move(next: StringName) -> void:
	_first_breath = true
	super(next)


func _prepare(next: StringName) -> float:
	_aim_dir = _aim()
	_face(_aim_dir)
	match next:
		&"breath":
			if _first_breath and boss_phase >= 2:
				_steps_left = 1
			_add_mark(AttackTelegraph.make_sector(breath_radius, _aim_dir, deg_to_rad(breath_half_angle_deg)))
			var seconds := breath_telegraph if _first_breath else breath_again_telegraph
			_first_breath = false
			return seconds
		&"meteor":
			if target != null:
				var count := meteor_count_phase2 if boss_phase >= 2 else meteor_count
				for i in count:
					var around := Vector2.from_angle(TAU * float(i) / float(maxi(1, count - 1)) + _age) * meteor_spread
					var at := CombatMath.clamp_to_arena(target.global_position + (around if i > 0 else Vector2.ZERO), meteor_radius)
					_track(FallingFlame.drop(self, at, scaled_damage(meteor_damage), meteor_radius,
							tell(meteor_telegraph), _tell_time(meteor_cast) + meteor_stagger * float(i)))
			return meteor_cast
		&"charge":
			_aim_length = _reach(_aim_dir, charge_length, 10.0)
			_add_mark(AttackTelegraph.make_line(_aim_dir, _aim_length, charge_width))
			return charge_telegraph
	return 0.8


func _release(current: StringName) -> void:
	match current:
		&"breath":
			hit_victims_in_sector(global_position, _aim_dir, breath_radius, deg_to_rad(breath_half_angle_deg), scaled_damage(breath_damage))
			BreathCone.blow(self, global_position, _aim_dir, breath_radius, deg_to_rad(breath_half_angle_deg), breath_time, true)
			CombatFx.trauma(self, 0.2)
			CombatFx.sfx(&"fire_breath", &"whoosh")
		&"charge":
			_charge_from = global_position
			_start_dash(_aim_dir, _aim_length, charge_speed, charge_width, scaled_damage(charge_damage))
			if boss_phase >= 2:
				for i in trail_flames:
					var at := _charge_from + _aim_dir * _aim_length * (float(i) + 0.5) / float(trail_flames)
					_track(FallingFlame.drop(self, CombatMath.clamp_to_arena(at, meteor_radius), scaled_damage(meteor_damage),
							meteor_radius, tell(trail_telegraph), 0.3 + 0.12 * float(i)))


func _recover_time(current: StringName) -> float:
	return rest_time * (1.3 if current != &"meteor" else 0.7)
