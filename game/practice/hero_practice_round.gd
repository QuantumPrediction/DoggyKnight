class_name HeroPracticeRound
extends RefCounted
## An isolated 45-second drill. No player actor, progression, global RNG or events.
## Positions are relative to the centre of the court in logical arena units.
const Warden = preload("res://game/characters/shield_warden.gd")
const Weaver = preload("res://game/characters/storm_weaver.gd")
const PAIRS := {&"shield_warden": &"golden_knight", &"storm_weaver": &"moon_sage"}
const SECONDS := 45
const STEP := 1.0 / 60.0
const TICKS := SECONDS * 60
const PERIOD := 264
const WARNING := 62
const FIRST := 165
const LANE := 11.0
const COURT := Vector2(62, 63)
const TARGETS := [Vector2(0, 6), Vector2(-29, -16), Vector2(29, -16), Vector2(0, -39)]
const INCOMING := 20

var id: StringName
var base: HeroClassData
var ability: CharacterBehavior
var hero := Vector2(0, 36)
var facing := Vector2.UP
var moving := false
var ticks := 0
var until_hit := FIRST
var lane := Vector2.DOWN
var windup := -1
var cooldown := 0
var last_hit := -100
var last_defence := -100
var last_received := 0
var defended := false
var damage := 0
var main_target := 0
var links: Array[int] = []
var record := {"attacks": 0, "blocks": 0, "counters": 0, "charges": 0, "turns": 0,
	"multi": 0, "jumps": 0, "taken": 0, "dodges": 0}
var _previous_dir := Vector2.ZERO
var _fraction := 0.0

func _init(character: StringName) -> void:
	assert(PAIRS.has(character) or PAIRS.values().has(character))
	id = character
	base = HeroClasses.get_data(Characters.archetype(id))
	ability = CharacterBehavior.create(null, id)

func finished() -> bool:
	return ticks >= TICKS

func warning() -> bool:
	return until_hit <= WARNING and not finished()

func in_lane() -> bool:
	var offset: Vector2 = hero - TARGETS[0]
	return offset.dot(lane) >= -5.0 and absf(offset.cross(lane)) <= LANE

func advance(seconds: float, direction: Vector2) -> void:
	_fraction += seconds
	while _fraction + 0.0000001 >= STEP and not finished():
		_fraction -= STEP
		_step(direction.limit_length())

func _step(direction: Vector2) -> void:
	ticks += 1
	var old := hero
	hero = (hero + direction * base.stats.move_speed * STEP).clamp(-COURT, COURT)
	moving = not hero.is_equal_approx(old)
	var mage := ability as Weaver
	var charged := mage != null and mage.charge >= float(mage.data.tuning.charge_time)
	ability.tick(STEP, moving)
	if mage != null and not charged and mage.charge >= float(mage.data.tuning.charge_time):
		record.charges += 1
	if moving:
		facing = (hero - old).normalized()
		if _previous_dir != Vector2.ZERO and _previous_dir.dot(facing) < 0.5:
			record.turns += 1
		_previous_dir = facing
		windup = -1
	else:
		_previous_dir = Vector2.ZERO
	until_hit -= 1
	if until_hit == WARNING:
		lane = (hero - TARGETS[0]).normalized()
		if lane.is_zero_approx():
			lane = Vector2.DOWN
	if until_hit == 0:
		_resolve_lane()
		until_hit = PERIOD
	cooldown = maxi(0, cooldown - 1)
	if moving or cooldown > 0:
		return
	var target := _nearest(hero, base.stats.attack_range + 7.0, [])
	if target < 0:
		windup = -1
		return
	if windup < 0:
		windup = ceili(base.windup / STEP)
		facing = hero.direction_to(TARGETS[target]) if hero != TARGETS[target] else facing
	windup -= 1
	if windup <= 0:
		_strike(target)
		windup = -1
		cooldown = maxi(1, roundi((base.stats.attack_interval - base.windup) / STEP))

func _resolve_lane() -> void:
	if not in_lane():
		record.dodges += 1
		return
	var received := INCOMING
	var shield := ability as Warden
	if shield != null:
		received = shield.guard_damage(INCOMING, TARGETS[0] - hero, facing)
	defended = received < INCOMING
	last_defence = ticks
	last_received = received
	record.taken += received
	if defended:
		record.blocks += 1

func _nearest(at: Vector2, radius: float, excluded: Array) -> int:
	var nearest := -1
	for i in TARGETS.size():
		var distance := at.distance_to(TARGETS[i])
		if not excluded.has(i) and distance <= radius:
			radius = distance
			nearest = i
	return nearest

func _strike(target: int) -> void:
	last_hit = ticks
	record.attacks += 1
	main_target = target
	links.clear()
	var mult := ability.attack_multiplier()
	damage = roundi(float(base.stats.attack_damage) * mult)
	if mult > 1.0:
		record.counters += 1
	var mage := ability as Weaver
	if mage != null and mage.spend_charge():
		var options := {}
		for i in TARGETS.size():
			if i != target:
				options[i] = TARGETS[i]
		var at: Vector2 = TARGETS[target]
		for hop in int(mage.data.tuning.chain_count):
			var idx := mage.next_link(at, options)
			if idx == -1:
				break
			links.append(idx)
			options.erase(idx)
			at = TARGETS[idx]
	elif id == &"moon_sage" and record.attacks % AbilitySet.TECHNIQUE_PERIOD == 0:
		var idx := _nearest(TARGETS[target], TechniqueVolley.ARC_REACH + 7.0, [target])
		if idx >= 0:
			links.append(idx)
	if not links.is_empty():
		record.multi += 1
		record.jumps += links.size()

func meter() -> float:
	if id == &"moon_sage":
		return float(record.attacks % AbilitySet.TECHNIQUE_PERIOD) / AbilitySet.TECHNIQUE_PERIOD
	if id == &"golden_knight":
		return clampf(1.0 - cooldown * STEP / base.stats.attack_interval, 0.0, 1.0)
	return float(ability.status().fraction)

func cue() -> String:
	if warning() and in_lane():
		return "UI_DRILL_LANE"
	if ticks - last_hit < 36 and last_hit >= last_defence and damage > base.stats.attack_damage:
		return "UI_DRILL_COUNTER"
	if ticks - last_defence < 42 and defended:
		return "UI_DRILL_BLOCK"
	if id == &"moon_sage":
		return "UI_DRILL_RUNE"
	if id == &"golden_knight":
		return "UI_DRILL_SWING"
	return ability.status().key
