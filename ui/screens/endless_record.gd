extends TextureRect
## The trial ledger reads the result snapshot, including the record at the start of the run.

const FOLIO: Texture2D = preload("res://assets/illustrated/endless/trial_folio.webp")
const DISPLAY_FACE: Font = preload("res://assets/fonts/StoryDisplay.tres")
const GOLD := Color("ffdc8b")
const IVORY := Color("fff7e3")
const SILVER := Color("d7e2f1")

var _heading: Label
var _cleared: Label
var _best: Label
var _status: Label

func _init() -> void:
	name = "EndlessRecord"
	texture = FOLIO
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	custom_minimum_size.y = 65
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var text := VBoxContainer.new()
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_theme_constant_override("separation", -2)
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(text)
	text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	text.set_anchor_and_offset(SIDE_LEFT, 0.32, 0)
	text.offset_right = -5
	text.offset_top = 3
	text.offset_bottom = -7
	_heading = _line(text, "RecordTitle", 8, SILVER)
	_heading.text = tr("UI_ENDLESS")
	_cleared = _line(text, "WavesCleared", 16, IVORY)
	_cleared.add_theme_font_override("font", DISPLAY_FACE)
	_best = _line(text, "PersonalBest", 8, SILVER)
	_status = _line(text, "RecordStatus", 8, GOLD)
	resized.connect(_fit_text)

func _line(parent: Control, id: String, point_size: int, color: Color) -> Label:
	var label := UiKit.label("", &"", HORIZONTAL_ALIGNMENT_LEFT)
	label.name = id
	label.clip_text = true
	label.add_theme_font_size_override("font_size", point_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func present(result: Dictionary) -> void:
	var wave := maxi(0, int(result.get("endless_wave", 0)))
	var best := maxi(wave, int(result.get("endless_best", 0)))
	var previous := int(result.get("endless_previous_best", -1))
	var week_override := str(result.get("endless_week", ""))
	_heading.text = "%s · %s" % [tr("UI_ENDLESS"), EndlessSeason.mutator_title(week_override)]
	_cleared.text = tr("UI_TRIAL_CLEARED_TOTAL") % wave
	_best.text = tr("UI_TRIAL_PERSONAL_BEST") % best
	if best == 0:
		_status.text = tr("UI_TRIAL_WAIT_FIRST")
	elif wave < best:
		_status.text = tr("UI_TRIAL_BELOW_RECORD") % (best - wave)
	elif bool(result.get("endless_new_best", false)):
		if previous == 0:
			_status.text = tr("UI_TRIAL_FIRST_RECORD")
		elif previous > 0 and previous < wave:
			_status.text = tr("UI_TRIAL_IMPROVED_RECORD") % (wave - previous)
		else:
			_status.text = tr("UI_NEW_BEST")
	else:
		_status.text = tr("UI_TRIAL_TIED_RECORD")
	_fit_text()

func _fit_text() -> void:
	# Keep long wave totals and weekly mutator titles inside the writing area without moving action buttons.
	var available := size.x * 0.68 - 5.0
	if available <= 0:
		return
	for label: Label in [_heading, _cleared, _best, _status]:
		var font := label.get_theme_font("font")
		var point_size := 16 if label == _cleared else 8
		var min_size := 5 if label == _heading else 7
		while point_size > min_size and font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, point_size).x > available:
			point_size -= 1
		label.add_theme_font_size_override("font_size", point_size)
