class_name BossCounterSign
extends Node2D
## The ring marks the relevant world position. The caption stays below the boss bar.
const FONT: Font = preload("res://assets/fonts/StoryDisplay.tres")
const INK := Color("26202e")
const GOLD := Color("ffdb8e")
const JADE := Color("a4f3df")
var message: StringName
var confirmed := false
var point: Vector2
var radius: float
var emblem: Texture2D

static func attach(host: BossBase, art: Texture2D) -> BossCounterSign:
	var sign := BossCounterSign.new()
	sign.name = "CounterSign"
	sign.emblem = art
	sign.top_level = true
	sign.z_as_relative = false
	sign.z_index = 6
	sign.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sign.hide()
	host.add_child(sign)
	sign.global_position = Vector2.ZERO
	return sign

func mark(at: Vector2, size: float, copy: StringName, success := false) -> void:
	if visible and message == copy and confirmed == success and point.is_equal_approx(at) and is_equal_approx(size, radius):
		return
	point = at
	radius = size
	message = copy
	confirmed = success
	show()
	queue_redraw()

func clear() -> void:
	hide()
	message = &""
	confirmed = false

func _draw() -> void:
	var color := JADE if confirmed else GOLD
	draw_arc(point, radius, 0, TAU, 48, Color(INK, 0.9), 2.6, true)
	draw_arc(point, radius, 0, TAU, 48, color, 1.15, true)
	var offset := Vector2(-1 if point.x > 90 else 1, -0.45).normalized()
	var seal := point + offset * (radius + 6)
	draw_line(point + offset * radius, seal, INK, 2, true)
	draw_circle(seal, 7.0, Color(INK, 0.92), true, -1, true)
	if emblem != null:
		draw_texture_rect(emblem, Rect2(seal - Vector2(7, 7), Vector2(14, 14)), false)
	var copy := tr(message)
	var font_size := 8
	if FONT.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > 158:
		font_size = 7
	var w := minf(174.0, FONT.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + 14.0)
	# Reef captions sit between the kraken and the mooring. Keep the world marker anchored.
	var caption_y := 143.0 if String(message).begins_with("BOSS_REEF_") else 107.0
	var rect := Rect2((180.0 - w) * 0.5, caption_y, w, 12)
	draw_rect(rect, Color(INK, 0.88))
	draw_line(rect.position, Vector2(rect.end.x, rect.position.y), color, 0.75, true)
	draw_string(FONT, rect.position + Vector2(0, 9), copy, HORIZONTAL_ALIGNMENT_CENTER, w, font_size, color)
