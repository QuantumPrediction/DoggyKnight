extends SceneTree
## Capture the shipped native voices at unity routing. The Python driver supplies a
## temporary output directory and a time in the chapter-one loop for the mixed take.

var captures: Dictionary[String, AudioEffectCapture] = {}
var voices: Variant
var music: Variant
var source := Node2D.new()
var directory: String
var accepted: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _attach(name_in: String, bus: int) -> void:
	var effect := AudioEffectCapture.new()
	effect.buffer_length = 1.0
	AudioServer.add_bus_effect(bus, effect)
	captures[name_in] = effect


func _clear() -> void:
	for effect: AudioEffectCapture in captures.values():
		effect.clear_buffer()


func _save(take: String) -> void:
	AudioServer.lock()
	for channel: String in captures:
		var effect := captures[channel]
		var frames := effect.get_buffer(effect.get_frames_available())
		var file := FileAccess.open(directory.path_join(take + "-" + channel + ".f32"), FileAccess.WRITE)
		file.store_buffer(frames.to_byte_array())
		file.close()
	AudioServer.unlock()


func _run() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	if args.size() != 2:
		printerr("Expected output directory and field-loop seek position.")
		quit(2)
		return
	directory = args[0]
	voices = root.get_node("Sfx")
	music = root.get_node("Music")
	var state: Variant = root.get_node("GameState")
	root.add_child(source)
	for name_in: String in ["music", "fx"]:
		var bus := AudioServer.bus_count
		AudioServer.add_bus()
		AudioServer.set_bus_name(bus, name_in)
		_attach(name_in, bus)
	_attach("master", 0)
	for bank: Array in [music._players, music._rhythm]:
		for deck: AudioStreamPlayer in bank:
			deck.bus = &"music"
	var levels := {}
	for id: StringName in voices._attack_voices:
		var voice: AudioStreamPlayer = voices._attack_voices[id]
		voice.bus = &"fx"
		levels[id] = voice.volume_db
	voices.attack_cue_played.connect(func(id: StringName, _enemy: Node2D) -> void: accepted.append(String(id)))
	music.stop(0.0)
	voices.stop_all()
	for id: String in ["muted", "straw_windup", "bow_lock"]:
		state.sound_on = id != "muted"
		AudioServer.lock()
		_clear()
		voices.play_attack_cue(&"straw_windup" if id == "muted" else StringName(id), source)
		AudioServer.unlock()
		await create_timer(0.48).timeout
		_save(id)
	# The existing pressure sensor reaches its real maximum from this controlled crowd.
	for i in ceili(music._crowd_full):
		var member := Node.new()
		source.add_child(member)
		member.add_to_group(&"enemy")
	state.music_on = true
	music.play(&"field", 0.0)
	await create_timer(3.2).timeout
	var deck: AudioStreamPlayer = music._players[music._active]
	var layer: AudioStreamPlayer = music._rhythm[music._active]
	levels["field"] = deck.volume_db
	levels["field_pressure"] = layer.volume_db
	AudioServer.lock()
	_clear()
	deck.seek(args[1].to_float())
	layer.seek(args[1].to_float())
	voices.play_attack_cue(&"straw_windup", source)
	voices.play_attack_cue(&"bow_lock", source)
	AudioServer.unlock()
	await create_timer(0.48).timeout
	_save("together")
	var file := FileAccess.open(directory.path_join("native.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"engine": Engine.get_version_info()["string"],
			"driver": AudioServer.get_driver_name(), "rate": AudioServer.get_mix_rate(),
			"pressure": music.pressure_level(), "gain_db": levels, "played": accepted}))
	file.close()
	music.stop(0.02)
	voices.stop_all()
	await create_timer(0.30).timeout
	for bank: Array in [music._players, music._rhythm]:
		for player: AudioStreamPlayer in bank:
			player.bus = &"Master"
	for voice: AudioStreamPlayer in voices._attack_voices.values():
		voice.bus = &"Master"
	AudioServer.remove_bus_effect(0, AudioServer.get_bus_effect_count(0) - 1)
	AudioServer.remove_bus(AudioServer.get_bus_index(&"fx"))
	AudioServer.remove_bus(AudioServer.get_bus_index(&"music"))
	captures.clear()
	source.free()
	await process_frame
	quit()
