class_name CampGoldie
extends Node2D
## 營地裡卸下盔甲、趴在營火旁的金毛(DEV_PLAN 15 DP1)。
##
## - 平常:呼吸(rest 動畫)、偶爾眨眼、慢慢搖尾巴。
## - 被摸頭(pet()):瞇眼吐舌(happy 動畫)、耳朵豎起、尾巴搖得飛快、前腳撐起身體,
##   耳旁浮起金色微光。
## - 進營地一會兒還沒被摸過時,頭上冒出「想被摸」的愛心泡泡(show_hint)。
## 位置是金毛圖的中心(畫面邏輯像素)。圖朝右畫,flip 時朝左。

signal petted()

var config: CampConfig
var happy_left: float = 0.0
var show_hint: bool = false

var _outfit := "default"
var _rig: Node2D
var _body: AnimatedSprite2D
var _tail: AnimatedSprite2D
var _overlay: Node2D
var _time: float = 0.0
var _blink_in: float = 3.0
var _blink_left: float = 0.0
const RISE_SECONDS := 0.48
const SETTLE_SECONDS := 0.64
var wake_phase := 0.0
var _rng := RandomNumberGenerator.new()
var _frame_size: Vector2 = Vector2(34, 24)


func _init(p_config: CampConfig = null) -> void:
	config = p_config
	name = "Goldie"


func _ready() -> void:
	if config == null:
		config = CampConfig.new()
	_outfit = WardrobeLedger.worn(GameState.current_character())
	_rng.seed = 11
	scale = Vector2.ONE * config.goldie_scale
	_rig = Node2D.new()
	_rig.name = "Rig"
	_rig.scale = Vector2(-1.0 if config.goldie_flip else 1.0, 1.0)
	add_child(_rig)
	if config.tail_frames != null and config.tail_frames.has_animation(&"wag"):
		_tail = AnimatedSprite2D.new()
		_tail.name = "Tail"
		_tail.sprite_frames = config.tail_frames
		_tail.centered = false
		var tex := config.tail_frames.get_frame_texture(&"wag", 0)
		var tail_size := tex.get_size() if tex != null else Vector2(14, 12)
		# 尾巴的根在每格的右下角附近
		_tail.offset = -Vector2(tail_size.x - 2.0, tail_size.y - 3.0)
		_tail.position = config.tail_offset
		_tail.play(&"wag")
		_rig.add_child(_tail)
	_body = AnimatedSprite2D.new()
	_body.name = "Body"
	_body.sprite_frames = config.goldie_frames
	_rig.add_child(_body)
	if config.goldie_frames != null:
		var anim := _pick(config.goldie_animation)
		if anim != &"":
			var tex := config.goldie_frames.get_frame_texture(anim, 0)
			if tex != null:
				_frame_size = tex.get_size()
	_play(config.goldie_animation)
	_overlay = Node2D.new()
	_overlay.name = "Overlay"
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)
	_blink_in = _rng.randf_range(config.blink_every_min, config.blink_every_max)
	_update_tail_speed()


func _process(delta: float) -> void:
	advance(delta)


## 推進動畫(_process 每格呼叫;測試可以直接呼叫)。
func advance(delta: float) -> void:
	_time += delta
	var awake_time := minf(delta, happy_left)
	wake_phase = move_toward(wake_phase, 1.0, awake_time / RISE_SECONDS)
	wake_phase = move_toward(wake_phase, 0.0, (delta - awake_time) / SETTLE_SECONDS)
	if happy_left > 0.0:
		happy_left = maxf(0.0, happy_left - delta)
		if happy_left == 0.0:
			_play(config.goldie_animation)
			_update_tail_speed()
	elif _blink_left > 0.0:
		_blink_left -= delta
		if _blink_left <= 0.0:
			_play(config.goldie_animation)
	else:
		_blink_in -= delta
		if _blink_in <= 0.0:
			_blink_in = _rng.randf_range(config.blink_every_min, config.blink_every_max)
			if _has(config.goldie_blink_animation):
				_blink_left = 0.14
				_play(config.goldie_blink_animation)
	# Breathing pivots about the ground while the weight transfers onto the forepaws.
	var breath := sin(_time * 2.8) * lerpf(0.018, 0.007, wake_phase)
	_rig.scale.y = 1.0 + breath
	_rig.position.y = -breath * _frame_size.y * 0.42
	_overlay.queue_redraw()


## 摸摸頭。只有反應(開心的動畫);滿意度由 Camp 決定。
func pet() -> void:
	happy_left = config.pet_react_sec
	_blink_left = 0.0
	show_hint = false
	_play(config.goldie_happy_animation)
	_update_tail_speed()
	petted.emit()


func is_happy() -> bool:
	return happy_left > 0.0


## 目前的動畫名稱(測試用)。
func current_animation() -> StringName:
	return _body.animation if _body != null else &""


## 頭頂的位置(畫面邏輯像素):愛心、泡泡與微光的錨點。
func head_position() -> Vector2:
	var local := Vector2(_frame_size.x * lerpf(0.23, 0.12, wake_phase), _frame_size.y * lerpf(0.08, -0.29, wake_phase))
	if config.goldie_flip:
		local.x = -local.x
	return position + local * scale


## 可以點的範圍(畫面邏輯像素),比圖稍大一些。
func touch_rect() -> Rect2:
	var sprite_size := _frame_size * scale
	return Rect2(position - sprite_size * 0.5, sprite_size).grow(config.pet_touch_margin)


func _update_tail_speed() -> void:
	if _tail == null:
		return
	# wag 動畫一來一回 4 格、每秒 8 格 = 每秒搖 2 下。
	var wags := config.tail_wags_per_sec * (config.pet_wag_mult if happy_left > 0.0 else 1.0)
	_tail.speed_scale = maxf(0.05, wags / 2.0)


func _pick(anim: StringName) -> StringName:
	if _has(anim):
		return anim
	if _has(&"idle"):
		return &"idle"
	return &""


func _has(anim: StringName) -> bool:
	return config.goldie_frames != null and anim != &"" and config.goldie_frames.has_animation(anim)


func _play(anim: StringName) -> void:
	var pick := _pick(anim)
	if pick != &"" and _body != null:
		_body.play(pick)


# --- 耳旁微光與提示泡泡 ---

func _draw_overlay() -> void:
	var inv := 1.0 / maxf(scale.x, 0.01)
	var head := (head_position() - position) * inv
	if _outfit != "default":
		# The companion rests without armour. The collar follows the wake animation.
		var facing := -1.0 if config.goldie_flip else 1.0
		var collar := head + Vector2(-3.0 * facing, 2.2)
		var band := Color(OutfitPaint.fabric(_outfit), 0.94)
		_overlay.draw_line(collar - Vector2(2.6 * facing, 3.4), collar + Vector2(1.6 * facing, 2.5), band, 2.2, true)
		OutfitPaint.emblem(_overlay, _outfit, collar, 2.4)
	if happy_left > 0.0:
		var t := 1.0 - happy_left / maxf(config.pet_react_sec, 0.01)
		# A small painted glint sits beyond the ear, leaving the expression visible.
		var side := -1.0 if config.goldie_flip else 1.0
		var drift := Vector2(side * (4.0 + 2.0 * t), -2.5 - 3.0 * t)
		var span := 2.0 + 2.0 * sin(PI * t)
		var glint := StoryArt.action_effect(2, 1)
		_overlay.draw_texture_rect(glint, Rect2(head + drift - Vector2.ONE * span * 0.5, Vector2.ONE * span), false, Color(1.0, 0.9, 0.65, sin(PI * t)))
	elif show_hint:
		# 「想被摸」:頭上溫柔飄浮的發光手繪愛心(無突兀白框)
		var bob := sin(_time * 3.8) * 1.4
		var center := head + Vector2(0, -10.0 + bob)
		var pulse := 0.88 + 0.14 * sin(_time * 6.0)
		_overlay.draw_circle(center, 5.2 * pulse, Color("ffe7a838"))
		_overlay.draw_circle(center, 3.6 * pulse, Color("fff3d458"))
		MinigameUi.draw_heart(_overlay, center + Vector2(0.5, -0.5), pulse)
