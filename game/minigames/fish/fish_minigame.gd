class_name FishMinigame
extends MinigameBase
## 小遊戲「接住跳跳魚」(v2.7 DW3):第四至六章的營地和「拉扯王室卷軸」「叫醒騎士」輪流出現。
##
## 第四章卡美洛的糧倉被搬空了，金毛來接魚和夥伴分享。魚一條條躍出水面，落向岸邊。
## 玩家在畫面上左右拖曳(或按一下),金毛就跑過去接。魚要落下的地方先在沙灘上出現影子。
## 金魚分數多;舊靴子不要接(接到會「呸!」、連續中斷,很可愛,不會受傷)。越後面魚越多、飛得越快。
## 金毛跳起接魚，下方依序顯示最近接到的魚。時間到時評價 2 以上，金毛就會歡呼「汪！」。
##
## 分數:點數 ÷ 這一局最多能拿的點數 × 100(0 至 100 分);評價與獎勵和其他小遊戲一樣(MinigameGrading)。
## 只用觸控(只認第一根手指);直向 180×320 起,依 SafeArea 排版;拖曳範圍避開底部的系統手勢區,
## 金毛離左右邊緣 edge_margin,手指不用拖到螢幕邊緣。金毛的接魚動畫以腳底為基準。
##
## 給測試與自動試玩機器人用的方法:
## - move_to(x):讓金毛往畫面上的 x 走(和手指按在 x 一樣)。
## - bot_target_x():現在該往哪裡走(下一條要接的魚的落點;沒有魚時傳回目前位置)。
## - bot_step(delta):每格呼叫一次就會自己玩(= move_to(bot_target_x()))。
## - next_catch():下一條要接的魚 {"x", "time", "kind"};items:整份時間表。
## 時間表保證:每條魚都接得到(reach_factor),靴子不會落在「從上一條魚走到下一條魚」的路上。

const GOLDIE_FRAMES := preload("res://game/minigames/fish/fish_goldie.tres")
const LEAP_SEC := 0.24
const READY_SEC := 0.10
const FOOT_PIVOT := 178.0  # y=370 on each 384 px cell, relative to its center.
const MUZZLE := Vector2(94, -257)  # Relative to the feet in the airborne pose.

enum Kind { FISH, GOLDEN, BOOT }
enum Hit { NONE, PERFECT, GOOD, MISS, BOOT, DODGED }

## 時間表:{"land": 落到接魚高度的時間(開始後幾秒), "flight": 飛行秒數, "u": 落點(0 至 1,左到右),
## "launch_u": 跳出水面的位置(0 至 1), "kind": Kind, "result": Hit, "judged_at": 判定的時間}
var items: Array[Dictionary] = []
var points: int = 0
var max_points: int = 1
## 接到的魚(含金魚)、其中的金魚、「完美!」、沒接到的魚、接到的靴子。
var caught: int = 0
var goldens: int = 0
var perfects: int = 0
var misses: int = 0
var boots: int = 0
var combo: int = 0
var best_combo: int = 0
## 金毛的中心 x 與要去的 x(畫面邏輯像素)。
var goldie_x: float = 90.0
var target_x: float = 90.0

var _cfg: FishMinigameConfig
var _rng := RandomNumberGenerator.new()
var _goldie: AnimatedSprite2D
var _front: Node2D
var _fx_layer: Node2D
var _score_label: Label
var _combo_label: Label
var _hint_label: Label
var _anim_time: float = 0.0
var _finger: int = -1
## 跳出的字:{"text", "pos", "age", "color", "big"}
var _popups: Array[Dictionary] = []
## 水花:{"pos", "age"}
var _splashes: Array[Dictionary] = []
var _recent_catches: Array[int] = []
var _arrival := Vector2.ZERO
var _arrival_age := 1.0
var _shake: float = 0.0
var _running := false
var _score_bump: float = 0.0
var _cheer: bool = false
var _face_left: bool = false
var _decor: int = 0
# 版面(畫面邏輯像素)
var _sea_top: float = 26.0
var _shore_y: float = 110.0
var _feet_y: float = 280.0
var _x_min: float = 22.0
var _x_max: float = 158.0
var _zone: Rect2 = Rect2()


func _on_build() -> void:
	_cfg = config as FishMinigameConfig
	if _cfg == null:
		_cfg = FishMinigameConfig.new()
		_cfg.grading = config.grading
		config = _cfg
	if _cfg.minigame_id == &"":
		_cfg.minigame_id = &"fish"
	_decor = int(_cfg.chapter_decor.get(GameState.chapter, 0))
	_goldie = AnimatedSprite2D.new()
	_goldie.name = "Goldie"
	_goldie.sprite_frames = GOLDIE_FRAMES
	_goldie.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_goldie.offset.y = -FOOT_PIVOT
	_goldie.scale = Vector2.ONE * _cfg.goldie_scale
	add_child(_goldie)
	_goldie.play(&"idle")
	# 魚和得分提示畫在金毛前面。
	_front = Node2D.new()
	_front.name = "Front"
	_front.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_front.draw.connect(_draw_front)
	add_child(_front)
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
	_hint_label = MinigameUi.make_label(tr("MINIGAME_FISH_HINT"), MinigameUi.FONT_S)
	_hint_label.name = "Hint"
	CampPlayRibbon.style_hint(_hint_label)
	add_child(_hint_label)


func _on_layout() -> void:
	var safe := SafeArea.get_safe_rect()
	_sea_top = safe.position.y + 26.0
	var bottom := safe.end.y
	_shore_y = roundf(_sea_top + (bottom - _sea_top) * _cfg.sea_ratio)
	_feet_y = roundf(bottom - _cfg.feet_bottom_margin)
	_x_min = roundf(safe.position.x + _cfg.edge_margin)
	_x_max = roundf(safe.end.x - _cfg.edge_margin)
	_zone = Rect2(safe.position.x, _sea_top, safe.size.x, bottom - _cfg.touch_bottom_margin - _sea_top)
	goldie_x = clampf(goldie_x, _x_min, _x_max)
	target_x = clampf(target_x, _x_min, _x_max)
	_score_label.size = Vector2(70, 12)
	_score_label.position = Vector2(safe.end.x - 74.0, safe.position.y + 46.0)
	_combo_label.size = Vector2(80, 12)
	_combo_label.position = Vector2(safe.position.x + 4.0, safe.position.y + 46.0)
	_hint_label.size = Vector2(safe.size.x - 8.0, 14.0)
	# The hint and recent catches take turns below the touch area.
	_hint_label.position = Vector2(safe.position.x + 4.0, safe.end.y - _hint_label.size.y - 3.0)
	_place_goldie()


func _on_reset() -> void:
	_rng.seed = _cfg.rng_seed if _cfg.rng_seed != 0 else int(Time.get_ticks_usec())
	items.assign(build_chart(_cfg, _rng, _x_max - _x_min))
	max_points = max_points_for(items, _cfg)
	points = 0
	caught = 0
	goldens = 0
	perfects = 0
	misses = 0
	boots = 0
	combo = 0
	best_combo = 0
	_recent_catches.clear()
	_arrival_age = 1.0
	_running = false
	_anim_time = 0.0
	_score_bump = 0.0
	_shake = 0.0
	_cheer = false
	_finger = -1
	_popups.clear()
	_splashes.clear()
	goldie_x = roundf((_x_min + _x_max) * 0.5)
	target_x = goldie_x
	_face_left = false
	_goldie.play(&"idle")
	_place_goldie()
	_update_labels()


## 產生時間表(同一個種子產生同一份)。width:金毛可以走的寬度(邏輯像素),用來保證每條魚都接得到。
## 傳回 Array[Dictionary](見 items 的說明),依落下的時間排序。
static func build_chart(cfg: FishMinigameConfig, rng: RandomNumberGenerator, width: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var duration := maxf(cfg.duration_sec, 0.01)
	var t := cfg.first_land_sec
	var last := cfg.duration_sec - cfg.last_land_margin_sec
	while t <= last:
		var ratio := clampf(t / duration, 0.0, 1.0)
		var kind := Kind.FISH
		if t >= cfg.boot_from_sec and rng.randf() < lerpf(cfg.boot_chance_start, cfg.boot_chance_end, ratio):
			kind = Kind.BOOT
		elif rng.randf() < cfg.golden_chance:
			kind = Kind.GOLDEN
		result.append({"land": t, "flight": lerpf(cfg.flight_start_sec, cfg.flight_end_sec, ratio), "u": 0.5, "launch_u": 0.5,
			"kind": kind, "result": Hit.NONE, "judged_at": -1.0})
		t += lerpf(cfg.interval_start_sec, cfg.interval_end_sec, ratio) * rng.randf_range(0.85, 1.15)
	# 要接的魚:每一條都從上一條走得到(金毛速度 × reach_factor),而且盡量要走一點路
	var w := maxf(width, 1.0)
	var prev_u := 0.5
	var prev_t := 0.0
	for item in result:
		if int(item["kind"]) == Kind.BOOT:
			continue
		var reach := cfg.goldie_speed * cfg.reach_factor * (float(item["land"]) - prev_t) / w
		var lo := maxf(0.0, prev_u - reach)
		var hi := minf(1.0, prev_u + reach)
		var u := rng.randf_range(lo, hi)
		var shift := cfg.min_shift / w
		for _attempt in 4:
			if absf(u - prev_u) >= shift or hi - lo < shift * 2.0:
				break
			u = rng.randf_range(lo, hi)
		item["u"] = u
		prev_u = u
		prev_t = float(item["land"])
	# 靴子:落在「上一條魚到下一條魚」那段路的外面;沒有地方放時就不放
	var keep: Array[Dictionary] = []
	var gap := cfg.catch_half_width * 2.0 / w
	for i in result.size():
		var item := result[i]
		if int(item["kind"]) == Kind.BOOT:
			var before := _neighbor_u(result, i, -1)
			var after := _neighbor_u(result, i, 1)
			var band_lo := minf(before, after) - gap
			var band_hi := maxf(before, after) + gap
			var room_left := band_lo
			var room_right := 1.0 - band_hi
			if room_left <= 0.0 and room_right <= 0.0:
				continue
			if room_right <= 0.0 or (room_left > 0.0 and rng.randf() < room_left / (room_left + room_right)):
				item["u"] = rng.randf_range(0.0, room_left)
			else:
				item["u"] = rng.randf_range(band_hi, 1.0)
		item["launch_u"] = clampf(float(item["u"]) + rng.randf_range(-1.0, 1.0) * cfg.launch_spread / w, 0.0, 1.0)
		keep.append(item)
	return keep


## 第 index 個之前(dir = -1)或之後(dir = 1)最近一條要接的魚的落點;沒有時:之前用正中間,之後用之前那條。
static func _neighbor_u(chart: Array[Dictionary], index: int, dir: int) -> float:
	var i := index + dir
	while i >= 0 and i < chart.size():
		if int(chart[i]["kind"]) != Kind.BOOT:
			return float(chart[i]["u"])
		i += dir
	return 0.5 if dir < 0 else _neighbor_u(chart, index, -1)


## 全部「完美!」而且一直連續時的點數。
static func max_points_for(chart: Array[Dictionary], cfg: FishMinigameConfig) -> int:
	var total := 0
	var good := 0
	for item in chart:
		match int(item["kind"]):
			Kind.FISH:
				total += cfg.fish_points + cfg.perfect_bonus
				good += 1
			Kind.GOLDEN:
				total += cfg.golden_points + cfg.perfect_bonus
				good += 1
	if cfg.combo_step > 0:
		total += (good / cfg.combo_step) * cfg.combo_bonus
	return maxi(1, total)


# --- 給測試與自動試玩機器人 ---

## 讓金毛往畫面上的 x 走(和手指按在 x 一樣;會限制在可以走的範圍內)。
func move_to(x: float) -> void:
	target_x = clampf(x, _x_min, _x_max)


## 第 item 個東西的落點(畫面邏輯像素)。
func item_x(item: Dictionary) -> float:
	return roundf(lerpf(_x_min, _x_max, float(item["u"])))


## 下一條還沒落下、要接的魚(不含靴子):{"x": 落點, "time": 落下的時間, "kind": Kind};沒有時傳回空字典。
func next_catch() -> Dictionary:
	for item in items:
		if int(item["result"]) == Hit.NONE and int(item["kind"]) != Kind.BOOT:
			return {"x": item_x(item), "time": float(item["land"]), "kind": int(item["kind"])}
	return {}


## 自動試玩:金毛現在該往哪裡走(下一條要接的魚的落點;沒有魚時留在原地)。
func bot_target_x() -> float:
	var next := next_catch()
	return float(next["x"]) if not next.is_empty() else goldie_x


## 自動試玩:每格呼叫一次就會自己玩(遊戲中才有作用)。
func bot_step(_delta: float) -> void:
	if state == State.PLAYING:
		move_to(bot_target_x())


## 金毛目前的動畫(測試用):idle、run、ready、catch，評價 2 以上時 victory。
func goldie_animation() -> StringName:
	return _goldie.animation if _goldie != null else &""


## 判定點不隨金毛的跳躍或朝向移動。
func catch_center() -> Vector2:
	return Vector2(goldie_x, catch_y())


func catch_y() -> float:
	return _feet_y - _cfg.catch_height


func _results_panel_rect() -> Rect2:
	var panel := super._results_panel_rect()
	# Allow for the victory hop and the paper shadow. Use the
	# resting catch height so the return button stays still while Goldie jumps.
	panel.position.y = maxf(SafeArea.get_safe_rect().position.y + 4.0,
			minf(panel.position.y, floorf(catch_y() - 12.0 - panel.size.y)))
	return panel


## 可以拖曳的範圍。
func touch_zone() -> Rect2:
	return _zone


## 金毛可以走的範圍(判定中心 x)。
func goldie_range() -> Vector2:
	return Vector2(_x_min, _x_max)


## 第 item 個東西現在的位置(畫面邏輯像素);還沒跳出水面時傳回 Vector2.INF。
func item_position(item: Dictionary) -> Vector2:
	var now := _now()
	var launch := float(item["land"]) - float(item["flight"])
	if now < launch:
		return Vector2.INF
	var u := (now - launch) / maxf(float(item["flight"]), 0.05)
	var from := Vector2(lerpf(_x_min, _x_max, float(item["launch_u"])), _launch_y(item))
	var to := Vector2(item_x(item), catch_y())
	var p := from.lerp(to, u)
	p.y -= 4.0 * _cfg.arc_height * u * (1.0 - u)
	return p


# --- 遊戲進行 ---

func _on_play_input(event: InputEvent) -> bool:
	var touch := event as InputEventScreenTouch
	if touch != null:
		if touch.canceled:
			if _finger != touch.index:
				return false
			_finger = -1
			target_x = goldie_x
			return true
		if touch.pressed:
			if _finger != -1 or not _zone.has_point(touch.position):
				return false
			_finger = touch.index
			move_to(touch.position.x)
			return true
		if touch.index == _finger:
			_finger = -1
			return true
		return false
	var drag := event as InputEventScreenDrag
	if drag != null and drag.index == _finger:
		move_to(drag.position.x)
		return true
	return false


func _on_play_started() -> void:
	_finger = -1


func _on_countdown_process(delta: float) -> void:
	_tick(delta)


func _on_play_process(delta: float) -> void:
	if controls.mode != "touch" and (not controls.keys.is_empty() or not controls.pad_buttons.is_empty() or controls.axis != 0.0):
		move_to(goldie_x + controls.horizontal() * _cfg.goldie_speed * delta)
	# 金毛跑向手指的位置
	var before := goldie_x
	goldie_x = move_toward(goldie_x, target_x, _cfg.goldie_speed * delta)
	_running = absf(goldie_x - before) > 0.01
	if _running:
		_face_left = goldie_x < before
	# 跳出水面的水花
	for item in items:
		if not item.has("splashed") and _now() >= float(item["land"]) - float(item["flight"]):
			item["splashed"] = true
			_splashes.append({"pos": Vector2(lerpf(_x_min, _x_max, float(item["launch_u"])), _launch_y(item)), "age": 0.0})
	# 落到接魚高度:判定
	for i in items.size():
		if int(items[i]["result"]) == Hit.NONE and play_elapsed >= float(items[i]["land"]):
			var until_landing := clampf(float(items[i]["land"]) - (play_elapsed - delta), 0.0, delta)
			var at_landing := move_toward(before, target_x, _cfg.goldie_speed * until_landing)
			_judge(i, at_landing)
	_tick(delta)


func _on_ending_process(delta: float) -> void:
	_tick(delta)


func _on_results_process(delta: float) -> void:
	_tick(delta)


func _on_paused(paused: bool) -> void:
	if paused:
		_goldie.pause()
		_finger = -1
	else:
		_goldie.play()


func _on_play_ended(_final_score: int, final_grade: int) -> void:
	# 評價 2 以上:金毛跳起來歡呼「汪!」
	_cheer = final_grade >= 2
	_finger = -1
	_running = false
	_place_goldie()
	if _cheer:
		Sfx.play(_cfg.cheer_sfx)
		_popups.append({"text": tr("MINIGAME_FISH_CHEER"), "pos": catch_center() + Vector2(0, -22), "age": 0.0, "color": MinigameUi.WHITE, "big": true})
		_spawn_fx(_cfg.catch_fx, catch_center() + Vector2(0, -8))


func _judge(index: int, at_landing: float) -> void:
	var item := items[index]
	item["judged_at"] = float(item["land"])
	var dx := absf(at_landing - item_x(item))
	var kind := int(item["kind"])
	if kind == Kind.BOOT:
		if dx <= _cfg.catch_half_width:
			item["result"] = Hit.BOOT
			boots += 1
			combo = 0
			_shake = 0.5
			Sfx.play(_cfg.boot_sfx)
			Haptics.play(&"light")
			_popups.append({"text": tr("MINIGAME_FISH_BOOT"), "pos": catch_center() + Vector2(0, -16), "age": 0.0, "color": Color("c8b8a0"), "big": false})
		else:
			item["result"] = Hit.DODGED
		_update_labels()
		return
	if dx > _cfg.catch_half_width:
		item["result"] = Hit.MISS
		misses += 1
		combo = 0
		_popups.append({"text": tr("MINIGAME_FISH_MISS"), "pos": Vector2(item_x(item), _feet_y - 18.0), "age": 0.0, "color": Color("b8d8f0"), "big": false})
		_update_labels()
		return
	var perfect := dx <= _cfg.perfect_half_width
	item["result"] = Hit.PERFECT if perfect else Hit.GOOD
	caught += 1
	combo += 1
	best_combo = maxi(best_combo, combo)
	_recent_catches.append(kind)
	if _recent_catches.size() > _cfg.history_limit:
		_recent_catches.pop_front()
	_arrival = Vector2(item_x(item), catch_y())
	_arrival_age = 0.0
	_score_bump = 0.3
	var golden := kind == Kind.GOLDEN
	points += _cfg.golden_points if golden else _cfg.fish_points
	if golden:
		goldens += 1
	if perfect:
		perfects += 1
		points += _cfg.perfect_bonus
	if _cfg.combo_step > 0 and combo % _cfg.combo_step == 0:
		points += _cfg.combo_bonus
	Sfx.play(_cfg.golden_sfx if golden else (_cfg.perfect_sfx if perfect else _cfg.catch_sfx))
	Haptics.play(&"light")
	var text := tr("MINIGAME_PERFECT") if perfect else tr("MINIGAME_GOOD")
	_popups.append({"text": text, "pos": catch_center() + Vector2(0, -18), "age": 0.0,
		"color": Color("ffe066") if perfect or golden else Color("bfe36d"), "big": perfect or golden})
	_spawn_fx(_cfg.catch_fx, catch_center() + Vector2(0, -4))
	_update_labels()


func _compute_score() -> int:
	return clampi(roundi(100.0 * points / maxf(max_points, 1)), 0, 100)


func _format_score(value: int) -> String:
	return tr("MINIGAME_FISH_SCORE") % value


func _go_text() -> String:
	return tr("MINIGAME_FISH_GO")


func _result_extra_lines() -> PackedStringArray:
	return PackedStringArray([tr("MINIGAME_FISH_RESULT") % [caught, goldens]])


func _countdown_center() -> Vector2:
	var safe := SafeArea.get_safe_rect()
	return Vector2(safe.get_center().x, roundf(lerpf(_shore_y, catch_y(), 0.62)))


func _tick(delta: float) -> void:
	_arrival_age = minf(1.0, _arrival_age + delta)
	_anim_time += delta
	_shake = maxf(0.0, _shake - delta)
	_score_bump = maxf(0.0, _score_bump - delta)
	for p: Dictionary in _popups:
		p["age"] = float(p["age"]) + delta
	_popups = _popups.filter(func(p: Dictionary) -> bool: return float(p["age"]) < 0.8)
	for s: Dictionary in _splashes:
		s["age"] = float(s["age"]) + delta
	_splashes = _splashes.filter(func(s: Dictionary) -> bool: return float(s["age"]) < 0.5)
	_hint_label.visible = state == State.COUNTDOWN or (state == State.PLAYING and play_elapsed < _cfg.hint_play_sec)
	_hint_label.text = tr("CAMP_PLAY_FISH_KEYS" if controls.mode == "keyboard" else "CAMP_PLAY_FISH_PAD" if controls.mode == "pad" else "MINIGAME_FISH_HINT")
	_place_goldie()
	_update_labels()
	_front.queue_redraw()


func _place_goldie() -> void:
	if _goldie == null:
		return
	var pose := &"run" if _running else &"idle"
	var rise := 0.0
	if _cheer:
		pose = &"victory"
		rise = 4.0 * absf(sin(_anim_time * 5.0))
	elif state == State.PLAYING:
		if _arrival_age < LEAP_SEC:
			pose = &"catch"
			var t := _arrival_age / LEAP_SEC
			rise = 4.0 * t * (1.0 - t) * _cfg.jump_height
		else:
			# Anticipate a nearby fish without changing movement or judging early.
			for item in items:
				if int(item["result"]) != Hit.NONE:
					continue
				if int(item["kind"]) != Kind.BOOT and float(item["land"]) - play_elapsed < READY_SEC \
						and absf(item_x(item) - goldie_x) <= _cfg.catch_half_width:
					pose = &"ready"
				break
	# Let a mid-air reversal move the player without flipping the fish across the face.
	if pose != &"catch" or _goldie.animation != pose:
		_goldie.flip_h = _face_left
	if _goldie.animation != pose:
		_goldie.play(pose)
	var x := goldie_x + sin(_shake * 36.0) * 4.0 * _shake
	var safe := SafeArea.get_safe_rect()
	# The running cape extends past the idle silhouette. Keep the hit window unchanged.
	var half := (160.0 if pose == &"run" else 138.0) * _cfg.goldie_scale
	_goldie.position = Vector2(clampf(x, safe.position.x + half, safe.end.x - half), _feet_y - rise)


func _muzzle() -> Vector2:
	var offset := MUZZLE * _cfg.goldie_scale
	if _goldie.flip_h:
		offset.x = -offset.x
	return _goldie.position + offset


func _update_labels() -> void:
	if _score_label == null:
		return
	_score_label.text = tr("MINIGAME_FISH_SCORE") % _compute_score()
	_score_label.pivot_offset = Vector2(_score_label.size.x, _score_label.size.y * 0.5)
	var bump := _score_bump / 0.3
	_score_label.scale = Vector2.ONE * (1.0 + 0.4 * bump * bump)
	_score_label.visible = state != State.RESULTS
	_combo_label.text = tr("MINIGAME_FISH_COMBO") % combo
	_combo_label.visible = combo >= 2 and state == State.PLAYING


func _spawn_fx(scene: PackedScene, at: Vector2) -> void:
	if scene == null or _fx_layer == null:
		return
	var fx := scene.instantiate()
	if fx is Node2D:
		(fx as Node2D).position = at.round()
	_fx_layer.add_child(fx)


## 遊戲時間(倒數時是負的),讓魚在倒數時也在正確的位置。
func _now() -> float:
	return play_elapsed if state != State.COUNTDOWN else -countdown_left


## 魚跳出水面的高度:每條魚在海裡的深淺不同(遠的在上面)。
func _launch_y(item: Dictionary) -> float:
	var depth := fmod(float(item["land"]) * 7.3, 1.0)
	return roundf(lerpf(_sea_top + 14.0, _shore_y - 6.0, 0.3 + 0.6 * depth))


func _draw() -> void:
	if _cfg == null:
		return
	var screen := SafeArea.get_screen_size()
	_draw_backdrop(screen)
	_draw_shadows()


## 背景:天空、海(浪、閃光、岸邊的泡沫)、沙灘(依章:海邊、雪、秋天)。
func _draw_backdrop(screen: Vector2) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	CampWorkshopArt.background(self, ["coast", "winter", "autumn"][clampi(_decor, 0, 2)], Rect2(Vector2.ZERO, screen))


func _draw_shadows() -> void:
	draw_set_transform(Vector2(goldie_x, _feet_y), 0.0, Vector2(1.0, 0.23))
	draw_circle(Vector2.ZERO, 16.0, Color("39231c40"), true, -1.0, true)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var now := _now()
	for item in items:
		var flight := float(item["flight"])
		var u := (now - float(item["land"]) + flight) / maxf(flight, 0.05)
		if int(item["result"]) != Hit.NONE or u < 0.0:
			continue
		var kind := int(item["kind"])
		var radius := lerpf(4.0, _cfg.catch_half_width, smoothstep(0.0, 1.0, u))
		var ink := Color("f5cc70") if kind == Kind.GOLDEN else Color("ffe6bf")
		var center := Vector2(item_x(item), _feet_y)
		draw_set_transform(center, 0.0, Vector2(1, 0.38))
		draw_circle(Vector2.ZERO, radius, Color(0.13, 0.16, 0.15, 0.22 + u * 0.25), true, -1.0, true)
		draw_arc(Vector2.ZERO, radius, -PI, PI, 32, Color(ink, 0.36 + u * 0.52), 1.0, true)
		if kind == Kind.GOLDEN:
			draw_arc(Vector2.ZERO, maxf(2.0, radius - 2.6), -PI, PI, 28, ink, 1.0, true)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		if kind == Kind.BOOT:
			for dy: float in [-1.0, 1.0]:
				draw_line(center - Vector2(3, 2 * dy), center + Vector2(3, 2 * dy), Color("f4b593"), 1.1, true)
	# Place the two catch limits and the perfect zone beside the landing shadow.
	if state == State.PLAYING:
		var foot := Vector2(goldie_x, _feet_y + 5.0)
		for side in [-1.0, 1.0]:
			var edge := foot + Vector2(side * _cfg.catch_half_width, 0)
			draw_line(edge - Vector2(0, 3), edge, Color("fff0cb"), 1.0, true)
		var perfect := Vector2(_cfg.perfect_half_width, 0)
		draw_line(foot - perfect, foot + perfect, Color("ffe190"), 1.5, true)
	# Touch selection persists until the running dog reaches it.
	if state == State.PLAYING and controls.mode == "touch" and absf(target_x - goldie_x) > 3.0:
		draw_set_transform(Vector2(target_x, _feet_y + 4.0), 0, Vector2(1, 0.4))
		draw_arc(Vector2.ZERO, 5, -PI, PI, 24, Color("c7e7d0be"), 1.1, true)
		draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_front() -> void:
	if _cfg == null:
		return
	_draw_splashes()
	_draw_catches()
	if state != State.RESULTS:
		_draw_items()
	_draw_popups()
	if state == State.COUNTDOWN:
		_draw_hint()


func _draw_splashes() -> void:
	for splash in _splashes:
		var t := clampf(float(splash["age"]) / 0.5, 0, 1)
		var center: Vector2 = splash["pos"]
		var foam := Color(0.89, 0.96, 0.9, 0.78 * (1.0 - t))
		_front.draw_set_transform(center, 0, Vector2(1, 0.32))
		_front.draw_arc(Vector2.ZERO, 3.0 + 12.0 * t, -PI, PI, 32, foam, 1.0, true)
		_front.draw_set_transform_matrix(Transform2D.IDENTITY)
		for i in 5:
			var velocity := Vector2((i - 2) * 8.0, -24.0 + absf(i - 2) * 3.1)
			var at := center + velocity * t + Vector2(0, 23.0 * t * t)
			_front.draw_circle(at, lerpf(1.2, 0.45, t), foam, true, -1.0, true)


## The fish follows the leaping muzzle, then its species joins the catch record.
func _draw_catches() -> void:
	var leaping := _arrival_age < LEAP_SEC and not _recent_catches.is_empty()
	if leaping:
		var t := smoothstep(0.0, 0.085, _arrival_age)
		var at := _arrival.lerp(_muzzle(), t)
		var extent := Vector2(26, 22).lerp(Vector2(17, 14), t)
		var bounds := SafeArea.get_safe_rect()
		at.x = clampf(at.x, bounds.position.x + extent.x * 0.5, bounds.end.x - extent.x * 0.5)
		var alpha := 1.0 - smoothstep(LEAP_SEC - 0.06, LEAP_SEC, _arrival_age)
		_front.draw_set_transform(at, 0.0, Vector2(-1 if _goldie.flip_h else 1, 1))
		CampWorkshopArt.fit(_front, CampPropArt.prop(_recent_catches.back()),
				Rect2(-extent * 0.5, extent), Color(1, 1, 1, alpha))
		_front.draw_set_transform_matrix(Transform2D.IDENTITY)
	if _hint_label.visible or _recent_catches.is_empty():
		return
	var safe := SafeArea.get_safe_rect()
	var count := _recent_catches.size()
	var spacing := minf(17.0, (safe.size.x - 12.0) / count)
	var center := Vector2(safe.get_center().x, safe.end.y - 12.0)
	var row := Rect2(center - Vector2(count * spacing * 0.5 + 3, 9), Vector2(count * spacing + 6, 18))
	_front.draw_rect(row, Color("132e2cda"))
	_front.draw_rect(row, Color("cead6e"), false, 0.6)
	for i in count:
		var pos := center + Vector2((i - (count - 1) * 0.5) * spacing, 0)
		var reveal := smoothstep(0.0, LEAP_SEC, _arrival_age) if i == count - 1 else 1.0
		CampWorkshopArt.fit(_front, CampPropArt.prop(_recent_catches[i]),
				Rect2(pos - Vector2(8, 7), Vector2(16, 14)), Color(1, 1, 1, reveal))


func _draw_items() -> void:
	var now := _now()
	for item in items:
		var result := int(item["result"])
		var kind := int(item["kind"])
		var p := item_position(item)
		if p == Vector2.INF:
			continue
		var since := now - float(item["judged_at"]) if result != Hit.NONE else 0.0
		match result:
			Hit.PERFECT, Hit.GOOD:
				continue   # 已接到，交由 _draw_catches 處理
			Hit.MISS, Hit.DODGED:
				# 繼續落到沙灘上,彈兩下,淡出
				var fall := minf(since * 220.0, _feet_y - 4.0 - catch_y())
				p = Vector2(item_x(item), catch_y() + fall)
				if since > 0.9:
					continue
				if fall >= _feet_y - 4.0 - catch_y():
					p.y -= absf(sin(since * 14.0)) * 3.0 * maxf(0.0, 1.0 - since)
				_draw_item(kind, p, 0.0 if kind == Kind.BOOT else sin(since * 20.0) * 0.6, clampf((0.9 - since) / 0.3, 0.0, 1.0))
			Hit.BOOT:
				# 舊靴彈開、轉著飛出去
				if since > 0.7:
					continue
				var side := -1.0 if item_x(item) > (_x_min + _x_max) * 0.5 else 1.0
				var q := Vector2(item_x(item) + side * since * 90.0, catch_y() - since * 60.0 + since * since * 160.0)
				_draw_item(kind, q, since * 12.0, clampf((0.7 - since) / 0.2, 0.0, 1.0))
			_:
				var launch := float(item["land"]) - float(item["flight"])
				var u := clampf((now - launch) / maxf(float(item["flight"]), 0.05), 0.0, 1.0)
				var dx := item_x(item) - lerpf(_x_min, _x_max, float(item["launch_u"]))
				var dir := -1.0 if dx < 0.0 else 1.0
				if kind == Kind.BOOT:
					_draw_item(kind, p, (now - launch) * 5.3 * dir, 1.0)
				else:
					var dy := catch_y() - _launch_y(item) - 4.0 * _cfg.arc_height * (1.0 - 2.0 * u)
					_draw_item(kind, p, clampf(atan2(dy, maxf(2, absf(dx))), -1.05, 1.05) * dir, 1.0, dir)


## 畫一條魚、一條金魚或一隻舊靴子(中心在 at,轉 angle;dir = -1 時左右翻過來,魚頭朝左)。
func _draw_item(kind: int, at: Vector2, angle: float, alpha: float, dir: float = 1.0) -> void:
	_front.draw_set_transform(at, angle, Vector2(dir, 1))
	var prop := CampPropArt.prop(kind)
	var extent := prop.get_size() * (28.0 / maxf(prop.get_width(), prop.get_height()))
	_front.draw_texture_rect(prop, Rect2(-extent * 0.5, extent), false, Color(1, 1, 1, alpha))
	_front.draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_popups() -> void:
	var font := _score_label.get_theme_font(&"font")
	for p: Dictionary in _popups:
		var age := float(p["age"])
		var big: bool = p["big"]
		var pop := clampf(age / 0.12, 0.0, 1.0)
		var alpha := clampf((0.8 - age) / 0.25, 0.0, 1.0)
		var text: String = p["text"]
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, MinigameUi.FONT_S).x
		var at := (p["pos"] as Vector2) + Vector2(-width * 0.5, -age * 16.0)
		var safe := SafeArea.get_safe_rect()
		at.x = clampf(at.x, safe.position.x + 2.0, safe.end.x - width - 2.0)
		var s := (0.6 + 0.4 * pop) * (1.25 if big else 1.0)
		_front.draw_set_transform(at.round() + Vector2(width * 0.5, 0), 0.0, Vector2.ONE * s)
		_front.draw_string_outline(font, Vector2(-width * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, MinigameUi.FONT_S, 4, Color(MinigameUi.INK, alpha))
		_front.draw_string(font, Vector2(-width * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, MinigameUi.FONT_S, Color(p["color"] as Color, alpha))
		_front.draw_set_transform_matrix(Transform2D.IDENTITY)


## 倒數時的提示:跟著爪印左右移動，示範的魚跳向金毛。
func _draw_hint() -> void:
	var t := fposmod(_anim_time, 1.75) / 1.75
	var c := catch_center()
	var from := Vector2(clampf(c.x + 30.0, _x_min, _x_max), _shore_y - 10)
	var u := smoothstep(0.04, 0.86, t)
	var p := from.lerp(c - Vector2(0, 3), u) - Vector2(0, 4.0 * 24.0 * u * (1.0 - u))
	var dy := c.y - 3.0 - from.y - 96.0 * (1.0 - 2.0 * u)
	if t < 0.92:
		_draw_item(Kind.FISH, p, -clampf(atan2(dy, maxf(1.0, from.x - c.x)), -1.05, 1.05), 1.0 - smoothstep(0.82, 0.92, t), -1)
	if controls.mode == "touch":
		var start := Vector2(_x_min + 12, _feet_y + 9)
		var end := Vector2(_x_max - 12, _feet_y + 9)
		var track := start.lerp(end, 0.5 - 0.5 * cos(t * TAU))
		_front.draw_line(start, end, Color("f3e7c38a"), 0.65, true)
		MinigameUi.draw_hand(_front, track, true, 0.93, 1.45)
