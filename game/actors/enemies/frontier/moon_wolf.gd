class_name MoonWolfBoss
extends FrontierBoss
## 邊境討伐第二關:月狼王。動作快,打法是「連續閃兩三次,等牠嚎完再反擊」。
## - 連撲(pounce):朝目標拉一條短紅線撲過去,落地後馬上重新瞄準再撲(第一階段兩次、第二階段三次)。
## - 嚎月(howl):以自己為中心的圓形預警,嚎叫時圈內的角色受傷。第二階段嚎完還有月光落在目標附近。
## - 月光碎片(shards):朝四面八方各拉一條細線,然後沿線射出碎片;站在兩條線中間就安全。
## 數值在場景的屬性欄與 data/enemies/moon_wolf.tres。

const SHARD: ProjectileData = preload("res://data/enemies/projectiles/ice_shard.tres")

@export_group("連撲")
@export var pounce_telegraph: float = 0.7
@export var pounce_again_telegraph: float = 0.42
@export var pounces: int = 2
@export var pounces_phase2: int = 3
@export var pounce_length: float = 96.0
@export var pounce_width: float = 18.0
@export var pounce_speed: float = 250.0
@export var pounce_damage: int = 12
@export_group("嚎月")
@export var howl_telegraph: float = 1.0
@export var howl_radius: float = 46.0
@export var howl_damage: int = 13
@export var moonfall_count: int = 4                ## 第二階段嚎完後落下幾道月光
@export var moonfall_radius: float = 12.0
@export var moonfall_spread: float = 30.0
@export var moonfall_telegraph: float = 0.85
@export var moonfall_stagger: float = 0.16
@export var moonfall_damage: int = 10
@export_group("月光碎片")
@export var shards_telegraph: float = 0.9
@export var shard_count: int = 6
@export var shard_count_phase2: int = 9
@export var shard: ProjectileData = SHARD

var _aim_dir: Vector2 = Vector2.DOWN
var _aim_length: float = 80.0
var _shard_dirs: Array[Vector2] = []
var _first_pounce := true


func _move_cycle() -> Array[StringName]:
	if boss_phase >= 2:
		return [&"pounce", &"howl", &"shards", &"pounce", &"howl"]
	return [&"pounce", &"howl", &"pounce", &"shards"]


func _begin_move(next: StringName) -> void:
	_first_pounce = true
	super(next)


func _prepare(next: StringName) -> float:
	_aim_dir = _aim()
	_face(_aim_dir)
	match next:
		&"pounce":
			if _first_pounce:
				_steps_left = (pounces_phase2 if boss_phase >= 2 else pounces) - 1
			_aim_length = _reach(_aim_dir, pounce_length, 8.0)
			_add_mark(AttackTelegraph.make_line(_aim_dir, _aim_length, pounce_width))
			var seconds := pounce_telegraph if _first_pounce else pounce_again_telegraph
			_first_pounce = false
			return seconds
		&"howl":
			_add_mark(AttackTelegraph.make_circle(howl_radius))
			return howl_telegraph
		&"shards":
			_shard_dirs.clear()
			var count := shard_count_phase2 if boss_phase >= 2 else shard_count
			# 每次出招轉半格,安全的位置不會每次都一樣。
			var turn := TAU / float(count) * (0.5 if moves_done % 2 == 0 else 0.0)
			for i in count:
				var dir := Vector2.from_angle(TAU * float(i) / float(count) + turn)
				_shard_dirs.append(dir)
				_add_mark(AttackTelegraph.make_line(dir, EnemyProjectile.travel_length(global_position, dir, shard.max_range), 7.0))
			return shards_telegraph
	return 0.8


func _release(current: StringName) -> void:
	match current:
		&"pounce":
			_start_dash(_aim_dir, _aim_length, pounce_speed, pounce_width, scaled_damage(pounce_damage))
		&"howl":
			hit_victims_in_circle(global_position, howl_radius, scaled_damage(howl_damage))
			CombatFx.ring(self, global_position, 6.0, howl_radius + 2.0, 0.35, Color(aura_color, 0.95), 2.5)
			CombatFx.trauma(self, 0.25)
			CombatFx.sfx(&"wolf_howl", &"boss_roar", -2.0)
			if boss_phase >= 2 and target != null:
				for i in moonfall_count:
					var around := Vector2.from_angle(TAU * float(i) / float(moonfall_count) + _age) * moonfall_spread
					var at := CombatMath.clamp_to_arena(target.global_position + (around if i > 0 else Vector2.ZERO), moonfall_radius)
					_track(FallingFlame.drop(self, at, scaled_damage(moonfall_damage), moonfall_radius,
							tell(moonfall_telegraph), 0.25 + moonfall_stagger * float(i)))
		&"shards":
			var damage := scaled_damage(shard.damage) if shard.damage > 0 else data.contact_damage
			for dir in _shard_dirs:
				EnemyProjectile.launch(self, shard, global_position + dir * 8.0, dir,
						EnemyProjectile.travel_length(global_position, dir, shard.max_range), damage, projectile_speed_mult(), self)
			CombatFx.sfx(&"ice_shard", &"magic", -4.0)


func _recover_time(current: StringName) -> float:
	return rest_time * (1.4 if current == &"pounce" else 1.0)
