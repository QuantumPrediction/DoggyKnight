class_name ScrollMinigame
extends MinigameBase
## 小遊戲「拉扯王室卷軸」(DEV_PLAN 11 D2)。
##
## 金毛咬住卷軸,玩家在下半部向下滑動把卷軸拉出來;拉得越長分數越高。
## 卷軸上的墨水漬會跟著紙往下走;墨水漬到達金毛咬住的地方時要停手一下,
## 金毛換個地方咬,墨水漬就會滑過去。停手時還在滑,金毛的臉會沾到墨水,並扣時間。
## 時間到,金毛被卷軸纏住(可愛的結束動畫),然後顯示評價。
##
## 倒數以繪本指爪示範向下拉;墨漬靠近時張開停爪,到達時以同一停爪呈現靜止進度。
##
## 手感(DEV_PLAN 15 DP2):拉得快時紙上與兩旁有速度線;墨水漬一到就停手(perfect_window_sec 之內、沒有犯錯)
## 是「完美!」:perfect 音效、閃光、手機輕震、加 perfect_bonus_score 分;慢一點停手是「好!」。
## 時間到時金毛被卷軸包成一捲(只露出頭,綁上紅色蝴蝶結)。
##
## 包裝(DEV_PLAN 16 DS3):卷軸是《王室守則》——開頭有標題,之後是有封蠟的四條循環誓言,
## 拉得越長,出來的條數越多。時間到時梅林從右邊走進來,對話泡泡問「讀完了嗎?」(MINIGAME_MERLIN_ASK)。

enum Ink { NONE, STOP, PASSING }

const GOLDIE_FRAMES_PATH: String = "res://assets/sprites/goldie/goldie_frames.tres"
const MERLIN_FRAMES_PATH: String = "res://assets/sprites/merlin/merlin_frames.tres"
## 卷軸上的一行是幾像素(淡淡的字線、條目編號都對齊這個間距)。
const LINE_GAP: float = 8.0
## 自動試玩(bot_step):每隔幾秒滑一次、每次滑多遠(和整合試玩機器人一樣)。
const BOT_SWIPE_SEC: float = 0.22
const BOT_SWIPE_PX: float = 70.0
const VOW_KEYS: PackedStringArray = ["CAMP_WORK_VOW_1", "CAMP_WORK_VOW_2", "CAMP_WORK_VOW_3", "CAMP_WORK_VOW_4"]

var pulled_px: float = 0.0
var ink_state: Ink = Ink.NONE
var blots: Array[float] = []
var next_blot: int = 0
var blots_passed: int = 0
var mistakes: int = 0
var swipe_count: int = 0
## 「完美!」與「好!」的次數。
var perfects: int = 0
var goods: int = 0

var _cfg: ScrollMinigameConfig
var _rng := RandomNumberGenerator.new()
var _goldie: AnimatedSprite2D
var _front: Control
var _score_label: Label
var _touch_index: int = -1
var _swipe_distance: float = 0.0
var _still_time: float = 0.0
var _stop_drag: float = 0.0
## 每次手指按下算一個新手勢。墨水漬到達時正在進行的手勢,以及已經被罰過的手勢,不會再被罰。
var _gesture: int = 0
var _exempt_gesture: int = -1
var _pass_from: float = 0.0
var _pass_to: float = 0.0
var _pass_t: float = 0.0
var _idle_time: float = 0.0
var _pull_speed: float = 0.0
var _pulled_this_frame: float = 0.0
var _sfx_accum: float = 0.0
var _ink_face_time: float = 0.0
var _hop_time: float = 0.0
var _floaters: Array[Dictionary] = []
var _anim_time: float = 0.0
## 這次停住經過的秒數、這次停住有沒有犯錯。
var _stop_elapsed: float = 0.0
var _stop_mistake: bool = false
## 大字彈出(「完美!」「好!」):{"text": String, "age": float, "big": bool}
var _popups: Array[Dictionary] = []
var _score_bump: float = 0.0
## 時間到之後的梅林(DS3):走進來、問「讀完了嗎?」。_merlin_time < 0 表示還沒出場。
var _merlin: AnimatedSprite2D
var _merlin_bubble: MinigameSpeechBubble
var _merlin_time: float = -1.0
var _bot_timer: float = 0.0
var _held_pull := false
var _control_hint: Label

# 版面(畫面的邏輯像素),由 _on_layout 計算。
var _roll_y: float = 30.0
var _bite_y: float = 88.0
var _paper_rect: Rect2 = Rect2()
var _swipe_zone: Rect2 = Rect2()
var _goldie_pos: Vector2 = Vector2.ZERO


func _on_build() -> void:
	_cfg = config as ScrollMinigameConfig
	if _cfg == null:
		_cfg = ScrollMinigameConfig.new()
		_cfg.grading = config.grading
		config = _cfg
	if _cfg.minigame_id == &"":
		_cfg.minigame_id = &"scroll"
	if _cfg.goldie_frames == null and ResourceLoader.exists(GOLDIE_FRAMES_PATH):
		_cfg.goldie_frames = load(GOLDIE_FRAMES_PATH) as SpriteFrames
	if _cfg.merlin_frames == null and ResourceLoader.exists(MERLIN_FRAMES_PATH):
		_cfg.merlin_frames = load(MERLIN_FRAMES_PATH) as SpriteFrames

	_goldie = AnimatedSprite2D.new()
	_goldie.name = "Goldie"
	_goldie.sprite_frames = _cfg.goldie_frames
	_goldie.scale = Vector2.ONE * _cfg.goldie_scale
	_play_goldie(_cfg.goldie_animation)
	add_child(_goldie)

	_front = Control.new()
	_front.name = "Front"
	_front.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_front.set_anchors_preset(Control.PRESET_FULL_RECT)
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.draw.connect(_draw_front)
	add_child(_front)

	_score_label = MinigameUi.make_label("", MinigameUi.FONT_S)
	_score_label.name = "Score"
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_score_label)

	_merlin = AnimatedSprite2D.new()
	_merlin.name = "Merlin"
	_merlin.sprite_frames = _cfg.merlin_frames
	_merlin.scale = Vector2.ONE * _cfg.merlin_scale
	_merlin.flip_h = true      # 圖朝右畫;走進來時朝左看著金毛
	_merlin.visible = false
	add_child(_merlin)
	_merlin_bubble = MinigameSpeechBubble.new()
	_merlin_bubble.name = "MerlinBubble"
	_merlin_bubble.max_width = 120.0
	_merlin_bubble.fill_color = Color("f0dfb3")
	_merlin_bubble.text_color = Color("35291f")
	add_child(_merlin_bubble)
	# 演出和泡泡共用 step() 的時鐘,不另靠引擎幀數推進彈出文字。
	_merlin_bubble.set_process(false)
	state_changed.connect(_on_scroll_state_changed)


func _on_layout() -> void:
	var safe := SafeArea.get_safe_rect()
	var cx := roundf(safe.get_center().x)
	_roll_y = roundf(safe.position.y + 74.0)
	if state in [State.ENDING, State.RESULTS]:
		_roll_y = minf(safe.position.y + 30.0, safe.end.y - CampResultCard.HEIGHT - 3.0 - 60.0 - 14.0 * _cfg.goldie_scale)
	_bite_y = _roll_y + 58.0
	var paper_x := cx - roundf(_cfg.paper_width * 0.5) + 12.0
	var screen := SafeArea.get_screen_size()
	_paper_rect = Rect2(paper_x, _roll_y, _cfg.paper_width, screen.y - _roll_y + 4.0)
	var zone_top := _bite_y + 14.0
	var zone_bottom := safe.end.y - _cfg.swipe_zone_bottom_margin
	_swipe_zone = Rect2(safe.position.x + 4.0, zone_top, safe.size.x - 8.0, maxf(40.0, zone_bottom - zone_top))
	_goldie_pos = Vector2(paper_x - 12.0 * _cfg.goldie_scale * 0.5 - 4.0, _bite_y + 2.0)
	_goldie.position = _goldie_pos
	_score_label.size = Vector2(64, 12)
	_score_label.position = Vector2(safe.position.x + 4.0, safe.position.y + 46.0)
	if _control_hint == null:
		_control_hint = MinigameUi.make_label("", 9)
		_control_hint.name = "PullInstruction"
		CampPlayRibbon.style_hint(_control_hint)
		add_child(_control_hint)
	_control_hint.position = Vector2(safe.position.x + 4, safe.end.y - 24)
	_control_hint.size = Vector2(safe.size.x - 8, 18)
	if _merlin != null and _merlin_time >= 0.0:
		_update_merlin(0.0)


func _on_reset() -> void:
	_held_pull = false
	pulled_px = 0.0
	ink_state = Ink.NONE
	next_blot = 0
	blots_passed = 0
	mistakes = 0
	swipe_count = 0
	_touch_index = -1
	_swipe_distance = 0.0
	_idle_time = 0.0
	_anim_time = 0.0
	_pull_speed = 0.0
	_pulled_this_frame = 0.0
	_still_time = 0.0
	_stop_elapsed = 0.0
	_ink_face_time = 0.0
	_hop_time = 0.0
	perfects = 0
	goods = 0
	_popups.clear()
	_score_bump = 0.0
	_floaters.clear()
	_goldie.rotation = 0.0
	_play_goldie(_cfg.goldie_animation)
	_merlin_time = -1.0
	_merlin.visible = false
	_merlin_bubble.hide_bubble()
	if _cfg.rng_seed != 0:
		_rng.seed = _cfg.rng_seed
	else:
		_rng.randomize()
	blots.clear()
	var at := _cfg.ink_first_at
	# 15 秒內不可能拉到這麼長,預先放足夠的墨水漬。
	while at < 40000.0 and blots.size() < 200:
		blots.append(at)
		at += _rng.randf_range(_cfg.ink_gap_min, _cfg.ink_gap_max)
	_update_score_label()


func _on_countdown_started() -> void:
	_relayout()
	_update_score_label()
	_front.queue_redraw()


func _on_play_started() -> void:
	_relayout()
	_idle_time = 0.0


func _on_countdown_process(delta: float) -> void:
	_anim_time += delta
	_front.queue_redraw()


func _on_play_process(delta: float) -> void:
	var pulling := controls.pulling()
	if pulling and not _held_pull:
		_begin_gesture()
	if pulling:
		pull(CampPlayControls.PULL_SPEED * delta)
	elif _held_pull:
		if _swipe_distance >= 12.0:
			swipe_count += 1
	_held_pull = pulling
	_anim_time += delta
	_pull_speed = lerpf(_pull_speed, _pulled_this_frame / maxf(delta, 0.001), 0.25)
	if _pulled_this_frame > 0.0:
		_idle_time = 0.0
	else:
		_idle_time += delta
	_pulled_this_frame = 0.0
	match ink_state:
		Ink.STOP:
			_still_time += delta
			_stop_elapsed += delta
			if _still_time >= _cfg.ink_still_sec:
				_start_ink_pass()
		Ink.PASSING:
			_pass_t += delta
			var t := clampf(_pass_t / maxf(_cfg.ink_pass_sec, 0.001), 0.0, 1.0)
			pulled_px = lerpf(_pass_from, _pass_to, t * t * (3.0 - 2.0 * t))
			if t >= 1.0:
				pulled_px = _pass_to
				ink_state = Ink.NONE
				next_blot += 1
				blots_passed += 1
				_add_floater("♥", _goldie_pos + Vector2(0, -26), Color("ff8fb0"))
		_:
			pass
	_ink_face_time = maxf(0.0, _ink_face_time - delta)
	_hop_time = maxf(0.0, _hop_time - delta)
	_score_bump = maxf(0.0, _score_bump - delta)
	_update_floaters(delta)
	_update_popups(delta)
	_animate_goldie()
	_update_score_label()
	_front.queue_redraw()


func _on_play_input(event: InputEvent) -> bool:
	var touch := event as InputEventScreenTouch
	if touch != null:
		if touch.pressed and _touch_index < 0 and _swipe_zone.has_point(touch.position):
			_touch_index = touch.index
			_begin_gesture()
			return true
		if not touch.pressed and touch.index == _touch_index:
			_touch_index = -1
			if _swipe_distance >= 12.0:
				swipe_count += 1
			return true
		return false
	var drag := event as InputEventScreenDrag
	if drag != null and drag.index == _touch_index:
		if drag.relative.y > 0.0:
			pull(drag.relative.y)
		return true
	return false


## 手指向下滑了 finger_dy 像素。測試與截圖腳本也用這個方法模擬滑動。
func pull(finger_dy: float) -> void:
	if state != State.PLAYING or finger_dy <= 0.0:
		return
	_swipe_distance += finger_dy
	match ink_state:
		Ink.NONE:
			var amount := minf(finger_dy, _cfg.max_pull_per_event) * _cfg.pull_ratio
			_advance(amount)
		Ink.STOP:
			_stop_drag += finger_dy
			if _stop_drag >= _cfg.ink_swipe_tolerance_px:
				# 手還在動,金毛沒辦法換位置咬;新的一次滑動就算犯錯。
				_still_time = 0.0
				if _gesture != _exempt_gesture:
					_exempt_gesture = _gesture
					_ink_mistake()
		_:
			pass


## 模擬一次完整的滑動(按下、往下滑、放開)。
func simulate_swipe(distance: float, steps: int = 6) -> void:
	_begin_gesture()
	for i in steps:
		pull(distance / steps)
	if distance >= 12.0:
		swipe_count += 1


## 模擬手指按下(開始一個新手勢)。和 pull()、simulate_touch_up() 一起用來逐格模擬玩家(測試與平衡用)。
func simulate_touch_down() -> void:
	if state == State.PLAYING:
		_begin_gesture()


## 模擬手指放開。
func simulate_touch_up() -> void:
	if _swipe_distance >= 12.0:
		swipe_count += 1
	_swipe_distance = 0.0


## 下一個墨水漬到達咬住位置時,pulled_px 的值。
func next_ink_stop_at() -> float:
	if next_blot >= blots.size():
		return INF
	return blots[next_blot] - _stop_margin()


## v2.7:自動試玩(MinigameBase.bot_step):每 bot_swipe_sec 秒往下滑一次,墨水漬停住時不動。
func bot_step(delta: float) -> void:
	if state != State.PLAYING:
		return
	_bot_timer -= delta
	if _bot_timer <= 0.0 and ink_state == Ink.NONE:
		_bot_timer = BOT_SWIPE_SEC
		simulate_swipe(BOT_SWIPE_PX)


## 分數 = 拉出的長度(公分)+ 每次「完美!」的加分。
func _compute_score() -> int:
	return floori(pulled_px / maxf(_cfg.px_per_score, 0.001)) + perfects * _cfg.perfect_bonus_score


func _results_top_min() -> float:
	return _goldie_pos.y + 14.0 * _cfg.goldie_scale


func _go_text() -> String:
	return tr("MINIGAME_GO")


func _result_extra_lines() -> PackedStringArray:
	var lines := PackedStringArray()
	if perfects > 0:
		lines.append(tr("MINIGAME_PERFECT_COUNT") % [perfects, perfects * _cfg.perfect_bonus_score])
	return lines


func _countdown_center() -> Vector2:
	return Vector2(_paper_rect.get_center().x, minf(_swipe_zone.position.y + 128.0, _swipe_zone.end.y - 26.0))


func _format_score(value: int) -> String:
	return tr("MINIGAME_SCROLL_LENGTH") % value


func _on_paused(paused: bool) -> void:
	_touch_index = -1
	_held_pull = false
	if paused:
		_goldie.pause()
	else:
		_goldie.play()


func _on_play_ended(_final_score: int, _final_grade: int) -> void:
	_relayout()
	_touch_index = -1
	_popups.clear()
	ink_state = Ink.NONE
	_anim_time = 0.0
	_play_goldie(_cfg.goldie_tangled_animation)
	_update_score_label()
	# 梅林在收卷演出中問話;泡泡保留在結果遮罩之下,進入評價時收起。
	_merlin_time = 0.0
	_merlin.visible = _merlin.sprite_frames != null
	_play_merlin(&"run")
	_update_merlin(0.0)


func _on_ending_process(delta: float) -> void:
	_anim_time += delta
	_ink_face_time = maxf(0.0, _ink_face_time - delta)
	_update_merlin(delta)
	# 被卷軸纏住:左右扭動。
	_goldie.rotation = sin(_anim_time * 18.0) * 0.12 * maxf(0.0, 1.0 - _anim_time)
	_goldie.position = _goldie_pos + Vector2(0, -absf(sin(_anim_time * 9.0)) * 2.0)
	_update_floaters(delta)
	if _anim_time > 0.5 and fmod(_anim_time, 0.35) < delta:
		_add_floater("♥", _goldie_pos + Vector2(_rng.randf_range(-10, 10), -24), Color("ff8fb0"))
	_front.queue_redraw()


func _on_results_process(delta: float) -> void:
	_anim_time += delta
	_ink_face_time = maxf(0.0, _ink_face_time - delta)
	_update_merlin(delta)
	_update_floaters(delta)
	_goldie.rotation = 0.0
	_front.queue_redraw()


## 在切換狀態的同一幀收回,不等下一次 results process 才留下殘影。
func _on_scroll_state_changed(new_state: State) -> void:
	if new_state != State.ENDING:
		_merlin_bubble.hide_bubble()


## 已經拉出幾條《王室守則》(條目編號經過金毛嘴巴的數目)。
func rules_pulled() -> int:
	return floori(pulled_px / (maxi(3, _cfg.rule_rows) * LINE_GAP))


## 梅林是否已經問了「讀完了嗎?」(測試用)。
func is_merlin_asking() -> bool:
	return _merlin_bubble != null and _merlin_bubble.is_showing()


func get_merlin_bubble() -> MinigameSpeechBubble:
	return _merlin_bubble


func get_merlin() -> AnimatedSprite2D:
	return _merlin


# --- 內部 ---

## 梅林:時間到時從畫面右邊走到卷軸旁(run),停下(idle),過一會兒問「讀完了嗎?」。
func _update_merlin(delta: float) -> void:
	if _merlin_time < 0.0:
		return
	_merlin_time += delta
	var screen := SafeArea.get_screen_size()
	var target := Vector2(minf(_paper_rect.end.x + _cfg.merlin_stand_dx, screen.x - 12.0 * _cfg.merlin_scale), _bite_y - 4.0)
	var start := Vector2(screen.x + 14.0 * _cfg.merlin_scale, target.y)
	var t := clampf(_merlin_time / maxf(_cfg.merlin_enter_sec, 0.01), 0.0, 1.0)
	var ease_t := 1.0 - pow(1.0 - t, 2.0)
	var hop := 0.0 if t >= 1.0 else -absf(sin(_merlin_time * 18.0)) * 2.0
	_merlin.position = Vector2(roundf(lerpf(start.x, target.x, ease_t)), target.y + roundf(hop))
	if t >= 1.0 and _merlin.animation != &"idle":
		_play_merlin(&"idle")
	if state != State.ENDING or _merlin_time < _cfg.merlin_ask_delay_sec:
		_merlin_bubble.hide_bubble()
		return
	var anchor := (_merlin.position + Vector2(-2.0, -12.0 * _cfg.merlin_scale - 1.0)).round()
	if not _merlin_bubble.is_showing():
		_merlin_bubble.show_text(tr(_cfg.merlin_ask_key), anchor, 0.0)
	else:
		_merlin_bubble.move_to(anchor)
	# 舊像素泡泡在 POP_SEC 內只畫白框。卷軸改為文字與紙框一起淡入,
	# 進度直接取自梅林演出時間,因此一般播放、快進及版面重排完全一致。
	var speech_age := maxf(0.0, _merlin_time - _cfg.merlin_ask_delay_sec)
	_merlin_bubble.advance(maxf(0.0, MinigameSpeechBubble.POP_SEC + speech_age - _merlin_bubble.age))
	_merlin_bubble.modulate.a = smoothstep(0.0, MinigameSpeechBubble.POP_SEC, speech_age)


func _play_merlin(animation: StringName) -> void:
	if _merlin == null or _merlin.sprite_frames == null:
		return
	if _merlin.sprite_frames.has_animation(animation):
		_merlin.play(animation)
	elif _merlin.sprite_frames.has_animation(&"idle"):
		_merlin.play(&"idle")


func _stop_margin() -> float:
	return _cfg.ink_size * 0.5 + 2.0


func _advance(amount: float) -> void:
	var stop_at := next_ink_stop_at()
	if pulled_px + amount >= stop_at:
		amount = maxf(0.0, stop_at - pulled_px)
		pulled_px = stop_at
		_enter_ink_stop()
	else:
		pulled_px += amount
	_pulled_this_frame += amount
	_sfx_accum += amount
	if _sfx_accum >= _cfg.scroll_sfx_every_px:
		_sfx_accum = 0.0
		Sfx.play(&"scroll")


func _begin_gesture() -> void:
	_gesture += 1
	_swipe_distance = 0.0
	_stop_drag = 0.0


func _enter_ink_stop() -> void:
	ink_state = Ink.STOP
	_still_time = 0.0
	_stop_drag = 0.0
	_stop_elapsed = 0.0
	_stop_mistake = false
	# 把墨水漬拉到咬住位置的那一下滑動不算犯錯(玩家來不及反應)。
	_exempt_gesture = _gesture


func _start_ink_pass() -> void:
	ink_state = Ink.PASSING
	_pass_t = 0.0
	_pass_from = pulled_px
	_pass_to = blots[next_blot] + _stop_margin() + 1.0
	_hop_time = 0.35
	Sfx.play(&"scroll")
	if _stop_mistake:
		return
	if is_perfect_stop(_stop_elapsed):
		perfects += 1
		_score_bump = 0.3
		_popups.append({"text": tr("MINIGAME_PERFECT"), "age": 0.0, "big": true})
		Sfx.play(&"perfect")
		Haptics.play(&"light")
		_spawn_fx(_cfg.perfect_fx, Vector2(_paper_rect.get_center().x, _bite_y))
		_add_floater("+%d" % _cfg.perfect_bonus_score, _score_label.position + Vector2(_score_label.size.x - 18.0, 24.0), Color("ffe066"))
	else:
		goods += 1
		_popups.append({"text": tr("MINIGAME_GOOD"), "age": 0.0, "big": false})


## 停住了 stop_elapsed 秒才滑過去,算不算「完美」(還要沒有犯錯)。
## 停手最少要 ink_still_sec;多出來的時間(玩家還在滑)不超過 perfect_window_sec 就是完美。
func is_perfect_stop(stop_elapsed: float) -> bool:
	return stop_elapsed - _cfg.ink_still_sec <= _cfg.perfect_window_sec + 0.0001


func _spawn_fx(scene: PackedScene, at: Vector2) -> void:
	if scene == null:
		return
	var fx := scene.instantiate()
	if fx is Node2D:
		(fx as Node2D).position = at.round()
	_front.add_child(fx)


func _update_popups(delta: float) -> void:
	for p: Dictionary in _popups:
		p["age"] = float(p["age"]) + delta
	_popups = _popups.filter(func(p: Dictionary) -> bool: return float(p["age"]) < 0.8)


func _ink_mistake() -> void:
	mistakes += 1
	_stop_mistake = true
	add_time(-_cfg.ink_penalty_sec)
	_ink_face_time = _cfg.ink_face_sec
	_still_time = 0.0
	Sfx.play(&"ink")
	var bar := _time_bar_rect()
	_add_floater("-%.1f" % _cfg.ink_penalty_sec, Vector2(bar.get_center().x - 8.0, bar.end.y + 12.0), Color("ff6b5a"))


func _play_goldie(animation: StringName) -> void:
	if _goldie == null or _goldie.sprite_frames == null:
		return
	if _goldie.sprite_frames.has_animation(animation):
		_goldie.play(animation)
	elif _goldie.sprite_frames.has_animation(&"idle"):
		_goldie.play(&"idle")


func _animate_goldie() -> void:
	var offset := Vector2.ZERO
	if ink_state == Ink.NONE and _pull_speed > 5.0:
		# 用力拉:身體往後一頓一頓。
		offset.x = -roundf(absf(sin(_anim_time * 22.0)) * 1.5)
	if _hop_time > 0.0:
		offset.y = -roundf(sin(_hop_time / 0.35 * PI) * 4.0)
	if _ink_face_time > 0.0:
		offset.x += roundf(sin(_anim_time * 40.0) * 1.0)
	_goldie.position = _goldie_pos + offset


func _update_score_label() -> void:
	if _score_label != null:
		_score_label.text = tr("MINIGAME_SCROLL_LENGTH") % _compute_score()
		_score_label.pivot_offset = Vector2(_score_label.size.x, _score_label.size.y * 0.5)
		var bump := _score_bump / 0.3
		_score_label.scale = Vector2.ONE * (1.0 + 0.5 * bump * bump)
		_score_label.add_theme_color_override(&"font_color", MinigameUi.WHITE.lerp(Color("ffe066"), bump))
		_score_label.visible = state not in [State.ENDING, State.RESULTS]
	if _control_hint != null:
		_control_hint.visible = state in [State.COUNTDOWN, State.PLAYING]
		if ink_state == Ink.STOP:
			_control_hint.text = tr("CAMP_PLAY_INK_WAIT")
		elif ink_state == Ink.PASSING:
			_control_hint.text = tr("CAMP_PLAY_INK_CLEAR")
		else:
			_control_hint.text = tr("CAMP_PLAY_SCROLL_KEYS" if controls.mode == "keyboard" else "CAMP_PLAY_SCROLL_PAD" if controls.mode == "pad" else "CAMP_PLAY_SCROLL_TOUCH")


func _add_floater(text: String, at: Vector2, color: Color) -> void:
	_floaters.append({"text": text, "pos": at, "color": color, "age": 0.0})


func _update_floaters(delta: float) -> void:
	for f: Dictionary in _floaters:
		f["age"] = float(f["age"]) + delta
		f["pos"] = (f["pos"] as Vector2) + Vector2(0, -14.0 * delta)
	_floaters = _floaters.filter(func(f: Dictionary) -> bool: return float(f["age"]) < 0.9)


func _show_hint() -> bool:
	if state == State.COUNTDOWN:
		return true
	if state != State.PLAYING or ink_state != Ink.NONE:
		return false
	return swipe_count < _cfg.hint_swipes_to_hide or _idle_time >= _cfg.hint_idle_sec


func _blot_screen_y(blot_at: float) -> float:
	return _bite_y + pulled_px - blot_at


# --- 繪圖 ---

func _draw() -> void:
	var screen := SafeArea.get_screen_size()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	CampWorkshopArt.background(self, "scriptorium", Rect2(Vector2.ZERO, screen))
	_draw_paper()
	_draw_rules(_paper_rect, screen)

	for i in range(next_blot, blots.size()):
		var y := _blot_screen_y(blots[i])
		if y < _roll_y + 6.0:
			break
		_draw_blot(Vector2(_paper_rect.get_center().x, y), i)
	for i in range(maxi(0, next_blot - 4), next_blot):
		var y := _blot_screen_y(blots[i])
		if y <= screen.y + 10.0:
			_draw_blot(Vector2(_paper_rect.get_center().x, y), i)

	# 同一張原畫的捲曲紙頭蓋住接縫,不再以色塊畫木桿。
	CampWorkshopArt.fit(self, CampWorkshopArt.prop(7), Rect2(_paper_rect.position.x - 7.0, _roll_y - 21.0, _paper_rect.size.x + 14.0, 36.0))


## 紙纖維和葉飾與字跡使用同一個 pulled_px;只裁切畫面內的紋理,停手時完全停住。
func _draw_paper() -> void:
	var vellum := CampWorkshopArt.texture("vellum")
	var tile_height := _paper_rect.size.x
	var tile_y := _roll_y + fposmod(pulled_px, tile_height) - tile_height
	while tile_y < _paper_rect.end.y:
		var tile := Rect2(_paper_rect.position.x, tile_y, _paper_rect.size.x, tile_height)
		var visible_tile := tile.intersection(_paper_rect)
		if visible_tile.has_area():
			var source := Rect2(0.0, (visible_tile.position.y - tile_y) / tile_height * vellum.get_height(), vellum.get_width(), visible_tile.size.y / tile_height * vellum.get_height())
			draw_texture_rect_region(vellum, Rect2(visible_tile.position + Vector2(2.0, 1.0), visible_tile.size), source, Color(0.16, 0.10, 0.08, 0.28))
			draw_texture_rect_region(vellum, visible_tile, source)
		tile_y += tile_height


## 每條規條仍佔 cfg.rule_rows × LINE_GAP,與 rules_pulled() 的既有里程相同。
func _draw_rules(paper: Rect2, screen: Vector2) -> void:
	var font := _score_label.get_theme_font(&"font")
	var title_y := _bite_y + pulled_px + LINE_GAP
	if title_y < screen.y:
		_draw_paper_text(font, tr(_cfg.rules_title_key), Vector2(paper.position.x + 5.0, title_y + 10.0), paper.size.x - 10.0, Color("873b32"), true, 10)
		CampWorkshopArt.fit(self, CampWorkshopArt.prop(3), Rect2(paper.get_center().x - 7.0, title_y + 17.0, 14.0, 18.0))

	var span := maxi(3, _cfg.rule_rows) * LINE_GAP
	var first := maxi(1, floori((pulled_px + _bite_y - screen.y) / span))
	var last := ceili((pulled_px + _bite_y - _roll_y) / span)
	for number in range(first, last + 1):
		var top := _bite_y + pulled_px - number * span
		# 文字整行進入紙面後才落墨,避免在紙頭外露出半截字。
		if top < _roll_y + 7.0 or top > screen.y:
			continue
		_draw_paper_text(font, tr(_cfg.rule_label_key) % number, Vector2(paper.position.x + 6.0, top + 8.0), paper.size.x - 12.0, Color("965342"), true, 8)
		var vow := tr(VOW_KEYS[(number - 1) % VOW_KEYS.size()])
		var vow_size := 9
		while vow_size > 6 and font.get_string_size(vow, HORIZONTAL_ALIGNMENT_LEFT, -1.0, vow_size).x > paper.size.x - 12.0:
			vow_size -= 1
		draw_multiline_string(font, Vector2(paper.position.x + 6.0, top + 21.0), vow, HORIZONTAL_ALIGNMENT_CENTER, paper.size.x - 12.0, vow_size, 3, Color("65472f"), TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_GRAPHEME_BOUND)
		CampWorkshopArt.fit(self, CampWorkshopArt.prop(3), Rect2(paper.end.x - 13.0, top + span - 13.0, 8.0, 10.0), Color(0.88, 0.75, 0.63, 0.7))


func _draw_paper_text(font: Font, text: String, baseline: Vector2, width: float, color: Color, centered: bool, font_size: int = MinigameUi.FONT_S) -> void:
	if font == null or text.is_empty():
		return
	var align := HORIZONTAL_ALIGNMENT_CENTER if centered and width > 0.0 else HORIZONTAL_ALIGNMENT_LEFT
	while font_size > 7 and width > 0.0 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x > width:
		font_size -= 1
	draw_string(font, baseline, text, align, width if centered else -1.0, font_size, color)


func _draw_blot(center: Vector2, index: int) -> void:
	# 保留判定的墨漬高度;墨的尖瓣和飛濺來自原畫,不同墨漬只翻面及微轉。
	var size_px := Vector2(_cfg.ink_size * 1.8, _cfg.ink_size + 2.0)
	draw_set_transform(center, float(posmod(index, 3) - 1) * 0.08, Vector2(-1.0 if index % 2 else 1.0, 1.0))
	CampWorkshopArt.fit(self, CampWorkshopArt.prop(2), Rect2(-size_px * 0.5, size_px))
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_front() -> void:
	# 蠟印書籤標示咬住的高度,金毛原畫本身保留嘴巴和牙齒。
	for side: float in [-1.0, 1.0]:
		var at := Vector2(_paper_rect.get_center().x + side * (_paper_rect.size.x * 0.5 + 3.0), _bite_y)
		CampWorkshopArt.fit(_front, CampWorkshopArt.prop(3), Rect2(at - Vector2(3.0, 4.0), Vector2(6.0, 8.0)), Color(1.0, 0.9, 0.74, 0.85))

	if state == State.PLAYING:
		_draw_ink_cue()
		_draw_speed_lines()
	if _ink_face_time > 0.0:
		var head := _goldie.position + Vector2(4, -10) * _cfg.goldie_scale * 0.5
		var fade := clampf(_ink_face_time / maxf(_cfg.ink_face_sec * 0.65, 0.001), 0.0, 1.0)
		var splash_size := Vector2(13.0, 10.0) * _cfg.goldie_scale * 0.5
		CampWorkshopArt.fit(_front, CampWorkshopArt.prop(2), Rect2(head - splash_size * 0.5, splash_size), Color(1, 1, 1, fade))
	if state == State.ENDING or state == State.RESULTS:
		_draw_tangle()
	if _show_hint():
		_draw_hint()
	_draw_popups()
	for f: Dictionary in _floaters:
		var alpha := 1.0 - float(f["age"]) / 0.9
		var font := _score_label.get_theme_font(&"font")
		var col := f["color"] as Color
		var text: String = f["text"]
		var pos := f["pos"] as Vector2
		_front.draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 1, Color(MinigameUi.INK, alpha))
		_front.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(col, alpha))


## 靜止環讀 _still_time;外圈金弧只顯示尚餘的完美反應窗口,不預先宣稱得獎。
func _draw_ink_cue() -> void:
	var distance := next_ink_stop_at() - pulled_px
	if ink_state == Ink.NONE:
		if distance > _cfg.ink_warn_px:
			return
		var near := 1.0 - clampf(distance / maxf(_cfg.ink_warn_px, 0.001), 0.0, 1.0)
		var size_px := Vector2.ONE * lerpf(13.0, 21.0, near)
		var cue := Vector2(_paper_rect.end.x + 15.0, _bite_y - 24.0)
		CampWorkshopArt.fit(_front, CampWorkshopArt.prop(5), Rect2(cue - size_px * 0.5, size_px), Color(1, 1, 1, lerpf(0.4, 1.0, near)))
		return

	var palm := Vector2(_paper_rect.get_center().x, _swipe_zone.position.y + 32.0)
	var passing := ink_state == Ink.PASSING
	var pass_ratio := clampf(_pass_t / maxf(_cfg.ink_pass_sec, 0.001), 0.0, 1.0) if passing else 0.0
	var alpha := 1.0 - pass_ratio
	var progress := 1.0 if passing else clampf(_still_time / maxf(_cfg.ink_still_sec, 0.001), 0.0, 1.0)
	var delay := maxf(0.0, _stop_elapsed - _still_time)
	var precise := not _stop_mistake and delay <= _cfg.perfect_window_sec
	# 將皮革原畫裁成圓章,不把素材方形底色蓋在紙上。
	var rim := PackedVector2Array()
	var uv := PackedVector2Array()
	for segment in 48:
		var direction := Vector2.from_angle(float(segment) / 48.0 * TAU)
		rim.append(palm + direction * 22.0)
		uv.append(Vector2.ONE * 0.5 + direction * 0.5)
	_front.draw_polygon(rim, PackedColorArray([Color(1, 1, 1, alpha)]), uv, CampWorkshopArt.texture("medal"))
	var ring_color := Color("f5dc8d") if precise else Color("c9d3cb")
	_front.draw_arc(palm, 19.0, -PI * 0.5, -PI * 0.5 + TAU * progress, 48, Color(ring_color, alpha), 1.6, true)
	if precise and not passing:
		var allowance := 1.0 - clampf(delay / maxf(_cfg.perfect_window_sec, 0.001), 0.0, 1.0)
		_front.draw_arc(palm, 23.0, -PI * 0.5, -PI * 0.5 + TAU * allowance, 48, Color(0.95, 0.74, 0.33, 0.8), 1.0, true)
	var lift := Vector2(0.0, -pass_ratio * 8.0)
	CampWorkshopArt.fit(_front, CampWorkshopArt.prop(5), Rect2(palm + lift - Vector2(14, 16), Vector2(28, 32)), Color(1, 1, 1, alpha))
	if passing:
		var resume_at := palm + Vector2(0, 14.0 + pass_ratio * 10.0)
		CampWorkshopArt.fit(_front, CampWorkshopArt.prop(4), Rect2(resume_at - Vector2(9, 10), Vector2(18, 20)), Color(1, 1, 1, pass_ratio))


## 四道原畫紙帶逐步收緊;最後一圈交疊後,紅結卷軸彈出,不遮金毛的臉。
func _draw_tangle() -> void:
	var t := clampf(_anim_time / 0.8, 0.0, 1.0) if state == State.ENDING else 1.0
	var center := _goldie.position
	var s := _cfg.goldie_scale
	var tail_from := center + Vector2(10, 7) * s
	var tail_to := Vector2(_paper_rect.get_center().x, _bite_y + 20)
	var tail := tail_to - tail_from
	_front.draw_set_transform((tail_from + tail_to) * 0.5, tail.angle())
	_front.draw_texture_rect(CampWorkshopArt.prop(7), Rect2(-tail.length() * 0.5, -5.0, tail.length(), 10.0), false)
	var settled := clampf((t - 0.72) / 0.28, 0.0, 1.0)
	var bands: Array[Vector2] = [Vector2(7, 0.24), Vector2(3, -0.18), Vector2(0, 0.11), Vector2(4, -0.06)]
	for i in bands.size():
		var winding := clampf(t * 5.0 - i, 0.0, 1.0)
		if winding <= 0.0:
			continue
		var width := lerpf(29.0, 22.0, winding) * s
		_front.draw_set_transform(center + Vector2(0, bands[i].x * s), _goldie.rotation + bands[i].y * (2.0 - winding))
		_front.draw_texture_rect(CampWorkshopArt.prop(7), Rect2(-width * 0.5, -5.0 * s, width, 10.0 * s), false, Color(1, 1, 1, winding * (1.0 - settled)))
	if settled > 0.0:
		var pop := 1.0 + sin(settled * PI) * 0.12
		_front.draw_set_transform(center + Vector2(0, 5.0 * s), _goldie.rotation, Vector2.ONE * pop)
		CampWorkshopArt.fit(_front, CampWorkshopArt.prop(6), Rect2(Vector2(-15, -7) * s, Vector2(30, 15) * s), Color(1, 1, 1, settled))
	_front.draw_set_transform_matrix(Transform2D.IDENTITY)


## 紙邊的弧形氣流跟著實際拉出距離前進,靜止時不自行滑走。
func _draw_speed_lines() -> void:
	var span := _cfg.speed_lines_full_speed - _cfg.speed_lines_min_speed
	var amount := clampf((_pull_speed - _cfg.speed_lines_min_speed) / maxf(span, 1.0), 0.0, 1.0)
	if amount <= 0.0 or ink_state != Ink.NONE:
		return
	var top := _bite_y + 8.0
	var height := maxf(40.0, _swipe_zone.end.y - top)
	for side: float in [-1.0, 1.0]:
		for i in _cfg.speed_line_count:
			var x := _paper_rect.get_center().x + side * (_paper_rect.size.x * 0.5 + 5.0 + i % 3 * 4.0)
			var y := top + fposmod(pulled_px + i * 37.0 + side * 13.0, height)
			var length := minf(6.0 + 13.0 * amount, _swipe_zone.end.y - y)
			var stroke := PackedVector2Array([Vector2(x + side * 1.5, y), Vector2(x, y + length * 0.5), Vector2(x + side, y + length)])
			_front.draw_polyline(stroke, Color(1.0, 0.90, 0.68, 0.15 + 0.35 * amount), 0.8, true)


## 已判定的完美／好停手落在原畫紙帶上,封蠟只在真正完美時出現。
func _draw_popups() -> void:
	var font := _score_label.get_theme_font(&"font")
	for p: Dictionary in _popups:
		var age := float(p["age"])
		var big: bool = p["big"]
		var pop := clampf(age / 0.12, 0.0, 1.0)
		var alpha := clampf((0.8 - age) / 0.25, 0.0, 1.0)
		var text: String = p["text"]
		var size_px := Vector2(76, 36)
		var at := Vector2(SafeArea.get_safe_rect().get_center().x, _swipe_zone.position.y + 85.0 - age * 12.0)
		_front.draw_set_transform(at, 0.0, Vector2.ONE * (0.88 + 0.12 * pop))
		CampWorkshopArt.fit(_front, CampWorkshopArt.prop(7), Rect2(-size_px * 0.5, size_px), Color(1, 1, 1, alpha))
		if big:
			CampWorkshopArt.fit(_front, CampWorkshopArt.prop(3), Rect2(-39, -16, 17, 22), Color(1, 1, 1, alpha))
		var font_size := 13 if big else 11
		var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		_front.draw_string(font, Vector2(-text_width * 0.5 + 2.0, 4.0), text, HORIZONTAL_ALIGNMENT_CENTER, text_width, font_size, Color(0.40, 0.20, 0.12, alpha))
		_front.draw_set_transform_matrix(Transform2D.IDENTITY)


## 繪本指爪直接示範拉紙的方向;兩次手勢後退場,閒置後依原規則重現。
func _draw_hint() -> void:
	var zone := _swipe_zone
	var x := _paper_rect.get_center().x + 4.0
	var t := fposmod(_anim_time, 1.15) / 1.15
	var travel := minf(65.0, zone.size.y - 60.0)
	var down := t < 0.72
	var progress := smoothstep(0.0, 0.72, t) if down else 1.0
	var alpha := 1.0 if down else 1.0 - (t - 0.72) / 0.28
	var tip := Vector2(x, zone.position.y + 23.0 + travel * progress)
	if down:
		var start := Vector2(x, zone.position.y + 15.0)
		_front.draw_polyline(PackedVector2Array([start, start.lerp(tip, 0.5) + Vector2(-2.0, 0.0), tip]), Color(1.0, 0.92, 0.70, 0.28), 1.5, true)
	CampWorkshopArt.fit(_front, CampWorkshopArt.prop(4), Rect2(tip - Vector2(13.0, 24.0), Vector2(26.0, 28.0)), Color(1, 1, 1, alpha))
