class_name BossBar
extends Control
## 頭目血條(C 線,CP4)。聽 boss_hp_changed 出現;第二階段(boss_phase_changed(2))更換赤羽盾徽，傷害餘光限於盾面。
## 名字:v2.3 起用 boss_appeared(enemy_id) 的 tr("ENEMY_" + id 大寫)(HUD 呼叫 set_boss);
## 沒收到時預設 tr("ENEMY_BLACK_KNIGHT")。不攔觸控。

const Art = preload("res://ui/illustrated/fieldcraft_art.gd")
const BAR_HEIGHT: float = 7.0

var name_label: Label
var bar: PixelBar
var icon: TextureRect
var spell_sign: MorganaSpellSign
var phase: int = 1
var boss_id: StringName = &"black_knight"

var _shown: bool = false
var _tween: Tween
var _flash: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon = UiKit.texture_rect(null)
	icon.texture = Art.mark(Art.HELM)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.size = Vector2(15, 15)
	icon.name = "Icon"
	add_child(icon)
	name_label = UiKit.label(tr("ENEMY_BLACK_KNIGHT"), &"LabelLight", HORIZONTAL_ALIGNMENT_LEFT)
	name_label.name = "Name"
	add_child(name_label)
	spell_sign = MorganaSpellSign.new()
	spell_sign.name = "SpellSign"
	add_child(spell_sign)
	spell_sign.visibility_changed.connect(_layout_heading)
	bar = PixelBar.new()
	bar.name = "Bar"
	bar.fill_color = PaletteColors.VIOLET
	bar.fill_light = PaletteColors.LILAC
	bar.empty_color = PaletteColors.INK
	bar.trail_color = PaletteColors.WHITE
	bar.segments = 10
	add_child(bar)
	modulate.a = 0.0
	visible = false


## 頭目(或中頭目)出場:換上它的名字 tr("ENEMY_<代號>");沒有這個鍵時用故事的名牌 SPEAKER_<代號>,
## 再沒有才用黑騎士。
func set_boss(enemy_id: StringName) -> void:
	var code := String(enemy_id).to_upper()
	if boss_id != enemy_id:
		spell_sign.set_intent(&"")
		set_phase(1)
	boss_id = enemy_id
	var text := tr("ENEMY_" + code)
	if text == "ENEMY_" + code:
		text = tr("SPEAKER_" + code)
	if text == "SPEAKER_" + code:
		text = tr("ENEMY_BLACK_KNIGHT")
	name_label.text = text
	_layout_heading()


func set_hp(current: int, maximum: int) -> void:
	var previous := bar.value
	bar.set_values(current, maximum)
	if current <= 0:
		if _shown:
			_disappear(0.6)
	elif not _shown:
		bar.snap_to_value()
		_appear()
	elif current < previous:
		_flash = 0.16

var _phase_tween: Tween


func set_phase(p: int) -> void:
	if p == phase:
		return
	phase = p
	var enraged := phase >= 2
	icon.texture = Art.mark(Art.FURY if enraged else Art.HELM)
	bar.fill_color = PaletteColors.RED if enraged else PaletteColors.VIOLET
	bar.fill_light = PaletteColors.PINK if enraged else PaletteColors.LILAC
	name_label.add_theme_color_override(&"font_color", Color("ffd1aa") if enraged else Color("f4e5c7"))
	_flash = 0.42 if enraged else 0.0
	icon.self_modulate = Color.WHITE
	if enraged:
		Haptics.play(&"crit")
		if not ControlsConfig.reduce_flashes() and is_inside_tree():
			icon.pivot_offset = icon.size * 0.5
			if _phase_tween != null and _phase_tween.is_valid():
				_phase_tween.kill()
			icon.scale = Vector2(1.30, 1.30)
			_phase_tween = create_tween().set_ignore_time_scale(true)
			_phase_tween.tween_property(icon, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func is_shown() -> bool:
	return _shown


func reset() -> void:
	_shown = false
	if _tween != null:
		_tween.kill()
	set_phase(1)
	_flash = 0.0
	icon.self_modulate = Color.WHITE
	spell_sign.set_intent(&"")
	spell_sign.suspend(false)
	set_boss(&"black_knight")
	bar.fill_color = PaletteColors.VIOLET
	bar.fill_light = PaletteColors.LILAC
	name_label.remove_theme_color_override(&"font_color")
	visible = false
	modulate.a = 0.0


func layout(width: float) -> void:
	size = Vector2(width, 18)
	icon.position = Vector2(0, -5)
	_layout_heading()
	spell_sign.position = Vector2(width - MorganaSpellSign.SIGN_SIZE.x, -4)
	bar.position = Vector2(0, 10)
	bar.size = Vector2(width, BAR_HEIGHT)


func _layout_heading() -> void:
	if spell_sign == null or name_label == null:
		return
	var reserve := MorganaSpellSign.SIGN_SIZE.x + 2 if spell_sign.visible else 0.0
	Art.fit_label(name_label, name_label.text, maxf(1, size.x - 17 - reserve), 10, 7)
	name_label.position = Vector2(16, 3 - name_label.size.y * 0.5)

func _appear() -> void:
	_shown = true
	visible = true
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_ignore_time_scale(true)
	_tween.tween_property(self, "modulate:a", 1.0, 0.3)


func _disappear(delay: float) -> void:
	_shown = false
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_ignore_time_scale(true)
	_tween.tween_interval(delay)
	_tween.tween_property(self, "modulate:a", 0.0, 0.4)
	_tween.tween_callback(func() -> void: visible = false)


func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta)
		icon.self_modulate = Color.WHITE.lerp(Color(1.3, 1.15, 0.85), clampf(_flash / 0.32, 0.0, 1.0))
