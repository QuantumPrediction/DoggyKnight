class_name OutfitPaint
extends RefCounted
## Cloth recolouring is applied to the illustrated pose, never to collision sprites.
const INK := preload("res://ui/illustrated/hero_ink.gdshader")

static func ink(sid: String) -> ShaderMaterial:
	var shader := ShaderMaterial.new()
	shader.shader = INK
	if sid != "default":
		shader.set_shader_parameter("cloth", fabric(sid))
	return shader


static func fabric(sid: String) -> Color:
	match sid:
		"royal_coronation": return Color("ffd374")
		"sakura_samurai": return Color("ed3959")
		"starlight_astral": return Color("6553ed")
	return Color.TRANSPARENT


static func emblem(canvas: CanvasItem, sid: String, center: Vector2, radius: float, alpha := 1.0) -> void:
	if sid == "default":
		return
	var gold := Color("ffe6a0", alpha)
	var ink_color := Color("351f2d", alpha)
	var jewel := Color(fabric(sid), alpha)
	canvas.draw_circle(center, radius * 1.18, ink_color)
	canvas.draw_circle(center, radius, gold)
	canvas.draw_circle(center, radius * 0.82, jewel.darkened(0.43))
	if sid == "sakura_samurai":
		for i in 5:
			canvas.draw_circle(center + Vector2.UP.rotated(TAU * i / 5.0) * radius * 0.44, radius * 0.28, Color("ffd2da", alpha))
		canvas.draw_circle(center, radius * 0.18, gold)
	elif sid == "royal_coronation":
		var crown := PackedVector2Array()
		for p: Vector2 in [Vector2(-0.62,-0.4),Vector2(-0.22,0),Vector2(0,-0.58),Vector2(0.22,0),Vector2(0.62,-0.4),Vector2(0.4,0.39),Vector2(-0.4,0.39)]:
			crown.append(center + p * radius)
		canvas.draw_colored_polygon(crown, gold)
	else:
		var star := PackedVector2Array()
		for i in 8:
			star.append(center + Vector2.UP.rotated(TAU * i / 8.0) * radius * (0.76 if i % 2 == 0 else 0.24))
		canvas.draw_colored_polygon(star, Color("d3f7ff", alpha))
