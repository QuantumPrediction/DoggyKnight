class_name PurchaseSettings
extends Control
signal closed()
signal locale_changed(locale: String)
var service: PurchaseService
var consent_path: String = PlatformAnalytics.CONSENT_PATH
var _panel: PanelContainer
var _page: VBoxContainer
var _feedback: Label
var _restore_result: Dictionary = {}
var restore_button: Button
var language_button: Button
var analytics_button: Button
var privacy_button: Button
var _show_privacy := false
var _busy := false
const MOCK_OUTCOMES := ["verified", "cancelled", "failed", "pending"]


func _ready() -> void:
	UiKit.setup_root(self)
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	add_child(UiKit.dim())
	_panel = PanelContainer.new()
	add_child(_panel)
	_panel.minimum_size_changed.connect(func() -> void: _layout.call_deferred())
	_page = VBoxContainer.new()
	_page.add_theme_constant_override(&"separation", 3)
	_panel.add_child(_page)
	_rebuild_contents()
	get_viewport().size_changed.connect(_layout)
	_layout()


func _rebuild_contents() -> void:
	for child in _page.get_children():
		_page.remove_child(child)
		child.queue_free()
	_page.add_child(UiKit.label(tr("UI_SHOP_SETTINGS"), &"LabelHeading"))
	var notice := UiKit.wrapped_label(tr("UI_SHOP_MOCK_NOTICE") if service.is_mock() else tr("UI_SHOP_PREVIEW_NOTICE"), 150, &"LabelSoft")
	notice.add_theme_font_size_override(&"font_size", 8)
	_page.add_child(notice)

	var toggles := HBoxContainer.new()
	toggles.add_theme_constant_override(&"separation", 3)
	_page.add_child(toggles)
	for key in ["sound_on", "music_on", "haptics_on"]:
		var button := UiKit.button(tr("UI_SHOP_SETTING_" + key.to_upper()), &"ButtonAlt", Vector2(0, 22))
		button.add_theme_font_size_override(&"font_size", 8)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.set_pressed_no_signal(GameState.get(key))
		button.pressed.connect(func() -> void:
			GameState.set(key, not GameState.get(key))
			Music.refresh())
		toggles.add_child(button)

	language_button = _button(tr("UI_SETTING_LANGUAGE") % LocaleService.current_label(), _cycle_language, 22)
	language_button.name = "LanguageToggle"

	var privacy_row := HBoxContainer.new()
	privacy_row.name = "PrivacyRow"
	privacy_row.add_theme_constant_override(&"separation", 3)
	_page.add_child(privacy_row)
	var consent_on := PlatformAnalytics.load_saved_consent(consent_path)
	analytics_button = UiKit.button(tr("UI_PRIVACY_ANALYTICS_ON" if consent_on else "UI_PRIVACY_ANALYTICS_OFF"), &"" if consent_on else &"ButtonAlt", Vector2(0, 22))
	analytics_button.name = "AnalyticsConsentToggle"
	analytics_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	analytics_button.clip_text = true
	analytics_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	analytics_button.add_theme_font_size_override(&"font_size", 7)
	analytics_button.pressed.connect(_toggle_analytics_consent)
	privacy_row.add_child(analytics_button)

	privacy_button = UiKit.button(tr("UI_PRIVACY_POLICY_BTN"), &"" if _show_privacy else &"ButtonAlt", Vector2(0, 22))
	privacy_button.name = "PrivacyPolicyButton"
	privacy_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	privacy_button.clip_text = true
	privacy_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	privacy_button.add_theme_font_size_override(&"font_size", 7)
	privacy_button.pressed.connect(_toggle_privacy_info)
	privacy_row.add_child(privacy_button)

	if _show_privacy:
		var pcard := PanelContainer.new()
		pcard.name = "PrivacyInfoCard"
		var pstyle := StyleBoxFlat.new()
		pstyle.bg_color = Color("143133")
		pstyle.border_color = Color("cfa664")
		pstyle.set_border_width_all(1)
		pstyle.set_corner_radius_all(4)
		pstyle.set_content_margin_all(4)
		pcard.add_theme_stylebox_override(&"panel", pstyle)
		var cloud_txt := tr("UI_PRIVACY_CLOUD_LIVE" if CloudSaveBridge.LIVE_CLOUD_ENABLED else "UI_PRIVACY_CLOUD_OFFLINE")
		var plbl := UiKit.wrapped_label(tr("UI_PRIVACY_POLICY_BODY") % cloud_txt, 146, &"LabelLight")
		plbl.add_theme_font_size_override(&"font_size", 7)
		plbl.add_theme_color_override(&"font_color", Color("d7ebe0"))
		pcard.add_child(plbl)
		_page.add_child(pcard)

	restore_button = _button(tr("UI_SHOP_RESTORE"), _restore, 22)
	restore_button.name = "RestorePurchases"
	if service.is_mock():
		var mode := OptionButton.new()
		mode.name = "MockOutcome"
		mode.custom_minimum_size.y = 22
		mode.add_theme_font_size_override(&"font_size", 8)
		for key in MOCK_OUTCOMES:
			mode.add_item(tr("UI_SHOP_MOCK_" + key.to_upper()))
		mode.select(maxi(0, MOCK_OUTCOMES.find(service.backend.next_outcome)))
		mode.item_selected.connect(func(index: int) -> void: service.backend.next_outcome = MOCK_OUTCOMES[index])
		_page.add_child(mode)
	_feedback = UiKit.wrapped_label(_restore_message(), 150, &"LabelSoft")
	_feedback.name = "RestoreFeedback"
	_feedback.add_theme_font_size_override(&"font_size", 7)
	_feedback.visible = not _feedback.text.is_empty()
	_page.add_child(_feedback)
	var back_button := _button(tr("UI_BACK"), back, 24)
	var buttons: Array[Button] = []
	for node in _page.find_children("*", "Button", true, false):
		if node is Button and not (node is OptionButton):
			buttons.append(node)
	UiKit.focus_ring(buttons)
	back_button.grab_focus()
	_layout()


func _toggle_analytics_consent() -> void:
	if _busy:
		return
	var next_state := not PlatformAnalytics.load_saved_consent(consent_path)
	PlatformAnalytics.apply_consent(next_state, consent_path)
	UiKit.tap_sound()
	_rebuild_contents()
	_feedback.text = tr("UI_PRIVACY_CONSENT_SAVED_ON" if next_state else "UI_PRIVACY_CONSENT_SAVED_OFF")
	_feedback.visible = true
	analytics_button.grab_focus(true)
	_layout()


func _toggle_privacy_info() -> void:
	if _busy:
		return
	_show_privacy = not _show_privacy
	UiKit.tap_sound()
	_rebuild_contents()
	privacy_button.grab_focus(true)


func _cycle_language() -> void:
	if _busy:
		return
	var next_code := LocaleService.cycle_locale(true)
	locale_changed.emit(next_code)
	_rebuild_contents()
	language_button.grab_focus(true)


func _button(copy: String, action: Callable, height: float = 24.0) -> Button:
	var button := UiKit.button(copy, &"ButtonAlt", Vector2(0, height))
	button.add_theme_font_size_override(&"font_size", 8)
	button.pressed.connect(action)
	_page.add_child(button)
	return button


func _restore() -> void:
	if _busy:
		return
	_busy = true
	restore_button.disabled = true
	_feedback.text = tr("UI_SHOP_WORKING")
	_feedback.visible = true
	var result := await service.restorePurchases()
	if not is_inside_tree():
		return
	_restore_result = result
	_feedback.text = _restore_message()
	_feedback.visible = not _feedback.text.is_empty()
	_busy = false
	restore_button.disabled = false
	_layout()

func _restore_message() -> String:
	if _restore_result.is_empty():
		return ""
	if not _restore_result.get("ok", false):
		return ShopPanel.message(_restore_result)
	return tr("UI_SHOP_RESTORED" if _restore_result.get("restored", false) else "UI_SHOP_NOTHING_RESTORE")


func _layout() -> void:
	size = SafeArea.get_screen_size()
	var safe := UiKit.safe_rect().grow(-5)
	_panel.size = Vector2(minf(166, safe.size.x), 0)
	_panel.size.y = minf(safe.size.y, _panel.get_combined_minimum_size().y)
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
