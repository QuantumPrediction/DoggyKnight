class_name CampPlayRibbon
extends Control
## A quiet, fixed header: actual seconds, grade thresholds and pause target.

signal pause_pressed()
var pause_button: Button
var title: Label
var clock_label: Label
var goal_label: Label
var ratio := 1.0
var warning := false
var thresholds: Array[int] = []
var current_score := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	title = _label(9, Color("f4e8cc"))
	clock_label = _label(9, Color("f4e8cc"))
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	goal_label = _label(8, Color("d9cbb0"))
	pause_button = UiKit.button("Ⅱ", &"ButtonAlt", Vector2(24, 24), true)
	pause_button.name = "PauseActivity"
	pause_button.accessibility_name = tr("CAMP_PLAY_PAUSE")
	pause_button.pressed.connect(func() -> void: pause_pressed.emit())
	add_child(pause_button)
	resized.connect(_layout)
	_layout()

func _label(points: int, color: Color) -> Label:
	var label := UiKit.label("", &"", HORIZONTAL_ALIGNMENT_LEFT)
	label.add_theme_font_size_override(&"font_size", points)
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_constant_override(&"outline_size", 0)
	add_child(label)
	return label

func _layout() -> void:
	if pause_button == null:
		return
	title.position = Vector2(4, 0)
	title.size = Vector2(maxf(44, size.x - 76), 13)
	clock_label.position = Vector2(size.x - 71, 0)
	clock_label.size = Vector2(39, 13)
	pause_button.position = Vector2(size.x - 26, 0)
	pause_button.size = Vector2(24, 24)
	goal_label.position = Vector2(4, 25)
	goal_label.size = Vector2(size.x - 8, 14)

func update_state(id: StringName, seconds: float, time_ratio: float, score: int, grading: MinigameGrading, playing: bool, warning_seconds: float = 3.0) -> void:
	title.text = tr("CAMP_RESULT_" + String(id).to_upper())
	clock_label.text = tr("CAMP_PLAY_SECONDS") % ceili(seconds)
	ratio = time_ratio
	warning = playing and seconds <= warning_seconds
	clock_label.add_theme_color_override(&"font_color", Color("f5b99c") if warning else Color("f4e8cc"))
	thresholds = grading.grade_thresholds
	current_score = score
	var grade := grading.grade_for(score)
	goal_label.text = tr("CAMP_PLAY_ALL_STARS") if grade >= thresholds.size() else tr("CAMP_PLAY_NEXT_STAR") % [grade + 1, maxi(0, thresholds[grade] - score)]
	queue_redraw()

static func style_hint(label: Label) -> void:
	label.add_theme_font_size_override(&"font_size", 9)
	label.add_theme_constant_override(&"outline_size", 0)
	label.add_theme_color_override(&"font_color", Color("f4e8cc"))
	var background := StyleBoxFlat.new()
	background.bg_color = Color("142b2bdf")
	background.set_corner_radius_all(3)
	background.content_margin_left = 3
	background.content_margin_right = 3
	label.add_theme_stylebox_override(&"normal", background)

func _draw() -> void:
	draw_rect(Rect2(Vector2(-4, -4), size + Vector2(8, 4)), Color("142b2bee"))
	var width := maxf(1, size.x - 38)
	draw_rect(Rect2(4, 17, width, 3), Color("52615a"))
	draw_rect(Rect2(4, 17, width * ratio, 3), Color("dcac76") if warning else Color("d8bf87"))
	# Small fixed thresholds show grade progress without moving the score.
	if not thresholds.is_empty():
		for i in thresholds.size():
			var x := 5.0 + width * float(thresholds[i]) / maxf(1, thresholds[-1])
			draw_circle(Vector2(minf(x, width + 4), 22), 1.1, Color("efd69c") if current_score >= thresholds[i] else Color("687870"))
