extends CanvasLayer
## 一頁有書籤的布面封皮覆蓋場景。完全合上才換景，揭開後才恢復輸入。
signal covered
signal revealed

const Art = preload("res://ui/illustrated/fieldcraft_art.gd")
const CLOTH := Color("203a35")
const RULE := Color("b89560")
var _wipe: Control
var _progress := 0.0
var _ticket := 0
var _tween: Tween

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_wipe = Control.new()
	_wipe.name = "Wipe"
	_wipe.set_anchors_preset(Control.PRESET_FULL_RECT)
	_wipe.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_wipe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wipe.draw.connect(_draw_wipe)
	add_child(_wipe)

func cover(duration: float = 0.25) -> void:
	_ticket += 1
	var mine := _ticket
	_wipe.mouse_filter = Control.MOUSE_FILTER_STOP
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null and duration >= 0.08:
		sfx.call(&"play", &"whoosh", -4.0)
	await _animate(1.0, duration)
	if mine == _ticket:
		covered.emit()

func reveal(duration: float = 0.25) -> void:
	_ticket += 1
	var mine := _ticket
	_wipe.mouse_filter = Control.MOUSE_FILTER_STOP
	await _animate(0.0, duration)
	if mine == _ticket:
		_wipe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		revealed.emit()

func is_covered() -> bool:
	return _progress >= 0.999

func progress() -> float:
	return _progress

func _animate(target: float, duration: float) -> void:
	if _tween != null:
		_tween.kill()
	if duration <= 0.0 or is_equal_approx(target, _progress):
		_set_progress(target)
		return
	var move := create_tween().set_ignore_time_scale(true)
	_tween = move
	move.tween_method(_set_progress, _progress, target, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	while move.is_running():
		await get_tree().process_frame

func _set_progress(value: float) -> void:
	_progress = clampf(value, 0, 1)
	_wipe.queue_redraw()

func _draw_wipe() -> void:
	if _progress <= 0:
		return
	var view := _wipe.get_viewport_rect().size
	var w := view.x * _progress
	var h := view.y
	_wipe.draw_rect(Rect2(0, 0, w, h), CLOTH)
	# 封皮固定在頁緣上，翻到中途或反向揭頁也保持在同一個位置。
	var edge := minf(w, 8)
	var rim := PackedVector2Array([Vector2(w-edge,0), Vector2(w,0), Vector2(w,h), Vector2(w-edge,h)])
	_wipe.draw_polygon(rim, PackedColorArray([Color("244038"), Color("b58b52"), Color("b58b52"), Color("244038")]))
	if w > 9:
		_wipe.draw_line(Vector2(w-7, 0), Vector2(w-7, h), RULE, 0.8, true)
	if w > 26:
		var corner := Vector2(w - 23, 6)
		_wipe.draw_texture_rect(Art.mark(Art.RIBBON), Rect2(corner, Vector2(14, 24)), false)
		_wipe.draw_line(Vector2(4, h-6), Vector2(w-10, h-6), Color("68735b"), 0.7, true)
