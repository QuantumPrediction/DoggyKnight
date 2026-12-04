class_name ShopPanel
extends Control
signal closed()
signal switch_save_requested()
signal milestone_requested()
var service: PurchaseService
var group: String = "featured"
var selected_id := ""
var confirming := false
var _busy := false
var _panel: VBoxContainer
var _body: VBoxContainer
var _scroll: ScrollContainer
var _feedback: Label
var _wallet: Label
var _tabs: Array[Button] = []
var restore_button: Button
var back_button: Button
const ART: Texture2D = preload("res://assets/illustrated/shop/royal_outfitter.webp")

func _ready() -> void:
	UiKit.setup_root(self)
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	var art := UiKit.backdrop(ART)
	add_child(art)
	UiKit.place_backdrop(art)
	_panel = VBoxContainer.new()
	_panel.add_theme_constant_override(&"separation", 3)
	add_child(_panel)
	_panel.minimum_size_changed.connect(func() -> void: _layout.call_deferred())
	var heading := VBoxContainer.new()
	heading.custom_minimum_size.y = 65
	_panel.add_child(heading)
	var title := _note(heading, tr("UI_SHOP_TITLE"), 17)
	title.add_theme_color_override(&"font_color", Color("ffe1a0"))
	title.add_theme_color_override(&"font_outline_color", Color("102323"))
	title.add_theme_constant_override(&"outline_size", 3)
	var paper := PanelContainer.new()
	paper.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color("102b2af5")
	style.set_content_margin_all(5)
	style.set_corner_radius_all(4)
	paper.add_theme_stylebox_override(&"panel", style)
	_panel.add_child(paper)
	var page := VBoxContainer.new()
	page.add_theme_constant_override(&"separation", 3)
	paper.add_child(page)
	_note(page, tr("UI_SHOP_MOCK_NOTICE") if service.is_mock() else tr("UI_SHOP_PREVIEW_NOTICE"), 8)
	_wallet = _note(page, "", 9)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override(&"separation", 4)
	page.add_child(tabs)
	for id in ["featured", "heroes", "growth", "currency"]:
		var button := _button(tabs, tr("UI_SHOP_TAB_" + id.to_upper()), select_group.bind(id))
		button.name = "Tab_" + id
		_tabs.append(button)
		button.toggle_mode = true
		button.set_pressed_no_signal(id == group)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override(&"separation", 5)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_body)
	_feedback = _note(page, "", 9)
	_feedback.name = "ShopFeedback"
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override(&"separation", 4)
	page.add_child(footer)
	restore_button = _button(footer, tr("UI_SHOP_RESTORE"), _restore)
	restore_button.name = "RestorePurchases"
	back_button = _button(footer, tr("UI_BACK"), back)
	back_button.name = "ShopBack"
	get_viewport().size_changed.connect(_layout)
	_layout()
	render()
	back_button.grab_focus()

func _note(parent: Node, copy: String, font: int = 9) -> Label:
	var label := UiKit.wrapped_label(copy, 0, &"LabelLight")
	label.add_theme_font_size_override(&"font_size", font)
	parent.add_child(label)
	return label

func _button(parent: Node, copy: String, action: Callable) -> Button:
	var button := UiKit.button(copy, &"ButtonAlt", Vector2(0, 24))
	button.add_theme_font_size_override(&"font_size", 9)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(action)
	parent.add_child(button)
	return button

func select_group(id: String) -> void:
	if _busy:
		return
	group = id
	selected_id = ""
	confirming = false
	_scroll.scroll_vertical = 0
	render()

func _price(id: String) -> String:
	for offer: Dictionary in service.getOfferings().products:
		if offer.get("id") == id:
			return str(offer.get("localized_price", ""))
	return tr("UI_SHOP_UNAVAILABLE")

func _available(entry: Dictionary) -> bool:
	return service.is_mock() and not CommerceCatalog.owned(GameState.profile, entry) and (entry.kind != "starter" or CommerceCatalog.starter_eligible(GameState.profile))

func render() -> void:
	for index in _tabs.size():
		_tabs[index].set_pressed_no_signal(["featured", "heroes", "growth", "currency"][index] == group)
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	_wallet.text = tr("UI_SHOP_WALLET") % [GameState.equipment.coins, GameState.equipment.gems]
	if selected_id != "":
		_details(CommerceCatalog.product(selected_id))
	else:
		for entry in CommerceCatalog.RULES.products:
			if entry.group != group:
				continue
			var badge := tr("UI_SHOP_OWNED") if CommerceCatalog.owned(GameState.profile, entry) else _price(entry.id)
			var button := _button(_body, CommerceCatalog.title(entry) + "\n" + badge, show_product.bind(entry.id))
			button.name = "Product_" + entry.id
			button.custom_minimum_size.y = 36
		if group == "growth":
			_milestones()
		if group == "featured":
			_button(_body, tr("UI_SHOP_RETURN_NORMAL") if service.is_mock() else tr("UI_SHOP_TRY_MOCK"), func() -> void: switch_save_requested.emit())
	if service.is_mock() and not service.backend.pending_receipts().is_empty():
		_note(_body, tr("UI_SHOP_PENDING_DELIVERY"))
		_button(_body, tr("UI_SHOP_RETRY_DELIVERY"), _recover)
	_sync_focus.call_deferred()

func show_product(id: String) -> void:
	if _busy or CommerceCatalog.product(id).is_empty():
		return
	service.recordProductView(id)
	selected_id = id
	confirming = false
	_scroll.scroll_vertical = 0
	render()

func _details(entry: Dictionary) -> void:
	_note(_body, CommerceCatalog.title(entry), 12)
	if entry.kind == "hero":
		var portrait := UiKit.texture_rect(HeroClassSelect.ACTION_ART[Characters.archetype(entry.character)] if Characters.get_data(entry.character).behavior == &"" else StoryArt.texture("characters/%s_portrait" % entry.character))
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.custom_minimum_size = Vector2(0, 52)
		_body.add_child(portrait)
	_note(_body, tr(entry.description))
	var content := CommerceCatalog.reward_copy(entry)
	if not content.is_empty():
		_note(_body, content)
	if entry.kind == "starter" or entry.kind == "fund":
		_note(_body, tr("UI_SHOP_DUPLICATE_GEAR") % CommerceCatalog.RULES.duplicate_gear_shards, 8)
	if entry.kind == "hero" and Characters.get_data(entry.character).access == &"earned":
		var hero := Characters.get_data(entry.character)
		_note(_body, tr("UI_CHAR_UNLOCK_COST") % [hero.coins, hero.shards])
	if entry.kind == "bundle":
		var names: Array[String] = []
		for id in Characters.IDS:
			if not EntitlementResolver.owns(GameState.profile, id):
				names.append(Characters.display_name(id))
		_note(_body, tr("UI_SHOP_NEW_HEROES") % "、".join(names))
		_note(_body, tr("UI_SHOP_BUNDLE_NO_PRORATE"), 8)
	if entry.kind == "starter" and not CommerceCatalog.starter_eligible(GameState.profile):
		_note(_body, tr("UI_SHOP_STARTER_LOCKED"))
	var owned := CommerceCatalog.owned(GameState.profile, entry)
	if owned:
		_note(_body, tr("UI_SHOP_OWNED"))
	elif confirming:
		_note(_body, tr("UI_SHOP_CONFIRM") % [CommerceCatalog.title(entry), _price(entry.id)])
		var cancel := _button(_body, tr("UI_SHOP_CANCEL"), _cancel_confirmation)
		cancel.name = "CancelPurchase"
		var confirm := _button(_body, tr("UI_SHOP_CONFIRM_MOCK"), _purchase)
		confirm.name = "ConfirmPurchase"
		cancel.grab_focus.call_deferred()
	else:
		var buy := _button(_body, tr("UI_SHOP_BUY_MOCK") % _price(entry.id) if service.is_mock() else tr("UI_SHOP_UNAVAILABLE"), _request_confirmation)
		buy.name = "ReviewPurchase"
		buy.disabled = not _available(entry)
	if entry.kind == "fund" and not confirming:
		_milestones()

func _milestones() -> void:
	_note(_body, tr("UI_SHOP_MILESTONES"), 10)
	for milestone in CommerceCatalog.RULES.milestones:
		var claimed: bool = GameState.profile.reward_grants.has("growth:" + milestone.stage)
		var reached: bool = GameState.profile.journey.seen_stages.has(milestone.stage)
		var status := "UI_SHOP_COLLECTED" if claimed else ("UI_SHOP_REACHED" if reached else "UI_SHOP_NOT_REACHED")
		_note(_body, "%s · %s\n%s" % [tr("LEVEL_" + str(milestone.stage).replace("-", "_")), tr(status), CommerceCatalog.reward_copy(milestone)])
	if service.is_mock():
		_button(_body, tr("UI_SHOP_MOCK_CLEAR"), func() -> void: milestone_requested.emit(); render())

func _request_confirmation() -> void:
	if _busy or not _available(CommerceCatalog.product(selected_id)):
		return
	confirming = true
	render()

func _cancel_confirmation() -> void:
	confirming = false
	render()

func _set_busy(value: bool) -> void:
	_busy = value
	for button in find_children("*", "Button", true, false):
		button.disabled = value
	if value:
		_feedback.text = tr("UI_SHOP_WORKING")

func _purchase() -> void:
	if _busy or not confirming:
		return
	confirming = false
	_set_busy(true)
	var result := await service.purchaseProduct(selected_id)
	if not is_inside_tree():
		return
	_set_busy(false)
	render()
	show_result(result)

func _restore() -> void:
	if _busy:
		return
	_set_busy(true)
	var result := await service.restorePurchases()
	if not is_inside_tree():
		return
	_set_busy(false)
	render()
	show_result(result, true)

func _recover() -> void:
	if _busy:
		return
	show_result(service.init(), true)
	render()

func show_result(result: Dictionary, restored: bool = false) -> void:
	if result.get("ok", false):
		var receipt: Dictionary = result.get("receipt", {})
		_feedback.text = tr("UI_SHOP_RESTORED" if result.get("restored", false) else "UI_SHOP_NOTHING_RESTORE") if restored else tr("UI_SHOP_SUCCESS")
		var granted := CommerceCatalog.reward_copy(receipt)
		if not granted.is_empty():
			_feedback.text += "\n" + granted
		var count: int = result.get("fund_rewards", result.get("rewards", [])).size()
		if count > 0:
			_feedback.text += "\n" + tr("UI_SHOP_FUND_GRANTED") % count
	else:
		_feedback.text = message(result)

static func message(result: Dictionary) -> String:
	var reason := str(result.get("reason", "failed"))
	var key := "UI_SHOP_RESULT_" + reason.to_upper()
	return TranslationServer.translate(key) if TranslationServer.translate(key) != key else TranslationServer.translate("UI_SHOP_RESULT_FAILED")

func back() -> void:
	if _busy:
		return
	if confirming:
		_cancel_confirmation()
	elif not selected_id.is_empty():
		selected_id = ""
		render()
	else:
		closed.emit()

func _sync_focus() -> void:
	var buttons: Array[Button] = []
	for node in find_children("*", "Button", true, false):
		if node.is_visible_in_tree() and not node.disabled:
			buttons.append(node)
	UiKit.focus_ring(buttons)
	if get_viewport().gui_get_focus_owner() == null and not buttons.is_empty():
		buttons[0].grab_focus()

func _layout() -> void:
	size = SafeArea.get_screen_size()
	var safe := UiKit.safe_rect().grow(-5)
	_panel.position = safe.position
	_panel.size = safe.size

func _input(event: InputEvent) -> void:
	if event.is_action_released(&"back") or event.is_action_released(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back()
	elif event is InputEventJoypadButton:
		UiKit.forward_menu_pad(event, get_viewport())
