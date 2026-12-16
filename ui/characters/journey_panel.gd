class_name JourneyPanel
extends Control
signal closed()
signal character_requested(id: StringName)
signal trial_requested(mode: StringName)

var retention_action: Callable
var state_path: String = RetentionRewards.STATE_PATH
var pass_state_path: String = KnightPass.STATE_PATH
var wardrobe_state_path: String = WardrobeService.STATE_PATH
var endless_state_path: String = EndlessSeason.STATE_PATH
var rt_state_path: String = RoundTableHeroes.STATE_PATH
var gc_state_path: String = GameCenterService.STATE_PATH
var trials_state_path: String = KingdomTrials.STATE_PATH
var day_override: String = ""
var week_override: String = ""
var now_unix_override: int = 0
var active_tab: String = "rewards"
var _review_gold := false
var _gold_confirm: Button

var _panel: PanelContainer
var _tabs_row: HBoxContainer
var _tab_buttons: Dictionary = {}
var _scroll: ScrollContainer
var _notes: VBoxContainer
var _feedback: Label
var _back: Button
var _cards: Array[Button] = []

const GEMS_SHEET_PATH := "res://assets/illustrated/shop/gems_tiers_sheet.webp"
const BADGES_SHEET_PATH := "res://assets/illustrated/shop/commerce_badges_sheet.webp"
const PASS_BANNER_PATH := "res://assets/illustrated/shop/knights_pass_banner.webp"
const TAB_IDS: Array[String] = ["rewards", "quests", "pass", "trophies", "trials"]


static func pass_banner_texture() -> Texture2D:
	if ResourceLoader.exists(PASS_BANNER_PATH):
		return load(PASS_BANNER_PATH) as Texture2D
	return null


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

	_tabs_row = HBoxContainer.new()
	_tabs_row.name = "JourneyTabs"
	_tabs_row.add_theme_constant_override(&"separation", 2)
	page.add_child(_tabs_row)
	var max_len := 0
	for tid in TAB_IDS:
		max_len = maxi(max_len, tr("UI_JOURNEY_TAB_" + tid.to_upper()).length())
	var tab_font := 5 if max_len >= 7 else (6 if max_len >= 5 else 7)
	for tid in TAB_IDS:
		var tb := UiKit.button(tr("UI_JOURNEY_TAB_" + tid.to_upper()), &"ButtonAlt", Vector2(0, 22))
		tb.name = "Tab_" + tid
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.clip_text = true
		tb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		tb.add_theme_font_size_override(&"font_size", tab_font)
		tb.pressed.connect(select_tab.bind(tid))
		_tabs_row.add_child(tb)
		_tab_buttons[tid] = tb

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


func select_tab(tab_id: String) -> void:
	if not TAB_IDS.has(tab_id):
		return
	_review_gold = false
	active_tab = tab_id
	_scroll.scroll_vertical = 0
	_render_body()


func _tab_style(active: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color("d8a956") if active else Color("19393c")
	s.border_color = Color("6b491c") if active else Color("8b754c")
	s.set_border_width_all(1)
	s.set_corner_radius_all(3)
	s.content_margin_left = 1.0
	s.content_margin_right = 1.0
	s.content_margin_top = 2.0
	s.content_margin_bottom = 2.0
	return s


func _refresh_tab_styles() -> void:
	for tid in TAB_IDS:
		var tb := _tab_buttons.get(tid) as Button
		if tb == null:
			continue
		var active := tid == active_tab
		tb.theme_type_variation = &"" if active else &"ButtonAlt"
		var box := _tab_style(active)
		tb.add_theme_stylebox_override(&"normal", box)
		tb.add_theme_stylebox_override(&"hover", box)
		tb.add_theme_stylebox_override(&"pressed", box)
		tb.add_theme_color_override(&"font_color", Color("1c160c") if active else Color("f3ead4"))


func _render_body() -> void:
	_refresh_tab_styles()
	_gold_confirm = null
	for child in _notes.get_children():
		_notes.remove_child(child)
		child.queue_free()
	_cards.clear()
	for tid in TAB_IDS:
		var tb := _tab_buttons.get(tid) as Button
		if tb != null:
			_cards.append(tb)

	match active_tab:
		"trials":
			_render_trials_tab()
		"quests":
			_render_quests_tab()
		"pass":
			_render_pass_tab()
		"trophies":
			_render_trophies_tab()
		_:
			_render_rewards_tab()

	_cards.append(_back)
	for i in _cards.size():
		var button := _cards[i]
		button.focus_next = button.get_path_to(_cards[(i + 1) % _cards.size()])
		button.focus_previous = button.get_path_to(_cards[posmod(i - 1, _cards.size())])
		button.focus_neighbor_bottom = button.focus_next
		button.focus_neighbor_top = button.focus_previous
	if _review_gold and is_instance_valid(_gold_confirm):
		_gold_confirm.get_parent().get_child(0).grab_focus()
	else:
		_back.grab_focus()


func _render_rewards_tab() -> void:
	_build_patrol_card()
	_build_carnival_card()
	_build_endless_season_card()

	_note(_notes, JourneyProgression.next_goal(GameState.profile), 10)
	_note(_notes, tr("UI_JOURNEY_TOTAL") % [GameState.profile.journey.seen_stages.size(), ChapterLooks.total_rooms(GameState.CHAPTER_COUNT), int(GameState.profile.hero_shards)])
	_note(_notes, tr("UI_JOURNEY_REWARDS") % [JourneyProgression.RULES.first_clear_shards, JourneyProgression.RULES.repeat_clear_shards])
	_note(_notes, tr("UI_JOURNEY_NO_EXPIRY"))
	var completed: Array = GameState.profile.journey.seen_stages
	for chapter in range(1, GameState.CHAPTER_COUNT + 1):
		var count := 0
		var rooms := ChapterLooks.rooms(chapter)
		for stage in range(1, rooms + 1):
			count += int(completed.has("%d-%d" % [chapter, stage]))
		_note(_notes, tr("UI_JOURNEY_CHAPTER_RECORD") % [chapter, count, rooms])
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
	_build_round_table_showcase_card()


func _build_round_table_showcase_card() -> void:
	var heroes := RoundTableHeroes.available_heroes()
	if heroes.is_empty():
		return
	var active_rt := RoundTableHeroes.active_hero(rt_state_path)
	var box := PanelContainer.new()
	box.name = "RoundTableShowcaseCard"
	box.add_theme_stylebox_override(&"panel", _card_style(Color("142b33"), Color("e8bd55"), 1, 6))
	_notes.add_child(box)

	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 4)
	box.add_child(col)

	var heading := UiKit.wrapped_label(tr("UI_RT_SHOWCASE_TITLE"), 0, &"LabelLight")
	heading.add_theme_font_size_override(&"font_size", 10)
	heading.add_theme_color_override(&"font_color", Color("ffe7ad"))
	col.add_child(heading)

	var sub := UiKit.wrapped_label(tr("UI_RT_SHOWCASE_SUB"), 0, &"LabelLight")
	sub.add_theme_font_size_override(&"font_size", 7)
	sub.add_theme_color_override(&"font_color", Color("bad4c8"))
	col.add_child(sub)

	for hid in heroes:
		var sp := RoundTableHeroes.spec(hid)
		var unlocked := RoundTableHeroes.is_unlocked(hid, GameState.chapters_cleared, rt_state_path)
		var is_active := active_rt == hid
		var item := PanelContainer.new()
		item.name = "RoundTableHero_" + String(hid)
		item.add_theme_stylebox_override(&"panel", _card_style(
			Color("22464b") if is_active else Color("1c3a40"),
			Color("ffdf85") if is_active else Color("9d7e46"), 1, 4))
		col.add_child(item)

		var icol := VBoxContainer.new()
		icol.add_theme_constant_override(&"separation", 3)
		item.add_child(icol)

		var tex := RoundTableHeroes.banner_texture(hid)
		if tex != null:
			var pic := TextureRect.new()
			pic.name = "RtBanner_" + String(hid)
			pic.texture = tex
			pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			pic.custom_minimum_size = Vector2(0, 62)
			pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icol.add_child(pic)

		var title_lbl := UiKit.wrapped_label(tr(str(sp.get("name_key", ""))), 0, &"LabelLight")
		title_lbl.add_theme_font_size_override(&"font_size", 9)
		title_lbl.add_theme_color_override(&"font_color", Color("ffeaad"))
		icol.add_child(title_lbl)

		var desc_lbl := UiKit.wrapped_label(tr(str(sp.get("desc_key", ""))), 0, &"LabelLight")
		desc_lbl.add_theme_font_size_override(&"font_size", 7)
		desc_lbl.add_theme_color_override(&"font_color", Color("cde3d7"))
		icol.add_child(desc_lbl)

		var cta := tr("UI_RT_ACTIVE_BTN") if is_active else (
			tr("UI_RT_EQUIP_BTN") if unlocked else tr("UI_RT_UNLOCK_BTN") % [int(sp.get("unlock_chapter", 2)), int(sp.get("early_gems", 180))])
		var btn := UiKit.button(cta, &"" if (is_active or unlocked) else &"ButtonAlt", Vector2(0, 22))
		btn.name = "RtAction_" + String(hid)
		btn.add_theme_font_size_override(&"font_size", 8)
		btn.clip_text = true
		btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		btn.pressed.connect(_on_rt_hero_action.bind(hid))
		icol.add_child(btn)
		_cards.append(btn)


func _render_quests_tab() -> void:
	var qs := KnightPass.quest_statuses(pass_state_path, day_override, week_override, now_unix_override)
	_build_quest_section(tr("UI_QUEST_DAILY_TITLE"), qs.daily, Color("133036"))
	_build_quest_section(tr("UI_QUEST_WEEKLY_TITLE"), qs.weekly, Color("1a2a3a"))


func _build_quest_section(heading: String, entries: Array, bg: Color) -> void:
	var title_lbl := UiKit.wrapped_label(heading, 0, &"LabelSoft")
	title_lbl.add_theme_font_size_override(&"font_size", 9)
	_notes.add_child(title_lbl)
	for entry: Dictionary in entries:
		var qid := str(entry.id)
		var claimable := bool(entry.claimable)
		var claimed := bool(entry.claimed)
		var box := PanelContainer.new()
		box.name = "Quest_" + qid
		var border := Color("f3ca70") if claimable else (Color("62b68b") if claimed else Color("4a6964"))
		box.add_theme_stylebox_override(&"panel", _card_style(bg, border, 1, 5))
		_notes.add_child(box)

		var col := VBoxContainer.new()
		col.add_theme_constant_override(&"separation", 3)
		box.add_child(col)

		var q_title := UiKit.wrapped_label(tr("UI_QUEST_" + qid.to_upper()), 0, &"LabelLight")
		q_title.add_theme_font_size_override(&"font_size", 9)
		q_title.add_theme_color_override(&"font_color", Color("ffe7ad"))
		col.add_child(q_title)

		var bar := ProgressBar.new()
		bar.max_value = float(maxi(1, int(entry.target)))
		bar.value = float(int(entry.current))
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 6)
		_style_progress_bar(bar, Color("62c88e") if claimable or claimed else Color("e8bd55"))
		col.add_child(bar)

		var meta := UiKit.wrapped_label("%s · %s" % [
			tr("UI_QUEST_PROGRESS") % [int(entry.current), int(entry.target)],
			RetentionRewards.reward_summary(entry.reward),
		], 0, &"LabelLight")
		meta.add_theme_font_size_override(&"font_size", 7)
		meta.add_theme_color_override(&"font_color", Color("9be4b7") if claimable or claimed else Color("bad4c8"))
		col.add_child(meta)

		var cta := tr("UI_QUEST_CLAIMED") if claimed else (
			tr("UI_QUEST_CLAIM") % int(entry.xp) if claimable else tr("UI_QUEST_PROGRESS") % [int(entry.current), int(entry.target)])
		var btn := UiKit.button(cta, &"" if claimable else &"ButtonAlt", Vector2(0, 22))
		btn.name = "ClaimQuest_" + qid
		btn.add_theme_font_size_override(&"font_size", 8)
		btn.disabled = not claimable
		btn.pressed.connect(_claim_quest.bind(qid))
		col.add_child(btn)
		if not btn.disabled:
			_cards.append(btn)


func _render_pass_tab() -> void:
	var st := KnightPass.pass_status(pass_state_path, day_override, week_override, now_unix_override)
	var header_box := PanelContainer.new()
	header_box.name = "PassHeaderCard"
	header_box.add_theme_stylebox_override(&"panel", _card_style(Color("1c2e38"), Color("e8bd55"), 1, 5))
	_notes.add_child(header_box)

	var hcol := VBoxContainer.new()
	hcol.add_theme_constant_override(&"separation", 3)
	header_box.add_child(hcol)

	var pass_banner := pass_banner_texture()
	if pass_banner != null and not _review_gold:
		var banner_rect := TextureRect.new()
		banner_rect.name = "PassSeasonBanner"
		banner_rect.texture = pass_banner
		banner_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		banner_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		banner_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		banner_rect.custom_minimum_size = Vector2(0, 32 if UiKit.safe_rect().size.y < 350 else 44)
		banner_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hcol.add_child(banner_rect)

	var title_lbl := UiKit.wrapped_label(tr("UI_PASS_TITLE"), 0, &"LabelLight")
	title_lbl.add_theme_font_size_override(&"font_size", 10)
	title_lbl.add_theme_color_override(&"font_color", Color("ffe7ad"))
	hcol.add_child(title_lbl)

	var lvl_lbl := UiKit.wrapped_label(tr("UI_PASS_LEVEL") % [int(st.tier), int(st.max_tier), int(st.xp_in_tier), int(st.xp_per_tier)], 0, &"LabelLight")
	lvl_lbl.add_theme_font_size_override(&"font_size", 8)
	lvl_lbl.add_theme_color_override(&"font_color", Color("cde3d7"))
	hcol.add_child(lvl_lbl)

	var xp_bar := ProgressBar.new()
	xp_bar.max_value = float(int(st.xp_per_tier))
	xp_bar.value = float(int(st.xp_in_tier))
	xp_bar.show_percentage = false
	xp_bar.custom_minimum_size = Vector2(0, 7)
	_style_progress_bar(xp_bar, Color("f3ca70"))
	hcol.add_child(xp_bar)

	var free := OfferValue.pass_track(st, false)
	var gold := OfferValue.pass_track(st, true)
	var info: ValuePanel
	if bool(st.golden):
		_review_gold = false
		info = ValuePanel.new(hcol, "PassValue", tr("UI_PASS_GOLDEN_ACTIVE"))
	else:
		info = ValuePanel.balance(hcol, "PassValue", tr("UI_VALUE_GOLD"), int(st.golden_cost_gems), int(GameState.equipment.gems))
	info.line(tr("UI_VALUE_GOLD_ACTIVE" if st.golden else "UI_VALUE_GOLD_READY") % [gold.ready_count, gold.ready])
	info.line(tr("UI_VALUE_GOLD_FUTURE") % gold.later)
	info.line(tr("UI_VALUE_FREE") % [free.ready_count, free.ready], Color("b0e6d8"))
	if _review_gold and WardrobeLedger.owns("starlight_astral", wardrobe_state_path):
		info.line(tr("UI_SKIN_ASTRAL") + " · " + tr("UI_FIT_DUPLICATE"))
	if not bool(st.golden):
		if _review_gold:
			var confirmation := HBoxContainer.new()
			hcol.add_child(confirmation)
			var cancel := UiKit.button(tr("UI_SHOP_CANCEL"), &"ButtonAlt", Vector2(0, 24))
			cancel.name = "CancelGold"
			cancel.pressed.connect(_toggle_gold.bind(false))
			_gold_confirm = UiKit.button(tr("UI_VALUE_GOLD_OK"), &"", Vector2(0, 24))
			_gold_confirm.name = "ConfirmGold"
			var source := _gold_confirm
			source.pressed.connect(func() -> void:
				if source == _gold_confirm and source.is_inside_tree():
					_unlock_golden_pass())
			for button: Button in [cancel, _gold_confirm]:
				button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				button.add_theme_font_size_override("font_size", 8)
				confirmation.add_child(button)
				_cards.append(button)
		else:
			var unlock_btn := UiKit.button(tr("UI_PASS_UNLOCK_GOLDEN") % int(st.golden_cost_gems), &"", Vector2(0, 24))
			unlock_btn.name = "UnlockGoldenPassButton"
			unlock_btn.add_theme_font_size_override(&"font_size", 8)
			unlock_btn.disabled = int(GameState.equipment.gems) < int(st.golden_cost_gems)
			unlock_btn.pressed.connect(_toggle_gold.bind(true))
			hcol.add_child(unlock_btn)
			if not unlock_btn.disabled:
				_cards.append(unlock_btn)

	# Show unlocked + upcoming tiers (compact overview highlighting key milestones up to tier 30).
	var show_tiers: Array[int] = [1, 2, 3, 5, 10, 15, 20, 25, 30]
	for t in range(1, mini(int(st.tier) + 3, KnightPass.MAX_TIER) + 1):
		if not show_tiers.has(t):
			show_tiers.append(t)
	show_tiers.sort()

	for tier in show_tiers:
		var reached := tier <= int(st.tier)
		var row_box := PanelContainer.new()
		row_box.name = "PassTier_%d" % tier
		row_box.add_theme_stylebox_override(&"panel", _card_style(
			Color("153234") if reached else Color("102226"),
			Color("e2b968") if tier in [15, 30] else (Color("62b68b") if reached else Color("435f5c")), 1, 4))
		_notes.add_child(row_box)

		var rcol := VBoxContainer.new()
		rcol.add_theme_constant_override(&"separation", 2)
		row_box.add_child(rcol)

		var t_head := UiKit.label(tr("UI_PASS_TIER_LABEL") % tier, &"LabelLight")
		t_head.add_theme_font_size_override(&"font_size", 8)
		t_head.add_theme_color_override(&"font_color", Color("ffe7ad") if reached or tier in [15, 30] else Color("9db7ae"))
		rcol.add_child(t_head)

		var tracks := HBoxContainer.new()
		tracks.add_theme_constant_override(&"separation", 4)
		rcol.add_child(tracks)
		_add_pass_track_cell(tracks, tier, "free", reached, st)
		_add_pass_track_cell(tracks, tier, "golden", reached and bool(st.golden), st)


func _style_progress_bar(bar: ProgressBar, fill_color: Color) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("0c1f22")
	bg.border_color = Color("466862")
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override(&"background", bg)
	bar.add_theme_stylebox_override(&"fill", fill)


func _add_pass_track_cell(parent: Container, tier: int, track: String, unlocked: bool, st: Dictionary) -> void:
	var reward := KnightPass.free_reward_for_tier(tier) if track == "free" else KnightPass.golden_reward_for_tier(tier)
	var claimed_list: Array = st.free_claimed if track == "free" else st.golden_claimed
	var claimed := claimed_list.has(tier)
	var claimable := unlocked and not claimed
	var cell := VBoxContainer.new()
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.add_theme_constant_override(&"separation", 2)
	parent.add_child(cell)

	var label_txt := _pass_reward_text(reward)
	if not claimed and not reward.skin.is_empty() and WardrobeLedger.owns(reward.skin, wardrobe_state_path):
		label_txt += "\n" + tr("UI_FIT_DUPLICATE")
	var track_name := tr("UI_PASS_TRACK_FREE") if track == "free" else tr("UI_PASS_TRACK_GOLDEN")
	var desc := UiKit.wrapped_label("%s: %s" % [track_name, label_txt], 0, &"LabelLight")
	desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc.add_theme_font_size_override(&"font_size", 7)
	desc.add_theme_color_override(&"font_color", Color("f7d478") if track == "golden" else Color("d6ebe0"))
	cell.add_child(desc)

	var btn_text := "✓ " + tr("UI_QUEST_CLAIMED") if claimed else (tr("UI_PASS_CLAIM") if claimable else tr("UI_PASS_LOCKED"))
	var btn := UiKit.button(btn_text, &"" if claimable else &"ButtonAlt", Vector2(0, 20))
	btn.name = "ClaimPass_%s_%d" % [track, tier]
	btn.add_theme_font_size_override(&"font_size", 7)
	btn.disabled = not claimable
	btn.pressed.connect(_claim_pass_tier.bind(tier, track))
	cell.add_child(btn)
	if not btn.disabled:
		_cards.append(btn)


static func _pass_reward_text(reward: Dictionary) -> String:
	var parts: Array[String] = []
	var summary := RetentionRewards.reward_summary(reward)
	if not summary.is_empty():
		parts.append(summary)
	var skin := str(reward.get("skin", ""))
	if not skin.is_empty():
		var sdata := WardrobeService.skin_data(skin)
		parts.append(String(TranslationServer.translate("UI_PASS_REWARD_SKIN")) % String(TranslationServer.translate(str(sdata.name_key))))
	return " · ".join(parts)


func _card_style(bg: Color, border: Color, border_w: int = 1, pad: int = 4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(4)
	s.set_content_margin_all(pad)
	return s


func _build_patrol_card() -> void:
	var status := RetentionRewards.patrol_status(GameState.chapters_cleared, state_path, now_unix_override, CommerceMockSaveStore.MONTHLY_PATH if pass_state_path == CommerceMockSaveStore.PASS_PATH else MonthlyBlessing.STATE_PATH)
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


func _build_endless_season_card() -> void:
	var st := EndlessSeason.status(endless_state_path, week_override, now_unix_override)
	var mut: Dictionary = st.mutator
	var claimables: Array = st.claimable_waves
	var has_ready := not claimables.is_empty()
	var box := PanelContainer.new()
	box.name = "EndlessSeasonCard"
	box.add_theme_stylebox_override(&"panel", _card_style(Color("162636"), Color("f3ca70") if has_ready else Color("5e7d8a"), 1, 5))
	_notes.add_child(box)

	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 3)
	box.add_child(col)

	var head := UiKit.wrapped_label("%s · %s" % [tr("UI_ENDLESS_SEASON_TITLE"), tr(str(mut.name_key))], 0, &"LabelLight")
	head.add_theme_font_size_override(&"font_size", 9)
	head.add_theme_color_override(&"font_color", Color("ffe7ad"))
	col.add_child(head)

	var desc := UiKit.wrapped_label("%s · %s" % [tr(str(mut.desc_key)), tr("UI_ENDLESS_WEEK_BEST") % int(st.best_wave)], 0, &"LabelLight")
	desc.add_theme_font_size_override(&"font_size", 7)
	desc.add_theme_color_override(&"font_color", Color("bdd8df"))
	col.add_child(desc)

	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 2)
	col.add_child(row)
	for entry: Dictionary in st.milestones:
		var w := int(entry.wave)
		var is_claimed := bool(entry.claimed)
		var is_ready := bool(entry.claimable)
		var bg := Color("1d473a") if is_claimed else (Color("3a351c") if is_ready else Color("101e2a"))
		var border := Color("62b68b") if is_claimed else (Color("f3ca70") if is_ready else Color("455f6e"))
		var tile := PanelContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.add_theme_stylebox_override(&"panel", _card_style(bg, border, 1, 2))
		row.add_child(tile)
		var t_col := VBoxContainer.new()
		t_col.add_theme_constant_override(&"separation", 1)
		tile.add_child(t_col)
		var w_lbl := UiKit.label("W%d" % w, &"LabelLight")
		w_lbl.add_theme_font_size_override(&"font_size", 6)
		w_lbl.add_theme_color_override(&"font_color", Color("9be4b7") if is_claimed else (Color("ffe7a0") if is_ready else Color("9db7ae")))
		t_col.add_child(w_lbl)
		var r_lbl := UiKit.label("✓" if is_claimed else RetentionRewards.short_reward_label(entry.reward), &"LabelLight")
		r_lbl.add_theme_font_size_override(&"font_size", 6)
		r_lbl.add_theme_color_override(&"font_color", Color("9be4b7") if is_claimed else Color("fff2d4"))
		t_col.add_child(r_lbl)

	var target_wave := int(claimables[0]) if has_ready else int(st.next_wave)
	var cta := tr("UI_ENDLESS_MILESTONE_CLAIM") % target_wave if has_ready else (
		tr("UI_ENDLESS_MILESTONE_NEXT") % target_wave if target_wave > 0 else tr("UI_ENDLESS_MILESTONE_ALL_DONE"))
	var btn := UiKit.button(cta, &"" if has_ready else &"ButtonAlt", Vector2(0, 22))
	btn.name = "ClaimEndlessMilestoneButton"
	btn.add_theme_font_size_override(&"font_size", 8)
	btn.disabled = not has_ready
	if has_ready:
		btn.pressed.connect(_claim_endless_milestone.bind(target_wave))
	col.add_child(btn)
	if not btn.disabled:
		_cards.append(btn)


func _execute_retention(action: String) -> Dictionary:
	var target_path := rt_state_path if action.begins_with("rt_unlock:") else (
		endless_state_path if action.begins_with("endless_milestone:") else (
		pass_state_path if (action.begins_with("quest:") or action.begins_with("pass_")) else state_path))
	if retention_action.is_valid():
		return retention_action.call(action, target_path, day_override, now_unix_override)
	var snap := {"profile": GameState.profile, "equipment": GameState.equipment}
	if action == "checkin":
		return RetentionRewards.claim_checkin(snap, state_path, day_override)
	if action == "patrol":
		return RetentionRewards.claim_patrol(snap, GameState.chapters_cleared, state_path, now_unix_override)
	if action.begins_with("quest:"):
		return KnightPass.claim_quest(snap, action.substr(6), pass_state_path, day_override, week_override, now_unix_override)
	if action == "pass_golden":
		return KnightPass.unlock_golden(snap, pass_state_path, day_override, week_override, now_unix_override)
	if action.begins_with("pass_tier:"):
		var parts := action.split(":")
		if parts.size() == 3:
			return KnightPass.claim_tier(snap, int(parts[2]), parts[1], pass_state_path, wardrobe_state_path, day_override, week_override, now_unix_override)
	if action.begins_with("endless_milestone:"):
		var wave := int(action.substr(18))
		return EndlessSeason.claim_milestone(snap, wave, endless_state_path, week_override, now_unix_override)
	if action.begins_with("rt_unlock:"):
		return RoundTableHeroes.unlock_early(snap, StringName(action.substr(10)), GameState.chapters_cleared, rt_state_path)
	return {"ok": false, "reason": "invalid"}


func _on_rt_hero_action(hid: StringName) -> void:
	if RoundTableHeroes.active_hero(rt_state_path) == hid:
		RoundTableHeroes.clear_active(rt_state_path)
		UiKit.play_sfx(&"ui_tap")
		_feedback.text = tr("UI_RT_RESTORED_GOLDIE")
		_feedback.visible = true
		_render_body()
		return
	if RoundTableHeroes.is_unlocked(hid, GameState.chapters_cleared, rt_state_path):
		RoundTableHeroes.set_active_hero(hid, GameState.chapters_cleared, rt_state_path)
		UiKit.play_sfx(&"clear")
		_feedback.text = tr("UI_RT_EQUIPPED_MSG") % RoundTableHeroes.display_name(hid)
		_feedback.visible = true
		_render_body()
		return
	var result := _execute_retention("rt_unlock:" + String(hid))
	if result.get("ok", false):
		RoundTableHeroes.set_active_hero(hid, GameState.chapters_cleared, rt_state_path)
		UiKit.play_fanfare(&"epic")
		_feedback.text = tr("UI_RT_UNLOCKED_MSG") % RoundTableHeroes.display_name(hid)
		_feedback.visible = true
		_render_body()
	else:
		_feedback.text = ShopPanel.message(result)
		_feedback.visible = true


func _claim_endless_milestone(wave: int) -> void:
	var result := _execute_retention("endless_milestone:%d" % wave)
	if result.get("ok", false):
		UiKit.play_sfx(&"evolve")
		_feedback.text = tr("UI_ENDLESS_MILESTONE_CLAIMED") % [int(result.wave), RetentionRewards.reward_summary(result.reward)]
		_feedback.visible = true
		_render_body()
	else:
		_feedback.text = ShopPanel.message(result)
		_feedback.visible = true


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


func _claim_quest(quest_id: String) -> void:
	var result := _execute_retention("quest:" + quest_id)
	if result.get("ok", false):
		UiKit.play_sfx(&"evolve")
		_feedback.text = tr("UI_QUEST_CLAIMED_MSG") % [int(result.xp), RetentionRewards.reward_summary(result.reward)]
		_feedback.visible = true
		_render_body()
	else:
		_feedback.text = ShopPanel.message(result)
		_feedback.visible = true


func _toggle_gold(review: bool) -> void:
	if active_tab != "pass":
		return
	_review_gold = review
	_render_body()


func _unlock_golden_pass() -> void:
	if not _review_gold or not is_instance_valid(_gold_confirm) or _gold_confirm.disabled or active_tab != "pass":
		return
	_gold_confirm.disabled = true
	_review_gold = false
	var result := _execute_retention("pass_golden")
	if result.get("ok", false):
		UiKit.play_fanfare(&"epic")
		_feedback.text = tr("UI_PASS_GOLDEN_UNLOCKED_MSG")
	else:
		_feedback.text = ShopPanel.message(result)
	_feedback.visible = true
	_render_body()


func _claim_pass_tier(tier: int, track: String) -> void:
	var result := _execute_retention("pass_tier:%s:%d" % [track, tier])
	if result.get("ok", false):
		var has_skin := not bool(result.get("duplicate_skin", false)) and not str(result.get("reward", {}).get("skin", "")).is_empty()
		if has_skin:
			UiKit.play_fanfare(&"epic")
		else:
			UiKit.play_sfx(&"evolve")
		var receipt: Dictionary = result.reward.duplicate()
		if result.get("duplicate_skin", false):
			receipt.skin = ""
		_feedback.text = tr("UI_PASS_CLAIMED_MSG") % [int(result.tier), _pass_reward_text(receipt)]
		_feedback.visible = true
		_render_body()
	else:
		_feedback.text = ShopPanel.message(result)
		_feedback.visible = true


func _render_trophies_tab() -> void:
	GameCenterService.sync_from_state(GameState.chapters_cleared, GameState.endless_best, gc_state_path)
	var sum := GameCenterService.summary(gc_state_path)
	var state := GameCenterService.load_state(gc_state_path)
	var unlocked: Dictionary = state.unlocked

	var header := PanelContainer.new()
	header.name = "TrophiesHeaderCard"
	var hstyle := StyleBoxFlat.new()
	hstyle.bg_color = Color("163632")
	hstyle.border_color = Color("e2b968")
	hstyle.set_border_width_all(1)
	hstyle.set_corner_radius_all(4)
	hstyle.set_content_margin_all(5)
	header.add_theme_stylebox_override(&"panel", hstyle)
	var hcol := VBoxContainer.new()
	hcol.add_theme_constant_override(&"separation", 2)
	header.add_child(hcol)
	var title := UiKit.wrapped_label(tr("UI_GC_HEADER") % [int(sum.unlocked_count), int(sum.total_count), int(sum.earned_points), int(sum.total_points)], 0, &"LabelLight")
	title.add_theme_font_size_override(&"font_size", 8)
	title.add_theme_color_override(&"font_color", Color("ffe7a0"))
	hcol.add_child(title)
	var sync_key := "UI_GC_STATUS_LIVE" if GameCenterService.LIVE_GAME_CENTER_ENABLED else "UI_GC_STATUS_OFFLINE"
	var status := UiKit.wrapped_label(tr(sync_key), 0, &"LabelLight")
	status.add_theme_font_size_override(&"font_size", 7)
	status.add_theme_color_override(&"font_color", Color("cfe8dc"))
	hcol.add_child(status)
	var scores: Dictionary = sum.scores
	var lb_line := UiKit.wrapped_label(tr("UI_GC_LB_SUMMARY") % [int(scores.get("endless_weekly", 0)), int(scores.get("endless_alltime", GameState.endless_best))], 0, &"LabelLight")
	lb_line.add_theme_font_size_override(&"font_size", 7)
	lb_line.add_theme_color_override(&"font_color", Color("f4d799"))
	hcol.add_child(lb_line)
	_notes.add_child(header)

	for item in GameCenterService.ACHIEVEMENTS:
		var aid := String(item.id)
		var cat := String(item.get("cat", "story"))
		var done := unlocked.has(aid)
		var card := PanelContainer.new()
		card.name = "Ach_" + aid
		var cstyle := StyleBoxFlat.new()
		cstyle.bg_color = Color("1b3d38") if done else Color("162626")
		cstyle.border_color = Color("e2b968") if done else Color("4c6460")
		cstyle.set_border_width_all(1)
		cstyle.set_corner_radius_all(3)
		cstyle.set_content_margin_all(4)
		card.add_theme_stylebox_override(&"panel", cstyle)
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override(&"separation", 5)
		card.add_child(hbox)
		var medal := Control.new()
		medal.name = "Medal"
		medal.custom_minimum_size = Vector2(20, 20)
		medal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		medal.mouse_filter = Control.MOUSE_FILTER_IGNORE
		medal.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		medal.draw.connect(func() -> void:
			FlagshipArt.draw_trophy_medal(medal, medal.size * 0.5, 8.6, cat, done))
		hbox.add_child(medal)
		var row := VBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override(&"separation", 1)
		hbox.add_child(row)
		var heading := UiKit.wrapped_label("%s · +%d" % [tr(String(item.title_key)), int(item.pts)], 0, &"LabelLight")
		heading.add_theme_font_size_override(&"font_size", 8)
		heading.add_theme_color_override(&"font_color", Color("ffe7a0") if done else Color("c7d8d2"))
		row.add_child(heading)
		var desc := UiKit.wrapped_label(tr(String(item.desc_key)), 0, &"LabelLight")
		desc.add_theme_font_size_override(&"font_size", 7)
		desc.add_theme_color_override(&"font_color", Color("dceee6") if done else Color("9cb2aa"))
		row.add_child(desc)
		_notes.add_child(card)


func _render_trials_tab() -> void:
	var sum := KingdomTrials.summary(day_override, trials_state_path)
	var daily: Dictionary = sum.daily

	# 1. Daily Seeded Run Card
	var d_box := PanelContainer.new()
	d_box.name = "DailyTrialCard"
	d_box.add_theme_stylebox_override(&"panel", _card_style(Color("16333a"), Color("f3ca70"), 1, 5))
	_notes.add_child(d_box)
	var d_col := VBoxContainer.new()
	d_col.add_theme_constant_override(&"separation", 3)
	d_box.add_child(d_col)
	var d_head := UiKit.wrapped_label("%s · %s" % [tr("UI_TRIAL_DAILY_TITLE"), str(daily.code)], 0, &"LabelLight")
	d_head.add_theme_font_size_override(&"font_size", 9)
	d_head.add_theme_color_override(&"font_color", Color("ffe7a0"))
	d_col.add_child(d_head)
	var muts: Array = daily.mutators
	var mut_names: Array[String] = []
	for m: Dictionary in muts:
		mut_names.append(tr(str(m.name_key)))
	var d_mut := UiKit.wrapped_label(tr("UI_TRIAL_DAILY_MUTATORS") % " + ".join(mut_names), 0, &"LabelLight")
	d_mut.add_theme_font_size_override(&"font_size", 7)
	d_mut.add_theme_color_override(&"font_color", Color("cfe8dc"))
	d_col.add_child(d_mut)
	var medal_key := "UI_TRIAL_MEDAL_" + str(sum.today_medal).to_upper()
	var d_stat := UiKit.wrapped_label(tr("UI_TRIAL_DAILY_STATUS") % [tr(medal_key), int(sum.streak), int(sum.best_streak)], 0, &"LabelLight")
	d_stat.add_theme_font_size_override(&"font_size", 7)
	d_stat.add_theme_color_override(&"font_color", Color("9be4b7"))
	d_col.add_child(d_stat)
	var d_btn := UiKit.button(tr("UI_TRIAL_DAILY_PLAY"), &"", Vector2(0, 24))
	d_btn.name = "PlayDailyTrialButton"
	d_btn.add_theme_font_size_override(&"font_size", 8)
	d_btn.pressed.connect(func() -> void: trial_requested.emit(KingdomTrials.MODE_DAILY))
	d_col.add_child(d_btn)
	_cards.append(d_btn)

	# 2. 6-Boss Rush Gauntlet Card
	var r_box := PanelContainer.new()
	r_box.name = "BossRushCard"
	r_box.add_theme_stylebox_override(&"panel", _card_style(Color("2b1c2a"), Color("ff9e70"), 1, 5))
	_notes.add_child(r_box)
	var r_col := VBoxContainer.new()
	r_col.add_theme_constant_override(&"separation", 3)
	r_box.add_child(r_col)
	var r_head := UiKit.wrapped_label(tr("UI_TRIAL_BOSS_RUSH_TITLE"), 0, &"LabelLight")
	r_head.add_theme_font_size_override(&"font_size", 9)
	r_head.add_theme_color_override(&"font_color", Color("ffd4b8"))
	r_col.add_child(r_head)
	var r_desc := UiKit.wrapped_label(tr("UI_TRIAL_BOSS_RUSH_DESC"), 0, &"LabelLight")
	r_desc.add_theme_font_size_override(&"font_size", 7)
	r_desc.add_theme_color_override(&"font_color", Color("e6cfc4"))
	r_col.add_child(r_desc)
	var pb_sec := float(sum.rush_best_time_sec)
	var pb_str := UiKit.format_time(pb_sec) if pb_sec > 0.0 else "--:--"
	var r_stat := UiKit.wrapped_label(tr("UI_TRIAL_BOSS_RUSH_STATUS") % [int(sum.rush_best_bosses), KingdomTrials.BOSS_RUSH_STAGES.size(), pb_str], 0, &"LabelLight")
	r_stat.add_theme_font_size_override(&"font_size", 7)
	r_stat.add_theme_color_override(&"font_color", Color("ffe7a0"))
	r_col.add_child(r_stat)
	var r_btn := UiKit.button(tr("UI_TRIAL_BOSS_RUSH_PLAY"), &"", Vector2(0, 24))
	r_btn.name = "PlayBossRushButton"
	r_btn.add_theme_font_size_override(&"font_size", 8)
	r_btn.pressed.connect(func() -> void: trial_requested.emit(KingdomTrials.MODE_BOSS_RUSH))
	r_col.add_child(r_btn)
	_cards.append(r_btn)

	# 3. 邊境討伐:四隻新頭目,四個可選的關卡(打贏前一關才開下一關)。
	var f_box := PanelContainer.new()
	f_box.name = "FrontierHuntCard"
	f_box.add_theme_stylebox_override(&"panel", _card_style(Color("1c2b3a"), Color("8fd0ff"), 1, 5))
	_notes.add_child(f_box)
	var f_col := VBoxContainer.new()
	f_col.add_theme_constant_override(&"separation", 3)
	f_box.add_child(f_col)
	var f_head := UiKit.wrapped_label(tr("UI_FRONTIER_TITLE"), 0, &"LabelLight")
	f_head.add_theme_font_size_override(&"font_size", 9)
	f_head.add_theme_color_override(&"font_color", Color("cfeaff"))
	f_col.add_child(f_head)
	var f_desc := UiKit.wrapped_label(tr("UI_FRONTIER_DESC"), 0, &"LabelLight")
	f_desc.add_theme_font_size_override(&"font_size", 7)
	f_desc.add_theme_color_override(&"font_color", Color("d5e3ee"))
	f_col.add_child(f_desc)
	var f_done: Array = sum.frontier_cleared
	var f_times: Dictionary = sum.frontier_best_times
	var f_stat := UiKit.wrapped_label(tr("UI_FRONTIER_STATUS") % [f_done.size(), KingdomTrials.FRONTIER_STAGES.size()], 0, &"LabelLight")
	f_stat.add_theme_font_size_override(&"font_size", 7)
	f_stat.add_theme_color_override(&"font_color", Color("ffe7a0"))
	f_col.add_child(f_stat)
	var f_grid := GridContainer.new()
	f_grid.name = "FrontierStages"
	f_grid.columns = 2
	f_grid.add_theme_constant_override(&"h_separation", 3)
	f_grid.add_theme_constant_override(&"v_separation", 3)
	f_col.add_child(f_grid)
	for def in KingdomTrials.FRONTIER_STAGES:
		var stage := int(def.stage)
		var open := KingdomTrials.frontier_unlocked(stage, trials_state_path)
		var best := float(f_times.get(stage, 0.0))
		var note := tr("UI_FRONTIER_LOCKED")
		if open:
			note = UiKit.format_time(best) if f_done.has(stage) and best > 0.0 else tr("UI_FRONTIER_NEW")
		var f_btn := UiKit.button("%d. %s\n%s" % [stage, tr("ENEMY_" + String(def.boss).to_upper()), note], &"", Vector2(0, 30))
		f_btn.name = "FrontierStage%dButton" % stage
		f_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f_btn.add_theme_font_size_override(&"font_size", 7)
		f_btn.disabled = not open
		f_btn.add_theme_color_override(&"font_disabled_color", Color("463f33"))     # 鎖著的關卡也要看得清楚字
		f_btn.focus_mode = Control.FOCUS_ALL if open else Control.FOCUS_NONE
		f_btn.pressed.connect(func() -> void: trial_requested.emit(KingdomTrials.frontier_request(stage)))
		f_grid.add_child(f_btn)
		if open:
			_cards.append(f_btn)

	# 4. Royal Synergy & Relic Codex Card
	var seen_syn: Array = sum.discovered_synergies
	var c_box := PanelContainer.new()
	c_box.name = "RoyalCodexCard"
	c_box.add_theme_stylebox_override(&"panel", _card_style(Color("162a30"), Color("78b8a8"), 1, 5))
	_notes.add_child(c_box)
	var c_col := VBoxContainer.new()
	c_col.add_theme_constant_override(&"separation", 2)
	c_box.add_child(c_col)
	var c_head := UiKit.wrapped_label(tr("UI_CODEX_HEADER") % [seen_syn.size(), int(sum.total_synergies), RoyalSynergies.RELICS.size()], 0, &"LabelLight")
	c_head.add_theme_font_size_override(&"font_size", 8)
	c_head.add_theme_color_override(&"font_color", Color("ffe7a0"))
	c_col.add_child(c_head)
	for spec in RoyalSynergies.CROSS_SYNERGIES:
		var unlocked := seen_syn.has(String(spec.id))
		var mark := "★ " if unlocked else "◇ "
		var line := UiKit.wrapped_label("%s%s — %s" % [mark, tr(str(spec.title_key)), tr(str(spec.desc_key))], 0, &"LabelLight")
		line.add_theme_font_size_override(&"font_size", 6)
		line.add_theme_color_override(&"font_color", Color("f7e4a8") if unlocked else Color("a8c2ba"))
		c_col.add_child(line)


func _note(parent: Node, copy: String, font: int = 9) -> void:
	var label := UiKit.wrapped_label(copy, 0, &"LabelSoft")
	label.add_theme_font_size_override(&"font_size", font)
	parent.add_child(label)


func _layout() -> void:
	size = SafeArea.get_screen_size()
	var safe := DisplayProfile.storybook_panel_rect(UiKit.safe_rect(), 5.0, 228.0)
	_panel.position = safe.position
	_panel.size = safe.size


func _input(event: InputEvent) -> void:
	if event.is_action_released(&"back") or event.is_action_released(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
	elif event is InputEventJoypadButton:
		var pad := event as InputEventJoypadButton
		if pad.pressed and not pad.is_echo() and pad.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
			var idx := TAB_IDS.find(active_tab)
			var step := 1 if pad.button_index == JOY_BUTTON_RIGHT_SHOULDER else -1
			select_tab(TAB_IDS[posmod(idx + step, TAB_IDS.size())])
			get_viewport().set_input_as_handled()
		elif not pad.pressed and pad.button_index == JOY_BUTTON_B:
			get_viewport().set_input_as_handled()
			close()
		else:
			UiKit.forward_menu_pad(pad, get_viewport())


func close() -> void:
	if _review_gold:
		_toggle_gold(false)
		return
	if is_queued_for_deletion():
		return
	closed.emit()
	queue_free()
