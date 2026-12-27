class_name HeroClassSelect
extends Control
signal confirmed(id: StringName)
signal reinforced_confirmed(id: StringName)
signal cancelled()

const ACTION_ART := {
	&"knight": preload("res://assets/illustrated/class_codex/knight.webp"),
	&"mage": preload("res://assets/illustrated/class_codex/mage.webp"),
	&"archer": preload("res://assets/illustrated/class_codex/archer.webp"),
}
# The selection tabs use close-ups of the same paintings as the field guide below.
const PORTRAIT_CROPS := {
	&"knight": Rect2(108, 4, 230, 126),
	&"mage": Rect2(108, 3, 260, 143),
	&"archer": Rect2(64, 0, 230, 126),
}

const SELECTION_IDS: Array[StringName] = [&"knight", &"mage", &"archer", &"shield_warden", &"storm_weaver", &"dawn_knight"]
var selected: StringName = &"knight"
var transact: Callable
var retention_action: Callable
var mock_allowed: bool = false
var access_panel: CharacterAccessPanel
var _goal: Label
var confirm_button: Button
var cancel_button: Button
var practice_button: Button
var practice: HeroPractice
var fitting: OutfitFitting
var offer_reinforcements: bool = false
var reinforced_button: Button
var choices: Array[Button] = []
var _panel: PanelContainer
var _portrait: TextureRect
var _description: Label
var _tactic: Label
var _lore: Label
var _facts: HBoxContainer
var _vigor: Label
var _range: Label
var _ultimate: Label
var _fact_paper := StyleBoxFlat.new()
var _compact_paper := StyleBoxEmpty.new()
var wardrobe_state_path: String = WardrobeService.STATE_PATH
var rt_state_path: String = RoundTableHeroes.STATE_PATH
var _wardrobe_box: VBoxContainer
var _wardrobe_row: GridContainer
var _wardrobe_note: Label
var _wardrobe_buttons: Array[Button] = []
var _rt_row: HBoxContainer
var _rt_buttons: Array[Button] = []
var _preview_rt: StringName = &""
var route_buttons: Array[Button] = []
var selected_route: StringName = &""
var _route_notes: Label
var _route_options: Array[EventOption] = []
var _route_preview: Dictionary = {}
var _notes_scroll: ScrollContainer

const PAD_ACTIONS := {
	JOY_BUTTON_A: &"ui_accept", JOY_BUTTON_DPAD_LEFT: &"ui_left", JOY_BUTTON_DPAD_RIGHT: &"ui_right",
	JOY_BUTTON_DPAD_UP: &"ui_up", JOY_BUTTON_DPAD_DOWN: &"ui_down",
}

func _ready() -> void:
	UiKit.setup_root(self)
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	var dim := UiKit.dim(Color(0.04, 0.08, 0.07, 0.94))
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	_panel.name = "ClassPanel"
	add_child(_panel)
	var page := VBoxContainer.new()
	page.add_theme_constant_override(&"separation", 3)
	_panel.add_child(page)
	var title := UiKit.label(tr("UI_CLASS_SELECT"), &"LabelHeading")
	title.add_theme_font_size_override("font_size", 14)
	page.add_child(title)
	var row := GridContainer.new()
	row.columns = 3
	row.add_theme_constant_override(&"h_separation", 4)
	row.add_theme_constant_override(&"v_separation", 3)
	page.add_child(row)
	for id in SELECTION_IDS:
		var button := _class_tab(id)
		choices.append(button)
		row.add_child(button)
	_portrait = TextureRect.new()
	_portrait.name = "AttackIllustration"
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.custom_minimum_size = Vector2(0, 44)
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(_portrait)
	# Keep every departure reachable on short displays; only the written field notes scroll.
	var scroll := ScrollContainer.new()
	_notes_scroll = scroll
	scroll.name = "FieldNotes"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true
	page.add_child(scroll)
	var track := StyleBoxFlat.new()
	track.bg_color = Color("decca3")
	track.content_margin_left = 1.5
	track.content_margin_right = 1.5
	var thumb := track.duplicate() as StyleBoxFlat
	thumb.bg_color = Color("927248")
	scroll.get_v_scroll_bar().add_theme_stylebox_override(&"scroll", track)
	for state in [&"grabber", &"grabber_highlight", &"grabber_pressed"]:
		scroll.get_v_scroll_bar().add_theme_stylebox_override(state, thumb)
	var notes := VBoxContainer.new()
	notes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notes.add_theme_constant_override(&"separation", 2)
	scroll.add_child(notes)
	# Styles are available without a second modal or an extra confirmation.
	var style_row := HBoxContainer.new()
	style_row.name = "BattleStyles"
	style_row.add_theme_constant_override(&"separation", 4)
	notes.add_child(style_row)
	for i in 2:
		var style := UiKit.button("", &"ButtonAlt", Vector2(0, 24))
		style.name = "Style%d" % i
		style.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		style.add_theme_font_size_override(&"font_size", 8)
		style.add_theme_constant_override(&"icon_max_width", 13)
		style.add_theme_constant_override(&"h_separation", 2)
		style.pressed.connect(_pick_route.bind(i))
		style_row.add_child(style)
		route_buttons.append(style)
	_route_notes = UiKit.wrapped_label("", 0, &"LabelSoft", HORIZONTAL_ALIGNMENT_CENTER)
	_route_notes.name = "StyleDescription"
	_route_notes.add_theme_font_size_override(&"font_size", 8)
	notes.add_child(_route_notes)
	var style_end := HSeparator.new()
	style_end.custom_minimum_size.y = 9
	style_end.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notes.add_child(style_end)
	_rt_row = HBoxContainer.new()
	_rt_row.name = "RoundTableBar"
	_rt_row.add_theme_constant_override(&"separation", 3)
	notes.add_child(_rt_row)
	_wardrobe_box = VBoxContainer.new()
	_wardrobe_box.name = "WardrobeSection"
	_wardrobe_box.add_theme_constant_override(&"separation", 1)
	notes.add_child(_wardrobe_box)
	_wardrobe_row = GridContainer.new()
	_wardrobe_row.columns = 2
	_wardrobe_row.name = "WardrobeChips"
	_wardrobe_row.add_theme_constant_override(&"h_separation", 4)
	_wardrobe_row.add_theme_constant_override(&"v_separation", 4)
	_wardrobe_box.add_child(_wardrobe_row)
	_wardrobe_note = UiKit.wrapped_label("", 0, &"LabelSoft")
	_wardrobe_note.name = "WardrobeNote"
	_wardrobe_note.add_theme_font_size_override(&"font_size", 7)
	_wardrobe_box.add_child(_wardrobe_note)
	_description = UiKit.wrapped_label("", 0)
	_description.add_theme_font_size_override(&"font_size", 8)
	notes.add_child(_description)
	_tactic = UiKit.wrapped_label("", 0, &"LabelSoft")
	_tactic.add_theme_font_size_override(&"font_size", 8)
	notes.add_child(_tactic)
	_lore = UiKit.wrapped_label("", 0, &"LabelSoft")
	_lore.name = "HeroLoreNote"
	_lore.add_theme_font_size_override(&"font_size", 7)
	_lore.add_theme_color_override(&"font_color", Color("6e5530"))
	notes.add_child(_lore)
	_facts = HBoxContainer.new()
	notes.add_child(_facts)
	_fact_paper.bg_color = Color("f0e2c3")
	_fact_paper.border_color = Color("b59b6b")
	_fact_paper.border_width_top = 1
	_fact_paper.border_width_bottom = 1
	_fact_paper.content_margin_top = 4
	_fact_paper.content_margin_bottom = 4
	_fact_paper.content_margin_left = 2
	_fact_paper.content_margin_right = 2
	_vigor = _fact_value(tr("UI_CLASS_VIGOR"))
	_range = _fact_value(tr("UI_CLASS_RANGE"))
	_ultimate = _fact_value(tr("UI_CLASS_FINISHER"))
	# Longer translations can otherwise push the entire footer past the right edge.
	_ultimate.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ultimate.custom_minimum_size.x = 47
	_ultimate.get_parent().get_parent().size_flags_stretch_ratio = 1.5
	_goal = UiKit.wrapped_label("", 0, &"LabelSoft")
	_goal.name = "JourneyGoal"
	_goal.add_theme_font_size_override(&"font_size", 9)
	notes.add_child(_goal)
	access_panel = CharacterAccessPanel.new()
	access_panel.transact = transact
	access_panel.mock_allowed = mock_allowed
	access_panel.changed.connect(_access_changed)
	access_panel.focus_changed.connect(_bind_focus)
	notes.add_child(access_panel)
	confirm_button = UiKit.button(tr("UI_CLASS_DEPART"), &"", Vector2(0, 26))
	confirm_button.pressed.connect(_confirm_pick)
	if offer_reinforcements:
		var hint := UiKit.wrapped_label(tr("UI_REINFORCED_HINT"), 132, &"LabelSoft", HORIZONTAL_ALIGNMENT_CENTER)
		hint.name = "ReinforcementRule"
		hint.add_theme_font_size_override(&"font_size", 9)
		page.add_child(hint)
		var departures := HBoxContainer.new()
		departures.add_theme_constant_override(&"separation", 4)
		page.add_child(departures)
		confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		confirm_button.add_theme_font_size_override(&"font_size", 9)
		departures.add_child(confirm_button)
		reinforced_button = UiKit.button(tr("UI_REINFORCED_SHORT"), &"ButtonAlt", Vector2(0, 26))
		reinforced_button.name = "ReinforcedButton"
		reinforced_button.accessibility_name = tr("UI_REINFORCED_DEPART")
		reinforced_button.tooltip_text = hint.text
		reinforced_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		reinforced_button.add_theme_font_size_override(&"font_size", 9)
		reinforced_button.pressed.connect(func() -> void:
			if _can_depart():
				reinforced_confirmed.emit(selected))
		departures.add_child(reinforced_button)
	else:
		page.add_child(confirm_button)
	cancel_button = UiKit.button(tr("UI_BACK"), &"ButtonAlt", Vector2(0, 24))
	cancel_button.pressed.connect(func() -> void: cancelled.emit())
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 4)
	page.add_child(footer)
	cancel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(cancel_button)
	practice_button = UiKit.button(tr("UI_DRILL_OPEN"), &"ButtonAlt", Vector2(0, 24))
	practice_button.name = "Practice"
	practice_button.add_theme_font_size_override("font_size", 9)
	practice_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	practice_button.pressed.connect(open_practice)
	footer.add_child(practice_button)
	_bind_focus()
	var initial_rt := RoundTableHeroes.active_hero(rt_state_path)
	select(initial_rt if initial_rt != &"" else StringName(GameState.equipment_identity()))
	get_viewport().size_changed.connect(_layout)
	_layout()
	_layout.call_deferred()
	choices[SELECTION_IDS.find(selected)].grab_focus()

func _bind_focus() -> void:
	var order: Array[Button] = choices.duplicate()
	order.append_array(route_buttons)
	# 圓桌英雄的按鈕也要能用手把的十字鍵走到(v1.4)。
	if _rt_row != null and _rt_row.visible:
		for rt_button in _rt_buttons:
			if is_instance_valid(rt_button) and rt_button.is_inside_tree() and not rt_button.disabled:
				order.append(rt_button)
	if _wardrobe_box != null and _wardrobe_box.visible:
		order.append_array(_wardrobe_buttons)
	if access_panel != null:
		for node in access_panel.find_children("*", "Button", true, false):
			var button := node as Button
			if button.is_visible_in_tree() and not button.disabled:
				order.append(button)
	if not confirm_button.disabled:
		order.append(confirm_button)
	if reinforced_button != null and not reinforced_button.disabled:
		order.append(reinforced_button)
	order.append(practice_button)
	order.append(cancel_button)
	for i in order.size():
		var button := order[i]
		button.focus_previous = button.get_path_to(order[posmod(i - 1, order.size())])
		button.focus_next = button.get_path_to(order[(i + 1) % order.size()])
		button.focus_neighbor_left = button.focus_previous
		button.focus_neighbor_right = button.focus_next
		button.focus_neighbor_top = button.focus_previous
		button.focus_neighbor_bottom = button.focus_next
	for i in choices.size():
		var tab := choices[i]
		tab.focus_neighbor_top = tab.get_path_to(choices[i - 3] if i >= 3 else cancel_button)
		tab.focus_neighbor_bottom = tab.get_path_to(choices[i + 3] if i < 3 else order[6])
	cancel_button.focus_neighbor_bottom = cancel_button.get_path_to(choices[0])

func open_practice() -> void:
	if is_instance_valid(practice) or is_instance_valid(fitting) or not is_visible_in_tree():
		return
	access_panel.cancel_confirmation()
	_panel.hide()
	practice = HeroPractice.new()
	practice.name = "HeroPractice"
	practice.closed.connect(_close_practice)
	add_child(practice)

func _close_practice() -> void:
	practice.queue_free()
	practice = null
	_panel.show()
	_bind_focus()
	practice_button.grab_focus()

func _input(event: InputEvent) -> void:
	if is_instance_valid(fitting):
		if event.is_action(&"back") or event.is_action(&"ui_cancel") or (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_B):
			get_viewport().set_input_as_handled()
			if event.is_released():
				fitting.close()
		elif event is InputEventJoypadButton:
			UiKit.forward_menu_pad(event, get_viewport())
		return
	if is_instance_valid(practice):
		return
	if not is_visible_in_tree() or is_queued_for_deletion():
		return
	var pad := event as InputEventJoypadButton
	if event.is_action(&"back") or event.is_action(&"ui_cancel") or (pad and pad.button_index == JOY_BUTTON_B):
		get_viewport().set_input_as_handled()
		if event.is_released():
			if access_panel.cancel_confirmation():
				choices[SELECTION_IDS.find(selected)].grab_focus()
			else:
				cancelled.emit()
		return
	if pad:
		var action: StringName = PAD_ACTIONS.get(pad.button_index, &"")
		if action != &"" and not pad.is_action(action):
			var mapped := InputEventAction.new()
			mapped.action = action
			mapped.pressed = pad.pressed
			get_viewport().push_input(mapped, true)
			get_viewport().set_input_as_handled()

static func _codex_banner(id: StringName) -> Texture2D:
	var hd := HdArt.hero_codex(id)
	if hd != null:
		return hd
	if ACTION_ART.has(id):
		return ACTION_ART[id]
	var path := "res://assets/illustrated/class_codex/%s.webp" % id
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


static var _phase1_crops_loaded: bool = false
static var _phase1_crops: Dictionary = {}


static func _portrait_crop(id: StringName) -> Rect2:
	if PORTRAIT_CROPS.has(id):
		return PORTRAIT_CROPS[id]
	if not _phase1_crops_loaded:
		_phase1_crops_loaded = true
		var meta_path := "res://assets/illustrated/class_codex/art_phase1_heroes.json"
		if FileAccess.file_exists(meta_path):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
			if parsed is Dictionary:
				for entry in parsed.get("assets", []):
					if entry is Dictionary and entry.has("file") and entry.has("portrait_xywh_in_asset"):
						var arr: Array = entry.portrait_xywh_in_asset
						if arr.size() == 4:
							var key := StringName(str(entry.file).get_basename())
							_phase1_crops[key] = Rect2(float(arr[0]), float(arr[1]), float(arr[2]), float(arr[3]))
	return _phase1_crops.get(id, Rect2(80, 4, 240, 132))


static func _scaled_portrait_crop(id: StringName, banner: Texture2D) -> Rect2:
	var base := HdArt.LEGACY_CORE_HERO_SIZE if SELECTION_IDS.has(id) else HdArt.LEGACY_PHASE_HERO_SIZE
	var src := _portrait_crop(id)
	var scaled := HdArt.scale_region(src, base, banner)
	if banner == null or src.size.y <= 0.0:
		return scaled
	var tex_sz := banner.get_size()
	if tex_sz.x <= base.x and tex_sz.y <= base.y:
		return scaled
	var target_aspect := src.size.x / src.size.y
	var w := minf(tex_sz.x, maxf(scaled.size.x, scaled.size.y * target_aspect * 0.78))
	var h := w / target_aspect
	if h > tex_sz.y:
		h = tex_sz.y
		w = h * target_aspect
	var cx := clampf(scaled.get_center().x, w * 0.5, tex_sz.x - w * 0.5)
	var cy := clampf(scaled.get_center().y, h * 0.5, tex_sz.y - h * 0.5)
	return Rect2(roundf(cx - w * 0.5), roundf(cy - h * 0.5), roundf(w), roundf(h))


func _class_tab(id: StringName) -> Button:
	var painting: Texture2D
	var banner := _codex_banner(id)
	if banner != null:
		var crop := AtlasTexture.new()
		crop.atlas = banner
		crop.region = _scaled_portrait_crop(id, banner)
		crop.filter_clip = true
		painting = crop
	else:
		painting = StoryArt.texture("characters/%s_portrait" % id)
	var button := CharacterCard.new()
	button.configure(id, painting)
	button.pressed.connect(select.bind(id))
	return button

func _access_changed() -> void:
	select(selected)
	if not confirm_button.disabled:
		confirm_button.grab_focus()
	else:
		choices[SELECTION_IDS.find(selected)].grab_focus()


func _fact_value(title: String) -> Label:
	var cell := PanelContainer.new()
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_facts.add_child(cell)
	var contents := BoxContainer.new()
	contents.alignment = BoxContainer.ALIGNMENT_CENTER
	cell.add_child(contents)
	var label := UiKit.label(title, &"LabelSoft")
	label.add_theme_font_size_override(&"font_size", 9)
	contents.add_child(label)
	var value := UiKit.label("")
	contents.add_child(value)
	return value

func _show_routes(hero: StringName) -> void:
	_route_options = BuildRoutes.event_for(hero).options
	var saved: StringName = _route_preview.get(hero, ProfileState.preferred_route(GameState.profile, hero))
	_pick_route(1 if StringName(_route_options[1].effects.route) == saved else 0)
	_notes_scroll.scroll_vertical = 0


func _pick_route(index: int) -> void:
	var option := _route_options[index]
	selected_route = StringName(option.effects.route)
	_route_preview[BuildRoutes.get_route(selected_route).hero] = selected_route
	var evolution := BuildRoutes.get_route(selected_route).signature_evolution()
	_route_notes.text = tr(option.desc)
	if evolution != &"":
		_route_notes.text += "\n→  " + tr(EvolutionInfo.name_key(evolution))
	for i in route_buttons.size():
		var button := route_buttons[i]
		var item := _route_options[i]
		button.theme_type_variation = &"" if i == index else &"ButtonAlt"
		button.text = ("✓ " if i == index else "") + tr(item.title)
		button.icon = load(item.icon) if not item.icon.is_empty() else null
		button.accessibility_name = tr("UI_ROUTE_TITLE") + " · " + button.text + " · " + tr(item.desc)


func select(id: StringName) -> void:
	var active_rt := id if RoundTableHeroes.known(id) else &""
	var unlocked := RoundTableHeroes.is_unlocked(active_rt, GameState.chapters_cleared, rt_state_path)
	if (active_rt == &"" or unlocked) and RoundTableHeroes.active_hero(rt_state_path) != active_rt:
		if not RoundTableHeroes.set_active_hero(active_rt, GameState.chapters_cleared, rt_state_path).ok:
			_tactic.text = tr("UI_CHAR_SAVE_FAILED")
			return
	_preview_rt = active_rt
	selected = StringName(Characters.equipment_key(id)) if active_rt == &"" else RoundTableHeroes.archetype(id)
	var current_tab: Button = choices[SELECTION_IDS.find(selected)]
	confirm_button.focus_neighbor_top = confirm_button.get_path_to(current_tab)
	if reinforced_button != null:
		reinforced_button.focus_neighbor_top = reinforced_button.get_path_to(current_tab)
	var character := Characters.get_data(selected)
	var data := HeroClasses.get_data(character.archetype)
	_show_routes(character.archetype)
	if active_rt != &"" and RoundTableHeroes.has_art(active_rt):
		var sp := RoundTableHeroes.spec(active_rt)
		_portrait.texture = RoundTableHeroes.banner_texture(active_rt)
		_portrait.modulate = Color.WHITE
		_description.text = "%s\n%s" % [tr(str(sp.get("name_key", ""))), tr(str(sp.get("desc_key", "")))]
		_tactic.text = tr(str(sp.get("tactic_key", "")))
		_lore.visible = false
		_vigor.text = str(data.stats.max_vigor)
		_range.text = str(roundi(data.stats.attack_range * float(sp.get("range_mult", 1.0))))
		_ultimate.text = tr(str(sp.get("ult_key", "")))
		_goal.text = JourneyProgression.next_goal(GameState.profile)
		_refresh_rt_bar(active_rt)
		_wardrobe_box.visible = false
		access_panel.visible = false
		var cost := int(sp.early_gems)
		if not unlocked:
			_tactic.text = tr("UI_RT_UNLOCK_HINT") % [int(sp.unlock_chapter), cost]
		confirm_button.disabled = not unlocked and (not retention_action.is_valid() or GameState.equipment.gems < cost)
		confirm_button.text = tr("UI_CLASS_DEPART") if unlocked else tr("UI_SKIN_UNLOCK_GEMS") % cost
		if reinforced_button != null:
			reinforced_button.disabled = not unlocked
	else:
		access_panel.visible = true
		_wardrobe_box.visible = true
		var banner := _codex_banner(selected)
		var eq_skin := WardrobeLedger.worn(selected, wardrobe_state_path)
		var custom_tex := WardrobeService.custom_art_texture(eq_skin)
		_portrait.texture = custom_tex if custom_tex != null else (banner if banner != null else StoryArt.texture("characters/%s_portrait" % selected))
		_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_portrait.modulate = Color.WHITE if custom_tex != null else WardrobeService.skin_data(eq_skin).tint
		_description.text = tr(character.description_key if character.description_key != "" else data.description)
		_tactic.text = Characters.tactic(selected) if character.tactic_key != "" else tr(data.tactic)
		_lore.visible = character.lore_key != ""
		_lore.text = tr(character.lore_key) if character.lore_key != "" else ""
		_vigor.text = str(data.stats.max_vigor)
		_range.text = str(int(data.stats.attack_range))
		_ultimate.text = tr(character.ultimate_key if character.ultimate_key != "" else data.ultimate_name)
		_goal.text = JourneyProgression.next_goal(GameState.profile)
		_refresh_rt_bar(&"")
		_refresh_wardrobe()
		access_panel.present(character.id)
		var owned := EntitlementResolver.owns(GameState.profile, character.id)
		confirm_button.disabled = not RunAccess.can_start(GameState.profile, character.id)
		confirm_button.text = tr("UI_CLASS_DEPART") if owned or EntitlementResolver.offline_ios() else tr("UI_CHAR_START_TRIAL")
		if reinforced_button != null:
			reinforced_button.disabled = confirm_button.disabled
	for i in choices.size():
		var card := choices[i] as CharacterCard
		var tab_id := SELECTION_IDS[i]
		var tab_skin := WardrobeLedger.worn(tab_id, wardrobe_state_path)
		var skin_portrait := WardrobeService.portrait_texture(tab_skin)
		if skin_portrait != null:
			card.set_portrait(skin_portrait)
		else:
			var tab_banner := _codex_banner(tab_id)
			if tab_banner != null:
				var atlas := AtlasTexture.new()
				atlas.atlas = tab_banner
				atlas.region = _scaled_portrait_crop(tab_id, tab_banner)
				atlas.filter_clip = true
				card.set_portrait(atlas)
		card.refresh(active_rt == &"" and tab_id == selected)
	_bind_focus()


func _refresh_rt_bar(current_rt: StringName) -> void:
	if _rt_row == null:
		return
	for child in _rt_row.get_children():
		_rt_row.remove_child(child)
		child.queue_free()
	_rt_buttons.clear()
	var available := RoundTableHeroes.available_heroes()
	_rt_row.visible = not available.is_empty()
	for hid in available:
		var unlocked := RoundTableHeroes.is_unlocked(hid, GameState.chapters_cleared, rt_state_path)
		var is_cur := current_rt == hid
		var label := ("✓ " if is_cur and unlocked else ("★ " if unlocked else "🔒 ")) + RoundTableHeroes.short_name(hid)
		var btn := UiKit.button(label, &"" if is_cur else &"ButtonAlt", Vector2(0, 22))
		btn.name = "RtPick_" + String(hid)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.clip_text = true
		btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		btn.add_theme_font_size_override(&"font_size", 7)
		btn.pressed.connect(_on_rt_pick_pressed.bind(hid))
		_rt_row.add_child(btn)
		_rt_buttons.append(btn)


func _on_rt_pick_pressed(hid: StringName) -> void:
	# Previewing a locked hero never spends gems or changes the previous vanguard.
	select(&"knight" if _preview_rt == hid else hid)


func _can_depart() -> bool:
	if not _panel.is_visible_in_tree() or _preview_rt != RoundTableHeroes.active_hero(rt_state_path):
		return false
	var id := Characters.valid_id(selected)
	if _preview_rt != &"":
		return RoundTableHeroes.can_deploy(_preview_rt, id, rt_state_path)
	return RunAccess.can_start(GameState.profile, id)


func _confirm_pick() -> void:
	if confirm_button.disabled or not _panel.is_visible_in_tree():
		return
	if _can_depart():
		confirmed.emit(selected)
		return
	if _preview_rt == &"" or not retention_action.is_valid() or RoundTableHeroes.is_unlocked(_preview_rt, GameState.chapters_cleared, rt_state_path):
		return
	var hid := _preview_rt
	var res: Dictionary = retention_action.call("rt_unlock:" + String(hid), rt_state_path)
	select(hid)
	if bool(res.get("ok", false)):
		UiKit.play_fanfare(&"epic")
		_tactic.text = tr("UI_RT_UNLOCKED_MSG") % RoundTableHeroes.display_name(hid)
	elif res.get("reason") == "save_failed":
		_tactic.text = tr("UI_CHAR_SAVE_FAILED")


func _refresh_wardrobe() -> void:
	if _wardrobe_row == null:
		return
	for child in _wardrobe_row.get_children():
		_wardrobe_row.remove_child(child)
		child.queue_free()
	_wardrobe_buttons.clear()
	var equipped := WardrobeLedger.worn(selected, wardrobe_state_path)
	for entry in WardrobeService.SKINS:
		var sid := str(entry.id)
		var is_owned := WardrobeLedger.owns(sid, wardrobe_state_path)
		var is_equipped := sid == equipped
		var caption := tr(str(entry.name_key))
		if is_equipped:
			caption = "✓ " + caption + "\n" + tr("UI_SKIN_EQUIPPED")
		else:
			caption += "\n" + (tr("UI_SKIN_EQUIP") if is_owned else tr("UI_SHOP_GEMS") % int(entry.gems))
		var btn := UiKit.button(caption, &"" if is_equipped else &"ButtonAlt", Vector2(0, 25))
		btn.name = "Skin_" + sid
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override(&"font_size", 7)
		btn.add_theme_constant_override("line_spacing", 0)
		for state in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
			var style := UiKit.THEME.get_stylebox(state, &"Button" if is_equipped else &"ButtonAlt").duplicate() as StyleBox
			style.content_margin_top = 1
			style.content_margin_bottom = 1
			btn.add_theme_stylebox_override(state, style)
		btn.accessibility_name = tr("UI_FIT_PREVIEW") + " · " + caption
		btn.pressed.connect(_on_skin_pressed.bind(sid))
		_wardrobe_row.add_child(btn)
		_wardrobe_buttons.append(btn)
	var cur := WardrobeService.skin_data(equipped)
	_wardrobe_note.text = tr(str(cur.desc_key))


func _on_skin_pressed(sid: String) -> void:
	if is_instance_valid(fitting) or is_instance_valid(practice) or not _panel.is_visible_in_tree():
		return
	access_panel.cancel_confirmation()
	_panel.hide()
	fitting = OutfitFitting.new(selected, sid, wardrobe_state_path)
	fitting.dismissed.connect(_dismiss_fitting.bind(sid))
	fitting.confirmed.connect(_confirm_fitting.bind(sid, selected))
	add_child(fitting)


func _dismiss_fitting(sid: String) -> void:
	fitting.hide()
	fitting.queue_free()
	remove_child(fitting)
	fitting = null
	_panel.show()
	_bind_focus()
	var chip := _wardrobe_row.get_node_or_null("Skin_" + sid) as Button
	if chip != null:
		chip.grab_focus()


func _confirm_fitting(buy: bool, sid: String, hero: StringName) -> void:
	if not is_instance_valid(fitting) or hero != selected or not transact.is_valid():
		if is_instance_valid(fitting):
			fitting.show_error("unavailable")
		return
	var result: Dictionary = transact.call("skin_unlock" if buy else "skin_equip", StringName("%s:%s" % [hero, sid]), wardrobe_state_path)
	if not result.get("ok", false):
		fitting.show_error(str(result.get("reason", "failed")))
		return
	UiKit.play_sfx(&"evolve" if buy else &"clear")
	select(selected)
	_dismiss_fitting(sid)
	_wardrobe_note.text = tr("UI_SKIN_UNLOCKED_MSG" if buy else "UI_SKIN_EQUIPPED_MSG") % tr(WardrobeService.skin_data(sid).name_key)


func _layout() -> void:
	size = SafeArea.get_screen_size()
	var safe := UiKit.safe_rect()
	# On notched screens the same three facts fit on a single line below the tactic.
	var spacious := safe.size.y >= 310.0
	_portrait.custom_minimum_size.y = 34 if safe.size.y >= 348.0 else 26
	_facts.add_theme_constant_override(&"separation", 3 if spacious else 2)
	for value in [_vigor, _range, _ultimate]:
		var contents := value.get_parent() as BoxContainer
		contents.vertical = true
		contents.add_theme_constant_override(&"separation", 1 if spacious else 2)
		var cell := contents.get_parent() as PanelContainer
		cell.add_theme_stylebox_override(&"panel", _fact_paper if spacious else _compact_paper)
		value.add_theme_font_size_override(&"font_size", 12 if spacious else 9)
	var width := minf(174.0, safe.size.x - 8.0)
	_panel.position = Vector2(floorf(safe.get_center().x - width * 0.5), safe.position.y + 5.0)
	_panel.size = Vector2(width, safe.size.y - 10.0)
