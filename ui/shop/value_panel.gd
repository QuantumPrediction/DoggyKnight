class_name ValuePanel
extends PanelContainer
## A compact, non-interactive section within the existing scrolling product page.
var lines := VBoxContainer.new()

func _init(parent: Control, tag: String, title: String) -> void:
	name = tag
	var style := StyleBoxFlat.new()
	style.bg_color = Color("133e39")
	style.border_color = Color("dcbb70")
	style.set_border_width(SIDE_LEFT, 2)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(5)
	add_theme_stylebox_override("panel", style)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(self)
	lines.add_theme_constant_override("separation", 2)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lines)
	line(title, Color("ffde91"), 9)

func line(copy: String, color := Color("ecf6e9"), points := 8) -> void:
	var label := UiKit.wrapped_label(copy, 0, &"LabelLight", HORIZONTAL_ALIGNMENT_LEFT)
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", points)
	lines.add_child(label)


static func balance(parent: Control, tag: String, title: String, cost: int, gems: int) -> ValuePanel:
	var panel := ValuePanel.new(parent, tag, title)
	var delta := gems - cost
	panel.line(panel.tr("UI_VALUE_BALANCE" if delta >= 0 else "UI_VALUE_SHORT") % [cost, absi(delta)])
	return panel
