class_name CharacterCard
extends Button
var character_id: StringName
var caption: Label
var state_label: Label

func configure(id: StringName, painting: Texture2D) -> void:
	character_id = Characters.valid_id(id)
	name = String(id).capitalize()
	custom_minimum_size = Vector2(46, 49)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toggle_mode = true
	theme_type_variation = &"ButtonAlt"
	accessibility_name = Characters.display_name(id)
	var portrait := TextureRect.new()
	portrait.name = "Portrait"
	portrait.texture = painting
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(portrait)
	portrait.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	portrait.offset_left = 2
	portrait.offset_right = -2
	portrait.offset_top = 1
	portrait.offset_bottom = 28
	caption = UiKit.label(Characters.display_name(id))
	caption.name = "Caption"
	caption.clip_text = true
	caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var name_size := 6 if caption.text.length() > 6 else 8
	caption.add_theme_font_size_override(&"font_size", name_size)
	add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	caption.offset_left = 2
	caption.offset_right = -2
	caption.offset_top = -21
	caption.offset_bottom = -10
	state_label = UiKit.label("")
	state_label.name = "AccessState"
	state_label.clip_text = true
	state_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	state_label.add_theme_font_size_override(&"font_size", 7)
	add_child(state_label)
	state_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	state_label.offset_left = 2
	state_label.offset_right = -2
	state_label.offset_top = -11
	state_label.offset_bottom = -1
	refresh(false)

func refresh(chosen: bool) -> void:
	set_pressed_no_signal(chosen)
	theme_type_variation = &"" if chosen else &"ButtonAlt"
	var owned := EntitlementResolver.owns(GameState.profile, character_id)
	state_label.text = tr("UI_CHAR_OWNED") if owned else (tr("UI_CHAR_TRIAL_RESERVED") if RunAccess.can_start(GameState.profile, character_id) else tr("UI_CHAR_LOCKED"))
	caption.add_theme_color_override(&"font_color", get_theme_color(&"font_color"))
	state_label.add_theme_color_override(&"font_color", get_theme_color(&"font_color"))
	accessibility_name = Characters.display_name(character_id) + " · " + state_label.text


func set_portrait(painting: Texture2D) -> void:
	var p := get_node_or_null("Portrait") as TextureRect
	if p != null and painting != null:
		p.texture = painting
