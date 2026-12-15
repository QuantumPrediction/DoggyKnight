class_name Haptics
extends RefCounted
## 震動回饋(DEV_PLAN 4.10)。任何線呼叫:Haptics.play(&"light") / (&"medium") / (&"heavy")。
##
## 只在手機上真的震動;遵守 GameState.haptics_on;同一時間連續呼叫會被合併(避免手機一直嗡嗡響)。
## Android 需要匯出設定的 VIBRATE 權限(D 線)。iOS 不需要權限。
## 建議用法:light = 介面輕觸、拾取;medium = 金毛被擊中、升級;heavy = 必殺技、頭目重劈、打倒頭目。

const DURATION_MS: Dictionary = {
	&"light": 12,
	&"medium": 28,
	&"heavy": 55,
	&"hit": 9,
	&"crit": 24,
	&"dash": 15,
	&"combo_milestone": 26,
	&"excalibur_tick": 16,
	&"excalibur_burst": 68,
	&"achievement": 32,
}
const AMPLITUDE: Dictionary = {
	&"light": 0.3,
	&"medium": 0.6,
	&"heavy": 1.0,
	&"hit": 0.25,
	&"crit": 0.78,
	&"dash": 0.45,
	&"combo_milestone": 0.68,
	&"excalibur_tick": 0.52,
	&"excalibur_burst": 1.0,
	&"achievement": 0.72,
}
const MIN_INTERVAL_MS: int = 60

## 節奏震動(v1.4):由幾拍組成的短節奏。每一拍是 [延遲毫秒, 長度毫秒, 強度 0 至 1]。
## 用法:Haptics.play_pattern(&"perfect_dodge")。
## perfect_dodge = 清脆的兩下(完美閃避);guard_counter = 一輕一重(護陣換來反擊);
## ultimate_charge = 四拍漸強(必殺技蓄力;斬下那一刻另有 heavy)。
const PATTERNS: Dictionary = {
	&"perfect_dodge": [[0, 10, 0.5], [75, 16, 0.95]],
	&"guard_counter": [[0, 14, 0.6], [90, 20, 1.0]],
	&"ultimate_charge": [[0, 10, 0.25], [80, 12, 0.42], [160, 14, 0.62], [240, 18, 0.85]],
}

## 測試用:記錄最後一次有效的震動與次數(桌面上不會真的震動)。
static var last_kind: StringName = &""
static var last_amplitude: float = 0.0
static var play_count: int = 0
static var _last_ms: int = -100000
## 測試用:最後一次開始的節奏、已經震了幾拍。
static var last_pattern: StringName = &""
static var pattern_beats: int = 0
static var _pattern_serial: int = 0


static func play(kind: StringName) -> void:
	play_scaled(kind, 1.0)


static func play_scaled(kind: StringName, intensity_scale: float) -> void:
	if not GameState.haptics_on:
		return
	if not DURATION_MS.has(kind):
		push_warning("Haptics: unknown kind %s" % kind)
		return
	var now := Time.get_ticks_msec()
	if now - _last_ms < MIN_INTERVAL_MS:
		return
	_last_ms = now
	var amp := clampf(float(AMPLITUDE[kind]) * clampf(intensity_scale, 0.2, 1.5), 0.1, 1.0)
	var dur := maxi(6, roundi(float(DURATION_MS[kind]) * clampf(intensity_scale, 0.5, 1.4)))
	last_kind = kind
	last_amplitude = amp
	play_count += 1
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(dur, amp)


## 播放一段節奏震動。pace 是節奏的快慢倍數(2 = 拍子之間的間隔加倍)。
## 新的節奏開始時,上一段還沒震的拍子會取消。遵守 GameState.haptics_on。
## 節奏不計入一般震動的合併間隔:緊接著的 play()(例如必殺技斬下的 heavy)照樣會震。
static func play_pattern(kind: StringName, pace: float = 1.0) -> void:
	if not GameState.haptics_on:
		return
	if not PATTERNS.has(kind):
		push_warning("Haptics: unknown pattern %s" % kind)
		return
	_pattern_serial += 1
	var serial := _pattern_serial
	last_pattern = kind
	var stretch := clampf(pace, 0.25, 4.0)
	var tree := Engine.get_main_loop() as SceneTree
	for beat: Array in PATTERNS[kind]:
		var delay := float(beat[0]) * 0.001 * stretch
		if delay <= 0.0:
			_beat(serial, int(beat[1]), float(beat[2]))
		elif tree != null:
			# 用真實時間計時:暫停與慢動作都不會拖慢節奏。
			tree.create_timer(delay, true, false, true).timeout.connect(
					_beat.bind(serial, int(beat[1]), float(beat[2])))


static func _beat(serial: int, duration_ms: int, amplitude: float) -> void:
	if serial != _pattern_serial or not GameState.haptics_on:
		return
	pattern_beats += 1
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(maxi(6, duration_ms), clampf(amplitude, 0.1, 1.0))


## 測試用:清除合併計時,讓下一次呼叫一定有效。
static func reset_for_tests() -> void:
	_last_ms = -100000
	last_kind = &""
	last_amplitude = 0.0
	play_count = 0
	_pattern_serial += 1        # 取消還沒震的拍子
	last_pattern = &""
	pattern_beats = 0
