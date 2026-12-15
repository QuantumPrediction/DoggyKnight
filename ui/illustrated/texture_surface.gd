extends Control
const TITLE_FONT: Font = preload("res://assets/fonts/StoryDisplay.tres")
const CAPTION_FONT: Font = preload("res://assets/fonts/StorySerif.otf")
## Re-skins existing controls without changing their layout, signals or hit targets.
var _source: Control
var _path: String = ""
var _kind: String = ""
var _tex: Texture2D
var _last_size := Vector2.ZERO
var _code: String = ""
var _ultimate_role: StringName

func _ready() -> void:
	_source = get_parent() as Control
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visibility_changed.connect(_sync_visibility)
	_sync_visibility()

func _sync_visibility() -> void:
	set_process(is_visible_in_tree())
	if is_visible_in_tree():
		_update()

func _process(_delta: float) -> void:
	_update()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _kind == "logo":
		queue_redraw()

func _update() -> void:
	if _source == null:
		return
	var original: Texture2D
	if _source is TextureButton:
		var button := _source as TextureButton
		original = button.texture_pressed if button.is_pressed() and button.texture_pressed != null else button.texture_normal
	else:
		original = _source.get("texture") as Texture2D
	var path := original.resource_path if original != null else ""
	var role := _ultimate_role
	if _kind == "ultimate" or (path != _path and path.begins_with("res://assets/ui/ultimate_")):
		role = UltimateArt.active_role()
	if path != _path or (_kind == "ultimate" and _ultimate_role != role):
		_path = path
		_kind = ""
		_tex = null
		_code = path.get_file().get_basename()
		if path.begins_with("res://assets/portraits/"):
			_code = path.trim_prefix("res://assets/portraits/").get_slice("/", 0)
			var emotion := path.get_file().get_basename()
			var pose := 0
			if _code == "goldie":
				pose = 6 if emotion == "happy" else (7 if emotion == "tired" else (4 if emotion == "serious" else 0))
			elif emotion in ["serious", "angry", "proud"]:
				pose = 3
			_tex = StoryArt.actor("morgana" if _code == "morgana_true" else _code, pose)
			_kind = "portrait" if _tex != null else ""
		elif path.begins_with("res://assets/icons/tricks/"):
			var index := StoryArt.TRICKS.find(_code)
			if index >= 0:
				_tex = EvolutionInfo.icon_of(StringName(_code))
				_kind = "image" if _tex != null else ""
		elif path.begins_with("res://assets/story/"):
			_tex = StoryArt.story(_code)
			_kind = "image" if _tex != null else ""
		elif path.begins_with("res://assets/ui/title_bg"):
			_tex = StoryArt.texture("title_art")
			_kind = "cover"
		elif path.begins_with("res://assets/ui/"):
			_tex = StoryArt.ui_icon(_code)
			if _tex != null:
				_kind = "image"
			elif _code.begins_with("ultimate_"):
				_kind = "ultimate"
				_ultimate_role = role
				_tex = UltimateArt.seal(role)
			elif _code == "cutin_goldie":
				_kind = "cutin"
				_tex = StoryArt.motion_pose(GameState.hero_class, 5)
			elif _code in ["logo", "logo_2x"]:
				_kind = "logo"
			elif _code in ["dialogue_panel", "panel", "page_frame", "portrait_frame", "name_plate", "hud_plate", "panel_dark", "ribbon", "ribbon_gold"]:
				_kind = "frame"
			elif _code.begins_with("cloud_"):
				_kind = "hidden"
		_source.self_modulate.a = 0.0 if not _kind.is_empty() else 1.0
		queue_redraw()
	if _last_size != _source.size:
		_last_size = _source.size
		size = _last_size
		queue_redraw()

func _draw() -> void:
	if _kind.is_empty() or _last_size.x <= 0:
		return
	var rect := Rect2(Vector2.ZERO, _last_size)
	match _kind:
		"ultimate":
			var index := UltimateArt.index(_ultimate_role)
			var pressed := _code.ends_with("pressed")
			draw_style_box(_box(UltimateArt.ENAMEL[index], UltimateArt.FOIL[index]), rect)
			var face := rect.grow(-3 if pressed else -1)
			if pressed:
				face.position.y += 1
			draw_texture_rect(_tex, face, false, Color("d4c9b1") if pressed else Color.WHITE)
		"image":
			if _tex != null:
				draw_texture_rect(_tex, rect, false)
		"cutin":
			if _tex != null:
				var source := _tex.get_size()
				var fitted := source * minf(rect.size.x / source.x, rect.size.y / source.y)
				draw_texture_rect(_tex, Rect2(rect.get_center() - fitted * 0.5, fitted), false)
		"cover":
			if _tex != null:
				draw_texture_rect(_tex, rect, false)
		"portrait":
			draw_style_box(_box(Color("e6d5af"), Color("96754b")), rect)
			if _tex != null:
				# Authored full-body portraits keep weapons and breed silhouettes readable.
				draw_texture_rect(StoryArt.fine(_tex), rect.grow(-2), false, Color("271d40") if _code == "morgana" else Color.WHITE)
		"frame":
			var dark := _code in ["hud_plate", "panel_dark", "name_plate", "ribbon", "ribbon_gold"]
			var paper := Color("f0dfb9")
			var ink := Color("1a302f")
			if _code in ["portrait_frame", "page_frame"]:
				draw_style_box(_box(Color(0, 0, 0, 0), Color("b79960")), rect)
			else:
				draw_style_box(_box(ink if dark else paper, Color("b79960")), rect)
			if rect.size.x > 32 and rect.size.y > 16:
				var line := Color("a18752")
				line.a = 0.6
				draw_rect(rect.grow(-2.5), line, false, 0.4)
		"logo":
			_draw_wordmark(rect)


func _draw_wordmark(rect: Rect2) -> void:
	# A wider title keeps the lettering proportional, including on the smaller seal.
	var factor := rect.size.y / 29.0
	if factor <= 0.0:
		return
	var width := rect.size.x / factor
	draw_set_transform(rect.position, 0.0, Vector2.ONE * factor)
	var ink := Color("213b35")
	var foil := Color("ffe9a6")
	var title := tr("GAME_TITLE")
	var caption := tr("UI_GAME_TITLE_EN")
	var points := wordmark_font_size(title, width)
	var title_width := TITLE_FONT.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x
	var baseline := Vector2(0.5 * (width - title_width), 20.5 if title == caption else 18.2)
	draw_string_outline(TITLE_FONT, baseline + Vector2(0, 0.8), title, HORIZONTAL_ALIGNMENT_LEFT, -1, points, 2, ink)
	draw_string(TITLE_FONT, baseline + Vector2(0, 0.7), title, HORIZONTAL_ALIGNMENT_LEFT, -1, points, Color("b77a39"))
	draw_string(TITLE_FONT, baseline, title, HORIZONTAL_ALIGNMENT_LEFT, -1, points, foil)
	if title == caption:
		draw_line(Vector2(width * 0.29, 25), Vector2(width * 0.71, 25), Color("c4a16c"), 0.8, true)
		return
	draw_set_transform(rect.position + Vector2((width - 106.0) * factor * 0.5, 0), 0.0, Vector2.ONE * factor)
	var ribbon := PackedVector2Array([Vector2(5, 20), Vector2(101, 20), Vector2(97, 24.5),
			Vector2(101, 29), Vector2(5, 29), Vector2(9, 24.5)])
	draw_colored_polygon(ribbon, ink)
	draw_line(Vector2(10, 24.5), Vector2(13, 24.5), Color("bfa06d"), 0.65, true)
	draw_line(Vector2(93, 24.5), Vector2(96, 24.5), Color("bfa06d"), 0.65, true)
	draw_string(CAPTION_FONT, Vector2(0, 26.8), caption,
			HORIZONTAL_ALIGNMENT_CENTER, 106, 8, Color("fff2ca"))

static func wordmark_font_size(copy: String, width: float) -> int:
	var points := 23
	while points > 8 and TITLE_FONT.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x > width - 5:
		points -= 1
	return points


static func _box(fill: Color, border: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = fill
	b.border_color = border
	b.set_border_width_all(1)
	b.set_corner_radius_all(2)
	b.anti_aliasing = true
	return b
