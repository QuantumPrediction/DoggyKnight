class_name CharacterFlash
extends Sprite2D
var age: float = 0.0
var lifetime: float = 0.42

static func place(host: Node, id: StringName, at: Vector2, diameter: float) -> void:
	if host == null or not host.is_inside_tree():
		return
	var painting := StoryArt.texture("characters/%s_ultimate" % id)
	if painting == null:
		return
	var mark := CharacterFlash.new()
	mark.texture = painting
	mark.scale = Vector2.ONE * diameter / maxf(painting.get_width(), painting.get_height())
	mark.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	CombatFx.layer_for(host, true).add_child(mark)
	mark.global_position = at
	mark.add_to_group(&"combat_fx")

func _process(delta: float) -> void:
	age += delta * CombatFx.time_scale
	modulate.a = 1.0 - clampf(age / lifetime, 0.0, 1.0)
	if age >= lifetime:
		queue_free()
