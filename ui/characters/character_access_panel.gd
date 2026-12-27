class_name CharacterAccessPanel
extends VBoxContainer
signal changed()
signal focus_changed()
var transact: Callable
var mock_allowed: bool = false
var character_id: StringName
var _feedback: Label
var _trial_hint: Label
var _confirm: VBoxContainer
var _pending_currency := ""
var _buttons: Array[Button] = []
var _time: float = 0.0

func present(id: StringName) -> void:
	character_id = Characters.valid_id(id)
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_buttons.clear()
	_trial_hint = null
	_pending_currency = ""
	add_theme_constant_override(&"separation", 3)
	var profile: Dictionary = GameState.profile
	var data := Characters.get_data(id)
	var owned := EntitlementResolver.owns(profile, character_id)
	var count := int(profile.journey.mastery.get(String(character_id), 0))
	var rank := JourneyProgression.rank_for(count)
	_note(tr("UI_CHAR_MASTERY") % [tr(JourneyProgression.RULES.mastery_keys[rank]), count])
	if rank < JourneyProgression.RULES.mastery_thresholds.size() - 1:
		var bar := ProgressBar.new()
		bar.custom_minimum_size.y = 5
		bar.show_percentage = false
		bar.min_value = JourneyProgression.RULES.mastery_thresholds[rank]
		bar.max_value = JourneyProgression.RULES.mastery_thresholds[rank + 1]
		bar.value = count
		add_child(bar)
		_note(tr("UI_CHAR_MASTERY_NEXT") % (int(bar.max_value) - count))
	if owned:
		_note(tr("UI_CHAR_PERMANENT"))
	elif data.access == &"earned":
		_note(tr("UI_CHAR_UNLOCK_COST") % [data.coins, data.shards])
		_note(tr("UI_CHAR_WALLET") % [int(GameState.equipment.coins), int(profile.hero_shards)])
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 3)
		add_child(row)
		var coins := _button(tr("UI_CHAR_USE_COINS"), _request.bind("coins"), row)
		coins.disabled = int(GameState.equipment.coins) < data.coins or not transact.is_valid()
		var shards := _button(tr("UI_CHAR_USE_SHARDS"), _request.bind("hero_shards"), row)
		shards.disabled = int(profile.hero_shards) < data.shards or not transact.is_valid()
		_note(tr("UI_CHAR_COIN_GAP") % maxi(0, data.coins - int(GameState.equipment.coins)))
		_note(JourneyProgression.shard_clear_hint(profile, data.shards))
		var target := _button(tr("UI_CHAR_TARGET_SET") if profile.journey.target_character == String(character_id) else tr("UI_CHAR_TARGET"), _set_target)
		target.disabled = not transact.is_valid() or profile.journey.target_character == String(character_id)
	elif EntitlementResolver.offline_ios() and EntitlementResolver.OFFLINE_HERO_CHAPTERS.has(character_id):
		_note(tr("UI_CHAR_UNLOCK_CHAPTER") % EntitlementResolver.OFFLINE_HERO_CHAPTERS[character_id])
	elif data.access == &"premium":
		_trial_hint = _note("")
		refresh_time()
		var state := DailyTrials.status(profile, character_id, int(Time.get_unix_time_from_system()))
		var available: bool = EntitlementResolver.resolve(profile).ad_free or mock_allowed
		var claim := _button(tr("UI_CHAR_TRIAL_MOCK") if mock_allowed and not EntitlementResolver.resolve(profile).ad_free else tr("UI_CHAR_TRIAL_FREE"), _claim_trial)
		claim.disabled = state != "available" or not available or not transact.is_valid()
		if not available:
			_note(tr("UI_CHAR_TRIAL_LATER"))
		_note(tr("UI_CHAR_TRIAL_RULE"))
	else:
		_note(tr("UI_CHAR_BUNDLE_ACCESS"))
	_feedback = _note("")
	_feedback.name = "AccessFeedback"
	_confirm = VBoxContainer.new()
	_confirm.name = "UnlockConfirmation"
	_confirm.visible = false
	add_child(_confirm)

func _note(copy: String) -> Label:
	var label := UiKit.wrapped_label(copy, 0, &"LabelSoft")
	label.add_theme_font_size_override(&"font_size", 9)
	add_child(label)
	return label

func _button(copy: String, callback: Callable, parent: Node = null) -> Button:
	var button := UiKit.button(copy, &"ButtonAlt", Vector2(0, 24))
	button.add_theme_font_size_override(&"font_size", 9)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	(parent if parent != null else self).add_child(button)
	_buttons.append(button)
	return button

func _request(currency: String) -> void:
	_pending_currency = currency
	for child in _confirm.get_children():
		_confirm.remove_child(child)
		child.queue_free()
	var data := Characters.get_data(character_id)
	var cost := data.coins if currency == "coins" else data.shards
	var balance := int(GameState.equipment.coins) if currency == "coins" else int(GameState.profile.hero_shards)
	var text := UiKit.wrapped_label(tr("UI_CHAR_UNLOCK_CONFIRM") % [Characters.display_name(character_id), cost, tr("UI_CHAR_COINS" if currency == "coins" else "UI_CHAR_SHARDS"), balance - cost], 0)
	text.add_theme_font_size_override(&"font_size", 9)
	_confirm.add_child(text)
	var row := HBoxContainer.new()
	_confirm.add_child(row)
	var cancel := _button(tr("UI_BACK"), func() -> void: _confirm.hide(); _pending_currency = ""; focus_changed.emit(), row)
	_button(tr("UI_CHAR_CONFIRM_UNLOCK"), _confirm_unlock, row)
	_confirm.show()
	focus_changed.emit()
	cancel.grab_focus()

func _confirm_unlock() -> void:
	if _pending_currency == "" or not transact.is_valid():
		return
	var currency := _pending_currency
	_pending_currency = ""
	_apply_result(transact.call("unlock", character_id, currency))

func _set_target() -> void:
	if transact.is_valid():
		_apply_result(transact.call("target", character_id, ""))

func _claim_trial() -> void:
	if transact.is_valid():
		_apply_result(transact.call("trial", character_id, ""))

func _apply_result(result: Dictionary) -> void:
	if result.get("ok", false):
		UiKit.play_sfx(&"evolve")
		changed.emit()
	else:
		_feedback.text = tr("UI_CHAR_SAVE_FAILED") if result.get("reason") == "save_failed" else tr("UI_CHAR_ACTION_FAILED")
		_confirm.hide()

func _process(delta: float) -> void:
	_time += delta
	if _time >= 1.0:
		_time = 0.0
		refresh_time()

func refresh_time() -> void:
	if _trial_hint == null or not is_instance_valid(_trial_hint):
		return
	var now := int(Time.get_unix_time_from_system())
	var state := DailyTrials.status(GameState.profile, character_id, now)
	var seconds := DailyTrials.seconds_to_reset(now)
	var key: String = {"reserved": "UI_CHAR_TRIAL_RESERVED_NOTE", "active": "UI_CHAR_TRIAL_ACTIVE_NOTE", "occupied": "UI_CHAR_TRIAL_OCCUPIED", "clock_changed": "UI_CHAR_CLOCK_CHANGED", "used": "UI_CHAR_TRIAL_USED"}.get(state, "UI_CHAR_TRIAL_AVAILABLE")
	_trial_hint.text = tr(key) + "\n" + tr("UI_CHAR_RESET_IN") % [seconds / 3600, (seconds % 3600) / 60]

func cancel_confirmation() -> bool:
	if _confirm == null or not _confirm.visible:
		return false
	_confirm.hide()
	_pending_currency = ""
	focus_changed.emit()
	return true
