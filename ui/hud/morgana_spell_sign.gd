class_name MorganaSpellSign
extends Control
## A caption inside the existing boss heading. The actor owns the intent and its lifetime.

const SEALS: Texture2D = preload("res://assets/illustrated/bosses/morgana_spell_seals.webp")
const SIGN_SIZE := Vector2(92, 14)
const MIRROR := Color("c3c7ff")
const MOON := Color("ffdc92")
const CAPTIONS := {&"clone": &"UI_MORGANA_MIRROR_SIGN", &"beam": &"UI_MORGANA_BEAM_SIGN"}

var intent: StringName = &""
var _suspended := false
var _seal: AtlasTexture
var _words: Label

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = SIGN_SIZE
	_seal = AtlasTexture.new()
	_seal.atlas = SEALS
	_seal.filter_clip = true
	var stamp := TextureRect.new()
	stamp.name = "Seal"
	stamp.texture = _seal
	stamp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stamp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	stamp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stamp.position = Vector2(2, 0)
	stamp.size = Vector2(17, 14)
	add_child(stamp)
	_words = UiKit.label("")
	_words.name = "Words"
	_words.add_theme_font_size_override(&"font_size", 9)
	_words.add_theme_color_override(&"font_color", Color("fff2d2"))
	_words.position = Vector2(20, 0)
	add_child(_words)
	# Size after inheriting the story font; the unattached default line is taller.
	_words.size = Vector2(70, 14)
	hide()

func set_intent(value: StringName) -> void:
	intent = value if CAPTIONS.has(value) else &""
	if intent != &"":
		_seal.region = Rect2(0 if intent == &"clone" else 192, 0, 192, 192)
		_words.text = tr(CAPTIONS[intent])
		accessibility_name = _words.text
		queue_redraw()
	visible = intent != &"" and not _suspended

func suspend(value: bool) -> void:
	_suspended = value
	visible = intent != &"" and not _suspended

func _draw() -> void:
	var edge := MIRROR if intent == &"clone" else MOON
	var width := SIGN_SIZE.x
	var height := SIGN_SIZE.y
	var plate := PackedVector2Array([Vector2(0, 2), Vector2(3, 0), Vector2(width - 4, 0),
			Vector2(width, height * 0.5), Vector2(width - 4, height), Vector2(3, height), Vector2(0, height - 2)])
	draw_colored_polygon(plate, Color("172837"))
	draw_line(Vector2(4, 0.5), Vector2(width - 5, 0.5), edge.darkened(0.30))
	draw_line(Vector2(4, height - 0.5), Vector2(width - 5, height - 0.5), edge.darkened(0.52))
