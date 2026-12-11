class_name UltimateImprint
extends Node2D
## A brief painted mark, anchored to the resolved melee centre or spell target.
const LIFETIME := 0.38
var role: StringName
var radius: float
var side: float
var age := 0.0
var _ink: Texture2D

static func place(host: Node, id: StringName, at: Vector2, reach: float, face: Vector2) -> void:
	var mark := UltimateImprint.new()
	mark.role = id
	mark.radius = reach
	mark.side = -1.0 if face.x < 0.0 else 1.0
	mark._ink = UltimateArt.stroke(id)
	if id == &"lancelot_shiba":
		mark.rotation = face.angle()
	CombatFx.layer_for(host, true).add_child(mark)
	mark.global_position = at

func _ready() -> void:
	add_to_group(&"combat_fx")
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func _process(delta: float) -> void:
	age += delta * CombatFx.time_scale
	if age >= LIFETIME:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var t := clampf(age / LIFETIME, 0.0, 1.0)
	var fade := 1.0 - smoothstep(0.28, 1.0, t)
	if ControlsConfig.reduce_flashes():
		fade *= 0.45
	if RoundTableHeroes.known(role):
		# The lance travels across its caster, the ballad opens from its chosen landing point.
		var extent := radius * lerpf(0.7, 2.0, ease(t, 0.45))
		var dim := Vector2.ONE * extent
		draw_texture_rect(_ink, Rect2(-dim * 0.5, dim), false, Color(Color.WHITE, fade))
	elif Characters.archetype(role) == &"knight":
		var extent := radius * lerpf(0.78, 1.84, ease(t, 0.35))
		draw_set_transform(Vector2.ZERO, side * lerpf(-0.60, 1.0, t), Vector2(side, 1))
		draw_texture_rect(_ink, Rect2(-Vector2.ONE * extent * 0.5, Vector2.ONE * extent), false, Color(Color.WHITE, fade))
	else:
		var extent := radius * lerpf(1.10, 0.65, t)
		var dim := Vector2.ONE * extent
		# The painted star core is at (0.518, 0.566) of its cell.
		draw_texture_rect(_ink, Rect2(-dim * Vector2(0.518, 0.566), dim), false, Color(Color.WHITE, fade))
