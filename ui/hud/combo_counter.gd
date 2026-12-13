class_name ComboCounter
extends Control
## 文字保持在安全區內，連擊門檻由麥穗、銀葉與王冠三種紋章表示。

const Art = preload("res://ui/illustrated/fieldcraft_art.gd")
var number_label: Label
var word_label: Label
var burst: TextureRect
var count := 0
var min_show := 2
var tiers: Array[int] = [5, 10, 20]
var _pulse: Tween
var _fade: Tween

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(64, 40)
	burst = UiKit.texture_rect(null)
	burst.name = "Burst"
	burst.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	burst.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	burst.size = Vector2(35, 30)
	burst.position = Vector2(27, 0)
	burst.pivot_offset = burst.size * 0.5
	add_child(burst)
	number_label = UiKit.label("0", &"LabelTitle", HORIZONTAL_ALIGNMENT_CENTER)
	number_label.add_theme_font_override(&"font", preload("res://assets/fonts/QuillFigures.ttf"))
	number_label.add_theme_color_override(&"font_outline_color", Color("35291c"))
	number_label.add_theme_constant_override(&"outline_size", 2)
	number_label.name = "Number"
	add_child(number_label)
	word_label = UiKit.label(tr("UI_COMBO"), &"LabelLight", HORIZONTAL_ALIGNMENT_CENTER)
	word_label.name = "Word"
	word_label.add_theme_constant_override(&"outline_size", 2)
	word_label.add_theme_color_override(&"font_outline_color", Color("332820"))
	add_child(word_label)
	visible = false

const TIER_COLORS: Array[Color] = [
	Color("fff2ce"),
	Color("ffe394"),
	Color("ffd15c"),
	Color("ffb23f"),
]
var _pop_tween: Tween


func set_count(c: int) -> void:
	var prev := count
	count = maxi(c, 0)
	if count < min_show:
		if visible and _fade == null:
			_fade = create_tween().set_ignore_time_scale(true)
			_fade.tween_property(self, "modulate:a", 0.0, 0.3)
			_fade.tween_callback(func() -> void:
				hide()
				_fade = null)
		return
	if _fade != null:
		_fade.kill()
		_fade = null
	if prev == count and visible:
		return
	show()
	modulate.a = 1.0
	var tier := _tier(count)
	burst.visible = tier > 0
	if tier > 0:
		burst.texture = Art.mark(Art.BRONZE + tier - 1)
	Art.fit_label(number_label, str(count), 32, 17 if tier else 21, 7)
	number_label.add_theme_color_override(&"font_color", TIER_COLORS[clampi(tier, 0, TIER_COLORS.size() - 1)])
	number_label.position = Vector2(28.5, (29 - number_label.size.y) * 0.5 + (1 if tier == 3 else 0))
	number_label.pivot_offset = number_label.size * 0.5
	Art.fit_label(word_label, tr("UI_COMBO"), 39, 9, 7)
	word_label.position = Vector2(25, 26)
	if count > prev and not ControlsConfig.reduce_flashes():
		if _pop_tween != null and _pop_tween.is_valid():
			_pop_tween.kill()
		number_label.scale = Vector2(1.14, 1.14) if tier >= 2 else Vector2(1.08, 1.08)
		_pop_tween = create_tween().set_ignore_time_scale(true)
		_pop_tween.tween_property(number_label, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if tier > _tier(prev):
		if _pulse != null:
			_pulse.kill()
		burst.scale = Vector2(0.78, 0.78)
		burst.modulate = Color("fff5cd")
		_pulse = create_tween().set_ignore_time_scale(true)
		_pulse.tween_property(burst, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_pulse.parallel().tween_property(burst, "modulate", Color.WHITE, 0.24)

func _tier(c: int) -> int:
	var t := 0
	for i in tiers.size():
		if c >= tiers[i]:
			t = i + 1
	return mini(t, 3)
