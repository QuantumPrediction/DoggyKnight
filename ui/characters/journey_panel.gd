class_name JourneyPanel
extends Control
signal closed()
signal character_requested(id: StringName)

var retention_action: Callable
var state_path: String = RetentionRewards.STATE_PATH
var day_override: String = ""
var now_unix_override: int = 0

var _panel: PanelContainer
var _scroll: ScrollContainer
var _notes: VBoxContainer
var _feedback: Label
var _back: Button
var _cards: Array[Button] = []

const GEMS_SHEET_PATH := "res://assets/illustrated/shop/gems_tiers_sheet.webp"
const BADGES_SHEET_PATH := "res://assets/illustrated/shop/commerce_badges_sheet.webp"


func _ready() -> void:
	UiKit.setup_root(self)
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	add_child(UiKit.dim(Color("102323ef")))
	_panel = PanelContainer.new()
	add_child(_panel)
	var page := VBoxContainer.new()
	page.add_theme_constant_override(&"separation", 4)
	_panel.add_child(page)
	page.add_child(UiKit.label(tr("UI_JOURNEY_TITLE"), &"LabelHeading"))
	_feedback = UiKit.wrapped_label("", 0, &"LabelSoft")
	_feedback.name = "RetentionFeedback"
	_feedback.add_theme_font_size_override(&"font_size", 8)
	_feedback.add_theme_color_override(&"font_color", Color("1f5d3e"))
	_feedback.visible = false
	page.add_child(_feedback)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(_scroll)
	_notes = VBoxContainer.new()
	_notes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notes.add_theme_constant_override(&"separation", 5)
	_scroll.add_child(_notes)
	_back = UiKit.button(tr("UI_BACK"), &"ButtonAlt", Vector2(0, 26))
	_back.pressed.connect(close)
	page.add_child(_back)
	_render_body()
	get_viewport().size_changed.connect(_layout)
	_layout()
	_layout.call_deferred()


func _render_body() -> void:
	for child in _notes.get_children():
		_notes.remove_child(child)
		child.queue_free()
	_cards.clear()

	_build_patrol_card()
	_build_carnival_card()

	_note(_notes, JourneyProgression.next_goal(GameState.profile), 10)
	_note(_notes, tr("UI_JOURNEY_TOTAL") % [GameState.profile.journey.seen_stages.size(), 36, int(GameState.profile.hero_shards)])
	_note(_notes, tr("UI_JOURNEY_REWARDS") % [JourneyProgression.RULES.first_clear_shards, JourneyProgression.RULES.repeat_clear_shards])
	_note(_notes, tr("UI_JOURNEY_NO_EXPIRY"))
	var completed: Array = GameState.profile.journey.seen_stages
	for chapter in range(1, 7):
		var count := 0
		for stage in range(1, 7):
			count += int(completed.has("%d-%d" % [chapter, stage]))
		_note(_notes, tr("UI_JOURNEY_CHAPTER_RECORD") % [chapter, count, 6])
	_note(_notes, tr("UI_JOURNEY_ROSTER"), 11)
	for id in Characters.IDS:
		var count := int(GameState.profile.journey.mastery.get(String(id), 0))
		var rank := JourneyProgression.rank_for(count)
		var name_text := Characters.display_name(id)
		var badge := tr("UI_CHAR_OWNED") if EntitlementResolver.owns(GameState.profile, id) else tr("UI_CHAR_LOCKED")
		var button := UiKit.button("%s · %s\n%s · %d" % [name_text, badge, tr(JourneyProgression.RULES.mastery_keys[rank]), count], &"ButtonAlt", Vector2(0, 32))
		button.add_theme_font_size_override(&"font_size", 9)
		button.pressed.connect(func() -> void: character_requested.emit(id))
		_notes.add_child(button)
		_cards.append(button)

	_cards.append(_back)
	for i in _cards.size():
		var button := _cards[i]
		button.focus_next = button.get_path_to(_cards[(i + 1) % _cards.size()])
		button.focus_previous = button.get_path_to(_cards[posmod(i - 1, _cards.size())])
		button.focus_neighbor_bottom = button.focus_next
		button.focus_neighbor_top = button.focus_previous
	_back.grab_focus()


func _card_style(bg: Color, border: Color, border_w: int = 1, pad: int = 4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(4)
	s.set_content_margin_all(pad)
	return s


func _build_patrol_card() -> void:
	var status := RetentionRewards.patrol_status(GameState.chapters_cleared, state_path, now_unix_override)
	var box := PanelContainer.new()
	box.name = "PatrolCard"
	box.add_theme_stylebox_override(&"panel", _card_style(Color("123134"), Color("d8ae62") if status.claimable else Color("6f8d84"), 1, 5))
	_notes.add_child(box)

	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 3)
	box.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override(&"separation", 4)
	col.add_child(header)

	var icon_tex := ShopPanel._sheet_cell(BADGES_SHEET_PATH, 3, 2, 2)
	if icon_tex != null:
		var icon := TextureRect.new()
		icon.texture = icon_tex
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		icon.custom_minimum_size = Vector2(20, 20)
		header.add_child(icon)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override(&"separation", 1)
	header.add_child(info)

	var title_lbl := UiKit.wrapped_label(tr("UI_RETENTION_PATROL_TITLE"), 0, &"LabelLight")
	title_lbl.add_theme_font_size_override(&"font_size", 9)
	title_lbl.add_theme_color_override(&"font_color", Color("ffe7ad"))
	info.add_child(title_lbl)

	var hours := int(status.elapsed_sec) / 3600
	var mins := (int(status.elapsed_sec) % 3600) / 60
	var time_lbl := UiKit.wrapped_label(tr("UI_RETENTION_PATROL_TIME") % [hours, mins], 0, &"LabelLight")
	time_lbl.add_theme_font_size_override(&"font_size", 7)
	time_lbl.add_theme_color_override(&"font_color", Color("bad4c8"))
	info.add_child(time_lbl)

	if status.claimable:
		var preview := RetentionRewards.reward_summary({"coins": status.coins, "shards": status.shards})
		var rew_lbl := UiKit.wrapped_label(preview, 0, &"LabelLight")
		rew_lbl.add_theme_font_size_override(&"font_size", 8)
		rew_lbl.add_theme_color_override(&"font_color", Color("9be4b7"))
		col.add_child(rew_lbl)

	var btn := UiKit.button(tr("UI_RETENTION_PATROL_CLAIM") if status.claimable else tr("UI_RETENTION_PATROL_WAIT"), &"" if status.claimable else &"ButtonAlt", Vector2(0, 24))
	btn.name = "ClaimPatrolButton"
	btn.add_theme_font_size_override(&"font_size", 8)
	btn.disabled = not status.claimable
	btn.pressed.connect(_claim_patrol)
	col.add_child(btn)
	if not btn.disabled:
		_cards.append(btn)


func _build_carnival_card() -> void:
	var status := RetentionRewards.checkin_status(state_path, day_override)
	var box := PanelContainer.new()
	box.name = "CarnivalCard"
	box.add_theme_stylebox_override(&"panel", _card_style(Color("162e34"), Color("e2b968") if status.can_claim else Color("6f8d84"), 1, 5))
	_notes.add_child(box)

	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 4)
	box.add_child(col)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override(&"separation", 4)
	col.add_child(title_row)

	var gem_icon := ShopPanel._sheet_cell(GEMS_SHEET_PATH, 2, 2, 2)
	if gem_icon != null:
		var icon := TextureRect.new()
		icon.texture = gem_icon
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		icon.custom_minimum_size = Vector2(18, 18)
		title_row.add_child(icon)

	var title_lbl := UiKit.wrapped_label(tr("UI_RETENTION_CARNIVAL_TITLE"), 0, &"LabelLight")
	title_lbl.add_theme_font_size_override(&"font_size", 9)
	title_lbl.add_theme_color_override(&"font_color", Color("ffe7ad"))
	title_row.add_child(title_lbl)

	# Row 1: Days 1-4; Row 2: Days 5-7 (Day 7 slightly wider highlight)
	for slice: Array in [[0, 4], [4, 7]]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 3)
		col.add_child(row)
		for idx in range(int(slice[0]), int(slice[1])):
			var entry: Dictionary = RetentionRewards.SEVEN_DAY_REWARDS[idx]
			var day_num := int(entry.day)
			var is_claimed := day_num <= int(status.claimed_days)
			var is_today := bool(status.can_claim) and day_num == int(status.next_day)
			var is_grand := day_num == 7
			var bg := Color("1d473a") if is_claimed else (Color("3a351c") if is_today else (Color("242b3c") if is_grand else Color("0f2226")))
			var border := Color("62b68b") if is_claimed else (Color("f3ca70") if is_today else (Color("cfa664") if is_grand else Color("4a6964")))
			var tile := PanelContainer.new()
			tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if is_grand:
				tile.size_flags_stretch_ratio = 1.45
			tile.add_theme_stylebox_override(&"panel", _card_style(bg, border, 1, 2))
			row.add_child(tile)

			var t_col := VBoxContainer.new()
			t_col.add_theme_constant_override(&"separation", 1)
			tile.add_child(t_col)

			var d_lbl := UiKit.label(tr("UI_RETENTION_DAY_LABEL") % day_num, &"LabelLight")
			d_lbl.add_theme_font_size_override(&"font_size", 6)
			d_lbl.add_theme_color_override(&"font_color", Color("9be4b7") if is_claimed else (Color("ffe7a0") if is_today or is_grand else Color("9db7ae")))
			t_col.add_child(d_lbl)

			var body_txt := "✓" if is_claimed else RetentionRewards.short_reward_label(entry)
			var r_lbl := UiKit.label(body_txt, &"LabelLight")
			r_lbl.add_theme_font_size_override(&"font_size", 6)
			r_lbl.add_theme_color_override(&"font_color", Color("9be4b7") if is_claimed else Color("fff2d4"))
			t_col.add_child(r_lbl)

	var cta_text := tr("UI_RETENTION_ALL_DONE") if status.completed else (
		tr("UI_RETENTION_CLAIM_DAY") % int(status.next_day) if status.can_claim else tr("UI_RETENTION_CLAIMED_TODAY"))
	var claim_btn := UiKit.button(cta_text, &"" if status.can_claim else &"ButtonAlt", Vector2(0, 24))
	claim_btn.name = "ClaimCheckinButton"
	claim_btn.add_theme_font_size_override(&"font_size", 8)
	claim_btn.disabled = not status.can_claim
	claim_btn.pressed.connect(_claim_checkin)
	col.add_child(claim_btn)
	if not claim_btn.disabled:
		_cards.append(claim_btn)


func _execute_retention(action: String) -> Dictionary:
	if retention_action.is_valid():
		return retention_action.call(action, state_path, day_override, now_unix_override)
	var snap := {"profile": GameState.profile, "equipment": GameState.equipment}
	if action == "checkin":
		return RetentionRewards.claim_checkin(snap, state_path, day_override)
	if action == "patrol":
		return RetentionRewards.claim_patrol(snap, GameState.chapters_cleared, state_path, now_unix_override)
	return {"ok": false, "reason": "invalid"}


func _claim_checkin() -> void:
	var result := _execute_retention("checkin")
	if result.get("ok", false):
		UiKit.play_sfx(&"evolve")
		_feedback.text = tr("UI_RETENTION_CARNIVAL_CLAIMED") % [int(result.day), RetentionRewards.reward_summary(result.reward)]
		_feedback.visible = true
		_render_body()
	else:
		_feedback.text = ShopPanel.message(result)
		_feedback.visible = true


func _claim_patrol() -> void:
	var result := _execute_retention("patrol")
	if result.get("ok", false):
		UiKit.play_sfx(&"evolve")
		_feedback.text = tr("UI_RETENTION_PATROL_CLAIMED") % RetentionRewards.reward_summary(result.reward)
		_feedback.visible = true
		_render_body()
	else:
		_feedback.text = ShopPanel.message(result)
		_feedback.visible = true


func _note(parent: Node, copy: String, font: int = 9) -> void:
	var label := UiKit.wrapped_label(copy, 0, &"LabelSoft")
	label.add_theme_font_size_override(&"font_size", font)
	parent.add_child(label)


func _layout() -> void:
	size = SafeArea.get_screen_size()
	var safe := UiKit.safe_rect().grow(-5)
	_panel.position = safe.position
	_panel.size = safe.size


func _input(event: InputEvent) -> void:
	if event.is_action_released(&"back") or event.is_action_released(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
	elif event is InputEventJoypadButton:
		UiKit.forward_menu_pad(event, get_viewport())


func close() -> void:
	if is_queued_for_deletion():
		return
	closed.emit()
	queue_free()
