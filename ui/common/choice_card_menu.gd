extends Control
## Shared input for mandatory, single-column offers. Each menu owns its choices.

var cards: Array[Button] = []
var _focus_order: Array[Button] = []
var _accept_at: float = 0.0


func _open_card_input(delay: float, extra: Button = null) -> void:
	_focus_order.assign(cards)
	if extra != null:
		_focus_order.append(extra)
	_accept_at = Time.get_ticks_msec() / 1000.0 + delay
	for i in _focus_order.size():
		var card := _focus_order[i]
		# Follow data order even while the entrance tween moves the cards.
		var previous := card.get_path_to(_focus_order[posmod(i - 1, _focus_order.size())])
		var next := card.get_path_to(_focus_order[(i + 1) % _focus_order.size()])
		card.focus_previous = previous
		card.focus_next = next
		card.focus_neighbor_top = previous
		card.focus_neighbor_bottom = next
		card.focus_neighbor_left = ^"."
		card.focus_neighbor_right = ^"."
	if not cards.is_empty():
		cards[0].grab_focus(OS.has_feature("mobile"))


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	# A premature mouse/finger press must not arm a card for a late release.
	if Time.get_ticks_msec() / 1000.0 < _accept_at:
		if (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed) or (event is InputEventScreenTouch and event.pressed):
			for card in cards:
				if card.get_global_rect().has_point(event.position):
					get_viewport().set_input_as_handled()
					return
	# This project's ui_accept has keyboard bindings only. Translate the pad's
	# south button locally so the focused card uses the same native press/release.
	if event is InputEventJoypadButton and event.button_index == JOY_BUTTON_A and not event.is_action(&"ui_accept"):
		var viewport := get_viewport()
		if _focus_order.has(viewport.gui_get_focus_owner()):
			var accept := InputEventAction.new()
			accept.action = &"ui_accept"
			accept.pressed = event.pressed
			viewport.push_input(accept)
			viewport.set_input_as_handled()
		return
	# A key pressed during the entrance must not arm a button for a later release.
	if event.is_action_pressed(&"ui_accept", true) and (event.is_echo() or Time.get_ticks_msec() / 1000.0 < _accept_at):
		get_viewport().set_input_as_handled()


## The ink remains fully readable while the painted heading establishes the menu.
func _field_heading(panel: PanelContainer, label: Label, sheet: StringName) -> TextureRect:
	var backing := StyleBoxFlat.new()
	backing.bg_color = Color("263b39")
	backing.border_color = Color("bb9961")
	backing.set_border_width_all(1)
	backing.set_corner_radius_all(3)
	backing.content_margin_left = 26
	backing.content_margin_right = 7
	backing.content_margin_top = 2
	backing.content_margin_bottom = 2
	panel.add_theme_stylebox_override(&"panel", backing)
	label.add_theme_font_override(&"font", preload("res://assets/fonts/StoryDisplay.tres"))
	label.add_theme_font_size_override(&"font_size", 12)
	var emblem := TextureRect.new()
	emblem.name = "HeadingEmblem"
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	emblem.texture = preload("res://ui/illustrated/campaign_field_art.gd").icon(sheet)
	panel.get_parent().add_child(emblem)
	return emblem


func _position_heading(panel: PanelContainer, emblem: TextureRect, center_x: float, top: float) -> void:
	panel.position = Vector2(floorf(center_x - panel.size.x * 0.5), top)
	emblem.size = Vector2(21, panel.size.y - 2)
	emblem.position = panel.position + Vector2(3, 1)


func _paper_card(card: Button, paper: Color, edge: Color) -> void:
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
		var page := StyleBoxFlat.new()
		page.bg_color = paper
		if state == &"hover":
			page.bg_color = paper.lightened(0.12)
		elif state in [&"pressed", &"hover_pressed"]:
			page.bg_color = paper.darkened(0.06)
		page.set_border_width_all(1)
		page.border_color = edge
		page.set_corner_radius_all(3)
		page.shadow_color = Color("101c2275")
		page.shadow_size = 1
		page.shadow_offset = Vector2(0, 1)
		card.add_theme_stylebox_override(state, page)
