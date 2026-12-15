class_name PawTrail
extends Node2D
## Pooled GroundFx storybook paw-print trail for running canine knights (v1.2).
## Zero per-step node allocations; renders soft biome-tinted paw pads that fade naturally.

const MAX_PRINTS: int = 24
const PRINT_LIFE: float = 1.65

var _prints: Array[Dictionary] = []
var _side: float = 1.0


func _ready() -> void:
	name = "PawTrail"
	z_index = -1


static func biome_tint(chapter: int) -> Color:
	match chapter:
		2: return Color("3f372e", 0.34) # Castle cobblestone
		3: return Color("2c4752", 0.32) # Misty lakeside
		4: return Color("967048", 0.38) # Warm beach sand
		5: return Color("5a7a99", 0.42) # Crisp alpine snow
		6: return Color("5e3e28", 0.34) # Autumn Avalon earth
		_: return Color("334c2b", 0.30) # Sunlit meadow grass


func stamp(world_pos: Vector2, heading: Vector2, chapter: int = 1) -> void:
	if ControlsConfig.reduce_motion():
		return
	var dir := heading.normalized() if heading.length() > 0.01 else Vector2.RIGHT
	var perp := Vector2(-dir.y, dir.x) * (_side * 2.2)
	_side = -_side
	if _prints.size() >= MAX_PRINTS:
		_prints.pop_front()
	_prints.append({
		"pos": world_pos + perp + Vector2(0.0, 4.0),
		"angle": dir.angle(),
		"age": 0.0,
		"color": biome_tint(chapter),
	})
	queue_redraw()


func clear_prints() -> void:
	if not _prints.is_empty():
		_prints.clear()
		queue_redraw()


func active_count() -> int:
	return _prints.size()


func _process(delta: float) -> void:
	if _prints.is_empty():
		return
	var step := delta * CombatFx.time_scale
	for i in range(_prints.size() - 1, -1, -1):
		_prints[i].age = float(_prints[i].age) + step
		if float(_prints[i].age) >= PRINT_LIFE:
			_prints.remove_at(i)
	queue_redraw()


func _draw() -> void:
	for p in _prints:
		var life := 1.0 - clampf(float(p.age) / PRINT_LIFE, 0.0, 1.0)
		var base_col: Color = p.color
		var col := Color(base_col.r, base_col.g, base_col.b, base_col.a * life * life)
		var local_pos := to_local(p.pos as Vector2)
		draw_set_transform(local_pos, float(p.angle))
		# Main heel pad + 3 tiny toe beans
		draw_circle(Vector2(-0.8, 0.0), 1.45, col)
		draw_circle(Vector2(1.1, -1.2), 0.72, col)
		draw_circle(Vector2(1.5, 0.0), 0.72, col)
		draw_circle(Vector2(1.1, 1.2), 0.72, col)
	draw_set_transform(Vector2.ZERO)
