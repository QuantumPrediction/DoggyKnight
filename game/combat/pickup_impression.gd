class_name PickupImpression
extends Node2D
## A quiet, bounded collection mark. The pickup has already awarded its value.
const LIMIT := 10
const LIFE := 0.27
var snack := false
var elapsed := 0.0

static func leave(host: Node2D, is_snack: bool) -> void:
	if host.get_tree().get_node_count_in_group(&"pickup_impression") >= LIMIT:
		return
	var mark := PickupImpression.new()
	mark.snack = is_snack
	CombatFx.layer_for(host).add_child(mark)
	mark.global_position = host.global_position + Vector2(0, -2)

func _ready() -> void:
	add_to_group(&"combat_fx")
	add_to_group(&"pickup_impression")
	z_index = 2

func _process(delta: float) -> void:
	elapsed += delta * CombatFx.time_scale
	if elapsed >= LIFE:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var t := clampf(elapsed / LIFE, 0, 1)
	if snack:
		for i in 3:
			var angle := -2.65 + i * 1.05
			var at := Vector2.from_angle(angle) * (2.0 + 5.0*t) + Vector2(0, 4.0*t*t)
			draw_circle(at, 0.9 - 0.45*t, Color(Color("ffe3a0"), 1.0-t), true, -1.0, true)
	else:
		for i in 4:
			var axis := Vector2.from_angle(PI*0.25 + i*PI*0.5)
			draw_line(axis*(3.0 + 4.0*t), axis*(1.8 + 4.5*t), Color(Color("b0ffeb"), 1.0-t), 0.85, true)
