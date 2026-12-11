class_name CutIn
extends Control
## The folio opens over unused HUD space. The arena and interactive controls stay clear.
const TITLE: Font = preload("res://assets/fonts/StoryDisplay.tres")
const ROUND_TABLE_ART_PATH := "res://assets/illustrated/vfx/round_table_ult_cutin.webp"
const SIZES: Array[Vector2] = [Vector2(128, 28), Vector2(101, 23), Vector2(144, 20), Vector2(128, 19), Vector2(82, 18), Vector2(67, 15)]
var _role: StringName
var active_character: StringName = &"golden_knight"
var active_label: String = ""
var is_round_table: bool = false
var rendered_font_size: int = 0
var _painting: Texture2D
var _base_name: String = ""
var _name_text: String = ""
var _clock: Tween
var _phase := 0.0
var _reserved: Array[Control] = []
var folio_rect := Rect2()
var _safe := Rect2()
var _game := Rect2()
var _slot := Rect2()

static func round_table_texture() -> Texture2D:
	if ResourceLoader.exists(ROUND_TABLE_ART_PATH):
		return load(ROUND_TABLE_ART_PATH) as Texture2D
	return null

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	set_anchors_preset(Control.PRESET_FULL_RECT)
	hide()

func play(total: float = 0.6, protected_controls: Array[Control] = [], round_table: bool = false) -> void:
	if _clock != null:
		_clock.kill()
	active_character = GameState.current_character()
	_role = Characters.archetype(active_character)
	var active_rt := RoundTableHeroes.active_hero()
	var rt_tex := round_table_texture()
	is_round_table = round_table
	if is_round_table and rt_tex != null:
		_painting = rt_tex
	elif active_rt != &"" and RoundTableHeroes.banner_texture(active_rt) != null:
		_painting = RoundTableHeroes.banner_texture(active_rt)
	else:
		_painting = UltimateArt.folio(active_character)
	_base_name = RoundTableHeroes.ultimate_name(active_rt) if active_rt != &"" else Characters.ultimate_name(active_character)
	_name_text = tr("UI_CUTIN_ROUND_TABLE") % _base_name if is_round_table else _base_name
	active_label = _name_text
	rendered_font_size = 0
	_reserved = protected_controls
	_phase = 0.0
	_safe = Rect2()
	show()
	_advance(0.0)
	_clock = create_tween().set_ignore_time_scale(true)
	_clock.tween_method(_advance, 0.0, 1.0, total)
	_clock.tween_callback(hide)
	UiKit.play_fanfare(&"ultimate")

## Hold a specific normalized reveal phase (for deterministic visual audits).
func freeze_at(phase: float) -> void:
	if _clock != null:
		_clock.kill()
		_clock = null
	_advance(clampf(phase, 0.0, 1.0))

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

func _fit_caption_points(text: String, max_width: float, start_points: int, min_points: int) -> int:
	var pts := start_points
	while pts > min_points and TITLE.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, pts).x > max_width:
		pts -= 1
	return pts

func _draw() -> void:
	if not visible or not folio_rect.has_area() or _painting == null:
		return
	var quiet := ControlsConfig.reduce_flashes()
	var reveal := 1.0 if quiet else smoothstep(0.0, 0.15, _phase)
	var opacity := 1.0 - smoothstep(0.76, 1.0, _phase)
	if reveal < 0.005 or opacity < 0.005:
		return
	var r := folio_rect
	var dim := _painting.get_size()
	var crop := r.size * minf(dim.x / r.size.x, dim.y / r.size.y) / (1.0 if quiet else lerpf(1.0, 1.045, _phase))
	var source := Rect2((dim - crop) * Vector2(0.35, 0.32), crop)
	var stage := Rect2(r.position, Vector2(r.size.x * reveal, r.size.y))
	source.size.x *= reveal
	draw_texture_rect_region(_painting, stage, source, Color(Color.WHITE, opacity))
	var foil := Color("ffe59c") if is_round_table else UltimateArt.FOIL[UltimateArt.index(_role)]
	# Subtle dark scrim on the right caption zone keeps multilingual skill names razor-sharp.
	if reveal >= 0.45:
		var scrim_x := r.position.x + r.size.x * 0.36
		var scrim_w := maxf(0.0, stage.end.x - scrim_x)
		if scrim_w > 1.0:
			draw_rect(Rect2(scrim_x, stage.position.y, scrim_w, stage.size.y), Color(0.08, 0.10, 0.13, opacity * 0.56), true)
	# Sweeping gilded highlight strictly clipped inside stage.
	var sheen_t := smoothstep(0.08, 0.72, _phase)
	if not quiet and sheen_t > 0.01 and sheen_t < 0.99 and stage.size.x > 6.0:
		var band_w := clampf(stage.size.x * 0.16, 4.0, 16.0)
		var sx := lerpf(stage.position.x, stage.end.x - band_w, sheen_t)
		var glint := Rect2(sx, stage.position.y + 1.0, band_w, maxf(1.0, stage.size.y - 2.0))
		draw_rect(glint, Color(Color("fff6d6"), opacity * 0.24 * sin(sheen_t * PI)), true)
	# Gilded double-bezel frame strictly inside stage.
	draw_rect(stage, Color(foil, opacity * 0.92), false, -1.0)
	if stage.size.x > 4.0 and stage.size.y > 4.0:
		draw_rect(stage.grow(-1.5), Color(Color("fff3cf"), opacity * 0.36), false, -1.0)
	var name_alpha := opacity if quiet else smoothstep(0.10, 0.20, _phase) * opacity
	if name_alpha <= 0.0 or reveal < 0.90:
		return
	var available := r.size.x * 0.62
	var start_pts := maxi(7, roundi(r.size.y * 0.48))
	var caption := _name_text
	var points := _fit_caption_points(caption, available - 2.0, start_pts, 4)
	# On narrow notched slots, drop long Round Table prefix rather than shrinking below crisp 6pt.
	if is_round_table and points < 6 and not _base_name.is_empty():
		var compact_pts := _fit_caption_points(_base_name, available - 2.0, start_pts, 5)
		if compact_pts > points:
			caption = _base_name
			points = compact_pts
	rendered_font_size = points
	var label_x := r.position.x + r.size.x * 0.37
	var baseline := r.get_center().y + (TITLE.get_ascent(points) - TITLE.get_descent(points)) * 0.5
	var pen := Vector2(label_x, baseline).round()
	draw_string_outline(TITLE, pen, caption, HORIZONTAL_ALIGNMENT_CENTER, available, points, 1, Color(Color("241f23"), name_alpha))
	draw_string(TITLE, pen, caption, HORIZONTAL_ALIGNMENT_CENTER, available, points, Color(foil, name_alpha))
