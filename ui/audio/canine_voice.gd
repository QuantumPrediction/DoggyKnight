class_name CanineVoice
extends RefCounted
## 8-Breed Emotional Canine Vocal Engine (v1.2 Living Storybook Soul).
## Plays warm, expressive, non-human canine barks/cheers/pet-yips/alerts/sleepy-sighs
## pitch-tailored to each playable dog knight breed without mutating locked Sfx.IDS.

const CUES: Dictionary = {
	&"attack": "res://assets/sfx/voices/canine_attack.wav",
	&"cheer": "res://assets/sfx/voices/canine_cheer.wav",
	&"pet": "res://assets/sfx/voices/canine_pet.wav",
	&"alert": "res://assets/sfx/voices/canine_alert.wav",
	&"sleepy": "res://assets/sfx/voices/canine_sleepy.wav",
}

## Breed pitch multipliers (Golden warm baritone, Shiba crisp heroic, Corgi bright cheerful, Bulldog deep gravelly).
const BREED_PITCH: Dictionary = {
	&"golden_knight": 1.00,
	&"golden_mage": 1.08,
	&"golden_archer": 1.05,
	&"shield_warden": 0.86,
	&"storm_weaver": 1.14,
	&"dawn_knight": 0.96,
	&"lancelot_shiba": 1.18,
	&"tristan_corgi": 1.28,
	&"bulldog": 0.76,
	&"knight": 1.00,
	&"mage": 1.08,
	&"archer": 1.05,
}

const MIN_INTERVAL_MS: int = 120

static var _cache: Dictionary = {}
static var _last_played_ms: Dictionary = {}
static var _voice_rng := RandomNumberGenerator.new()


static func active_breed() -> StringName:
	var rt := RoundTableHeroes.active_hero()
	if rt != &"":
		return rt
	return GameState.current_character()


static func pitch_for_breed(breed: StringName) -> float:
	if BREED_PITCH.has(breed):
		return float(BREED_PITCH[breed])
	return 1.0


static func stream_for(cue: StringName) -> AudioStream:
	if not CUES.has(cue):
		return null
	if _cache.has(cue):
		return _cache[cue] as AudioStream
	var path: String = CUES[cue]
	if not ResourceLoader.exists(path):
		return null
	var res := load(path) as AudioStream
	if res != null:
		_cache[cue] = res
	return res


static func clear_cache() -> void:
	_cache.clear()
	_last_played_ms.clear()


## Plays an expressive breed-matched canine vocal cue. Obeys GameState.sound_on and throttles rapid bursts.
static func play(cue: StringName, breed: StringName = &"", volume_db: float = -4.5) -> bool:
	if AppLifecycle.is_quitting() or not GameState.sound_on:
		return false
	var resolved_breed := breed if breed != &"" else active_breed()
	var stream := stream_for(cue)
	if stream == null:
		return false
	var now := Time.get_ticks_msec()
	var prev := int(_last_played_ms.get(cue, -MIN_INTERVAL_MS))
	if now - prev < MIN_INTERVAL_MS:
		return false
	_last_played_ms[cue] = now

	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return false
	var sfx_node := tree.root.get_node_or_null(^"Sfx")
	var host: Node = sfx_node if sfx_node != null else tree.root
	var player := host.get_node_or_null(^"_CanineVoicePlayer") as AudioStreamPlayer
	if player == null:
		player = AudioStreamPlayer.new()
		player.name = "_CanineVoicePlayer"
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		host.add_child(player)
	var base_pitch := pitch_for_breed(resolved_breed)
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = clampf(base_pitch * _voice_rng.randf_range(0.96, 1.04), 0.65, 1.55)
	if DisplayServer.get_name() != "headless":
		player.play()
	return true
