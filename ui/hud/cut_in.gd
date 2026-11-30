class_name CutIn
extends Control
## The folio opens over unused HUD space. The arena and interactive controls stay clear.
const TITLE: Font = preload("res://assets/fonts/StoryDisplay.tres")
const SIZES: Array[Vector2] = [Vector2(128, 28), Vector2(101, 23), Vector2(82, 18), Vector2(67, 15)]
var _role: StringName
var _painting: Texture2D
var _name_text: String
var _clock: Tween
var _phase := 0.0
var _reserved: Array[Control] = []
var folio_rect := Rect2()
var _safe := Rect2()
var _game := Rect2()
var _slot := Rect2()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	set_anchors_preset(Control.PRESET_FULL_RECT)
	hide()

func play(total: float = 0.6, protected_controls: Array[Control] = []) -> void:
	if _clock != null:
		_clock.kill()
	_role = HeroClasses.valid_id(GameState.hero_class)
	_painting = UltimateArt.folio(_role)
	_name_text = tr(HeroClasses.get_data(_role).ultimate_name)
	_reserved = protected_controls
	_phase = 0.0
	_safe = Rect2()
	show()
	_advance(0.0)
	_clock = create_tween().set_ignore_time_scale(true)
	_clock.tween_method(_advance, 0.0, 1.0, total)
	_clock.tween_callback(hide)
	UiKit.play_sfx(&"whoosh")

func is_playing() -> bool:
	return visible and _clock != null and _clock.is_running()

func _advance(value: float) -> void:
	_phase = value
	var occupied: Array[Rect2] = []
	for node in _reserved:
		if is_instance_valid(node) and node.is_visible_in_tree():
			occupied.append(node.get_global_rect().grow(1))
	var safe := SafeArea.get_safe_rect()
	var game := SafeArea.get_game_rect()
	# A hit may start a combo mid-title. Reserve its right-hand column before the first frame.
	occupied.append(Rect2(safe.end.x - 45, safe.position.y + 39, 45, 38))
	if safe != _safe or game != _game:
		_safe = safe
		_game = game
		_slot = available_rect(safe, game, occupied)
	folio_rect = _slot
	for obstacle in occupied:
		if obstacle.intersects(_slot):
			folio_rect = Rect2()
			break
	queue_redraw()

static func available_rect(safe: Rect2, game: Rect2, occupied: Array[Rect2]) -> Rect2:
	var top := Rect2(safe.position + Vector2(4, 42), Vector2(safe.size.x - 8, game.position.y + Layout.ARENA_RECT.position.y - 2 - (safe.position.y + 42)))
	var bottom_y := maxf(safe.position.y + 2, game.position.y + Layout.ARENA_RECT.end.y + 2)
	var bottom := Rect2(safe.position.x + 4, bottom_y, safe.size.x - 8, safe.end.y - 2 - bottom_y)
	for dim in SIZES:
		for strip: Rect2 in [top, bottom]:
			if dim.x > strip.size.x or dim.y > strip.size.y:
				continue
			for anchor: float in [0.5, 0.0, 1.0]:
				var origin := strip.position + Vector2((strip.size.x - dim.x) * anchor, (strip.size.y - dim.y) * 0.5)
				var candidate := Rect2(origin.floor(), dim)
				if occupied.all(func(other: Rect2) -> bool: return not candidate.intersects(other)):
					return candidate
	return Rect2()

func _draw() -> void:
	if not visible or not folio_rect.has_area() or _painting == null:
		return
	var reveal := smoothstep(0.0, 0.15, _phase)
	var opacity := 1.0 - smoothstep(0.76, 1.0, _phase)
	if reveal < 0.005 or opacity < 0.005:
		return
	var r := folio_rect
	var dim := _painting.get_size()
	var crop := r.size * minf(dim.x / r.size.x, dim.y / r.size.y) / lerpf(1.0, 1.045, _phase)
	var source := Rect2((dim - crop) * Vector2(0.35, 0.32), crop)
	var stage := Rect2(r.position, Vector2(r.size.x * reveal, r.size.y))
	source.size.x *= reveal
	draw_texture_rect_region(_painting, stage, source, Color(Color.WHITE, opacity))
	var foil := UltimateArt.FOIL[UltimateArt.index(_role)]
	draw_rect(stage, Color(foil, opacity * 0.86), false, -1.0)
	var name_alpha := smoothstep(0.10, 0.20, _phase) * opacity
	if name_alpha <= 0.0 or reveal < 0.90:
		return
	var available := r.size.x * 0.50
	var points := maxi(7, roundi(r.size.y * 0.53))
	while points > 6 and TITLE.get_string_size(_name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x > available - 2:
		points -= 1
	var label_x := r.position.x + r.size.x * 0.49
	var baseline := r.get_center().y + (TITLE.get_ascent(points) - TITLE.get_descent(points)) * 0.5
	var pen := Vector2(label_x, baseline).round()
	draw_string_outline(TITLE, pen, _name_text, HORIZONTAL_ALIGNMENT_CENTER, available, points, 1, Color(Color("241f23"), name_alpha))
	draw_string(TITLE, pen, _name_text, HORIZONTAL_ALIGNMENT_CENTER, available, points, Color(foil, name_alpha))
