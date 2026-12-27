extends Control
## The rest page presents the frozen result. The active campaign still owns spending and checkpoints.

signal retry_pressed
signal title_pressed
signal revive_pressed
signal free_revive_pressed
signal advisor_action_pressed(kind: StringName, target_id: StringName)

const EndlessRecordFolio := preload("res://ui/screens/endless_record.gd")
const FieldArt := preload("res://ui/illustrated/campaign_field_art.gd")
const DISPLAY_FACE := preload("res://assets/fonts/StoryDisplay.tres")
const PANEL_WIDTH := 160.0
const TIP_COUNT := 20
const TIPS_BY_CHAPTER: Dictionary = {
	1: [1, 2, 3, 4, 5, 6, 7, 8],
	2: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 13],
	3: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14],
	4: [1, 2, 3, 4, 5, 6, 7, 15, 16],
	5: [1, 2, 3, 4, 5, 6, 7, 9, 11, 17, 18],
	6: [1, 2, 3, 4, 5, 6, 7, 8, 12, 13, 19, 20],
}
static var _last_tip := 0

var free_revive_button: Button
var revive_button: Button
var revive_hint: Label
var retry_button: Button
var title_button: Button
var title_label: Label
var time_value: Label
var kills_value: Label
var tip_label: Label
var tip_index := 0
var _result: Dictionary = {}
var _panel: PanelContainer
var _page: VBoxContainer
var _cover: PanelContainer
var _cover_art: TextureRect
var _wallet_icon: TextureRect
var _wallet_meter: ProgressBar
var _location: Label
var _scroll: ScrollContainer
var _notes: VBoxContainer
var _waves: Label
var _sleeping: Label
var _pouch: Label
var _budget: PanelContainer
var _record: EndlessRecordFolio
var _tip: Control
var _stars: CPUParticles2D
var _confirm: InputEvent
var _confirm_button: Button
var _power_box: PanelContainer
var _power_label: Label
var _power_bar: ProgressBar
var _coach_card: PanelContainer
var _coach_reason: Label
var _coach_button: Button
var _coach_kind: StringName = &""
var _cover_face: Control
var _cover_lines: VBoxContainer
var _advisor_first: bool = false
const COVER_MIN_HEIGHT := 40.0
var _coach_target: StringName = &""


func _ready() -> void:
	UiKit.setup_root(self)
	add_child(UiKit.dim(Color(PaletteColors.NIGHT_D, 0.78)))
	_stars = _make_stars()
	add_child(_stars)
	_panel = PanelContainer.new()
	_panel.custom_minimum_size.x = PANEL_WIDTH
	add_child(_panel)
	_page = VBoxContainer.new()
	_page.add_theme_constant_override(&"separation", 4)
	_panel.add_child(_page)
	_build_cover()
	_build_notes()
	var progress_note := UiKit.wrapped_label(tr("UI_JOURNEY_FAILURE") + "\n" + JourneyProgression.next_goal(GameState.profile), 0, &"LabelSoft")
	progress_note.name = "JourneyProgressKept"
	progress_note.add_theme_font_size_override(&"font_size", 9)
	_notes.add_child(progress_note)
	var growth_nudge := UiKit.wrapped_label("", 0, &"LabelSoft")
	growth_nudge.name = "GrowthNudge"
	growth_nudge.add_theme_font_size_override(&"font_size", 8)
	growth_nudge.add_theme_color_override(&"font_color", Color("6e4718"))
	growth_nudge.visible = false
	_notes.add_child(growth_nudge)
	var bottom_pad := Control.new()
	bottom_pad.custom_minimum_size = Vector2(0, 4)
	_notes.add_child(bottom_pad)
	_build_pouch()
	free_revive_button = _button("FreeReviveButton", &"")
	free_revive_button.add_theme_font_size_override(&"font_size", 9)
	free_revive_button.visible = false
	free_revive_button.pressed.connect(_on_free_revive)
	revive_button = _button("ReviveButton", &"")
	revive_button.icon = BestiaryArt.provision(true,1)
	revive_button.expand_icon = true
	revive_button.add_theme_constant_override(&"icon_max_width", 12)
	revive_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	revive_button.pressed.connect(_on_revive)
	if PlayLog.first_visit:
		var receipt := _button("ReceiptButton", &"ButtonAlt")
		receipt.text = tr("UI_FIRST_RECEIPT")
		receipt.pressed.connect(func() -> void: preload("res://ui/pause/first_receipt.gd").present(self, "failure"))
	retry_button = _button("RetryButton", &"")
	retry_button.pressed.connect(func() -> void: retry_pressed.emit())
	title_button = _button("TitleButton", &"ButtonAlt")
	title_button.text = tr("UI_BACK_TO_TITLE")
	title_button.pressed.connect(func() -> void: title_pressed.emit())
	_apply()
	retry_button.grab_focus(false)
	get_viewport().size_changed.connect(_layout)
	_notes.minimum_size_changed.connect(_layout.call_deferred)


func setup(result: Dictionary) -> void:
	_result = result
	if is_node_ready():
		_apply()
	var music := get_node_or_null("/root/Music")
	var jingle: StringName = music.call(&"playing_track") if music != null and music.has_method(&"playing_track") else &""
	if jingle != &"fail":
		UiKit.play_sfx(&"fail")


func _emblem(kind: StringName, side: int) -> TextureRect:
	var icon := TextureRect.new()
	icon.name = String(kind).capitalize() + "Seal"
	icon.texture = FieldArt.icon(kind)
	icon.custom_minimum_size = Vector2(side, side)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _text(parent: Control, id: String, wording: String, points: int, color: Color, wrap := false) -> Label:
	var label := UiKit.label(wording, &"", HORIZONTAL_ALIGNMENT_LEFT)
	label.name = id
	label.add_theme_font_size_override(&"font_size", points)
	label.add_theme_color_override(&"font_color", color)
	if wrap:
		# 英文在單字之間換行;中文與日文可以在任何字之間換行。
		var is_latin := TranslationServer.get_locale().to_lower().begins_with("en")
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if is_latin else TextServer.AUTOWRAP_ARBITRARY
	parent.add_child(label)
	return label


func _build_cover() -> void:
	_cover = PanelContainer.new()
	_cover.name = "RestCover"
	var leather := StyleBoxFlat.new()
	leather.bg_color = Color("263d40")
	leather.border_color = Color("987a52")
	leather.set_border_width_all(1)
	leather.set_corner_radius_all(3)
	leather.set_content_margin_all(3)
	_cover.add_theme_stylebox_override(&"panel", leather)
	_page.add_child(_cover)
	var face := Control.new()
	face.custom_minimum_size = Vector2(0, 40)
	face.clip_contents = true
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cover.add_child(face)
	_cover_face = face
	_cover_art = TextureRect.new()
	_cover_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cover_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_cover_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_cover_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_child(_cover_art)
	_cover_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := Gradient.new()
	shade.offsets = PackedFloat32Array([0.0,0.40,0.68,1.0])
	shade.colors = PackedColorArray([Color("132228ef"),Color("132228df"),Color("13222825"),Color("13222800")])
	var wash := GradientTexture2D.new()
	wash.gradient = shade
	wash.fill_from = Vector2(0,0.5)
	wash.fill_to = Vector2(1,0.5)
	var veil := TextureRect.new()
	veil.texture = wash
	veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var lines := VBoxContainer.new()
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.add_theme_constant_override(&"separation", -1)
	face.add_child(lines)
	lines.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lines.offset_left = 4
	lines.anchor_right = 0.73
	_cover_lines = lines
	_location = _text(lines, "RestLocation", "", 8, Color("f5d195"), true)
	title_label = _text(lines, "RestingTitle", tr("UI_LEVEL_FAILED"), 12, Color("fff0cc"), true)
	title_label.add_theme_font_override(&"font", DISPLAY_FACE)


func _build_notes() -> void:
	_scroll = ScrollContainer.new()
	_scroll.follow_focus = true
	_scroll.name = "RestNotes"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.get_v_scroll_bar().focus_mode = Control.FOCUS_NONE
	_page.add_child(_scroll)
	_notes = VBoxContainer.new()
	_notes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notes.add_theme_constant_override(&"separation", 3)
	_scroll.add_child(_notes)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 7)
	_notes.add_child(row)
	var bed := VBoxContainer.new()
	bed.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bed.add_theme_constant_override(&"separation", -2)
	row.add_child(bed)
	var goldie := UiKit.sprite_box("res://assets/sprites/goldie/goldie_frames.tres", &"sleep", 2)
	goldie.name = "SleepingGoldie"
	goldie.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bed.add_child(goldie)
	_sleeping = _text(bed, "Dream", tr("UI_SLEEPING"), 8, Color("655d50"))
	_sleeping.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override(&"h_separation", 7)
	grid.add_theme_constant_override(&"v_separation", 0)
	row.add_child(grid)
	_text(grid, "TimeCaption", tr("UI_TIME"), 9, Color("655d50"))
	time_value = _text(grid, "Time", "", 11, Color("302b24"))
	_text(grid, "KillsCaption", tr("UI_KILLS"), 9, Color("655d50"))
	kills_value = _text(grid, "Kills", "", 11, Color("302b24"))
	time_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	kills_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_waves = _text(_notes, "StoryWaves", "", 9, Color("655d50"))
	_waves.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_build_power_and_coach()
	_tip = _tip_row()
	_notes.add_child(_tip)


func _tip_row() -> Control:
	var row := HBoxContainer.new()
	row.name = "MerlinTip"
	row.add_theme_constant_override(&"separation", 4)
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(30, 30)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(holder)
	var portrait := TextureRect.new()
	portrait.name = "MerlinPortrait"
	portrait.texture = preload("res://assets/portraits/merlin/normal.png")
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(portrait)
	portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame := TextureRect.new()
	frame.texture = preload("res://assets/ui/portrait_frame.png")
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override(&"separation", 0)
	row.add_child(words)
	_text(words, "Byline", tr("UI_MERLIN_TIP"), 8, Color("655d50"))
	tip_label = _text(words, "Tip", "", 10, Color("302b24"), true)
	set_tip(_pick_tip())
	return row


func _build_pouch() -> void:
	_budget = PanelContainer.new()
	_budget.name = "RecoveryPouch"
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("dac69d")
	paper.border_color = Color("b29465")
	paper.set_border_width(SIDE_TOP, 1)
	paper.set_content_margin_all(2)
	_budget.add_theme_stylebox_override(&"panel", paper)
	_page.add_child(_budget)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 3)
	_budget.add_child(row)
	_wallet_icon = _emblem(&"provisions", 20)
	row.add_child(_wallet_icon)
	var values := VBoxContainer.new()
	values.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	values.add_theme_constant_override(&"separation", -1)
	row.add_child(values)
	_pouch = _text(values, "WalletNow", "", 10, Color("302b24"), true)
	revive_hint = _text(values, "ReviveHint", "", 9, Color("655d50"), true)
	_wallet_meter = ProgressBar.new()
	_wallet_meter.name = "ReviveReserve"
	_wallet_meter.show_percentage = false
	_wallet_meter.custom_minimum_size.y = 3
	_wallet_meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var track := StyleBoxFlat.new()
	track.bg_color = Color("807259")
	track.set_corner_radius_all(1)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("547a60")
	fill.set_corner_radius_all(1)
	_wallet_meter.add_theme_stylebox_override(&"background", track)
	_wallet_meter.add_theme_stylebox_override(&"fill", fill)
	values.add_child(_wallet_meter)


func _button(id: String, style: StringName) -> Button:
	var button := Button.new()
	button.name = id
	button.theme_type_variation = style
	button.custom_minimum_size.y = 26
	button.focus_mode = Control.FOCUS_ALL
	button.focus_neighbor_left = NodePath(".")
	button.focus_neighbor_right = NodePath(".")
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	button.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
	button.pressed.connect(UiKit.tap_feedback)
	_page.add_child(button)
	return button


func _apply() -> void:
	var endless := StringName(_result.get("mode", &"endless" if _result.has("endless_wave") else &"story")) == &"endless"
	time_value.text = UiKit.format_time(float(_result.get("time_sec", 0)))
	kills_value.text = str(int(_result.get("kills", 0)))
	_cover.visible = not endless
	_sleeping.visible = not endless
	title_label.visible = not endless
	_location.text = tr(String(_result.get("level_name", "")))
	_location.visible = not _location.text.is_empty()
	var total := int(_result.get("waves_total", 0))
	_waves.visible = not endless and total > 0 and _result.has("waves_cleared")
	if _waves.visible:
		_waves.text = tr("UI_RECOVERY_WAVES") % [int(_result.waves_cleared), total]
	if endless and _record == null:
		_record = EndlessRecordFolio.new()
		_page.add_child(_record)
		_page.move_child(_record, 0)
	if _record != null:
		_record.visible = endless
		if endless:
			_record.present(_result)
	var can_revive := bool(_result.get("can_revive", false))
	var cost := int(_result.get("revive_cost", 0))
	var wallet := int(_result.get("snacks", 0))
	var spent := bool(_result.get("revive_used", false))
	var can_free := bool(_result.get("can_free_revive", false)) and not spent
	var is_vip := RewardedAdService.is_ad_free(GameState.profile)
	var show_paid_revive := can_revive and not (can_free and is_vip)
	var any_revive := can_free or show_paid_revive
	var scene := &"revive_spent" if spent else (&"revive_available" if any_revive else &"resting")
	_cover_art.texture = BestiaryArt.subject("recovery", scene)
	_wallet_icon.texture = BestiaryArt.subject("relics", &"treat_pouch" if any_revive or (wallet >= cost and cost > 0) else (&"biscuit_pair" if wallet > 1 else &"biscuit"))
	_wallet_icon.modulate = Color("918977") if wallet == 0 else Color.WHITE
	_wallet_meter.visible = _result.has("snacks") and cost > 0 and not spent and _result.has("revive_used") and not (can_free and is_vip)
	_wallet_meter.max_value = maxi(1,cost)
	_wallet_meter.value = clampi(wallet,0,maxi(0,cost))
	_budget.visible = _result.has("snacks") or any_revive
	_pouch.visible = _result.has("snacks")
	_pouch.text = tr("UI_RECOVERY_POUCH") % wallet
	revive_hint.add_theme_color_override(&"font_color", Color("655d50"))
	_notes.get_node("JourneyProgressKept").show()
	revive_hint.text = ""
	if can_free and is_vip:
		revive_hint.text = tr("UI_REVIVE_FREE_HINT")
	elif show_paid_revive:
		revive_hint.text = tr("UI_RECOVERY_AFTER") % (wallet - cost) if _pouch.visible else tr("UI_REVIVE_HINT")
	elif bool(_result.get("revive_used", false)):
		revive_hint.text = tr("UI_RECOVERY_USED_ENDLESS" if endless else "UI_RECOVERY_USED_STORY")
	elif _result.has("revive_used") and _pouch.visible and wallet < cost:
		revive_hint.text = tr("UI_RECOVERY_SHORT") % [cost, cost - wallet]
	revive_hint.visible = not revive_hint.text.is_empty()
	free_revive_button.visible = can_free
	free_revive_button.disabled = false
	free_revive_button.text = tr("UI_REVIVE_FREE_VIP") if is_vip else tr("UI_REVIVE_AD")
	revive_button.visible = show_paid_revive
	revive_button.disabled = false
	revive_button.text = tr("UI_REVIVE") % cost
	revive_button.accessibility_description = "%s %s" % [_pouch.text, revive_hint.text] if _pouch.visible else revive_hint.text
	retry_button.theme_type_variation = &"ButtonAlt" if any_revive else &""
	retry_button.remove_theme_font_size_override(&"font_size")
	retry_button.text = tr("UI_RECOVERY_RETRY_TRIAL" if endless else "UI_RECOVERY_RETRY_ROOM")
	if not endless and _pouch.visible and _result.has("retry_snacks") and int(_result.retry_snacks) != wallet:
		retry_button.text = tr("UI_RECOVERY_RETRY_WALLET") % int(_result.retry_snacks)
		var font := retry_button.get_theme_font(&"font")
		var points := retry_button.get_theme_font_size(&"font_size")
		var available := PANEL_WIDTH - _panel.get_theme_stylebox(&"panel").get_minimum_size().x - retry_button.get_theme_stylebox(&"normal").get_minimum_size().x
		while points > 7 and font.get_string_size(retry_button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x > available:
			points -= 1
		retry_button.add_theme_font_size_override(&"font_size", points)
	_tip.visible = not any_revive
	var nudge := _notes.get_node_or_null("GrowthNudge") as Label
	if nudge != null:
		var has_gift := RetentionRewards.has_any_claimable(GameState.chapters_cleared) or KnightPass.has_any_claimable() or MonthlyBlessing.has_claimable() or EndlessSeason.has_claimable()
		var can_forge := int(GameState.equipment.get("coins", 0)) >= 100 or int(GameState.equipment.get("shards", 0)) >= 6
		if endless:
			var wk := str(_result.get("endless_week", ""))
			var mut_note := "%s · %s" % [EndlessSeason.mutator_title(wk), EndlessSeason.mutator_desc(wk)]
			nudge.text = (mut_note + "\n" + tr("UI_FAILURE_GROWTH_GIFT")) if has_gift else mut_note
			nudge.visible = true
		elif has_gift:
			nudge.text = tr("UI_FAILURE_GROWTH_GIFT")
			nudge.visible = true
		elif can_forge:
			nudge.text = tr("UI_FAILURE_GROWTH_ARMORY")
			nudge.visible = true
		else:
			nudge.text = ""
			nudge.visible = false
	_apply_advisor(endless)
	_confirm = null
	_scroll.scroll_vertical = 0
	_layout()
	_layout.call_deferred()


func _build_power_and_coach() -> void:
	_power_box = PanelContainer.new()
	_power_box.name = "PowerDiagnosisBox"
	var pstyle := StyleBoxFlat.new()
	pstyle.bg_color = Color("1b3335")
	pstyle.border_color = Color("7b8f82")
	pstyle.set_border_width_all(1)
	pstyle.set_corner_radius_all(3)
	pstyle.set_content_margin_all(4)
	_power_box.add_theme_stylebox_override(&"panel", pstyle)
	_power_box.visible = false
	_notes.add_child(_power_box)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override(&"separation", 2)
	_power_box.add_child(pv)
	_power_label = _text(pv, "PowerReadiness", "", 8, Color("f6e7c5"), true)
	_power_bar = ProgressBar.new()
	_power_bar.name = "PowerMeter"
	_power_bar.show_percentage = false
	_power_bar.custom_minimum_size.y = 4
	_power_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("102122")
	bg.set_corner_radius_all(1)
	var fg := StyleBoxFlat.new()
	fg.bg_color = Color("e5b557")
	fg.set_corner_radius_all(1)
	_power_bar.add_theme_stylebox_override(&"background", bg)
	_power_bar.add_theme_stylebox_override(&"fill", fg)
	pv.add_child(_power_bar)

	_coach_card = PanelContainer.new()
	_coach_card.name = "TacticalCoachCard"
	var cstyle := StyleBoxFlat.new()
	cstyle.bg_color = Color("2a2034")
	cstyle.border_color = Color("e0b25c")
	cstyle.set_border_width_all(1)
	cstyle.set_corner_radius_all(3)
	cstyle.set_content_margin_all(4)
	_coach_card.add_theme_stylebox_override(&"panel", cstyle)
	_coach_card.visible = false
	_notes.add_child(_coach_card)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override(&"separation", 3)
	_coach_card.add_child(cv)
	_coach_reason = _text(cv, "CoachReason", "", 8, Color("ffe7b5"), true)
	_coach_button = UiKit.button("", &"", Vector2(0, 22))
	_coach_button.name = "AdvisorActionButton"
	_coach_button.add_theme_font_size_override(&"font_size", 8)
	# 手把也要按得到這顆按鈕(v1.4):焦點順序在 _input 裡,排在最上面。
	_coach_button.focus_mode = Control.FOCUS_ALL
	_coach_button.focus_neighbor_left = NodePath(".")
	_coach_button.focus_neighbor_right = NodePath(".")
	_coach_button.pressed.connect(func() -> void:
		if _coach_kind != &"":
			advisor_action_pressed.emit(_coach_kind, _coach_target))
	cv.add_child(_coach_button)


func _apply_advisor(endless: bool) -> void:
	if _power_box == null or _coach_card == null:
		return
	if endless or KingdomTrials.is_trial_active():
		_power_box.visible = false
		_coach_card.visible = false
		return
	var rx := ConversionAdvisor.defeat_prescription(_result, GameState.profile, GameState.equipment, GameState.meta_upgrades)
	if rx.is_empty():
		_power_box.visible = false
		_coach_card.visible = false
		return
	var ratio := int(rx.get("ratio_pct", 100))
	_power_label.text = tr("UI_ADVISOR_POWER_READOUT") % [int(rx.player_power), int(rx.recommended_power), ratio]
	_power_bar.max_value = 100.0
	_power_bar.value = clampf(float(ratio), 0.0, 100.0)
	var fill := _power_bar.get_theme_stylebox(&"fill") as StyleBoxFlat
	if fill != null:
		fill.bg_color = Color("64c989") if ratio >= 95 else (Color("e8b956") if ratio >= 75 else Color("e57863"))
	_power_box.visible = true
	_coach_kind = StringName(rx.get("action_kind", &""))
	_coach_target = StringName(rx.get("target_id", &""))
	if _coach_kind != &"" and not str(rx.get("cta", "")).is_empty():
		_coach_reason.text = str(rx.get("reason", ""))
		_coach_button.text = str(rx.get("cta", ""))
		_coach_card.visible = true
	else:
		_coach_card.visible = false


func show_save_error() -> void:
	revive_button.disabled = false
	free_revive_button.disabled = false
	_notes.get_node("JourneyProgressKept").hide()
	_wallet_meter.hide()
	revive_hint.add_theme_color_override(&"font_color", Color("762819"))
	revive_hint.text = tr("UI_REVIVE_SAVE_FAILED")
	revive_hint.show()
	for button in [revive_button, free_revive_button]:
		if button.visible:
			button.accessibility_description = revive_hint.text
	_layout.call_deferred()


func _on_free_revive() -> void:
	if not free_revive_button.visible or free_revive_button.disabled:
		return
	free_revive_button.disabled = true
	revive_button.disabled = true
	free_revive_pressed.emit()
	if revive_button.disabled:
		UiKit.play_sfx(&"revive")


func _on_revive() -> void:
	if not revive_button.visible or revive_button.disabled:
		return
	revive_button.disabled = true
	free_revive_button.disabled = true
	revive_pressed.emit()
	if revive_button.disabled:
		UiKit.play_sfx(&"revive")


func _input(event: InputEvent) -> void:
	if has_node("FirstReceipt"):
		return
	if not is_visible_in_tree() or retry_button == null:
		return
	var view := get_viewport()
	var pad := event as InputEventJoypadButton
	if event.is_action(&"ui_page_up") or event.is_action(&"ui_page_down"):
		view.set_input_as_handled()
		if event.is_pressed():
			var step := maxi(1, int(_scroll.size.y) - 9)
			_scroll.scroll_vertical += -step if event.is_action(&"ui_page_up") else step
		return
	var up := event.is_action(&"ui_up") or event.is_action(&"ui_focus_prev") or (pad != null and pad.button_index == JOY_BUTTON_DPAD_UP)
	var down := event.is_action(&"ui_down") or event.is_action(&"ui_focus_next") or (pad != null and pad.button_index == JOY_BUTTON_DPAD_DOWN)
	if up or down:
		view.set_input_as_handled()
		if event.is_pressed() and not event.is_echo():
			var order: Array[Button] = [retry_button, title_button]
			if revive_button.visible and not revive_button.disabled:
				order.push_front(revive_button)
			if free_revive_button.visible and not free_revive_button.disabled:
				order.push_front(free_revive_button)
			if _coach_button != null and _coach_button.is_visible_in_tree() and not _coach_button.disabled:
				order.push_front(_coach_button)
			var index := order.find(view.gui_get_focus_owner())
			order[posmod(index + (1 if down else -1), order.size())].grab_focus(true)
			_confirm = null
		return
	if not event.is_action(&"ui_accept") and not (pad != null and pad.button_index == JOY_BUTTON_A):
		return
	view.set_input_as_handled()
	var button := view.gui_get_focus_owner() as Button
	if event.is_pressed():
		if not event.is_echo() and _confirm == null and button != null and is_ancestor_of(button):
			_confirm = event
			_confirm_button = button
	elif _confirm != null and event.device == _confirm.device and event.is_match(_confirm):
		_confirm = null
		if button != null and button == _confirm_button and button.is_visible_in_tree() and not button.disabled:
			button.pressed.emit()


func _layout() -> void:
	if not is_inside_tree() or not is_instance_valid(_scroll):
		return
	var area := SafeArea.get_safe_rect()
	# 標題換成兩行時(例如英文),封面跟著長高,不裁掉第二行。
	if is_instance_valid(_cover_face) and is_instance_valid(_cover_lines):
		_cover_face.custom_minimum_size.y = maxf(COVER_MIN_HEIGHT, _cover_lines.get_combined_minimum_size().y + 2.0)
	var fixed := _panel.get_combined_minimum_size().y - _scroll.custom_minimum_size.y
	var available := maxf(1.0, area.size.y - 8.0 - fixed)
	_place_advisor(_notes.get_combined_minimum_size().y > available + 0.5)
	_scroll.custom_minimum_size.y = minf(_notes.get_combined_minimum_size().y, available)
	_panel.size = _panel.get_combined_minimum_size()
	_panel.position = UiKit.center_in(area, _panel.size)
	_stars.position = area.get_center()

## 矮螢幕(小手機、平板)放不下全部內容時,把「戰力評估 + 對策建議」移到最上面,
## 不必捲動就看得到;放得下時維持原本的順序(成績在上)。
func _place_advisor(first: bool) -> void:
	if _power_box == null or _coach_card == null or first == _advisor_first:
		return
	if not first and not is_instance_valid(_waves):
		return
	_advisor_first = first
	if first:
		_notes.move_child(_power_box, 0)
		_notes.move_child(_coach_card, 1)
	else:
		_notes.move_child(_power_box, _waves.get_index() + 1)
		_notes.move_child(_coach_card, _power_box.get_index() + 1)


## 這一章可以抽的提示編號。
static func tips_for_chapter(chapter: int) -> Array[int]:
	var out: Array[int] = []
	if TIPS_BY_CHAPTER.has(chapter):
		out.assign(TIPS_BY_CHAPTER[chapter])
	else:
		for i in range(1, TIP_COUNT + 1):
			out.append(i)
	return out


## 這次失敗可以抽的提示:故事模式看這一章;無盡試煉合併已開啟各章(1 至 已打完的章數)的提示。
static func tip_pool() -> Array[int]:
	if GameState.mode != &"endless":
		return tips_for_chapter(GameState.chapter)
	var out: Array[int] = []
	for n in range(1, clampi(GameState.chapters_cleared, 1, GameState.CHAPTER_COUNT) + 1):
		for k: int in tips_for_chapter(n):
			if not out.has(k):
				out.append(k)
	out.sort()
	return out


static func _pick_tip() -> int:
	var pool := tip_pool()
	var n := pool[randi_range(0, pool.size() - 1)]
	if n == _last_tip:
		n = pool[(pool.find(n) + 1) % pool.size()]
	_last_tip = n
	return n


## 顯示第 n 句提示(1 至 TIP_COUNT;測試也用這個)。
func set_tip(n: int) -> void:
	tip_index = clampi(n, 1, TIP_COUNT)
	if tip_label == null:
		return
	var role := HeroClasses.get_data(GameState.hero_class)
	if role.id != &"knight" and tip_index == 1:
		tip_label.text = tr(role.tactic)
	elif role.id != &"knight" and tip_index == 3:
		tip_label.text = tr("UI_RECOVERY_ULT_TIP") % tr(role.ultimate_name)
	else:
		tip_label.text = tr("STORY_TIP_%02d" % tip_index)


func _make_stars() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "NightStars"
	p.texture = load("res://assets/fx/particles/tex/plus.png")
	p.amount = 14
	p.lifetime = 2.4
	p.preprocess = 2.4
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(96, 160)
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 0.0
	p.initial_velocity_max = 2.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.3, 0.5, 0.7, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 0.8, 0), Color(1, 1, 0.8, 0.9), Color(1, 1, 0.8, 0.3),
			Color(1, 1, 0.8, 0.9), Color(1, 1, 0.8, 0)])
	p.color_ramp = g
	return p
