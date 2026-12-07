class_name CampPlayRibbon
extends Control
## A quiet, fixed header: actual seconds, grade thresholds and pause target.

signal pause_pressed()
var pause_button: Button
var title: Label
var clock_label: Label
var goal_label: Label
var earned := 0
var ratio := 1.0
var warning := false
var thresholds: Array[int] = []
var current_score := 0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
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
	title.position = Vector2(5, 0)
	title.size = Vector2(maxf(40, size.x - 86), 13)
	clock_label.position = Vector2(size.x - 65, 0)
	clock_label.size = Vector2(33, 13)
	pause_button.position = Vector2(size.x - 26, 0)
	pause_button.size = Vector2(24, 24)
	goal_label.position = Vector2(36, 23)
	goal_label.size = Vector2(size.x - 40, 14)

func update_state(id: StringName, seconds: float, time_ratio: float, score: int, grading: MinigameGrading, playing: bool, warning_seconds: float = 3.0) -> void:
	title.text = tr("CAMP_RESULT_" + String(id).to_upper())
	clock_label.text = tr("CAMP_PLAY_SECONDS") % ceili(seconds)
	ratio = time_ratio
	warning = playing and seconds <= warning_seconds
	clock_label.add_theme_color_override(&"font_color", Color("f5b99c") if warning else Color("f4e8cc"))
	thresholds = grading.grade_thresholds
	current_score = score
	earned = grading.grade_for(score)
	var grade := earned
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
	var cloth := Rect2(Vector2(-4, -4), size + Vector2(8, 4))
	CampWorkshopArt.background(self, "cloth", cloth)
	draw_rect(cloth, Color(0.04, 0.1, 0.1, 0.65))
	draw_line(Vector2(cloth.position.x, size.y - 0.5), Vector2(cloth.end.x, size.y - 0.5), Color("b49c6b"), 0.7, true)
	CampWorkshopArt.fit(self, CampWorkshopArt.prop(11), Rect2(size.x - 69, 0, 10, 13))
	var start := Vector2(5, 18)
	var end := Vector2(maxf(6, size.x - 32), start.y)
	var tip := start.lerp(end, clampf(ratio, 0, 1))
	draw_line(start, end, Color("465348"), 3.0, true)
	if tip.x > start.x:
		draw_line(start, tip, Color("eaa17a") if warning else Color("d6bd84"), 2.2, true)
	draw_circle(tip, 1.8, Color("f5ddac"), true, -1.0, true)
	# The hourglass owns the time track. Earned stars form their own score row.
	for i in mini(3, thresholds.size()):
		MinigameUi.draw_star(self, Vector2(8.5 + i * 9.3, 30), 4.4, earned > i)
