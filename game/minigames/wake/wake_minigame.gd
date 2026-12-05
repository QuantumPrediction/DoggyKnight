class_name WakeMinigame
extends MinigameBase
## 小遊戲「叫醒騎士」(v2.6 DV3):第二、三章的營地和「拉扯王室卷軸」輪流出現。
##
## 圓桌旁坐著三位中了午睡咒、一直打瞌睡的騎士(頭上冒 Zzz、鼻子吹泡泡)。
## 跟著節拍,有圈圈從大縮小、縮到某位騎士頭上的那一刻,點他那一欄(騎士本人或下面的按鈕墊都可以),
## 騎士就會跳起來醒一下:「完美!」或「好!」。太早點或沒點到,他就繼續呼嚕。
## 速度越來越快,後半段偶爾有半拍。
##
## 分數:點數 ÷ 這一局最多能拿的點數 × 100(0 至 100 分);評價與獎勵和其他小遊戲一樣(MinigameGrading)。
## 只用觸控(點一下);直向 180×320 起,依 SafeArea 排版,按鈕墊避開底部的系統手勢區。
## 繪本大廳、三組睡醒肖像及各自的鈴沿用同一組節奏判定。測試可用 tap_lane()、step() 推進。

enum Hit { NONE, PERFECT, GOOD, MISS }

## Presentation timings and pitches never change note windows, scoring, or wake duration.
const BELL_PITCHES: PackedFloat32Array = [0.78, 1.0, 1.24]
const WAKE_RISE_SEC: float = 0.23
const SLEEP_SETTLE_SEC: float = 0.18

## 譜面:{"time": 開始後幾秒, "lane": 第幾欄, "result": Hit}
var notes: Array[Dictionary] = []
## 每一拍的時間(開始後幾秒)。
var beats: PackedFloat32Array = []
var points: int = 0
var max_points: int = 1
var perfects: int = 0
var goods: int = 0
var misses: int = 0
## 沒有音符時亂點的次數(會打斷連擊)。
var stray_taps: int = 0
var combo: int = 0
var best_combo: int = 0

var _cfg: WakeMinigameConfig
var _rng := RandomNumberGenerator.new()
var _fx_layer: Node2D
var _score_label: Label
var _combo_label: Label
var _hint_label: Label
var _anim_time: float = 0.0
var _next_beat: int = 0
var _beat_pulse: float = 0.0
## Gameplay awake remains separate from the time-driven 0/1/2 sleep/stir/awake portrait.
var _knights: Array[Dictionary] = []
## 頭上跳出的字:{"text", "lane", "age", "color", "big"}
var _popups: Array[Dictionary] = []
var _score_bump: float = 0.0
var _ending_cheer: bool = false
# 版面(畫面邏輯像素)
var _lane_x: PackedFloat32Array = []
var _head_y: float = 160.0
var _table_y: float = 170.0
var _pad_y: float = 260.0
var _zone: Rect2 = Rect2()


func _on_build() -> void:
	_cfg = config as WakeMinigameConfig
	if _cfg == null:
		_cfg = WakeMinigameConfig.new()
		_cfg.grading = config.grading
		config = _cfg
	if _cfg.minigame_id == &"":
		_cfg.minigame_id = &"wake"
	_fx_layer = Node2D.new()
	_fx_layer.name = "Fx"
	add_child(_fx_layer)
	_score_label = MinigameUi.make_label("", MinigameUi.FONT_S)
	_score_label.name = "Score"
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_score_label)
	_combo_label = MinigameUi.make_label("", MinigameUi.FONT_S, Color("ffe066"))
	_combo_label.name = "Combo"
	_combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(_combo_label)
	_hint_label = MinigameUi.make_label(tr("MINIGAME_WAKE_HINT"), MinigameUi.FONT_S)
	_hint_label.name = "Hint"
	CampPlayRibbon.style_hint(_hint_label)
	add_child(_hint_label)


func _on_layout() -> void:
	var safe := SafeArea.get_safe_rect()
	var lanes := maxi(_cfg.lane_count, 1)
	_lane_x.resize(lanes)
	for i in lanes:
		_lane_x[i] = roundf(safe.position.x + safe.size.x * (i + 0.5) / lanes)
	_pad_y = roundf(safe.end.y - _cfg.pad_bottom_margin - _cfg.pad_height)
	# 圓桌在畫面中間偏下;騎士的頭靠在桌面上
	_table_y = roundf(lerpf(safe.position.y + 60.0, _pad_y, 0.55))
	# 頭的下緣(頭的中心下面 6 格 × knight_scale)剛好靠在桌面上
	_head_y = _table_y - 6.0 - 6.0 * maxf(_cfg.knight_scale, 1.0)
	_zone = Rect2(safe.position.x, safe.position.y + 24.0, safe.size.x, _pad_y + _cfg.pad_height - safe.position.y - 24.0)
	_score_label.size = Vector2(70, 12)
	_score_label.position = Vector2(safe.end.x - 74.0, safe.position.y + 46.0)
	_combo_label.size = Vector2(80, 12)
	_combo_label.position = Vector2(safe.position.x + 4.0, safe.position.y + 46.0)
	_hint_label.size = Vector2(safe.size.x - 8.0, 14.0)
	_hint_label.position = Vector2(safe.position.x + 4.0, _pad_y - 20.0)


func _on_reset() -> void:
	_rng.seed = _cfg.rng_seed if _cfg.rng_seed != 0 else int(Time.get_ticks_usec())
	var chart := build_chart(_cfg, _rng)
	beats = chart["beats"]
	notes.assign(chart["notes"])
	max_points = max_points_for(notes.size(), _cfg)
	points = 0
	perfects = 0
	goods = 0
	misses = 0
	stray_taps = 0
	combo = 0
	best_combo = 0
	_anim_time = 0.0
	_score_bump = 0.0
	_next_beat = 0
	_beat_pulse = 0.0
	_popups.clear()
	_ending_cheer = false
	_knights.clear()
	for i in maxi(_cfg.lane_count, 1):
		_knights.append({"awake": 0.0, "snore": 0.0, "pad": 0.0, "cheer": false,
			"pose": 0.0, "wake_from": 0.0, "wake_age": 99.0, "bell_age": 99.0,
			"judge_age": 99.0, "last_hit": Hit.NONE, "combo_glow": 0.0})
	_update_labels()


## 產生譜面:{"beats": PackedFloat32Array, "notes": Array[Dictionary]}。同一個種子產生同一份譜面。
static func build_chart(cfg: WakeMinigameConfig, rng: RandomNumberGenerator) -> Dictionary:
	var beat_times := PackedFloat32Array()
	var t := cfg.first_beat_sec
	var last := cfg.duration_sec - cfg.last_note_margin_sec
	while t <= last:
		beat_times.append(t)
		var bpm := lerpf(cfg.bpm_start, cfg.bpm_end, clampf(t / maxf(cfg.duration_sec, 0.01), 0.0, 1.0))
		t += 60.0 / maxf(bpm, 20.0)
	var lanes := maxi(cfg.lane_count, 1)
	var result: Array[Dictionary] = []
	var last_lane := -1
	var same_run := 0
	var rested := false
	for i in beat_times.size():
		var beat := beat_times[i]
		if i > 0 and not rested and rng.randf() < cfg.rest_chance:
			rested = true
			continue
		rested = false
		var lane := rng.randi_range(0, lanes - 1)
		if lanes > 1:
			var want_same := last_lane >= 0 and same_run < 1 and rng.randf() < cfg.same_lane_chance
			if want_same:
				lane = last_lane
			else:
				while lane == last_lane:
					lane = rng.randi_range(0, lanes - 1)
		same_run = same_run + 1 if lane == last_lane else 0
		last_lane = lane
		result.append({"time": beat, "lane": lane, "result": Hit.NONE})
		# 後半段偶爾多一個半拍(叫另一位騎士)
		if i + 1 < beat_times.size() and beat / maxf(cfg.duration_sec, 0.01) >= cfg.offbeat_from_ratio \
				and rng.randf() < cfg.offbeat_chance:
			var half := (beat + beat_times[i + 1]) * 0.5
			var other := (lane + rng.randi_range(1, maxi(lanes - 1, 1))) % lanes
			result.append({"time": half, "lane": other, "result": Hit.NONE})
			last_lane = other
			same_run = 0
	return {"beats": beat_times, "notes": result}


## 全部「完美!」而且一直連擊時的點數。
static func max_points_for(note_count: int, cfg: WakeMinigameConfig) -> int:
	var bonus := (note_count / cfg.combo_step) * cfg.combo_bonus if cfg.combo_step > 0 else 0
	return maxi(1, note_count * cfg.perfect_points + bonus)


## 點了第 lane 欄(騎士或按鈕墊)。傳回判定;沒有音符可以判定時傳回 Hit.NONE(算亂點,打斷連擊)。
## 只在遊戲中有效。測試與截圖腳本也用這個方法。
func tap_lane(lane: int) -> Hit:
	if state != State.PLAYING or lane < 0 or lane >= _knights.size():
		return Hit.NONE
	_knights[lane]["pad"] = 1.0
	_knights[lane]["bell_age"] = 0.0
	# A separate chime is not swallowed by the quiet metronome on the same beat.
	Sfx.play(&"star", -9.0, BELL_PITCHES[lane % BELL_PITCHES.size()])
	var now := play_elapsed
	var target := -1
	for i in notes.size():
		var n := notes[i]
		if int(n["result"]) != Hit.NONE or int(n["lane"]) != lane:
			continue
		var dt := now - float(n["time"])
		if dt > _cfg.good_window_sec:
			continue
		if -dt <= _cfg.early_miss_window_sec:
			target = i
		break
	if target < 0:
		stray_taps += 1
		combo = 0
		_knights[lane]["snore"] = 0.4
		_feedback(lane, _timing_key(lane, now), Color("c6d9ee"))
		_update_labels()
		return Hit.NONE
	var note := notes[target]
	var off := absf(now - float(note["time"]))
	var hit := Hit.PERFECT if off <= _cfg.perfect_window_sec else (Hit.GOOD if off <= _cfg.good_window_sec else Hit.MISS)
	_judge(target, hit)
	return hit


## v2.7:自動試玩(MinigameBase.bot_step):音符一到就點那一欄(和整合試玩機器人一樣,幾乎全部「完美!」)。
func bot_step(_delta: float) -> void:
	if state != State.PLAYING:
		return
	for n: Dictionary in notes:
		if int(n["result"]) == Hit.NONE and play_elapsed >= float(n["time"]) - 0.02:
			tap_lane(int(n["lane"]))


## 第 lane 欄的音符中,還沒判定、最早的那一個的時間;沒有時傳回 -1。
func next_note_time(lane: int) -> float:
	for n: Dictionary in notes:
		if int(n["lane"]) == lane and int(n["result"]) == Hit.NONE:
			return float(n["time"])
	return -1.0


## 畫面上的 x 是第幾欄。
func lane_at(x: float) -> int:
	var safe := SafeArea.get_safe_rect()
	var lanes := maxi(_cfg.lane_count, 1)
	return clampi(int((x - safe.position.x) / maxf(safe.size.x / lanes, 1.0)), 0, lanes - 1)


## 第 lane 欄的按鈕墊(畫面邏輯像素)。
func pad_rect(lane: int) -> Rect2:
	var safe := SafeArea.get_safe_rect()
	var w := safe.size.x / maxi(_cfg.lane_count, 1)
	return Rect2(roundf(safe.position.x + w * lane + 3.0), _pad_y, roundf(w - 6.0), _cfg.pad_height)


## 可以點的範圍(整個遊戲區,扣掉上面的計時條)。
func touch_zone() -> Rect2:
	return _zone


## 第 lane 位騎士頭的中心(畫面邏輯像素)。
func knight_head(lane: int) -> Vector2:
	return Vector2(_lane_x[lane], _head_y)


func is_knight_awake(lane: int) -> bool:
	return lane >= 0 and lane < _knights.size() and (float(_knights[lane]["awake"]) > 0.0 or bool(_knights[lane]["cheer"]))


## Continuous portrait pose, also useful to inspect the same moments in rendered captures.
func knight_pose(lane: int) -> float:
	return float(_knights[lane]["pose"]) if lane >= 0 and lane < _knights.size() else 0.0


func _timing_key(lane: int, now: float) -> String:
	var closest := INF
	var offset := 0.0
	for n: Dictionary in notes:
		if int(n["lane"]) != lane:
			continue
		var distance := now - float(n["time"])
		if absf(distance) < closest:
			closest = absf(distance)
			offset = distance
	return "CAMP_WORK_EARLY" if offset < 0.0 else "CAMP_WORK_LATE"


func _feedback(lane: int, key: String, color: Color, big := false, detail := "") -> void:
	# One message per guest remains readable even when a player repeatedly taps.
	_popups = _popups.filter(func(p: Dictionary) -> bool: return int(p["lane"]) != lane)
	_popups.append({"text": tr(key), "lane": lane, "age": 0.0, "color": color, "big": big, "detail": detail})


func _judge(index: int, hit: Hit) -> void:
	var note := notes[index]
	note["result"] = hit
	var lane := int(note["lane"])
	var head := knight_head(lane)
	_knights[lane]["last_hit"] = hit
	_knights[lane]["judge_age"] = 0.0
	var timing := "CAMP_WORK_EARLY" if play_elapsed < float(note["time"]) else "CAMP_WORK_LATE"
	if hit == Hit.MISS:
		misses += 1
		combo = 0
		_knights[lane]["snore"] = 0.6
		_feedback(lane, timing, Color("c6d9ee"))
		_update_labels()
		return
	combo += 1
	best_combo = maxi(best_combo, combo)
	if hit == Hit.PERFECT:
		perfects += 1
		points += _cfg.perfect_points
		Sfx.play(_cfg.perfect_sfx, -3.0)
		_feedback(lane, "MINIGAME_PERFECT", Color("ffe6a1"), true)
	else:
		goods += 1
		points += _cfg.good_points
		Sfx.play(_cfg.good_sfx, -3.0)
		_feedback(lane, "MINIGAME_GOOD", Color("d0ecab"), false, tr(timing))
	if _cfg.combo_step > 0 and combo % _cfg.combo_step == 0:
		points += _cfg.combo_bonus
		_knights[lane]["combo_glow"] = 0.65
	_knights[lane]["wake_from"] = float(_knights[lane]["pose"])
	_knights[lane]["wake_age"] = 0.0
	_knights[lane]["awake"] = _cfg.wake_sec
	_score_bump = 0.3
	Haptics.play(&"light")
	_spawn_fx(_cfg.wake_fx, head + Vector2(0, -10))
	_update_labels()


func _compute_score() -> int:
	return clampi(roundi(100.0 * points / maxf(max_points, 1)), 0, 100)


func _format_score(value: int) -> String:
	return tr("MINIGAME_WAKE_SCORE") % value


func _go_text() -> String:
	return tr("MINIGAME_WAKE_GO")


func _result_extra_lines() -> PackedStringArray:
	return PackedStringArray([tr("MINIGAME_WAKE_RESULT") % [perfects, best_combo]])


func _results_top_min() -> float:
	return SafeArea.get_safe_rect().position.y + 78.0


func _countdown_center() -> Vector2:
	var safe := SafeArea.get_safe_rect()
	return Vector2(safe.get_center().x, roundf(lerpf(safe.position.y + 30.0, _head_y - 20.0, 0.5)))


func _on_play_input(event: InputEvent) -> bool:
	var lane := CampPlayControls.wake_lane(event)
	if lane >= 0:
		tap_lane(lane)
		return true
	var touch := event as InputEventScreenTouch
	if touch == null or not touch.pressed or not _zone.has_point(touch.position):
		return false
	tap_lane(lane_at(touch.position.x))
	return true


func _on_countdown_process(delta: float) -> void:
	_tick(delta)


func _on_play_process(delta: float) -> void:
	# 節拍:每一拍閃一下、輕輕「嗒」一聲
	while _next_beat < beats.size() and play_elapsed >= beats[_next_beat]:
		_next_beat += 1
		_beat_pulse = 1.0
		if _cfg.beat_sfx != &"":
			Sfx.play(_cfg.beat_sfx, _cfg.beat_volume_db)
	# 圈圈過了還沒點:沒叫醒
	for i in notes.size():
		var n := notes[i]
		if int(n["result"]) == Hit.NONE and play_elapsed - float(n["time"]) > _cfg.good_window_sec:
			_judge(i, Hit.MISS)
	_tick(delta)


func _on_ending_process(delta: float) -> void:
	_tick(delta)


func _on_results_process(delta: float) -> void:
	_tick(delta)


func _on_play_ended(_final_score: int, final_grade: int) -> void:
	# 評價 2 以上:大家都醒來歡呼「汪!」;不然大家又睡著了。
	_ending_cheer = final_grade >= 2
	for i in _knights.size():
		_knights[i]["cheer"] = _ending_cheer
		_knights[i]["awake"] = 0.0
		if _ending_cheer:
			_popups.append({"text": tr("MINIGAME_WAKE_CHEER"), "lane": i, "age": -0.12 * i, "color": MinigameUi.WHITE, "big": false})
			_spawn_fx(_cfg.wake_fx, knight_head(i) + Vector2(0, -10))
	if _ending_cheer:
		Sfx.play(_cfg.cheer_sfx)


func _tick(delta: float) -> void:
	_anim_time += delta
	_beat_pulse = maxf(0.0, _beat_pulse - delta * 4.0)
	_score_bump = maxf(0.0, _score_bump - delta)
	for k: Dictionary in _knights:
		k["awake"] = maxf(0.0, float(k["awake"]) - delta)
		k["snore"] = maxf(0.0, float(k["snore"]) - delta)
		k["pad"] = maxf(0.0, float(k["pad"]) - delta * 5.0)
		k["bell_age"] = float(k["bell_age"]) + delta
		k["judge_age"] = float(k["judge_age"]) + delta
		k["wake_age"] = float(k["wake_age"]) + delta
		k["combo_glow"] = maxf(0.0, float(k["combo_glow"]) - delta)
		if bool(k["cheer"]):
			k["pose"] = move_toward(float(k["pose"]), 2.0, delta * 8.0)
		else:
			var age := float(k["wake_age"])
			var rise := minf(WAKE_RISE_SEC, _cfg.wake_sec * 0.4)
			if age < rise:
				k["pose"] = lerpf(float(k["wake_from"]), 2.0, smoothstep(0.0, rise, age))
			elif age < _cfg.wake_sec * 0.7:
				k["pose"] = 2.0
			elif age < _cfg.wake_sec:
				k["pose"] = lerpf(2.0, 1.0, smoothstep(_cfg.wake_sec * 0.7, _cfg.wake_sec, age))
			else:
				k["pose"] = 1.0 - smoothstep(_cfg.wake_sec, _cfg.wake_sec + SLEEP_SETTLE_SEC, age)
	for p: Dictionary in _popups:
		p["age"] = float(p["age"]) + delta
	_popups = _popups.filter(func(p: Dictionary) -> bool: return float(p["age"]) < 0.8)
	_hint_label.visible = state == State.COUNTDOWN or (state == State.PLAYING and play_elapsed < _cfg.hint_play_sec)
	_hint_label.text = tr("CAMP_PLAY_WAKE_KEYS" if controls.mode == "keyboard" else "CAMP_PLAY_WAKE_PAD" if controls.mode == "pad" else "MINIGAME_WAKE_HINT")
	_update_labels()


func _update_labels() -> void:
	if _score_label == null:
		return
	_score_label.text = tr("MINIGAME_WAKE_SCORE") % _compute_score()
	_score_label.pivot_offset = Vector2(_score_label.size.x, _score_label.size.y * 0.5)
	var bump := _score_bump / 0.3
	_score_label.scale = Vector2.ONE * (1.0 + 0.18 * bump * bump)
	_score_label.visible = state != State.RESULTS
	_combo_label.text = tr("MINIGAME_WAKE_COMBO") % combo
	_combo_label.visible = combo >= 2 and state == State.PLAYING


func _spawn_fx(scene: PackedScene, at: Vector2) -> void:
	if scene == null or _fx_layer == null:
		return
	var fx := scene.instantiate()
	if fx is Node2D:
		(fx as Node2D).position = at.round()
	_fx_layer.add_child(fx)


# --- 繪圖 ---

func _draw() -> void:
	if _cfg == null or _knights.is_empty():
		return
	var screen := SafeArea.get_screen_size()
	_draw_hall(screen)
	if state == State.RESULTS:
		_draw_result_company()
		return
	for i in _knights.size():
		_draw_knight(i)
	_draw_table(screen)
	_draw_rings()
	_draw_judgment_echoes()
	_draw_pads()
	_draw_popups()
	if state == State.COUNTDOWN:
		_draw_hint()


func _draw_result_company() -> void:
	# The same three guests gather above the report; its controls remain unobscured.
	var safe := SafeArea.get_safe_rect()
	var panel := _results_panel_rect()
	var side := minf(54.0, safe.size.x / _knights.size() - 4.0)
	var top := maxf(safe.position.y + 4.0, panel.position.y - side - 9.0)
	for i in _knights.size():
		var bob := sin(_anim_time * 2.2 + i * 0.7) * (0.8 if _ending_cheer else 0.3)
		_draw_shadow(Vector2(_lane_x[i], top + side), side * 0.43, 0.22)
		_draw_portrait(i, knight_pose(i), Rect2(_lane_x[i] - side * 0.5, top + bob, side, side))


## 城堡大廳:石牆、拱窗(月亮)、兩面圓桌旗、燭台。
func _draw_hall(screen: Vector2) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	CampWorkshopArt.background(self, "hall", Rect2(Vector2.ZERO, screen))
	draw_rect(Rect2(0, 0, screen.x, 23), Color(0.04, 0.09, 0.08, 0.72))


func _draw_table(_screen: Vector2) -> void:
	var safe := SafeArea.get_safe_rect()
	var table := CampWorkshopArt.prop(0)
	var width := safe.size.x + 12.0
	var height := width * table.get_height() / table.get_width()
	_draw_shadow(Vector2(safe.get_center().x, _table_y + height - 1.0), width * 0.46, 0.26)
	CampWorkshopArt.fit(self, table, Rect2(safe.position.x - 6.0, _table_y + 1.0, width, height))
	# The painted flames breathe between notes and brighten on the actual metronome.
	for i in range(1, _lane_x.size()):
		var candle := Vector2((_lane_x[i - 1] + _lane_x[i]) * 0.5, _table_y + 7.0)
		var flicker := 0.5 + 0.5 * sin(_anim_time * 5.0 + i * 1.8)
		var flame := candle + Vector2(-1.0, -20.0)
		for halo in range(3, 0, -1):
			draw_circle(flame, (3.3 + _beat_pulse * 2.1 + flicker * 0.35) * halo,
				Color(1.0, 0.67, 0.27, (0.025 + _beat_pulse * 0.025) / halo))
		var extent := Vector2(17.0, 23.0 + _beat_pulse * 1.5 + flicker * 0.35)
		CampWorkshopArt.fit(self, CampWorkshopArt.prop(1), Rect2(candle - Vector2(extent.x * 0.5, extent.y), extent))


func _draw_shadow(at: Vector2, radius: float, alpha: float) -> void:
	draw_set_transform(at, 0.0, Vector2(1.0, 0.16))
	draw_circle(Vector2.ZERO, radius, Color(0.04, 0.025, 0.02, alpha))
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_portrait(lane: int, pose: float, rect: Rect2, tint := Color.WHITE) -> void:
	var lower := clampi(floori(pose), 0, 2)
	var fraction := clampf(pose - lower, 0.0, 1.0)
	CampWorkshopArt.fit(self, CampWorkshopArt.portrait(lane % 3, lower), rect, Color(tint, 1.0 - fraction))
	if fraction > 0.001 and lower < 2:
		CampWorkshopArt.fit(self, CampWorkshopArt.portrait(lane % 3, lower + 1), rect, Color(tint, fraction))


## 一位騎士:盔甲肩膀、狗頭(毛色各不同)、頭盔與羽飾。睡著時頭低低、閉眼、鼻子吹泡泡、冒 Zzz;
## 醒著時跳起來、眼睛圓圓、耳朵豎起。
func _draw_knight(lane: int) -> void:
	var k := _knights[lane]
	var base := knight_head(lane)
	var pose := knight_pose(lane)
	var sleeping := 1.0 - clampf(pose, 0.0, 1.0)
	var breathe := sin(_anim_time * 1.8 + lane * 1.1) * 0.8 * sleeping
	var lift := breathe - pose * 1.2
	var snore := float(k["snore"])
	var sway := sin(snore * 24.0) * snore * 1.2
	var side := minf(SafeArea.get_safe_rect().size.x / _knights.size() - 2.0, 68.0)
	var rect := Rect2(base.x - side * 0.5 + sway, _table_y - side + 6.0 + lift, side, side)
	_draw_shadow(Vector2(base.x, _table_y + 3.0), side * 0.38, 0.2)
	_draw_portrait(lane, pose, rect, Color("dce2ef").lerp(Color.WHITE, pose * 0.5))
	if sleeping <= 0.001:
		return
	# The breath bubble and sleepy letters dissolve with the first stir, rather than popping off.
	var bubble := 1.8 + 1.8 * (0.5 + 0.5 * sin(_anim_time * 2.0 + lane * 1.7))
	var bpos := base + Vector2(5.0 + bubble + sway, 4.0 + lift)
	draw_circle(bpos, bubble, Color(0.75, 0.9, 1.0, 0.2 * sleeping))
	draw_arc(bpos, bubble, 0, TAU, 24, Color(0.9, 0.97, 1.0, 0.65 * sleeping), 0.6, true)
	draw_circle(bpos + Vector2(-0.8, -1.0), 0.5, Color(1, 1, 1, sleeping * 0.7))
	var font := _score_label.get_theme_font(&"font")
	for z in 2:
		var phase := fmod(_anim_time * 0.6 + z * 0.5 + lane * 0.21, 1.0)
		var zp := base + Vector2(12.0 + z * 3.0 + phase * 3.0, -12.0 - phase * 12.0)
		var alpha := sleeping * (1.0 - phase)
		draw_string_outline(font, zp, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, MinigameUi.FONT_S, 2, Color(MinigameUi.INK, 0.6 * alpha))
		draw_string(font, zp, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, MinigameUi.FONT_S, Color(1, 1, 1, 0.8 * alpha))


## 圈圈:音符前 approach_beats 拍出現,縮到騎士頭上時就是點的時候。
func _draw_rings() -> void:
	if state != State.PLAYING and state != State.COUNTDOWN and state != State.PAUSED:
		return
	for lane in _knights.size():
		# Only the nearest note in a lane has an approach ring; later notes cannot cover it.
		var p := _cue_progress(lane)
		if p < 0.0:
			continue
		var plume: Color = _cfg.plume_colors[lane % _cfg.plume_colors.size()] if not _cfg.plume_colors.is_empty() else Color.WHITE
		var center := knight_head(lane) + Vector2(0, -3)
		var target := _cfg.ring_end_radius
		var r := lerpf(_cfg.ring_start_radius, target, clampf(p, 0.0, 1.0))
		var alpha := clampf(p * 2.5, 0.0, 1.0)
		# 終點的淡圈(看得到圈圈要縮到哪裡)
		draw_arc(center, target, 0, TAU, 64, Color(1, 1, 1, 0.25 * alpha), 0.7, true)
		draw_arc(center, r + 0.7, 0, TAU, 64, Color(MinigameUi.INK, 0.65 * alpha), 1.2, true)
		draw_arc(center, r, 0, TAU, 64, Color(plume.lightened(0.4), alpha), 1.3, true)
		# Three small timing marks make the stationary target readable beyond its color.
		for marker in 3:
			var direction := Vector2.from_angle(-PI * 0.5 + marker * TAU / 3.0)
			draw_line(center + direction * (target - 1.0), center + direction * (target + 1.5), Color(1, 0.91, 0.72, alpha * 0.7), 0.8, true)
		if p >= 0.9:
			# An illuminated target signals the arrival without hiding a guest's face.
			var flash := clampf((p - 0.9) / 0.1, 0.0, 1.0)
			draw_arc(center, target, 0, TAU, 64, Color(1, 1, 0.9, 0.65 * flash), 1.8, true)


func _cue_progress(lane: int) -> float:
	if state != State.PLAYING and state != State.COUNTDOWN and state != State.PAUSED:
		return -1.0
	var time := next_note_time(lane)
	if time < 0.0:
		return -1.0
	var now := play_elapsed if state != State.COUNTDOWN else -countdown_left
	if now - time > _cfg.good_window_sec:
		return -1.0
	return 1.0 - (time - now) / _approach_sec(time)


func _draw_judgment_echoes() -> void:
	for lane in _knights.size():
		var k := _knights[lane]
		var age := float(k["judge_age"])
		var center := knight_head(lane) + Vector2(0, -3)
		if age < 0.42:
			var hit := int(k["last_hit"])
			var color := Color("ffe6a1") if hit == Hit.PERFECT else Color("c6e7b5") if hit == Hit.GOOD else Color("afc3df")
			var alpha := (1.0 - age / 0.42) * (0.8 if hit != Hit.MISS else 0.35)
			var radius := _cfg.ring_end_radius + age * 18.0
			# A missed beat breaks into arcs; a successful bell leaves a complete resonance.
			if hit == Hit.MISS:
				for arc in 3:
					draw_arc(center, radius, arc * TAU / 3.0, arc * TAU / 3.0 + 1.1, 20, Color(color, alpha), 0.8, true)
			else:
				draw_arc(center, radius, 0, TAU, 64, Color(color, alpha), 1.0, true)
		var glow := float(k["combo_glow"]) / 0.65
		if glow > 0.0:
			for star in 3:
				var at := center + Vector2.from_angle(-PI * 0.5 + (star - 1) * 0.72) * (25.0 + (1.0 - glow) * 9.0)
				var ray := 1.0 + glow * 1.5
				draw_line(at - Vector2(ray, 0), at + Vector2(ray, 0), Color(1, 0.87, 0.48, glow), 1.0, true)
				draw_line(at - Vector2(0, ray), at + Vector2(0, ray), Color(1, 0.95, 0.75, glow), 1.0, true)


func _approach_sec(note_time: float) -> float:
	var bpm := lerpf(_cfg.bpm_start, _cfg.bpm_end, clampf(note_time / maxf(_cfg.duration_sec, 0.01), 0.0, 1.0))
	return maxf(_cfg.approach_beats * 60.0 / maxf(bpm, 20.0), 0.2)


## 下面的三個按鈕墊(手指好按的地方;整欄都可以點)。
func _draw_pads() -> void:
	for i in _knights.size():
		var rect := pad_rect(i)
		var plume: Color = _cfg.plume_colors[i % _cfg.plume_colors.size()] if not _cfg.plume_colors.is_empty() else Color.WHITE
		var lit := float(_knights[i]["pad"])
		var age := float(_knights[i]["bell_age"])
		var c := rect.get_center() + Vector2(0, -2.0 + lit * 1.5)
		_draw_shadow(rect.get_center() + Vector2(0, 12), 15.0 - lit, 0.32)
		var cue := clampf(_cue_progress(i), 0.0, 1.0)
		if cue > 0.0:
			# The matching bell glows during its approach, so a player need not track two rows.
			draw_circle(c, 16.0, Color(plume.lightened(0.3), cue * 0.09))
			draw_arc(c, 18.0, -PI * 0.5, -PI * 0.5 + TAU * cue, 48, Color(plume.lightened(0.5), cue * 0.72), 0.8, true)
		if age < 0.55:
			draw_arc(c, 14.0 + age * 22.0, -PI * 0.85, PI * 0.1, 32, Color(1, 0.9, 0.64, (1.0 - age / 0.55) * 0.7), 0.9, true)
			draw_arc(c, 14.0 + age * 22.0, PI * 0.15, PI * 1.1, 32, Color(1, 0.9, 0.64, (1.0 - age / 0.55) * 0.7), 0.9, true)
		var angle := sin(age * 25.0) * exp(-age * 5.8) * 0.21
		draw_set_transform(c + Vector2(0, -10.0), angle, Vector2(1.0, 1.0 - lit * 0.07))
		CampWorkshopArt.fit(self, CampWorkshopArt.prop(8 + i % 3), Rect2(-18, -7, 36, 34))
		draw_set_transform_matrix(Transform2D.IDENTITY)
		if controls.mode != "touch":
			var key: String = ["J", "K", "L"][i % 3] if controls.mode == "keyboard" else ["←", "↓", "→"][i % 3]
			var font := _score_label.get_theme_font(&"font")
			draw_string_outline(font, rect.position + Vector2(2, 12), key, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, 2, Color("293444"))
			draw_string(font, rect.position + Vector2(2, 12), key, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("fff0cc"))


func _draw_popups() -> void:
	var font := _score_label.get_theme_font(&"font")
	for p: Dictionary in _popups:
		var age := float(p["age"])
		if age < 0.0:
			continue
		var big: bool = p["big"]
		var font_size := MinigameUi.FONT_S
		var pop := clampf(age / 0.12, 0.0, 1.0)
		var alpha := clampf((0.8 - age) / 0.25, 0.0, 1.0)
		var text: String = p["text"]
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var head := knight_head(int(p["lane"]))
		var safe := SafeArea.get_safe_rect()
		var s := (0.6 + 0.4 * pop) * (1.25 if big else 1.0)
		s = minf(s, (safe.size.x - 8.0) / maxf(width, 1.0))
		var half := width * s * 0.5
		var x := clampf(head.x, safe.position.x + half + 4.0, safe.end.x - half - 4.0)
		var y := maxf(safe.position.y + 70.0, head.y - 33.0 - age * 12.0)
		draw_set_transform(Vector2(x, y), 0.0, Vector2.ONE * s)
		draw_string_outline(font, Vector2(-width * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 4, Color(MinigameUi.INK, alpha))
		draw_string(font, Vector2(-width * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(p["color"] as Color, alpha))
		draw_set_transform_matrix(Transform2D.IDENTITY)
		var detail: String = p.get("detail", "")
		if not detail.is_empty():
			var detail_width := font.get_string_size(detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
			var detail_x := clampf(x - detail_width * 0.5, safe.position.x + 2.0, safe.end.x - detail_width - 2.0)
			var detail_at := Vector2(detail_x, y + 10.0)
			draw_string_outline(font, detail_at, detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, Color(MinigameUi.INK, alpha))
			draw_string(font, detail_at, detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.88, 0.92, 1.0, alpha))


## 倒數時的提示:示範圈圈縮到中間的騎士頭上,手指點中間的按鈕墊。
func _draw_hint() -> void:
	var lane := mini(1, _knights.size() - 1)
	var cycle := 1.2
	var t := fmod(_anim_time, cycle) / cycle
	var center := knight_head(lane) + Vector2(0, -3)
	var r := lerpf(_cfg.ring_start_radius, _cfg.ring_end_radius, minf(t / 0.75, 1.0))
	if t < 0.85:
		draw_arc(center, _cfg.ring_end_radius, 0, TAU, 24, Color(1, 1, 1, 0.3), 1.0)
		draw_arc(center, r, 0, TAU, 28, Color(1, 1, 0.7, 0.9), 2.0)
	var pad := pad_rect(lane)
	var pressed := t >= 0.75 and t < 0.9
	var at := pad.get_center() + Vector2(5, 4 if pressed else -2)
	CampWorkshopArt.fit(self, CampWorkshopArt.prop(4), Rect2(at - Vector2(7, 19), Vector2(22, 24)))
