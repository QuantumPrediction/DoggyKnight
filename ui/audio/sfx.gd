extends Node
## 音效播放(Autoload 名稱:Sfx)。DEV_PLAN 4.9。擁有者:C 線。
##
## 用法(任何線):Sfx.play(&"swing")、Sfx.play(&"hit", -6.0)、Sfx.play(&"star", 0.0, 1.12)(第三個參數:音高)
## 音效檔:assets/sfx/<id>.wav(由 tools/pixel/sfx_gen.py 生成)。找不到檔案時安靜略過。
## 遵守 GameState.sound_on。暫停時仍可播放(介面按鍵音)。
##
## 為了不吵:同一個音效在 MIN_INTERVAL 秒內只播一次,同時最多 MAX_SAME 個;
## 揮劍、命中等常重複的音效每次音高略有不同,聽起來比較自然。

const IDS: Array[StringName] = [
	&"swing", &"hit", &"hurt", &"enemy_down", &"pickup", &"level_up", &"bark",
	&"boss_warning", &"ultimate", &"clear", &"fail", &"ui_tap", &"scroll", &"ink",
	# v2.2(DEV_PLAN 4.10)
	&"crit", &"combo", &"boss_roar", &"star", &"whoosh", &"heal", &"pet", &"perfect", &"countdown",
	# v2.3(DEV_PLAN 第 16 節 CS8):talk 是對白的說話聲(對白框用音高區分角色)
	&"talk", &"page_turn", &"arrow_shot", &"husk_clank", &"captain_shout", &"magic",
	# v2.4(DEV_PLAN 第 17 節 CV6)
	&"chest_open", &"evolve", &"snack", &"revive", &"event",
]
const VOICES: int = 12
const MIN_INTERVAL: float = 0.04
const MAX_SAME: int = 3
## Separate voices let a bow lock and a close sweep sound together in a busy fight.
signal attack_cue_played(id: StringName, source: Node2D)

const ATTACK_CUE_GAIN_DB := {&"straw_windup": -4.0, &"bow_lock": -7.0}
const SAME_CUE_INTERVAL: float = 0.12
var _attack_voices: Dictionary[StringName, AudioStreamPlayer] = {}
var _next_cue_frame: Dictionary[StringName, int] = {}
## 每次播放時音高隨機變化的幅度(只套用在常重複的音效)。
const PITCH_JITTER: Dictionary = {
	&"swing": 0.06, &"hit": 0.08, &"enemy_down": 0.06, &"pickup": 0.04, &"scroll": 0.08, &"crit": 0.04,
	&"pet": 0.05, &"arrow_shot": 0.06, &"husk_clank": 0.06, &"snack": 0.08,
}

var _players: Array[AudioStreamPlayer] = []
var _playing_id: Array[StringName] = []
var _cache: Dictionary = {}
var _last_played: Dictionary = {}
var _next: int = 0
var _rng := RandomNumberGenerator.new()
var last_fanfare: StringName = &""
var _pickup_chain: int = 0
var _pickup_last_ms: int = -10000
const PICKUP_SCALE: Array[float] = [1.0, 1.122, 1.26, 1.498, 1.682, 2.0]
const PICKUP_CHAIN_WINDOW_MS: int = 550


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.seed = 2026
	for i in VOICES:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
		_playing_id.append(&"")
	for id in IDS:
		_stream(id)       # 先載入,第一次播放時不會卡頓
	for id: StringName in ATTACK_CUE_GAIN_DB:
		var voice := AudioStreamPlayer.new()
		voice.stream = _stream(id)
		voice.volume_db = ATTACK_CUE_GAIN_DB[id]
		voice.max_polyphony = 2
		add_child(voice)
		_attack_voices[id] = voice
	get_tree().scene_changed.connect(_stop_attack_cues)
	EventBus.player_downed.connect(_stop_attack_cues)
	EventBus.level_started.connect(func(_id: StringName) -> void: _stop_attack_cues())
	EventBus.game_paused.connect(func(paused: bool) -> void:
		if paused:
			_stop_attack_cues())


func play_attack_cue(id: StringName, source: Node2D) -> void:
	if AppLifecycle.is_quitting() or not GameState.sound_on or get_tree().paused:
		return
	var voice: AudioStreamPlayer = _attack_voices.get(id)
	var frame := Engine.get_physics_frames()
	if voice == null or voice.stream == null or frame < _next_cue_frame.get(id, 0):
		return
	_next_cue_frame[id] = frame + ceili(SAME_CUE_INTERVAL * Engine.physics_ticks_per_second)
	voice.play()
	attack_cue_played.emit(id, source)


func _stop_attack_cues() -> void:
	for voice: AudioStreamPlayer in _attack_voices.values():
		voice.stop()
	_next_cue_frame.clear()


func play(id: StringName, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if AppLifecycle.is_quitting() or not GameState.sound_on:
		return
	var stream := _stream(id)
	if stream == null:
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last_played.get(id, -1.0)) < MIN_INTERVAL:
		return
	if _count_playing(id) >= MAX_SAME:
		return
	_last_played[id] = now
	var index := _free_voice()
	var player := _players[index]
	_playing_id[index] = id
	player.stream = stream
	player.volume_db = volume_db
	var jitter: float = PITCH_JITTER.get(id, 0.0)
	player.pitch_scale = maxf(0.25, pitch) * (1.0 + _rng.randf_range(-jitter, jitter))
	player.play()


## Pentatonic rising chime cascade when sweeping rapid XP orb clusters.
func play_pickup_cascade() -> float:
	var now_ms := Time.get_ticks_msec()
	if now_ms - _pickup_last_ms <= PICKUP_CHAIN_WINDOW_MS:
		_pickup_chain = mini(_pickup_chain + 1, PICKUP_SCALE.size() - 1)
	else:
		_pickup_chain = 0
	_pickup_last_ms = now_ms
	var pitch: float = PICKUP_SCALE[_pickup_chain]
	play(&"pickup", -1.5, pitch)
	return pitch


## Harmonic pitch climb for combo milestones (5 / 10 / 20 / 30+).
func play_combo_milestone(combo_count: int) -> float:
	var step := clampi(int(combo_count / 5) - 1, 0, PICKUP_SCALE.size() - 1)
	var pitch: float = PICKUP_SCALE[step]
	play(&"combo", -1.0, pitch)
	if combo_count >= 10:
		play(&"star", -6.0, minf(2.0, pitch * 1.12))
	return pitch


## Layered celebratory chime for forge epic drops, Golden Pass unlocks, climax cut-ins, synergies, and trophies.
func play_fanfare(celebration: StringName = &"epic") -> void:
	if not GameState.sound_on:
		return
	last_fanfare = celebration
	match celebration:
		&"epic":
			play(&"chest_open", 0.0, 1.0)
			play(&"star", -3.0, 1.18)
			play(&"evolve", -4.0, 1.06)
		&"forge":
			play(&"chest_open", -2.0, 1.04)
			play(&"pickup", -4.0, 1.12)
		&"victory":
			play(&"star", -2.0, 1.15)
			play(&"perfect", -3.0, 1.05)
		&"ultimate":
			play(&"whoosh", 0.0, 1.0)
			play(&"crit", -5.0, 1.15)
		&"synergy":
			play(&"magic", -3.0, 1.16)
			play(&"star", -4.5, 1.32)
		&"achievement":
			play(&"perfect", -2.0, 1.12)
			play(&"star", -3.0, 1.34)
		_:
			play(&"evolve", -2.0, 1.04)


## 立刻停止所有音效(例如關掉音效開關時)。
func stop_all() -> void:
	for p in _players:
		p.stop()
	_stop_attack_cues()


## 這個 id 有沒有對應的音效檔(測試用)。
func has_sound(id: StringName) -> bool:
	return _stream(id) != null


func _free_voice() -> int:
	for i in _players.size():
		var k := (_next + i) % _players.size()
		if not _players[k].playing:
			_next = (k + 1) % _players.size()
			return k
	var oldest := _next
	_next = (_next + 1) % _players.size()
	return oldest


func _count_playing(id: StringName) -> int:
	var n := 0
	for i in _players.size():
		if _players[i].playing and _playing_id[i] == id:
			n += 1
	return n


func _stream(id: StringName) -> AudioStream:
	if _cache.has(id):
		return _cache[id]
	var path := "res://assets/sfx/%s.wav" % id
	var stream: AudioStream = load(path) if ResourceLoader.exists(path) else null
	_cache[id] = stream
	return stream
