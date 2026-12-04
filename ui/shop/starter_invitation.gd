class_name StarterInvitation
extends Control
signal dismissed()
signal shop_requested()
var _panel: PanelContainer

func _ready() -> void:
	UiKit.setup_root(self)
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	add_child(UiKit.dim(Color("10232399")))
	_panel = PanelContainer.new()
	add_child(_panel)
	_panel.minimum_size_changed.connect(func() -> void: _layout.call_deferred())
	var page := VBoxContainer.new()
	page.add_theme_constant_override(&"separation", 5)
	_panel.add_child(page)
	page.add_child(UiKit.label(tr("UI_SHOP_STARTER_INVITE"), &"LabelHeading"))
	var content := UiKit.wrapped_label(tr("UI_SHOP_STARTER_INVITE_DETAIL"), 145, &"LabelSoft")
	content.add_theme_font_size_override(&"font_size", 10)
	page.add_child(content)
	var skip := UiKit.button(tr("UI_SHOP_SKIP"), &"ButtonAlt", Vector2(0, 26))
	skip.name = "SkipStarter"
	skip.pressed.connect(func() -> void: dismissed.emit())
	page.add_child(skip)
	var open := UiKit.button(tr("UI_SHOP_VIEW_STARTER"), &"ButtonAlt", Vector2(0, 26))
	open.pressed.connect(func() -> void: shop_requested.emit())
	page.add_child(open)
	UiKit.focus_ring([skip, open])
	skip.grab_focus()
	get_viewport().size_changed.connect(_layout)
	_layout()

func _layout() -> void:
	size = SafeArea.get_screen_size()
	var safe := UiKit.safe_rect().grow(-5)
	_panel.size = Vector2(minf(158, safe.size.x), _panel.get_combined_minimum_size().y)
	_panel.position = Vector2(safe.get_center().x - _panel.size.x / 2, safe.end.y - _panel.size.y)

func back() -> void:
	dismissed.emit()

func _input(event: InputEvent) -> void:
	if event.is_action_released(&"back") or event.is_action_released(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back()
