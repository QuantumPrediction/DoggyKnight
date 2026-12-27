class_name HeroProjectile
extends Node2D
## Swept collision prevents tunnelling at high speed. Damage is resolved at impact,
## not at launch. The arena owns the projectile, so scene changes clear it.
const MAX_PROJECTILES: int = 32
const MAX_SPLASH_TARGETS: int = 6
const RICOCHET_REACH := 48.0
var _dodge_counter := false
var _cast_origin := Vector2.ZERO
var _origin_mark: RingFx
var shooter: WeakRef
var loadout: HeroClassData
var direction: Vector2
var remaining: float
var multiplier: float = 1.0
var ultimate: bool = false
var damage: int = 0
var hits: int = 0
var hit_ids: Array[int] = []
var _tex: Texture2D
var _wake: Texture2D
var _flight_frames: Array[Texture2D] = []
var _paint_distance: float = 0.0

static func launch(host: GoldiePlayer, dir: Vector2, mult: float = 1.0, is_ultimate: bool = false, dodge_counter := false) -> HeroProjectile:
	var existing := host.get_tree().get_nodes_in_group(&"hero_projectile")
	if existing.size() >= MAX_PROJECTILES:
		existing[0].queue_free()
	var p := HeroProjectile.new()
	p.shooter = weakref(host)
	p.loadout = host.loadout.duplicate() as HeroClassData
	p.loadout.splash_radius += float(host.equipment_combat.effects.get("splash", 0.0))
	p.loadout.max_hits += roundi(float(host.equipment_combat.effects.get("pierce", 0.0)))
	p.direction = dir.normalized()
	p.remaining = GameState.player_stats.attack_range
	p.multiplier = mult
	p.ultimate = is_ultimate
	p._dodge_counter = dodge_counter and not is_ultimate
	p._cast_origin = host.global_position
	if p._dodge_counter and p.loadout.id == &"mage":
		var flight_time := p.remaining / p.loadout.projectile_speed
		p._origin_mark = CombatFx.ring(host, p._cast_origin, p.loadout.splash_radius * 0.8,
				p.loadout.splash_radius, flight_time + 0.1, p.loadout.accent, 1.0, true)
	CombatFx.layer_for(host).add_child(p)
	p.global_position = host.global_position
	return p

func _ready() -> void:
	add_to_group(&"hero_projectile")
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if loadout.id == &"mage":
		for frame in 4:
			_flight_frames.append(StoryArt.action_effect(1, frame))
		_tex = _flight_frames[0]
	else:
		_tex = StoryArt.object_icon("hero_arrow")
		if ultimate and not ControlsConfig.reduce_flashes():
			var trail := Sprite2D.new()
			trail.name = "WindWake"
			trail.texture = UltimateArt.stroke(&"archer")
			trail.scale = Vector2(23, 16) / trail.texture.get_size()
			trail.position = Vector2(-15, 0)
			trail.z_as_relative = false
			trail.z_index = -4
			add_child(trail)
	_wake = StoryArt.class_light(loadout.id, StoryArt.Light.TRAIL)
	rotation = direction.angle()
	z_index = 2

func _exit_tree() -> void:
	if is_instance_valid(_origin_mark) and not _origin_mark.is_queued_for_deletion():
		_origin_mark.queue_free()

func _physics_process(delta: float) -> void:
	var host := shooter.get_ref() as GoldiePlayer
	if host == null or not host.is_inside_tree() or host.is_downed() or host.celebrating:
		queue_free()
		return
	var distance := minf(remaining, loadout.projectile_speed * delta * CombatFx.time_scale)
	var from := global_position
	var to := from + direction * distance
	# Resolve in spatial order; scene insertion order must not decide penetration.
	var candidates: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group(&"enemy"):
		if host._is_valid_target(node) and not hit_ids.has(node.get_instance_id()):
			var enemy := node as Node2D
			if EnemyProjectile.segment_distance(from, to, enemy.global_position) <= GoldiePlayer._radius_of(enemy) + loadout.projectile_radius:
				candidates.append(enemy)
	candidates.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		return (a.global_position - from).dot(direction) < (b.global_position - from).dot(direction))
	for enemy in candidates:
		if not host._is_valid_target(enemy):
			continue
		var empowered := false
		if hits == 0:
			# Shake and its evolution advance on the first impact. A critical,
			# a ricochet or a splash alone must not repeat their shockwave.
			var prior := host.abilities.shake.triggers + host.abilities.high_five.triggers
			damage = host.projectile_impact_damage(multiplier, ultimate)
			empowered = host.abilities.shake.triggers + host.abilities.high_five.triggers > prior
		var at := enemy.global_position
		var basic_contact := hits == 0 and not ultimate
		var primary_id := enemy.get_instance_id()
		var touch := Geometry2D.get_closest_point_to_segment(at, from, to) if from != to else from
		var contact := at.move_toward(touch, GoldiePlayer._radius_of(enemy))
		_hit(host, enemy, damage if hits == 0 else maxi(1, roundi(damage * loadout.secondary_mult)), contact)
		# v1.4:命中處的地面亮一下(法術的濺射範圍較大,箭矢只是一小點)。
		CombatFx.light(host, at, maxf(14.0, loadout.splash_radius * 1.2), loadout.accent, 0.3,
				0.9 if loadout.splash_radius > 0.0 else 0.45)
		if loadout.splash_radius > 0.0:
			CombatFx.ring(host, at, 3.0, loadout.splash_radius, 0.24, loadout.accent, 1.5)
			var twin_seal := _dodge_counter and loadout.id == &"mage"
			if twin_seal:
				CombatFx.ring(host, _cast_origin, 3.0, loadout.splash_radius, 0.24, loadout.accent, 2.0, true)
			for other in get_tree().get_nodes_in_group(&"enemy"):
				if hit_ids.size() >= MAX_SPLASH_TARGETS:
					break
				if not host._is_valid_target(other) or hit_ids.has(other.get_instance_id()):
					continue
				var radius := loadout.splash_radius + GoldiePlayer._radius_of(other)
				if at.distance_to(other.global_position) <= radius or (twin_seal and _cast_origin.distance_to(other.global_position) <= radius):
					_hit(host, other, maxi(1, roundi(damage * loadout.secondary_mult)), other.global_position)
		if basic_contact:
			host.abilities.primary_impact(host, at, primary_id, direction)
			host.character_behavior.on_contact(at, primary_id)
			if empowered:
				host.trigger_comet_quake(at)
		if basic_contact and _dodge_counter and loadout.id == &"archer" and hits < MAX_SPLASH_TARGETS and _turn_toward_next(host, at):
			return # Recompute the swept segment along the new heading next tick.
		if loadout.splash_radius > 0.0 or hits >= loadout.max_hits:
			queue_free()
			return
	global_position = to
	remaining -= distance
	_paint_distance += distance
	if _paint_distance < 36.0 + distance:
		queue_redraw()
	if not _flight_frames.is_empty():
		var drawing := _flight_frames[floori(_paint_distance / 4.0) % _flight_frames.size()]
		if _tex != drawing:
			_tex = drawing
			queue_redraw()
	if remaining <= 0.0 or not Layout.ARENA_RECT.grow(12).has_point(global_position):
		queue_free()

## Spend the ordinary second hit along a new heading. Extra gear penetration still applies.
func _turn_toward_next(host: GoldiePlayer, at: Vector2) -> bool:
	var next: Node2D
	var best := RICOCHET_REACH * RICOCHET_REACH
	for node in get_tree().get_nodes_in_group(&"enemy"):
		if not host._is_valid_target(node) or hit_ids.has(node.get_instance_id()):
			continue
		var distance := at.distance_squared_to(node.global_position)
		if distance > 0.001 and distance <= best:
			best = distance
			next = node
	if next == null:
		return false
	direction = at.direction_to(next.global_position)
	rotation = direction.angle()
	global_position = at
	remaining = RICOCHET_REACH
	_paint_distance = 0.0
	loadout.max_hits = maxi(loadout.max_hits, hits + 1)
	CombatFx.ring(host, at, 2.0, 9.0, 0.18, loadout.accent, 1.4)
	queue_redraw()
	return true

func _hit(host: GoldiePlayer, enemy: Node2D, amount: int, contact: Vector2) -> void:
	hit_ids.append(enemy.get_instance_id())
	hits += 1
	var style := DamageNumber.Style.ULTIMATE if ultimate else DamageNumber.Style.NORMAL
	host._strike(enemy, amount, host.tuning.knockback_speed * 0.35, style, true, contact, true, _dodge_counter)
	host.last_swing_hits += 1
	host.last_swing_damage = amount
	if not ultimate:
		host.add_loyalty(host.tuning.loyalty_per_hit)
	Sfx.play(&"magic" if loadout.id == &"mage" else &"hit", -9.0)

func _draw() -> void:
	if _tex == null:
		return
	# Register the spell core and the arrow tip at the position used by swept collision.
	var dim := Vector2(14, 14) if loadout.id == &"mage" else Vector2(16, 16)
	var pivot := Vector2(0.74, 0.5) if loadout.id == &"mage" else Vector2(0.96, 0.5)
	# Keep the leading glint behind the swept hit point even when mirrored.
	var length := clampf(_paint_distance - 13.0, 0.0, 23.0)
	if _wake != null and not ultimate and length > 0.0:
		var height := minf(10.0, length * 0.7)
		draw_texture_rect(_wake, Rect2(-length - 1.0, -height * 0.5, length, height), false, Color(1, 1, 1, 0.92))
	draw_texture_rect(_tex, Rect2(-dim * pivot, dim), false)
