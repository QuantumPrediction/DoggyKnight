extends Control
## A crop of the actual room entrance keeps the notebook linked to its place.
var caption: Label
var heading: Label
var _painting: TextureRect

func _init(title: String, caption_id: String) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	custom_minimum_size = Vector2(130, 37)
	_painting = TextureRect.new()
	_painting.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_painting.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_painting.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_painting.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_painting)
	_painting.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ink := Gradient.new()
	ink.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	ink.colors = PackedColorArray([Color("152c2bfa"), Color("152c2be8"), Color("152c2b18")])
	var wash := GradientTexture2D.new()
	wash.gradient = ink
	wash.fill_to = Vector2.RIGHT
	var shade := TextureRect.new()
	shade.texture = wash
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	heading = UiKit.label(title, &"LabelHeading", HORIZONTAL_ALIGNMENT_LEFT)
	heading.add_theme_color_override(&"font_color", Color("fff3d6"))
	heading.add_theme_font_size_override(&"font_size", 15)
	add_child(heading)
	heading.position = Vector2(5, 1)
	caption = UiKit.label("", &"LabelSoft", HORIZONTAL_ALIGNMENT_LEFT)
	caption.name = caption_id
	caption.add_theme_color_override(&"font_color", Color("ffdf9c"))
	caption.add_theme_font_size_override(&"font_size", 9)
	add_child(caption)
	caption.position = Vector2(5, 22)


func present(words: String, chapter: int, room: int, endless: bool = false) -> void:
	caption.text = words
	if endless:
		_painting.texture = preload("res://assets/illustrated/endless/trial_folio.webp")
		return
	var world := StoryArt.world(clampi(chapter, 1, GameState.CHAPTER_COUNT), clampi(room, 0, StoryArt.world_count(chapter) - 1)) as AtlasTexture
	var crop := AtlasTexture.new()
	crop.atlas = world.atlas
	crop.region = Rect2(world.region.position, Vector2(world.region.size.x, world.region.size.x * 0.42))
	crop.filter_clip = true
	_painting.texture = crop
