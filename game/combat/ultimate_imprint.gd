class_name UltimateImprint
extends Node2D
## Ground art follows the resolved cast. Warnings and actors draw above it.
const LIFETIME := 0.38
var role: StringName
var radius: float
var side: float
var direction := Vector2.RIGHT
var age := 0.0
var _ink: Texture2D

static func place(host: Node, id: StringName, at: Vector2, reach: float, face: Vector2) -> void:
	var mark := UltimateImprint.new()
	mark.role = id
	mark.radius = reach
	mark.side = -1.0 if face.x < 0.0 else 1.0
	mark.direction = face.normalized() if face != Vector2.ZERO else Vector2.RIGHT
	mark._ink = UltimateArt.stroke(id)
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
	var alpha := 1.0 - smoothstep(0.28, 1.0, t)
	if ControlsConfig.reduce_flashes():
		_stamp(Vector2.ZERO, Vector2.ONE * clampf(radius * 0.75, 17, 30), alpha * 0.9)
		return
	var sweep := ease(t, 0.4)
	var span := radius * lerpf(0.72, 1.70, sweep)
	match role:
		&"knight":
			draw_set_transform(Vector2.ZERO, side * lerpf(-0.65, 0.95, t), Vector2(side, 1))
			_stamp(Vector2.ZERO, Vector2.ONE * span, alpha)
		&"mage":
			var size_at_target := radius * lerpf(1.18, 0.62, t)
			_stamp(Vector2.UP * radius * (1.0 - sweep) * 0.32, Vector2.ONE * size_at_target, alpha)
		&"archer":
			draw_set_transform(Vector2.ZERO, direction.angle())
			_stamp(Vector2(-4.0 * t, 0), Vector2(25 - 5 * t, 14 + 9 * sweep), alpha)
		&"shield_warden":
			# Two halves of the same crest lock at the caster.
			var dim := Vector2.ONE * radius * 1.12
			var half := Vector2(dim.x * 0.5, dim.y)
			var source_half := Vector2(_ink.get_width() * 0.5, _ink.get_height())
			for i in 2:
				var offset := (-1.0 if i == 0 else 1.0) * radius * 0.34 * (1.0 - sweep)
				draw_texture_rect_region(_ink, Rect2(Vector2(half.x * (i - 1) + offset, -half.y * 0.5), half),
						Rect2(Vector2(source_half.x * i, 0), source_half), Color(Color.WHITE, alpha))
		&"storm_weaver":
			var bolt := PackedVector2Array([Vector2(-0.28,-0.86), Vector2(0.04,-0.50), Vector2(-0.16,-0.44), Vector2.ZERO])
			for i in bolt.size():
				bolt[i] *= radius * (1.0 - 0.55 * t)
			draw_polyline(bolt, Color(0.74, 0.83, 1.0, alpha), 1.5, true)
			_stamp(Vector2.ZERO, Vector2.ONE * radius * lerpf(0.46, 1.18, sweep), alpha)
		&"dawn_knight":
			for i in range(-2, 3):
				var ray := Vector2.UP.rotated(i * 0.26)
				draw_line(ray * radius * 0.18, ray * radius * (0.30 + 0.62 * sweep), Color(1.0, 0.84, 0.52, alpha * 0.82), 1.2, true)
			_stamp(Vector2.UP * radius * 0.25 * sweep, Vector2.ONE * radius * 1.05, alpha)
		&"lancelot_shiba":
			draw_set_transform(direction * radius * lerpf(-0.23, 0.43, sweep), direction.angle())
			_stamp(Vector2.ZERO, Vector2(span, radius * 0.78), alpha)
		&"tristan_corgi":
			for base in [0.15, 0.38]:
				draw_arc(Vector2.ZERO, radius * (base + sweep * 0.53), 0.18, PI - 0.18, 24,
						Color(0.55, 0.86, 1.0, alpha * 0.85), 1.2, true)
			_stamp(Vector2.ZERO, Vector2.ONE * radius * lerpf(0.64, 1.04, sweep), alpha)

func _stamp(center: Vector2, dim: Vector2, opacity: float) -> void:
	draw_texture_rect(_ink, Rect2(center - dim * 0.5, dim), false, Color(Color.WHITE, opacity))
