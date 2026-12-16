class_name FieldcraftArt
extends RefCounted
## 地圖、戰場及故事書共用的繪本印記。沿用 StoryArt 的圖集快取。

enum { COMPASS, THUMB, BRONZE, SILVER, CROWN, HELM, FURY, QUILL,
	SEAL, LANTERN, KNOT, GATE, CORONA, CORNER, GLINT, RIBBON }

static func mark(index: int) -> Texture2D:
	return StoryArt.cell("fieldcraft/insignia", index % 4, floori(index / 4.0), 4, 4)

static func chapter(number: int) -> Texture2D:
	var index := ChapterLooks.of(number) - 1
	return StoryArt.cell("fieldcraft/chapters_and_threats", index % 3, floori(index / 3.0), 3, 3)

static func threat(shape_index: int) -> Texture2D:
	return StoryArt.cell("fieldcraft/chapters_and_threats", clampi(shape_index, 0, 2), 2, 3, 3)

static func fit_label(label: Label, value: String, width: float, preferred: int, smallest: int) -> void:
	label.text = value
	var font := label.get_theme_font(&"font")
	var point := preferred
	while point > smallest and font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x > width:
		point -= 1
	label.add_theme_font_size_override(&"font_size", point)
	label.clip_text = true
	label.size = Vector2(maxf(1.0, width), label.get_minimum_size().y)
