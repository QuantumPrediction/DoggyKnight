class_name PurchaseSettings
extends Control
signal closed()
var service: PurchaseService
var _panel: PanelContainer
var _page: VBoxContainer
var _feedback: Label
var restore_button: Button
var _busy := false

func _ready() -> void:
	UiKit.setup_root(self)
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	add_child(UiKit.dim())
	_panel = PanelContainer.new()
	add_child(_panel)
	_panel.minimum_size_changed.connect(func() -> void: _layout.call_deferred())
	_page = VBoxContainer.new()
	_page.add_theme_constant_override(&"separation", 5)
	_panel.add_child(_page)
	_page.add_child(UiKit.label(tr("UI_SHOP_SETTINGS"), &"LabelHeading"))
	var notice := UiKit.wrapped_label(tr("UI_SHOP_MOCK_NOTICE") if service.is_mock() else tr("UI_SHOP_PREVIEW_NOTICE"), 150, &"LabelSoft")
	notice.add_theme_font_size_override(&"font_size", 9)
	_page.add_child(notice)
	for key in ["sound_on", "music_on", "haptics_on"]:
		var button := _button(tr("UI_SHOP_SETTING_" + key.to_upper()), func() -> void:
			GameState.set(key, not GameState.get(key))
			Music.refresh())
		button.toggle_mode = true
		button.set_pressed_no_signal(GameState.get(key))
	restore_button = _button(tr("UI_SHOP_RESTORE"), _restore)
	restore_button.name = "RestorePurchases"
	if service.is_mock():
		var mode := OptionButton.new()
		mode.name = "MockOutcome"
		mode.custom_minimum_size.y = 24
		mode.add_theme_font_size_override(&"font_size", 9)
		for key in ["verified", "cancelled", "failed", "pending"]:
			mode.add_item(tr("UI_SHOP_MOCK_" + key.to_upper()))
		mode.item_selected.connect(func(index: int) -> void: service.backend.next_outcome = ["verified", "cancelled", "failed", "pending"][index])
		_page.add_child(mode)
	_feedback = UiKit.wrapped_label("", 150, &"LabelSoft")
	_feedback.name = "RestoreFeedback"
	_feedback.add_theme_font_size_override(&"font_size", 9)
	_page.add_child(_feedback)
	var back_button := _button(tr("UI_BACK"), back)
	var buttons: Array[Button] = []
	for node in _page.get_children():
		if node is Button:
			buttons.append(node)
	UiKit.focus_ring(buttons)
	back_button.grab_focus()
	get_viewport().size_changed.connect(_layout)
	_layout()

func _button(copy: String, action: Callable) -> Button:
	var button := UiKit.button(copy, &"ButtonAlt", Vector2(0, 24))
	button.add_theme_font_size_override(&"font_size", 10)
	button.pressed.connect(action)
	_page.add_child(button)
	return button

func _restore() -> void:
	if _busy:
		return
	_busy = true
	restore_button.disabled = true
	_feedback.text = tr("UI_SHOP_WORKING")
	var result := await service.restorePurchases()
	if not is_inside_tree():
		return
	_feedback.text = tr("UI_SHOP_RESTORED" if result.get("restored", false) else "UI_SHOP_NOTHING_RESTORE") if result.get("ok", false) else ShopPanel.message(result)
	_busy = false
	restore_button.disabled = false
	_layout()

func _layout() -> void:
	size = SafeArea.get_screen_size()
	var safe := UiKit.safe_rect().grow(-5)
	_panel.size = Vector2(minf(166, safe.size.x), 0)
	_panel.size.y = _panel.get_combined_minimum_size().y
	_panel.position = UiKit.center_in(safe, _panel.size)

func back() -> void:
	if not _busy:
		closed.emit()

func _input(event: InputEvent) -> void:
	if event.is_action_released(&"back") or event.is_action_released(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back()
	elif event is InputEventJoypadButton:
		UiKit.forward_menu_pad(event, get_viewport())
