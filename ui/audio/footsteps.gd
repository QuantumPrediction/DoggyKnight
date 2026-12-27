class_name Footsteps
extends RefCounted
## 分地形的腳步聲(v1.4 Phase 2):草地、石板、木板、沙灘、雪地、淺水。
##
## 用法:場景背景載入時呼叫 Footsteps.set_stage("bridge");金毛每踏一步呼叫 Footsteps.step()。
## 音檔在 assets/sfx/steps/step_<地形>.wav,由 tools/audio/make_footsteps.py 以程式合成(沒有外部錄音)。
## 音量很小,襯在音樂與打擊聲之下;遵守 GameState.sound_on;不改動 Sfx.IDS。
## 音高用自己的亂數,不碰戰鬥用的亂數。

const SURFACES: Array[StringName] = [&"grass", &"stone", &"wood", &"sand", &"snow", &"water"]
const PATH: String = "res://assets/sfx/steps/step_%s.wav"
const DEFAULT_SURFACE: StringName = &"grass"
## 36 關各自的地面(沒有列出的關卡用草地)。
const STAGE_SURFACE: Dictionary = {
	"bridge": &"wood",
	"castle_town": &"stone", "castle_courtyard": &"stone", "royal_library": &"wood", "castle_wall": &"stone",
	"misty_lake": &"water", "crystal_cave": &"stone", "morgana_tower": &"stone", "tower_top": &"stone",
	"golden_beach": &"sand", "sea_cliffs": &"stone", "pirate_ship": &"wood", "coral_reef": &"water",
	"sunken_city": &"water", "sunken_palace": &"water",
	"snowfield": &"snow", "ice_cave": &"snow", "hot_springs": &"water", "avalanche_pass": &"snow",
	"volcano": &"stone", "dragon_nest": &"stone",
	"occupied_town": &"stone", "throne_hall": &"stone", "avalon_gate": &"stone",
}
const VOLUME_DB: float = -17.0
const MIN_INTERVAL_MS: int = 90
const PITCH_JITTER: float = 0.07
const VOICES: int = 2

static var surface: StringName = DEFAULT_SURFACE
## 測試用:最後一次踏在哪一種地面、一共踏了幾步。
static var last_surface: StringName = &""
static var step_count: int = 0

static var _cache: Dictionary = {}
static var _last_ms: int = -100000
static var _next_voice: int = 0
static var _rng := RandomNumberGenerator.new()


static func surface_for(stage_id: String) -> StringName:
	return STAGE_SURFACE.get(stage_id, DEFAULT_SURFACE) as StringName


## 背景換場時呼叫。
static func set_stage(stage_id: String) -> void:
	surface = surface_for(stage_id)


static func stream_for(kind: StringName) -> AudioStream:
	if not SURFACES.has(kind):
		return null
	if _cache.has(kind):
		return _cache[kind] as AudioStream
	var path := PATH % kind
	var stream: AudioStream = load(path) as AudioStream if ResourceLoader.exists(path) else null
	if stream != null:
		_cache[kind] = stream
	return stream


## 踏一步。傳回這一步有沒有發出聲音(關掉音效或踏得太密時不發聲)。
static func step(kind: StringName = &"") -> bool:
	if AppLifecycle.is_quitting() or not GameState.sound_on:
		return false
	var resolved := kind if kind != &"" else surface
	var stream := stream_for(resolved)
	if stream == null:
		return false
	var now := Time.get_ticks_msec()
	if now - _last_ms < MIN_INTERVAL_MS:
		return false
	_last_ms = now
	last_surface = resolved
	step_count += 1
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return true
	var sfx_node := tree.root.get_node_or_null(^"Sfx")
	var host: Node = sfx_node if sfx_node != null else tree.root
	var voice_name := "_FootstepVoice%d" % _next_voice
	# 左右腳輪流用兩個聲道,音高一高一低。
	var paw_pitch := 1.04 if _next_voice == 0 else 0.96
	_next_voice = (_next_voice + 1) % VOICES
	var player := host.get_node_or_null(NodePath(voice_name)) as AudioStreamPlayer
	if player == null:
		player = AudioStreamPlayer.new()
		player.name = voice_name
		host.add_child(player)
	player.stream = stream
	player.volume_db = VOLUME_DB
	player.pitch_scale = paw_pitch * (1.0 + _rng.randf_range(-PITCH_JITTER, PITCH_JITTER))
	if DisplayServer.get_name() != "headless":
		player.play()
	return true


## 測試用:清除間隔計時與計數。
static func reset_for_tests() -> void:
	_last_ms = -100000
	last_surface = &""
	step_count = 0
	surface = DEFAULT_SURFACE
