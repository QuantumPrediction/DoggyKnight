class_name CampResultCard
extends Control
## The keepsake, score, earned rewards and way back share one physical card.

const ART: Texture2D = preload("res://assets/illustrated/camp/pastime_keepsakes.webp")
const DISPLAY: Font = preload("res://assets/fonts/StoryDisplay.tres")
const VARIANTS := {
	&"scroll": [0, &"CAMP_RESULT_SCROLL", Color("533a34")],
	&"wake": [1, &"CAMP_RESULT_WAKE", Color("303b54")],
	&"fish": [2, &"CAMP_RESULT_FISH", Color("234647")],
}
const PAPER := Color("f0e1be")
const INK := Color("2e342e")
const FOIL := Color("b6965d")
const HEIGHT := 199.0

var grade_label: Label
var score_label: Label
var extra_label: Label
var reward_label: Label
var return_button: Button

var _activity: Label
var _keepsake: TextureRect
var _binding := Color("32433c")
var _lit := 0
var _pop: Array[float] = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keepsake = TextureRect.new()
	_keepsake.name = "Keepsake"
	_keepsake.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_keepsake.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_keepsake.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_keepsake.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_keepsake)
	_activity = _label(&"Activity", 11, Color("ffebc5"), HORIZONTAL_ALIGNMENT_LEFT)
	grade_label = _label(&"Grade", 17, Color("fff2d5"), HORIZONTAL_ALIGNMENT_LEFT)
	grade_label.add_theme_font_override(&"font", DISPLAY)
	score_label = _label(&"Score", 14, INK)
	score_label.add_theme_font_override(&"font", DISPLAY)
	extra_label = _label(&"Detail", 10, Color("564b39"))
	reward_label = _label(&"Rewards", 11, INK)
	reward_label.add_theme_constant_override(&"line_spacing", -2)
	return_button = UiKit.button(tr("CAMP_RESULT_RETURN"), &"ButtonAlt", Vector2(116, 24))
	return_button.name = "ReturnToCamp"
	return_button.disabled = true
	add_child(return_button)
	resized.connect(_layout)
	_layout()

func _label(id: StringName, points: int, ink: Color, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := UiKit.label("", &"", align)
	label.name = id
	label.add_theme_font_size_override(&"font_size", points)
	label.add_theme_color_override(&"font_color", ink)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(label)
	return label

func keepsake_texture() -> Texture2D:
	return _keepsake.texture


func set_activity(id: StringName) -> void:
	if VARIANTS.has(id):
		var variant: Array = VARIANTS[id]
		var stamp := AtlasTexture.new()
		stamp.atlas = ART
		stamp.region = Rect2(256 * int(variant[0]), 0, 256, 256)
		stamp.filter_clip = true
		_keepsake.texture = stamp
		_activity.text = tr(variant[1])
		_binding = variant[2]
	else:
		_activity.text = tr("CAMP_RESULT_TITLE")
		_keepsake.hide()
	queue_redraw()

func _place(item: Control, x: float, y: float, width: float, height: float) -> void:
	item.position = Vector2(x, y)
	item.size = Vector2(width, height)

func _layout() -> void:
	if return_button == null or size.x < 1.0:
		return
	_place(_keepsake, 8, 4, 51, 54)
	_place(_activity, 65, 2, size.x - 69, 16)
	_place(grade_label, 65, 20, size.x - 69, 25)
	_place(score_label, 6, 64, size.x - 12, 21)
	_place(extra_label, 5, 85, size.x - 10, 15)
	_place(reward_label, 5, 102, size.x - 10, 63)
	var button_width := minf(124, size.x - 24)
	_place(return_button, floorf((size.x - button_width) * 0.5), HEIGHT - 29, button_width, 24)

func star_position(index: int) -> Vector2:
	return Vector2(72 + index * 20, 54)

func set_stars(lit: int, pop: Array[float]) -> void:
	_lit = lit
	_pop = pop
	queue_redraw()

func _draw() -> void:
	if size.x < 1.0:
		return
	var panel := Rect2(Vector2.ZERO, size)
	draw_rect(Rect2(Vector2(1, 2), size), Color("252321aa"))
	draw_rect(panel, Color("5d4c35"))
	draw_rect(panel.grow(-1), PAPER)
	draw_rect(Rect2(2, 2, size.x - 4, 61), _binding)
	draw_line(Vector2(2, 63), Vector2(size.x - 2, 63), FOIL, 1)
	draw_arc(Vector2(33, 31), 26, PI * 0.64, PI * 2.40, 40, Color(FOIL, 0.66), 0.8, true)
	draw_line(Vector2(19, 100), Vector2(size.x - 19, 100), Color("bca782"), 0.7)
	for i in 3:
		var pop := _pop[i] / 0.35 if i < _pop.size() and i < _lit else 0.0
		MinigameUi.draw_star(self, star_position(i), 7.0 + sin(pop * PI), i < _lit)
