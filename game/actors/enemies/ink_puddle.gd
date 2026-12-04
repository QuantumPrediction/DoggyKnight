class_name InkPuddle
extends Node2D
## v2.7 章魚王的墨汁落地後留下的一小片暗區:淡入、停留 lifetime 秒、淡出後自己刪除。
## 只是畫面(不傷人、不擋路),放在地面層(在預警圈與角色之下,不會蓋住危險訊號)。在群組 combat_fx。

var _ink := BestiaryArt.subject("relics", &"ink")

var radius: float = 14.0
var lifetime: float = 4.0
var fade_time: float = 0.5

var _age: float = 0.0


static func spill(host: Node, at: Vector2, p_radius: float, p_lifetime: float) -> InkPuddle:
	if host == null or not host.is_inside_tree():
		return null
	var puddle := InkPuddle.new()
	puddle.radius = p_radius
	puddle.lifetime = p_lifetime
	CombatFx.layer_for(host, true).add_child(puddle)
	puddle.global_position = at
	return puddle


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_to_group(&"combat_fx")
	z_index = -2


func _process(delta: float) -> void:
	_age += delta * CombatFx.time_scale
	if _age >= lifetime:
		queue_free()
		return
	queue_redraw()


func is_fading() -> bool:
	return _age >= lifetime - fade_time


func _draw() -> void:
	var arrive := clampf(_age / 0.18, 0.0, 1.0)
	var fade := clampf((lifetime - _age) / maxf(fade_time, 0.001), 0.0, 1.0)
	var spread := lerpf(0.58, 1.0, ease(arrive, 0.48))
	var span := Vector2(radius*2.0, radius*1.28) * spread
	draw_texture_rect(_ink, Rect2(-span*0.5, span), false, Color(1, 1, 1, 0.78 * fade * arrive))
