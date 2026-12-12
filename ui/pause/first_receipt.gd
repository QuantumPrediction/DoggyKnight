extends CanvasLayer
## A receipt is only shown by an explicit action in a first-session visit.
var origin: String
var summary: TextEdit
var copy: Button
var answer: Array[Button] = []
var previous: Control
var panel: PanelContainer

static func present(owner: Control, screen: String) -> void:
	if not PlayLog.first_visit or owner.has_node("FirstReceipt"):
		return
	var view := preload("res://ui/pause/first_receipt.gd").new()
	view.name = "FirstReceipt"
	view.origin = screen
	owner.add_child(view)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 90
	previous = get_viewport().gui_get_focus_owner()
	var dim := UiKit.dim(Color("091e29ed"))
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel = PanelContainer.new()
	panel.theme_type_variation = &"Ribbon"
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	panel.add_child(box)
	var heading := UiKit.label(tr("UI_FIRST_RECEIPT"), &"LabelLight")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(heading)
	summary = TextEdit.new()
	summary.name = "Summary"
	summary.editable = false
	summary.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	summary.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	summary.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary.add_theme_font_size_override("font_size", 9)
	summary.add_theme_color_override("font_readonly_color", Color("193b3b"))
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("fff2cd")
	paper.set_corner_radius_all(4)
	paper.set_content_margin_all(5)
	summary.add_theme_stylebox_override("read_only", paper)
	box.add_child(summary)
	var ask := UiKit.label(tr("UI_FIRST_QUESTION"), &"LabelLight")
	ask.add_theme_font_size_override("font_size", 9)
	ask.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(ask)
	var row := HBoxContainer.new()
	box.add_child(row)
	for vote: String in ["yes", "maybe", "no"]:
		var button := UiKit.button(tr("UI_FIRST_" + vote.to_upper()), &"ButtonAlt", Vector2(0, 25))
		button.add_theme_font_size_override("font_size", 9)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.name = vote
		button.pressed.connect(_vote.bind(vote))
		answer.append(button)
		row.add_child(button)
	copy = UiKit.button(tr("UI_FIRST_COPY"), &"", Vector2(0, 26))
	copy.pressed.connect(_copy)
	box.add_child(copy)
	var close := UiKit.button(tr("UI_FIRST_CLOSE"), &"ButtonAlt", Vector2(0, 23))
	close.pressed.connect(_close)
	box.add_child(close)
	get_viewport().size_changed.connect(_layout)
	_layout()
	_vote(PlayLog.return_vote)
	answer[0].grab_focus()

func _layout() -> void:
	var safe := SafeArea.get_safe_rect().grow(-5)
	panel.size = Vector2(minf(168, safe.size.x), minf(278, safe.size.y))
	panel.position = UiKit.center_in(safe, panel.size)

func _vote(value: String) -> void:
	PlayLog.return_vote = value
	for b in answer:
		b.set_pressed_no_signal(String(b.name) == value)
		b.modulate = Color("fff0a8") if b.button_pressed else Color.WHITE
	copy.disabled = value.is_empty()
	copy.text = tr("UI_FIRST_COPY")
	var r := PlayLog.receipt(origin)
	var lines := PackedStringArray(["%s · %s" % [r.v, r.platform],
			"%d × %d   %s  %s" % [r.viewport[0], r.viewport[1], tr("UI_FIRST_" + origin.to_upper()), r.furthest],
			tr("UI_FIRST_CONTROL") % (float(r.control_ms) / 1000.0)])
	for a in r.rooms:
		lines.append("%s · %d   %s   %.1fs" % [a.stage, a.attempt, tr("UI_FIRST_" + String(a.result).to_upper()), a.seconds])
		lines.append(tr("UI_FIRST_COUNTS") % [a.downs, a.cards, a.card_ms * 0.001])
		if not a.actions.is_empty():
			var counts := PackedStringArray()
			for id: String in ["guard", "dash", "ultimate"]:
				counts.append("%s %d/%d" % [tr("UI_FIRST_" + id.to_upper()), a.actions[id][1], a.actions[id][0]])
			lines.append("  ".join(counts))
	if not value.is_empty():
		lines.append(tr("UI_FIRST_QUESTION") + " " + tr("UI_FIRST_" + value.to_upper()))
		lines.append(PlayLog.receipt_code(r))
	summary.text = "\n".join(lines)
	summary.scroll_vertical = 0

func _copy() -> void:
	summary.grab_focus()
	summary.select_all()
	if OS.has_feature("web"):
		var browser := JavaScriptBridge.get_interface("window")
		browser.copyFirstVisit(summary.text, tr("UI_FIRST_MANUAL"), tr("UI_FIRST_CLOSE"), tr("UI_FIRST_COPIED"))
		return
	DisplayServer.clipboard_set(summary.text)
	copy.text = tr("UI_FIRST_MANUAL") if DisplayServer.clipboard_get() != summary.text else tr("UI_FIRST_COPIED")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		_close()

func _close() -> void:
	if is_instance_valid(previous):
		previous.grab_focus()
	queue_free()
