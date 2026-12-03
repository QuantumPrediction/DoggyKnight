class_name JourneyPanel
extends Control
signal closed()
signal character_requested(id: StringName)
var _panel: PanelContainer
var _back: Button
var _cards: Array[Button] = []

func _ready() -> void:
	UiKit.setup_root(self)
	add_child(UiKit.dim(Color("102323ef")))
	_panel = PanelContainer.new()
	add_child(_panel)
	var page := VBoxContainer.new()
	page.add_theme_constant_override(&"separation", 4)
	_panel.add_child(page)
	page.add_child(UiKit.label(tr("UI_JOURNEY_TITLE"), &"LabelHeading"))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(scroll)
	var notes := VBoxContainer.new()
	notes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notes.add_theme_constant_override(&"separation", 5)
	scroll.add_child(notes)
	_note(notes, JourneyProgression.next_goal(GameState.profile), 11)
	_note(notes, tr("UI_JOURNEY_TOTAL") % [GameState.profile.journey.seen_stages.size(), 36, int(GameState.profile.hero_shards)])
	_note(notes, tr("UI_JOURNEY_REWARDS") % [JourneyProgression.RULES.first_clear_shards, JourneyProgression.RULES.repeat_clear_shards])
	_note(notes, tr("UI_JOURNEY_NO_EXPIRY"))
	var completed: Array = GameState.profile.journey.seen_stages
	for chapter in range(1, 7):
		var count := 0
		for stage in range(1, 7):
			count += int(completed.has("%d-%d" % [chapter, stage]))
		_note(notes, tr("UI_JOURNEY_CHAPTER_RECORD") % [chapter, count, 6])
	_note(notes, tr("UI_JOURNEY_ROSTER"), 11)
	for id in Characters.IDS:
		var count := int(GameState.profile.journey.mastery.get(String(id), 0))
		var rank := JourneyProgression.rank_for(count)
		var name_text := Characters.display_name(id)
		var badge := tr("UI_CHAR_OWNED") if EntitlementResolver.owns(GameState.profile, id) else tr("UI_CHAR_LOCKED")
		var button := UiKit.button("%s · %s\n%s · %d" % [name_text, badge, tr(JourneyProgression.RULES.mastery_keys[rank]), count], &"ButtonAlt", Vector2(0, 32))
		button.add_theme_font_size_override(&"font_size", 9)
		button.pressed.connect(func() -> void: character_requested.emit(id))
		notes.add_child(button)
		_cards.append(button)
	_back = UiKit.button(tr("UI_BACK"), &"ButtonAlt", Vector2(0, 26))
	_back.pressed.connect(close)
	page.add_child(_back)
	_cards.append(_back)
	for i in _cards.size():
		var button := _cards[i]
		button.focus_next = button.get_path_to(_cards[(i + 1) % _cards.size()])
		button.focus_previous = button.get_path_to(_cards[posmod(i - 1, _cards.size())])
		button.focus_neighbor_bottom = button.focus_next
		button.focus_neighbor_top = button.focus_previous
	_back.grab_focus()
	get_viewport().size_changed.connect(_layout)
	_layout()
	_layout.call_deferred()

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
