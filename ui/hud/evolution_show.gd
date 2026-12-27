class_name EvolutionShow
extends Control
## Combine the two source icons inside the level shield. The HUD reserves
## the same caption row as a normal upgrade, leaving the arena unobstructed.

signal changed

const MERGE_TIME := 0.25
const HOLD_TIME := 1.0

var left_icon: TextureRect
var right_icon: TextureRect
var result_icon: TextureRect
var name_label: Label
var evolution_id: StringName = &""

var _badge: Control
var _queue: Array[StringName] = []
var _tween: Tween
var _playing := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_badge = Control.new()
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_badge)
	left_icon = _icon("Left", 10)
	right_icon = _icon("Right", 10)
	result_icon = _icon("Result", 18)
	name_label = UiKit.label("", &"LabelLight", HORIZONTAL_ALIGNMENT_RIGHT)
	name_label.name = "Name"
	name_label.add_theme_color_override(&"font_color", Color("ffdc79"))
	add_child(name_label)
	hide()
	EventBus.trick_evolved.connect(play)


func _icon(node_name: String, side: float) -> TextureRect:
	var icon := UiKit.texture_rect(null)
	icon.name = node_name
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size = Vector2.ONE * side
	icon.pivot_offset = icon.size * 0.5
	_badge.add_child(icon)
	return icon


func place_badge(rect: Rect2) -> void:
	_badge.position = rect.get_center()


func is_playing() -> bool:
	return _playing


func play(id: StringName) -> void:
	if _playing:
		_queue.append(id)
		return
	var parents := EvolutionInfo.parents_of(id)
	if parents.size() != 2:
		push_error("Invalid evolution sources for %s" % id)
		return
	_playing = true
	evolution_id = id
	left_icon.texture = EvolutionInfo.icon_of(parents[0])
	right_icon.texture = EvolutionInfo.icon_of(parents[1])
	result_icon.texture = EvolutionInfo.icon_of(id)
	name_label.text = tr("UI_TRICK_EVOLVE") + " " + tr(EvolutionInfo.name_key(id))
	modulate.a = 1.0
	show()
	changed.emit()
	result_icon.hide()
	_tween = create_tween().set_ignore_time_scale(true)
	for icon: TextureRect in [left_icon, right_icon]:
		icon.show()
		var offset := -5.0 if icon == left_icon else 5.0
		icon.position = -icon.pivot_offset + Vector2(offset, offset * 0.5)
		_tween.parallel().tween_property(icon, "position", -icon.pivot_offset, MERGE_TIME).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(_merge)
	_tween.tween_property(result_icon, "scale", Vector2.ONE, 0.16).from(Vector2.ONE * 0.65).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(HOLD_TIME)
	_tween.tween_property(self, "modulate:a", 0.0, 0.18)
	_tween.tween_callback(_finish)


func _merge() -> void:
	left_icon.hide()
	right_icon.hide()
	result_icon.position = -result_icon.pivot_offset
	result_icon.show()
	UiKit.play_sfx(&"evolve")
	Haptics.play(&"medium")


func _finish() -> void:
	_playing = false
	if not _queue.is_empty():
		play(_queue.pop_front())
		return
	hide()
	changed.emit()
