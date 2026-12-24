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
var _last_forge_reveal: Dictionary = {}
var _render_revision := 0
var _show_forge_odds := false
var monthly_path: String = MonthlyBlessing.STATE_PATH
var monthly_day_override: String = ""
var _panel: VBoxContainer
var _heading: Control
var _body: VBoxContainer
var _scroll: ScrollContainer
var _feedback: Label
var _wallet: Label
var _tabs: Array[Button] = []
var _tab_ids: Array[String] = ["featured", "heroes", "growth", "currency"]
var _offline := EntitlementResolver.offline_ios()
var restore_button: Button
var back_button: Button

const ART: Texture2D = preload("res://assets/illustrated/shop/royal_outfitter.webp")
const TITLE_FONT: Font = preload("res://assets/fonts/StorySerif.otf")
const STARTER_BANNER_PATH := "res://assets/illustrated/shop/pack_starter_bundle.webp"
const GROWTH_BANNER_PATH := "res://assets/illustrated/shop/growth_fund_banner.webp"
const GEMS_SHEET_PATH := "res://assets/illustrated/shop/gems_tiers_sheet.webp"
const BADGES_SHEET_PATH := "res://assets/illustrated/shop/commerce_badges_sheet.webp"
const GEMS_SHEET_SLOTS := {"gems_120": 0, "gems_360": 1, "gems_800": 2, "gems_1800": 3}
const BADGES_SHEET_SLOTS := {
	"monthly_pass": 0, "all_heroes": 1, "remove_ads": 2,
	"forge_chest_1": 3, "forge_chest_10": 3,
}
var _monthly_review := false
var _monthly_action: Button


func _tab_label(id: String) -> String:
	if _offline:
		return tr("UI_SHOP_TAB_FORGE" if id == "currency" else "UI_MONTHLY_TITLE")
	return tr("UI_SHOP_TAB_" + id.to_upper())


func _ready() -> void:
	if _offline:
		_tab_ids = ["currency", "growth"]
		if group not in _tab_ids:
			group = "currency"
	elif service.is_mock() and monthly_path == MonthlyBlessing.STATE_PATH:
		monthly_path = CommerceMockSaveStore.MONTHLY_PATH
	UiKit.setup_root(self)
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	var art := UiKit.backdrop(ART)
	add_child(art)
	UiKit.place_backdrop(art)

	_panel = VBoxContainer.new()
	_panel.add_theme_constant_override(&"separation", 3)
	add_child(_panel)
	_panel.minimum_size_changed.connect(func() -> void: _layout.call_deferred())

	_build_merchant_window()

	var paper := PanelContainer.new()
	paper.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color("0f282ae3")
	style.border_color = Color("cfa664")
	style.set_border_width_all(1)
	style.set_content_margin_all(4)
	style.set_corner_radius_all(5)
	paper.add_theme_stylebox_override(&"panel", style)
	_panel.add_child(paper)

	var page := VBoxContainer.new()
	page.add_theme_constant_override(&"separation", 3)
	paper.add_child(page)

	if not _offline:
		var notice := _note(page, tr("UI_SHOP_MOCK_NOTICE") if service.is_mock() else tr("UI_SHOP_PREVIEW_NOTICE"), 7)
		notice.add_theme_color_override(&"font_color", Color("b7c9be"))

	var wallet_bar := PanelContainer.new()
	var w_style := StyleBoxFlat.new()
	w_style.bg_color = Color("163638eb")
	w_style.border_color = Color("997f53")
	w_style.set_border_width_all(1)
	w_style.set_corner_radius_all(3)
	w_style.set_content_margin_all(3)
	wallet_bar.add_theme_stylebox_override(&"panel", w_style)
	page.add_child(wallet_bar)
	_wallet = _note(wallet_bar, "", 7)
	_wallet.add_theme_color_override(&"font_color", Color("fce2a5"))

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override(&"separation", 3)
	page.add_child(tabs)
	var max_tab_len := 0
	for id in _tab_ids:
		max_tab_len = maxi(max_tab_len, _tab_label(id).length())
	var tab_font_size := 6 if max_tab_len >= 6 else 8
	for id in _tab_ids:
		var button := _button(tabs, _tab_label(id), select_group.bind(id))
		button.name = "Tab_" + id
		button.clip_text = true
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.add_theme_font_size_override(&"font_size", tab_font_size)
		_tabs.append(button)
		button.toggle_mode = true
		button.set_pressed_no_signal(id == group)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override(&"separation", 4)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_body)

	_feedback = _note(page, "", 8)
	_feedback.name = "ShopFeedback"
	_feedback.add_theme_color_override(&"font_color", Color("f8dfa6"))

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override(&"separation", 4)
	page.add_child(footer)
	if not _offline:
		restore_button = _button(footer, tr("UI_SHOP_RESTORE"), _restore)
		restore_button.name = "RestorePurchases"
	back_button = _button(footer, tr("UI_BACK"), back)
	back_button.name = "ShopBack"

	get_viewport().size_changed.connect(_layout)
	_layout()
	render()
	back_button.grab_focus()


## Transparent top showcase framing the painted Golden Retriever merchant above the oak counter.
func _build_merchant_window() -> void:
	_heading = Control.new()
	_heading.name = "MerchantWindow"
	_heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_heading.custom_minimum_size.y = 88
	_panel.add_child(_heading)

	var plaque := PanelContainer.new()
	plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p_style := StyleBoxFlat.new()
	p_style.bg_color = Color("0d2224c8")
	p_style.border_color = Color("d4aa64")
	p_style.set_border_width_all(1)
	p_style.set_corner_radius_all(4)
	p_style.content_margin_left = 5
	p_style.content_margin_right = 6
	p_style.content_margin_top = 1
	p_style.content_margin_bottom = 2
	plaque.add_theme_stylebox_override(&"panel", p_style)
	plaque.position = Vector2(2, 2)
	_heading.add_child(plaque)

	var title := UiKit.label(tr("UI_SHOP_TITLE"), &"LabelLight", HORIZONTAL_ALIGNMENT_LEFT)
	title.add_theme_font_override(&"font", TITLE_FONT)
	title.add_theme_font_size_override(&"font_size", 14)
	title.add_theme_color_override(&"font_color", Color("ffe6ad"))
	title.add_theme_color_override(&"font_outline_color", Color("102323"))
	title.add_theme_constant_override(&"outline_size", 3)
	plaque.add_child(title)


func _note(parent: Node, copy: String, font: int = 9) -> Label:
	var label := UiKit.wrapped_label(copy, 0, &"LabelLight")
	label.add_theme_font_size_override(&"font_size", font)
	parent.add_child(label)
	return label


func _button(parent: Node, copy: String, action: Callable) -> Button:
	var button := UiKit.button(copy, &"ButtonAlt", Vector2(0, 24))
	button.add_theme_font_size_override(&"font_size", 9)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(func() -> void:
		if button.is_inside_tree() and not button.disabled and not button.is_queued_for_deletion():
			action.call())
	parent.add_child(button)
	return button


static func _sheet_cell(path: String, index: int, cols: int = 2, rows: int = 2) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	var sheet := load(path) as Texture2D
	if sheet == null:
		return null
	var dim := sheet.get_size() / Vector2(float(cols), float(rows))
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(Vector2(index % cols, index / cols) * dim + Vector2(2, 2), dim - Vector2(4, 4))
	atlas.filter_clip = true
	return atlas


static func _crop_tex(path: String, region: Rect2) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	var tex := load(path) as Texture2D
	if tex == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = region
	atlas.filter_clip = true
	return atlas


static func _codex_key(character: String) -> StringName:
	# The original three paintings are indexed by class. Later heroes have their own art.
	var legacy: Variant = Characters.LEGACY.find_key(character)
	return StringName(character if legacy == null else str(legacy))


func _product_icon(entry: Dictionary) -> Texture2D:
	var id := str(entry.get("id", ""))
	if GEMS_SHEET_SLOTS.has(id):
		var gem_tex := _sheet_cell(GEMS_SHEET_PATH, int(GEMS_SHEET_SLOTS[id]), 2, 2)
		if gem_tex != null:
			return gem_tex
	if BADGES_SHEET_SLOTS.has(id):
		var badge_tex := _sheet_cell(BADGES_SHEET_PATH, int(BADGES_SHEET_SLOTS[id]), 2, 2)
		if badge_tex != null:
			return badge_tex
	if id == "starter_pack":
		var starter_tex := _crop_tex(STARTER_BANNER_PATH, Rect2(130, 12, 260, 260))
		if starter_tex != null:
			return starter_tex
	if id == "growth_fund":
		var growth_tex := _crop_tex(GROWTH_BANNER_PATH, Rect2(305, 8, 224, 224))
		if growth_tex != null:
			return growth_tex
	if entry.get("kind") == "hero":
		var ch := _codex_key(entry.character)
		var banner := HeroClassSelect._codex_banner(ch)
		if banner != null:
			var crop := AtlasTexture.new()
			crop.atlas = banner
			crop.region = HeroClassSelect._portrait_crop(ch)
			crop.filter_clip = true
			return crop
		return StoryArt.texture("characters/%s_portrait" % entry.character)
	match str(entry.get("kind", "")):
		"starter": return StoryArt.ui_icon("icon_snack")
		"ad_free": return StoryArt.ui_icon("star_full")
		"fund": return StoryArt.ui_icon("icon_trophy")
		"bundle": return StoryArt.ui_icon("icon_wave")
		"currency": return StoryArt.ui_icon("icon_exp")
		"chest": return StoryArt.actor("chest", 2)
		"convert": return StoryArt.ui_icon("icon_snack")
		"refine": return StoryArt.ui_icon("icon_paw")
	return StoryArt.ui_icon("star_full")


func _card_button(parent: Node, card_name: String, title_text: String, subtitle_text: String, price_text: String, tag_text: String, icon_tex: Texture2D, highlighted: bool, owned_state: bool, action: Callable) -> Button:
	var button := UiKit.button("", &"ButtonAlt", Vector2(0, 38))
	button.name = card_name
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 40
	button.accessibility_name = "%s · %s · %s" % [title_text, subtitle_text, price_text]
	button.pressed.connect(func() -> void:
		if button.is_inside_tree() and not button.disabled and not button.is_queued_for_deletion():
			action.call())

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("1a3c3c") if highlighted else Color("143133")
	normal.border_color = Color("e0b564") if highlighted else (Color("5a8d7d") if owned_state else Color("6c847b"))
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(4)
	normal.set_content_margin_all(3)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = normal.bg_color.lightened(0.08)
	hover.border_color = Color("f6d48a")
	button.add_theme_stylebox_override(&"normal", normal)
	button.add_theme_stylebox_override(&"hover", hover)
	button.add_theme_stylebox_override(&"focus", hover)
	button.add_theme_stylebox_override(&"pressed", normal)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 3)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 4
	row.offset_right = -5
	row.offset_top = 3
	row.offset_bottom = -3
	button.add_child(row)

	var icon_box := PanelContainer.new()
	icon_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_box.custom_minimum_size = Vector2(24, 24)
	icon_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ib_style := StyleBoxFlat.new()
	ib_style.bg_color = Color("0d2224")
	ib_style.border_color = Color("a28658")
	ib_style.set_border_width_all(1)
	ib_style.set_corner_radius_all(3)
	ib_style.set_content_margin_all(2)
	icon_box.add_theme_stylebox_override(&"panel", ib_style)
	row.add_child(icon_box)

	var icon := TextureRect.new()
	icon.texture = icon_tex
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.custom_minimum_size = Vector2(18, 18)
	icon_box.add_child(icon)

	var info := VBoxContainer.new()
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.clip_contents = false
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.add_theme_constant_override(&"separation", 0)
	row.add_child(info)

	var header := HBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_theme_constant_override(&"separation", 2)
	info.add_child(header)

	var title_lbl := UiKit.label(title_text, &"LabelLight", HORIZONTAL_ALIGNMENT_LEFT)
	title_lbl.add_theme_font_size_override(&"font_size", 8)
	title_lbl.add_theme_color_override(&"font_color", Color("fff1d0"))
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_lbl)

	if not tag_text.is_empty() and not owned_state:
		var tag := Label.new()
		tag.text = tag_text
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		tag.add_theme_font_size_override(&"font_size", 5)
		tag.add_theme_color_override(&"font_color", Color("1c2824"))
		var tag_style := StyleBoxFlat.new()
		tag_style.bg_color = Color("f0c66c")
		tag_style.set_corner_radius_all(2)
		tag_style.content_margin_left = 2
		tag_style.content_margin_right = 2
		tag.add_theme_stylebox_override(&"normal", tag_style)
		header.add_child(tag)

	if not subtitle_text.is_empty():
		var sub := UiKit.label(subtitle_text, &"LabelLight", HORIZONTAL_ALIGNMENT_LEFT)
		sub.add_theme_font_size_override(&"font_size", 7)
		sub.add_theme_color_override(&"font_color", Color("bed4c8"))
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(sub)

	var pill := Label.new()
	pill.text = price_text
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pill.size_flags_horizontal = Control.SIZE_SHRINK_END
	pill.add_theme_font_size_override(&"font_size", 7)
	pill.add_theme_color_override(&"font_color", Color("a7e8be") if owned_state else Color("fff2cf"))
	var pill_style := StyleBoxFlat.new()
	pill_style.bg_color = Color("1f4e3f") if owned_state else Color("5c4727")
	pill_style.border_color = Color("62b68b") if owned_state else Color("d8ae62")
	pill_style.set_border_width_all(1)
	pill_style.set_corner_radius_all(3)
	pill_style.content_margin_left = 3
	pill_style.content_margin_right = 3
	pill_style.content_margin_top = 1
	pill_style.content_margin_bottom = 1
	pill.add_theme_stylebox_override(&"normal", pill_style)
	row.add_child(pill)

	# A translated two-line label must increase the hit area, never cover the next card.
	row.minimum_size_changed.connect(func() -> void:
		button.custom_minimum_size.y = maxf(40, row.get_combined_minimum_size().y + 6))
	parent.add_child(button)
	return button


func select_group(id: String) -> void:
	if _busy or id not in _tab_ids:
		return
	if id != "currency":
		_last_forge_reveal = {}
		_show_forge_odds = false
	group = id
	_monthly_review = false
	_feedback.text = ""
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
	if _offline or entry.is_empty() or not service.is_mock() or CommerceCatalog.owned(GameState.profile, entry):
		return false
	if entry.kind == "bundle" and OfferValue.roster(GameState.profile).prefer_separate:
		return false
	return entry.kind != "starter" or CommerceCatalog.starter_eligible(GameState.profile)


func render() -> void:
	_render_revision += 1
	for index in _tabs.size():
		_tabs[index].set_pressed_no_signal(_tab_ids[index] == group)
	# Keep the wallet and Back visible. A product sheet uses the space otherwise
	# occupied by the category strip and the merchant illustration.
	_tabs[0].get_parent().visible = selected_id.is_empty() and not _monthly_review
	_layout()
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	_wallet.text = tr("UI_SHOP_WALLET_FULL") % [
		int(GameState.equipment.coins),
		int(GameState.equipment.gems),
		int(GameState.equipment.shards),
		int(GameState.profile.hero_shards),
	]
	_monthly_action = null
	if group == "currency" and selected_id.is_empty() and not _last_forge_reveal.is_empty():
		_build_forge_reveal_card(_last_forge_reveal)
	if _monthly_review:
		_review_blessing()
	elif _offline:
		# Keep only the exchanges paid for with in-game rewards.
		if group == "growth":
			_build_monthly_blessing_card()
		else:
			_forge_exchange_section()
	elif selected_id != "":
		_details(CommerceCatalog.product(selected_id))
	else:
		if group == "growth" and ResourceLoader.exists(GROWTH_BANNER_PATH):
			var banner := TextureRect.new()
			banner.texture = load(GROWTH_BANNER_PATH) as Texture2D
			banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			banner.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			banner.custom_minimum_size = Vector2(0, 44)
			banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_body.add_child(banner)
		if group == "featured" and MonthlyBlessing.has_claimable(monthly_path, monthly_day_override):
			_build_monthly_blessing_card()
		if group in ["featured", "growth"]:
			var piggy := ConversionAdvisor.piggy_bank_summary(GameState.profile, GameState.equipment)
			if int(piggy.locked_fund_gems) > 0:
				var pdetail := (tr("UI_SHOP_PIGGY_DETAIL_ITEMS") % [int(piggy.locked_fund_gems), int(piggy.fund_ready_items)]) if int(piggy.fund_ready_items) > 0 else (tr("UI_SHOP_PIGGY_DETAIL") % int(piggy.locked_fund_gems))
				_card_button(_body, "PiggyBankCard", tr("UI_SHOP_PIGGY_TITLE"), pdetail, "+%d" % int(piggy.locked_fund_gems), "", _product_icon(CommerceCatalog.product("growth_fund")), false, false, show_product.bind("growth_fund"))
		for entry in CommerceCatalog.RULES.products:
			if entry.group != group:
				continue
			var is_owned := CommerceCatalog.owned(GameState.profile, entry)
			var badge := tr("UI_SHOP_OWNED") if is_owned else _price(entry.id)
			var summary := CommerceCatalog.reward_copy(entry)
			if summary.is_empty():
				summary = tr(entry.description)
			if entry.kind == "starter" and not is_owned:
				summary = CommerceCatalog.reward_copy(PurchaseGrants.preview_reward(GameState.equipment, entry))
			if entry.kind == "bundle" and not is_owned and OfferValue.roster(GameState.profile).prefer_separate:
				summary = tr("UI_VALUE_CHECK")
			if entry.kind == "hero" and not is_owned:
				var gap := OfferValue.free_gap(GameState.profile, GameState.equipment, StringName(entry.character))
				if not gap.is_empty():
					summary = _gap_text(gap)
			if entry.kind == "fund":
				var ready: Dictionary = OfferValue.fund(GameState.profile, GameState.equipment).ready
				summary = tr("UI_VALUE_FUND_READY") % [ready.count, ready.gems]
			_card_button(_body, "Product_" + entry.id, CommerceCatalog.title(entry), summary, badge, "", _product_icon(entry), false, is_owned, show_product.bind(entry.id))
		if group == "growth":
			_build_monthly_blessing_card()
			_milestones()
		if group == "currency":
			_forge_exchange_section()
		if group == "featured":
			_button(_body, tr("UI_SHOP_RETURN_NORMAL") if service.is_mock() else tr("UI_SHOP_TRY_MOCK"), func() -> void: switch_save_requested.emit())
	if not _offline and service.is_mock() and not service.backend.pending_receipts().is_empty():
		_note(_body, tr("UI_SHOP_PENDING_DELIVERY"))
		_button(_body, tr("UI_SHOP_RETRY_DELIVERY"), _recover)
	_sync_focus.call_deferred()


func _build_monthly_blessing_card() -> void:
	var st := MonthlyBlessing.status(monthly_path, monthly_day_override)
	var active := bool(st.active)
	var ready := bool(st.claimable)
	var copy := tr("UI_VALUE_MONTHLY") % MonthlyBlessing.DURATION_DAYS
	var price := tr("UI_FORGE_COST_GEMS") % MonthlyBlessing.COST_GEMS
	if active:
		copy = tr("UI_VALUE_MONTH_CLAIM" if ready else "UI_VALUE_MONTH_DONE") % int(st.days_left)
		price = tr("UI_MONTHLY_CLAIM_BTN") if ready else tr("UI_SHOP_OWNED")
	var icon := _sheet_cell(BADGES_SHEET_PATH, int(BADGES_SHEET_SLOTS.monthly_pass), 2, 2)
	_monthly_action = _card_button(_body, "MonthlyBlessingCard", tr("UI_MONTHLY_TITLE"), copy, price,
			"", icon, ready, active and not ready, _open_blessing.bind(ready))
	if active:
		var remaining := int(st.days_left)
		_note(_body, tr("UI_VALUE_REMAIN") % [remaining, remaining * MonthlyBlessing.DAILY_GEMS])
		_note(_body, tr("UI_VALUE_PATROL") % MonthlyBlessing.PATROL_BONUS_PCT)
		_monthly_action.disabled = not ready


func _open_blessing(claim: bool) -> void:
	if _busy or _monthly_review or not is_instance_valid(_monthly_action):
		return
	if claim:
		_action_monthly_blessing(true)
		return
	_monthly_review = true
	_scroll.scroll_vertical = 0
	render()


func _review_blessing() -> void:
	var card := ValuePanel.balance(_body, "BlessingTerms", tr("UI_MONTHLY_TITLE"),
			MonthlyBlessing.COST_GEMS, int(GameState.equipment.gems))
	card.line(tr("UI_VALUE_MONTHLY") % MonthlyBlessing.DURATION_DAYS)
	card.line(tr("UI_VALUE_PER_CLAIM") % [MonthlyBlessing.DAILY_GEMS, MonthlyBlessing.DAILY_COINS])
	card.line(tr("UI_VALUE_PATROL") % MonthlyBlessing.PATROL_BONUS_PCT)
	card.line(tr("UI_VALUE_SKIP"))
	var row := HBoxContainer.new()
	_body.add_child(row)
	var cancel := _button(row, tr("UI_SHOP_CANCEL"), back)
	cancel.name = "CancelBlessing"
	_monthly_action = _button(row, tr("UI_VALUE_MONTH_OK"), _action_monthly_blessing.bind(false))
	_monthly_action.name = "ConfirmBlessing"
	_monthly_action.disabled = int(GameState.equipment.gems) < MonthlyBlessing.COST_GEMS
	cancel.grab_focus()


func _action_monthly_blessing(claim: bool) -> void:
	if _busy or not is_instance_valid(_monthly_action) or _monthly_action.disabled or claim == _monthly_review:
		return
	var st := MonthlyBlessing.status(monthly_path, monthly_day_override)
	if bool(st.active) != claim or (claim and not st.claimable):
		_monthly_review = false
		render()
		return
	if service.store == null or not service.snapshot.is_valid() or not service.adopt.is_valid():
		_feedback.text = tr("UI_VALUE_SAVE")
		return
	_busy = true
	var result := ClaimCheckout.commit(SaveService.new(service.store), service.snapshot.call(), monthly_path,
		func(candidate: Dictionary, draft: String) -> Dictionary:
			if claim:
				return MonthlyBlessing.prepare_claim_daily(candidate, draft, monthly_day_override)
			return MonthlyBlessing.prepare_activate(candidate, draft))
	if result.get("ok", false):
		service.adopt.call(result.saved)
		_monthly_review = false
		UiKit.play_fanfare(&"forge" if claim else &"epic")
		_feedback.text = tr("UI_MONTHLY_CLAIMED") % [result.gems, result.coins] if claim else tr("UI_VALUE_MONTH_NEW") % result.new_days_left
		render()
	else:
		_feedback.text = tr("UI_VALUE_SAVE") if result.reason == "save_failed" else message(result)
	_busy = false


func _forge_exchange_section() -> void:
	if RewardedAdService.can_offer_daily_supply(GameState.profile):
		var vip := RewardedAdService.is_ad_free(GameState.profile)
		var left := RewardedAdService.remaining_today(RewardedAdService.PLACEMENT_DAILY_SUPPLY)
		var cap := int(RewardedAdService.DAILY_CAPS[RewardedAdService.PLACEMENT_DAILY_SUPPLY])
		var detail_key := "UI_AD_DAILY_SUPPLY_DETAIL_FREE" if vip else "UI_AD_DAILY_SUPPLY_DETAIL_AD"
		var pill_text := tr("UI_AD_CLAIMED_TODAY") if left <= 0 else (tr("UI_AD_CLAIM_FREE") if vip else tr("UI_AD_WATCH"))
		var supply_icon := _sheet_cell(GEMS_SHEET_PATH, 0, 2, 2)
		var supply_card := _card_button(_body, "DailyGemSupply", tr("UI_AD_DAILY_SUPPLY"), tr(detail_key) % [left, cap], pill_text, tr("UI_SHOP_TAG_RECOMMENDED") if left > 0 else "", supply_icon if supply_icon != null else StoryArt.ui_icon("icon_exp"), left > 0, left <= 0, _claim_daily_supply)
		supply_card.disabled = left <= 0
	if not EquipmentInventory.valid_forge(GameState.equipment.get("forge")):
		_note(_body, tr("UI_FORGE_SAVE_FAILED"))
		return
	var heading_row := HBoxContainer.new()
	heading_row.add_theme_constant_override(&"separation", 4)
	_body.add_child(heading_row)
	var heading := _note(heading_row, tr("UI_FORGE_SECTION"), 9)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_theme_color_override(&"font_color", Color("ffe09e"))
	var odds_btn := UiKit.button(tr("UI_FORGE_ODDS_BTN"), &"" if _show_forge_odds else &"ButtonAlt", Vector2(0, 18))
	odds_btn.name = "ForgeOddsButton"
	odds_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	odds_btn.add_theme_font_size_override(&"font_size", 6)
	odds_btn.pressed.connect(_toggle_forge_odds)
	heading_row.add_child(odds_btn)

	if _show_forge_odds:
		_build_forge_odds_card()

	var pity := _note(_body, tr("UI_FORGE_PITY_HINT") % ForgeExchange.pulls_to_pity(GameState.equipment), 7)
	pity.add_theme_color_override(&"font_color", Color("b8d9c8"))
	var snap := {"profile": GameState.profile, "equipment": GameState.equipment}
	for entry in ForgeExchange.OFFERS:
		var cost_key := "UI_FORGE_COST_GEMS" if entry.currency == "gems" else "UI_FORGE_COST_HERO_SHARDS"
		var price_text := tr(cost_key) % int(entry.cost)
		var tag := tr(str(entry.badge))
		var affordable := ForgeExchange.can_afford(snap, entry.id)
		var card := _card_button(_body, "Forge_" + entry.id, tr(entry.title), tr(entry.detail), price_text, tag, _product_icon(entry), entry.id == "forge_chest_10", false, _redeem_forge.bind(entry.id, _render_revision))
		card.modulate = Color.WHITE if affordable else Color(0.82, 0.86, 0.86, 0.92)


func _toggle_forge_odds() -> void:
	if _busy:
		return
	_show_forge_odds = not _show_forge_odds
	UiKit.tap_sound()
	render()


func _build_forge_odds_card() -> void:
	var box := PanelContainer.new()
	box.name = "ForgeOddsCard"
	var st := StyleBoxFlat.new()
	st.bg_color = Color("132d31")
	st.border_color = Color("d8ae62")
	st.set_border_width_all(1)
	st.set_corner_radius_all(4)
	st.set_content_margin_all(4)
	box.add_theme_stylebox_override(&"panel", st)
	_body.add_child(box)

	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 2)
	box.add_child(col)
	var title_lbl := _note(col, tr("UI_FORGE_ODDS_TITLE"), 8)
	title_lbl.add_theme_color_override(&"font_color", Color("ffe7a2"))
	var body_lbl := _note(col, tr("UI_FORGE_ODDS_BODY") % ForgeExchange.pulls_to_pity(GameState.equipment), 7)
	body_lbl.add_theme_color_override(&"font_color", Color("cde3d7"))


func _build_forge_reveal_card(reveal: Dictionary) -> void:
	var epic_hits := int(reveal.get("epic_hits", 0))
	var items: Array = reveal.get("items", [])
	var box := PanelContainer.new()
	box.name = "ForgeLootReveal"
	var st := StyleBoxFlat.new()
	st.bg_color = Color("233b32") if epic_hits > 0 else Color("173436")
	st.border_color = Color("f6ce6e") if epic_hits > 0 else Color("85c5a3")
	st.set_border_width_all(1)
	st.set_corner_radius_all(4)
	st.set_content_margin_all(5)
	box.add_theme_stylebox_override(&"panel", st)
	_body.add_child(box)

	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 3)
	box.add_child(col)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override(&"separation", 4)
	col.add_child(top_row)

	var chest_icon := _sheet_cell(BADGES_SHEET_PATH, 3, 2, 2)
	if chest_icon != null:
		var ico := TextureRect.new()
		ico.texture = chest_icon
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		ico.custom_minimum_size = Vector2(20, 20)
		top_row.add_child(ico)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override(&"separation", 1)
	top_row.add_child(title_col)

	var title_lbl := _note(title_col, tr("UI_FORGE_REVEAL_TITLE"), 9)
	title_lbl.add_theme_color_override(&"font_color", Color("ffe7a2"))
	if int(reveal.get("pity_hits", 0)) > 0:
		var pity_lbl := _note(title_col, tr("UI_FORGE_REVEAL_PITY"), 7)
		pity_lbl.add_theme_color_override(&"font_color", Color("ffb86c"))

	var parts: Array[String] = []
	if int(reveal.get("shards", 0)) > 0:
		parts.append(tr("UI_SHOP_REWARD_SHARDS") % int(reveal.shards))
	if int(reveal.get("coins", 0)) > 0:
		parts.append(tr("UI_SHOP_REWARD_COINS") % int(reveal.coins))
	if not parts.is_empty():
		var mat_lbl := _note(col, " · ".join(parts), 8)
		mat_lbl.add_theme_color_override(&"font_color", Color("a7e8be"))
	if not items.is_empty():
		var names: Array[String] = []
		for item_id in items:
			names.append(EquipmentInventory.display_name(str(item_id)))
		var gear_lbl := _note(col, tr("UI_FORGE_NEW_GEAR") % " · ".join(names), 8)
		gear_lbl.add_theme_color_override(&"font_color", Color("fff0c4"))


func _claim_daily_supply() -> void:
	if _busy:
		return
	var current: Dictionary = service.snapshot.call() if service != null and service.snapshot.is_valid() else {"profile": GameState.profile, "equipment": GameState.equipment}
	var result: Dictionary
	if service != null and service.store != null and service.snapshot.is_valid() and service.adopt.is_valid():
		result = SaveService.new(service.store).commit(current, func(candidate: Dictionary) -> Dictionary:
			return RewardedAdService.claim_daily_supply(candidate))
		if result.get("ok", false):
			service.adopt.call(result.saved)
			result.erase("saved")
	else:
		result = RewardedAdService.claim_daily_supply(current)
	if result.get("ok", false):
		UiKit.play_sfx(&"evolve")
		_feedback.text = tr("UI_AD_SUPPLY_SUCCESS") % int(result.get("gems", RewardedAdService.DAILY_SUPPLY_GEMS))
		render()
	else:
		_feedback.text = message(result)


func _redeem_forge(offer_id: String, revision: int = -1) -> void:
	# A queued second signal from a retired card is not a new purchase.
	if _busy or (revision != -1 and revision != _render_revision):
		return
	if service == null or service.store == null or not service.snapshot.is_valid() or not service.adopt.is_valid():
		_feedback.text = tr("UI_FORGE_SAVE_FAILED")
		return
	_busy = true
	var current: Dictionary = service.snapshot.call()
	var result := SaveService.new(service.store).commit(current, func(candidate: Dictionary) -> Dictionary:
		return ForgeExchange.transact(candidate, offer_id))
	if result.get("ok", false):
		service.adopt.call(result.saved)
		result.erase("saved")
	_busy = false
	if result.get("ok", false):
		KnightPass.record_event(&"forge_action", 1, CommerceMockSaveStore.PASS_PATH if service.is_mock() else KnightPass.STATE_PATH)
		_last_forge_reveal = result.duplicate(true)
		var items: Array = result.get("items", [])
		var fanfare_kind := &"epic" if (int(result.get("epic_hits", 0)) > 0 or not items.is_empty()) else &"forge"
		UiKit.play_fanfare(fanfare_kind)
		var parts: Array[String] = []
		if int(result.get("shards", 0)) > 0:
			parts.append(tr("UI_SHOP_REWARD_SHARDS") % int(result.shards))
		if int(result.get("coins", 0)) > 0:
			parts.append(tr("UI_SHOP_REWARD_COINS") % int(result.coins))
		_feedback.text = tr("UI_FORGE_SUCCESS") % " · ".join(parts)
		if not items.is_empty():
			var names: Array[String] = []
			for item_id in items:
				names.append(EquipmentInventory.display_name(str(item_id)))
			_feedback.text += "\n" + tr("UI_FORGE_NEW_GEAR") % "、".join(names)
		_scroll.scroll_vertical = 0
		render()
	else:
		match result.get("reason", ""):
			"insufficient_balance": _feedback.text = tr("UI_FORGE_INSUFFICIENT")
			"save_failed": _feedback.text = tr("UI_FORGE_SAVE_FAILED")
			"wallet_full": _feedback.text = tr("UI_FORGE_WALLET_FULL")
			_: _feedback.text = message(result)


func show_product(id: String) -> void:
	if _offline or _busy or CommerceCatalog.product(id).is_empty():
		return
	service.recordProductView(id)
	selected_id = id
	_monthly_review = false
	_feedback.text = ""
	confirming = false
	_scroll.scroll_vertical = 0
	render()


func _details(entry: Dictionary) -> void:
	_note(_body, CommerceCatalog.title(entry), 12)
	if entry.kind == "starter" and ResourceLoader.exists(STARTER_BANNER_PATH):
		var art := UiKit.texture_rect(load(STARTER_BANNER_PATH) as Texture2D)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		art.custom_minimum_size = Vector2(0, 56)
		_body.add_child(art)
	elif entry.kind == "hero":
		var ch := _codex_key(entry.character)
		var banner := HeroClassSelect._codex_banner(ch)
		var portrait := UiKit.texture_rect(banner if banner != null else StoryArt.texture("characters/%s_portrait" % entry.character))
		portrait.name = "ShopHeroPortrait"
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		portrait.custom_minimum_size = Vector2(0, 52)
		_body.add_child(portrait)
	if entry.kind == "starter":
		var pack := ValuePanel.new(_body, "PackContents", tr("UI_VALUE_PACK"))
		if CommerceCatalog.owned(GameState.profile, entry):
			pack.line(CommerceCatalog.reward_copy(entry))
		else:
			var reward := PurchaseGrants.preview_reward(GameState.equipment, entry)
			pack.line(CommerceCatalog.reward_copy(reward))
			if reward.shards:
				pack.line(tr("UI_VALUE_PACK_OWNED"))
		pack.line(tr("UI_VALUE_STORY"))
	elif entry.kind == "fund":
		_fund_summary()
	elif entry.kind == "bundle":
		_bundle_summary()
		_note(_body, tr(entry.description))
	elif entry.kind == "hero" and Characters.get_data(entry.character).access == &"earned":
		var hero := Characters.get_data(entry.character)
		var gap := OfferValue.free_gap(GameState.profile, GameState.equipment, StringName(entry.character))
		if not gap.is_empty():
			var choice := ValuePanel.new(_body, "FreePath", _gap_text(gap))
			choice.line(tr("UI_CHAR_UNLOCK_COST") % [hero.coins, hero.shards])
			choice.line(tr("UI_VALUE_LATER"))
		else:
			_note(_body, tr(entry.description))
	else:
		_note(_body, tr(entry.description))
		if entry.kind == "currency":
			_note(_body, CommerceCatalog.reward_copy(entry))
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
		cancel.grab_focus()
	else:
		var buy := _button(_body, tr("UI_SHOP_BUY_MOCK") % _price(entry.id) if service.is_mock() else tr("UI_SHOP_UNAVAILABLE"), _request_confirmation)
		buy.name = "ReviewPurchase"
		buy.add_theme_color_override("font_disabled_color", Color("f8f0dc"))
		buy.disabled = not _available(entry)
	if entry.kind == "fund" and not confirming:
		_milestones()


func _gap_text(gap: Dictionary) -> String:
	if gap.coins == 0 or gap.shards == 0:
		return tr("UI_VALUE_READY")
	return tr("UI_VALUE_EARN") % [gap.coins, gap.shards]


func _bundle_summary() -> void:
	var quote := OfferValue.roster(GameState.profile)
	var names: Array[String] = []
	for hero: String in quote.missing:
		names.append(Characters.display_name(hero))
	if names.is_empty():
		_note(_body, tr("UI_VALUE_OWNED"))
		return
	var card := ValuePanel.new(_body, "RosterValue", tr("UI_SHOP_NEW_HEROES") % " · ".join(names))
	if service.is_mock() and quote.comparable:
		card.line(tr("UI_VALUE_COMPARE") % _price("all_heroes"))
		var price := "US$%.2f" % (float(quote.alternative) / 100.0)
		card.line(tr("UI_VALUE_FUND_ALT" if quote.includes_fund else "UI_VALUE_SINGLE") % price)
	if quote.prefer_separate:
		card.line(tr("UI_VALUE_CHECK"), Color("ffde91"))
	card.line(tr("UI_SHOP_BUNDLE_NO_PRORATE"))


func _fund_summary() -> void:
	var rows := OfferValue.fund(GameState.profile, GameState.equipment)
	var owns := EntitlementResolver.owns(GameState.profile, &"dawn_knight")
	var card := ValuePanel.new(_body, "FundValue", tr("UI_VALUE_FUND_HAVE" if owns else "UI_VALUE_FUND_NEW"))
	for key: String in ["ready", "later", "claimed"]:
		var row: Dictionary = rows[key]
		if key == "claimed" and row.count == 0:
			continue
		card.line(tr("UI_VALUE_FUND_" + key.to_upper()) % [row.count, row.gems])
		if row.items or row.shards:
			card.line(tr("UI_VALUE_GEAR") % [row.items, row.shards], Color("bcdbd4"))
	_note(_body, tr("UI_SHOP_DUPLICATE_GEAR") % CommerceCatalog.RULES.duplicate_gear_shards, 8)


func _milestones() -> void:
	var heading := _note(_body, tr("UI_SHOP_MILESTONES"), 9)
	heading.add_theme_color_override(&"font_color", Color("ffe09e"))
	for milestone in CommerceCatalog.RULES.milestones:
		var claimed: bool = GameState.profile.reward_grants.has("growth:" + milestone.stage)
		var reached: bool = GameState.profile.journey.seen_stages.has(milestone.stage)
		var status := "UI_SHOP_COLLECTED" if claimed else ("UI_SHOP_REACHED" if reached else "UI_SHOP_NOT_REACHED")
		var card := PanelContainer.new()
		var c_style := StyleBoxFlat.new()
		c_style.bg_color = Color("173a34") if claimed else (Color("2c3727") if reached else Color("132a2c"))
		c_style.border_color = Color("62b68b") if claimed else (Color("e0b564") if reached else Color("4a615d"))
		c_style.set_border_width_all(1)
		c_style.set_corner_radius_all(3)
		c_style.set_content_margin_all(3)
		card.add_theme_stylebox_override(&"panel", c_style)
		_body.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 4)
		card.add_child(row)
		var left := VBoxContainer.new()
		left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left.add_theme_constant_override(&"separation", 0)
		row.add_child(left)
		var stage_lbl := _note(left, tr("LEVEL_" + str(milestone.stage).replace("-", "_")), 8)
		stage_lbl.add_theme_color_override(&"font_color", Color("fff0cf"))
		var rew_lbl := _note(left, CommerceCatalog.reward_copy(milestone), 7)
		rew_lbl.add_theme_color_override(&"font_color", Color("b9d8c9"))
		var status_lbl := UiKit.label(tr(status), &"LabelLight", HORIZONTAL_ALIGNMENT_RIGHT)
		status_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		status_lbl.add_theme_font_size_override(&"font_size", 7)
		status_lbl.add_theme_color_override(&"font_color", Color("9be4b7") if claimed else (Color("ffd884") if reached else Color("8aa19b")))
		row.add_child(status_lbl)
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
	if not _available(CommerceCatalog.product(selected_id)):
		_cancel_confirmation()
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
	if _offline or _busy:
		return
	_set_busy(true)
	var result := await service.restorePurchases()
	if not is_inside_tree():
		return
	_set_busy(false)
	render()
	show_result(result, true)


func _recover() -> void:
	if _offline or _busy:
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
	if _monthly_review:
		_monthly_review = false
		render()
	elif confirming:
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
	var backdrop := get_node_or_null("Backdrop") as TextureRect
	if backdrop != null:
		UiKit.place_backdrop(backdrop)
	var safe := UiKit.safe_rect().grow(-5)
	if _heading != null:
		var showcase := clampf(floorf(safe.size.y * 0.27), 70.0, 102.0)
		_heading.custom_minimum_size.y = showcase if selected_id.is_empty() and not _monthly_review else 32.0
	_panel.position = safe.position
	_panel.size = safe.size


func _input(event: InputEvent) -> void:
	if event.is_action_released(&"back") or event.is_action_released(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back()
	elif event is InputEventJoypadButton:
		var pad := event as InputEventJoypadButton
		if pad.pressed and not pad.is_echo() and pad.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
			var idx := _tab_ids.find(group)
			var step := 1 if pad.button_index == JOY_BUTTON_RIGHT_SHOULDER else -1
			select_group(_tab_ids[posmod(idx + step, _tab_ids.size())])
			get_viewport().set_input_as_handled()
		elif not pad.pressed and pad.button_index == JOY_BUTTON_B:
			get_viewport().set_input_as_handled()
			back()
		else:
			UiKit.forward_menu_pad(pad, get_viewport())
