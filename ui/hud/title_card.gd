class_name TitleCard
extends Control
## 出征時書頁上的章名與章徽。操控在整段演出期間仍然有效。

const Art = preload("res://ui/illustrated/fieldcraft_art.gd")
const MARGIN_X := 12.0
const BAND_HEIGHT := 46.0

var chapter_label: Label
var name_label: Label
var chapter_number := 1
var _plate := StyleBoxFlat.new()
var _open := 0.0
var _tween: Tween

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_plate.bg_color = Color("213632f5")
	_plate.border_color = Color("b49561")
	_plate.set_border_width_all(1)
	_plate.set_corner_radius_all(4)
	chapter_label = UiKit.label("", &"LabelLight", HORIZONTAL_ALIGNMENT_LEFT)
	chapter_label.name = "Chapter"
	chapter_label.add_theme_color_override(&"font_color", Color("ead5a8"))
	add_child(chapter_label)
	name_label = UiKit.label("", &"LabelTitle", HORIZONTAL_ALIGNMENT_LEFT)
	name_label.name = "LevelName"
	name_label.add_theme_color_override(&"font_color", Color("fff0c9"))
	add_child(name_label)
	resized.connect(_layout)
	visible = false

func play(chapter_text: String, level_text: String, total: float) -> void:
	chapter_number = clampi(GameState.chapter, 1, GameState.CHAPTER_COUNT)
	var parts := level_text.split(" ", false, 1)
	if parts.size() == 2 and parts[0].contains("-"):
		var number := parts[0].get_slice("-", 0)
		if number.is_valid_int():
			chapter_number = clampi(number.to_int(), 1, GameState.CHAPTER_COUNT)
		chapter_text = "%s  %s" % [chapter_text, parts[0]]
		level_text = parts[1]
	chapter_label.text = chapter_text
	name_label.text = level_text
	if _tween != null:
		_tween.kill()
	visible = true
	_layout()
	_set_open(0.0)
	_tween = create_tween().set_ignore_time_scale(true)
	var fade := minf(0.23, maxf(0.0, total) * 0.3)
	_tween.tween_method(_set_open, 0.0, 1.0, fade).set_trans(Tween.TRANS_SINE)
	_tween.tween_interval(maxf(0.0, total - 2.0 * fade))
	_tween.tween_method(_set_open, 1.0, 0.0, fade).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(hide)
	UiKit.play_sfx(&"whoosh")

func is_playing() -> bool:
	return visible and _tween != null and _tween.is_running()

func _set_open(amount: float) -> void:
	_open = amount
	modulate.a = amount
	queue_redraw()

func _band_rect() -> Rect2:
	var safe := SafeArea.get_safe_rect()
	var w := minf(218.0, safe.size.x - 10.0)
	return Rect2(floorf(safe.get_center().x - w * 0.5), floorf(safe.position.y + safe.size.y * 0.34 - BAND_HEIGHT * 0.5), w, BAND_HEIGHT)

func _layout() -> void:
	if name_label == null or not visible:
		return
	var r := _band_rect()
	var available := maxf(12, r.size.x - 48)
	Art.fit_label(chapter_label, chapter_label.text, available, 10, 7)
	Art.fit_label(name_label, name_label.text, available, 20, 8)
	chapter_label.position = r.position + Vector2(40, 3)
	name_label.position = r.position + Vector2(40, 17)
	queue_redraw()

func _draw() -> void:
	if _open <= 0.0:
		return
	var r := _band_rect()
	draw_style_box(_plate, r)
	var tint := StoryArt.chapter_color(chapter_number)
	var x := r.position.x + 35.5
	draw_line(Vector2(x, r.position.y + 9), Vector2(x, r.end.y - 9), Color(tint, 0.7), 0.7, true)
	draw_texture_rect(Art.chapter(chapter_number), Rect2(r.position + Vector2(3, 7), Vector2(31, 31)), false)
	draw_texture_rect(Art.mark(Art.CORNER), Rect2(r.end - Vector2(1, 1), Vector2(-7, -7)), false, Color(tint, 0.85))
