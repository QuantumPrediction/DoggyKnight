class_name FieldObjective
extends Node2D
## Optional room encounters. Only LevelSession advances them during live combat.
const START := Vector2(77, 212)
const GATE := Vector2(106, 119)
const PADS := [Vector2(55, 166), Vector2(125, 192)]
const NEAR := 17.0
const LIGHT_SPEED := 22.0
const HOLD := 0.65
const GRACE := 2.2
const BONUS := 25.0
const FONT: Font = preload("res://assets/fonts/StoryDisplay.tres")
const FOIL := Color("f7d184")
const AQUA := Color("a5e5db")
const INK := Color("182c35")
var kind: StringName
var outcome: StringName
var gained := 0
var lantern := START
var blocked := false
var _called_distance := 0.0
var _walked_distance := 0.0
var charge := [0.0, 0.0]
var grace := [0.0, 0.0]
var _idle_after := 0.0
var _session: LevelSession
var _arena: CombatArena
var _hero: GoldiePlayer
var _lantern_art: Texture2D
var _gate_art: Texture2D
var _dial_art: Texture2D

static func in_session(session: LevelSession) -> FieldObjective:
	if session == null or session.arena == null:
		return null
	return session.arena.get_node_or_null(^"FieldObjective") as FieldObjective

func _ready() -> void:
	_arena = get_parent() as CombatArena
	_arena.ready.connect(_bind_room, CONNECT_ONE_SHOT)

func _bind_room() -> void:
	_session = _arena.get_parent() as LevelSession
	if _session == null or _session.level == null or _session.endless:
		set_physics_process(false)
		return
	kind = _session.level.field_task
	_hero = _arena.get_player() as GoldiePlayer
	_session.wave_began.connect(_on_wave)
	z_index = -9
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_lantern_art = StoryArt.cell("fieldcraft/insignia", 1, 2)
	_gate_art = StoryArt.cell("fieldcraft/insignia", 3, 2)
	_dial_art = StoryArt.cell("fieldcraft/insignia", 0, 0)

func _on_wave(_index: int) -> void:
	if outcome == &"":
		show()

func _physics_process(delta: float) -> void:
	if _session != null and _session.is_playing():
		advance(delta * CombatFx.time_scale)

func advance(delta: float) -> void:
	if not visible or _hero.is_downed():
		return
	if outcome != &"":
		_idle_after += delta
		if _idle_after >= 2.5:
			hide()
		return
	var at := _hero.global_position
	if kind == &"lantern":
		_step_lantern(at, delta)
	else:
		_step_plates(at, delta)
	queue_redraw()

func _step_lantern(at: Vector2, delta: float) -> void:
	var beside := at.distance_to(lantern) <= NEAR + 4
	var beckoning := at.distance_to(GATE) <= NEAR
	blocked = false
	if not beside and not beckoning:
		return
	if not beside:
		for actor in _arena.entities.get_children():
			if actor is EnemyBase and actor.is_targetable() and not actor.is_queued_for_deletion():
				var nearest := Geometry2D.get_closest_point_to_segment(actor.global_position, lantern, GATE)
				if actor.global_position.distance_to(nearest) < NEAR:
					blocked = true
					return
	var next := lantern.move_toward(GATE, delta * LIGHT_SPEED)
	if beside:
		_walked_distance += lantern.distance_to(next)
	else:
		_called_distance += lantern.distance_to(next)
	lantern = next
	if lantern == GATE:
		_finish(&"FIELD_CALL_DONE" if _called_distance > _walked_distance else &"FIELD_WALK_DONE")

func _step_plates(at: Vector2, delta: float) -> void:
	var occupied := -1
	var weights := [false, false]
	for i in 2:
		if at.distance_to(PADS[i]) <= NEAR:
			occupied = i
		for actor in _arena.entities.get_children():
			if actor is EnemyBase and actor.is_targetable() and not actor.is_queued_for_deletion() and actor.global_position.distance_to(PADS[i]) <= NEAR:
				weights[i] = true
				break
		grace[i] = maxf(0, grace[i] - delta)
		if occupied == i or weights[i]:
			charge[i] = minf(HOLD, charge[i] + delta)
		elif grace[i] <= 0:
			charge[i] = 0.0
		if occupied == i and charge[i] >= HOLD:
			grace[i] = GRACE
	if occupied >= 0 and charge[occupied] >= HOLD and charge[1 - occupied] >= HOLD:
		_finish(&"FIELD_WEIGHT_DONE" if weights[1 - occupied] and grace[1 - occupied] <= 0 else &"FIELD_RELAY_DONE")

func _finish(result: StringName) -> void:
	outcome = result
	var before := _hero.loyalty
	_hero.add_loyalty(BONUS)
	gained = roundi(_hero.loyalty - before)

func _draw() -> void:
	if _hero == null:
		return
	var title: String
	var hint: String
	if kind == &"lantern":
		title = tr("FIELD_LANTERN")
		hint = tr("FIELD_BLOCKED" if blocked else "FIELD_LANTERN_HINT")
		draw_dashed_line(START, GATE, Color(FOIL, 0.65), 1, 3, true)
		_marker(GATE, _gate_art, true, 1.0)
		# Keep the lantern visible alongside its escort. Its footring marks the gameplay position.
		var lifted := lantern + Vector2(-15, -9)
		draw_arc(lantern, 5.0, 0, TAU, 20, FOIL, 1.0, true)
		draw_line(lantern, lifted, Color(FOIL, 0.80), 1.0, true)
		_stamp(_lantern_art, lifted, 21)
	else:
		title = tr("FIELD_PLATES")
		hint = tr("FIELD_PLATES_HINT")
		for i in 2:
			_marker(PADS[i], _dial_art, charge[i] >= HOLD, charge[i] / HOLD)
			if grace[i] > 0 and grace[i] < GRACE:
				draw_arc(PADS[i], NEAR + 2, -PI/2, -PI/2 + TAU * grace[i] / GRACE, 24, FOIL, 1.6, true)
	if outcome != &"":
		title = tr(outcome)
		hint = tr("UI_FIELD_GAIN") % gained
	_caption(title, 86, 8, FOIL)
	_caption(hint, 97, 7, Color.WHITE)

func _marker(at: Vector2, texture: Texture2D, lit: bool, fraction: float) -> void:
	draw_circle(at, NEAR, Color(INK, 0.57), true, -1, true)
	draw_arc(at, NEAR, 0, TAU, 36, Color(FOIL, 0.8), 1, true)
	if fraction > 0:
		draw_arc(at, NEAR - 2, -PI/2, -PI/2 + TAU * fraction, 36, AQUA, 2, true)
	_stamp(texture, at, 23 if lit else 19)

func _stamp(texture: Texture2D, center: Vector2, size: float) -> void:
	draw_texture_rect(texture, Rect2(center - Vector2.ONE * size / 2, Vector2.ONE * size), false)

func _caption(copy: String, y: float, points: int, color: Color) -> void:
	var pos := Vector2(3, y)
	draw_string_outline(FONT, pos, copy, HORIZONTAL_ALIGNMENT_CENTER, 174, points, 2, INK)
	draw_string(FONT, pos, copy, HORIZONTAL_ALIGNMENT_CENTER, 174, points, color)
