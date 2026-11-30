extends SceneTree
## Offline native probe. Run against an imported checkout with Godot's Dummy audio driver.
## Uses the chapter resolver and real Music decks. The flow object is never attached or saved.

var failures: Array[String] = []
var music: Variant
var capture: AudioEffectCapture


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _import_matches(path: String) -> bool:
	# A stale editor import can still play perfectly while measuring the wrong audio.
	var remap := ConfigFile.new()
	if remap.load(path + ".import") != OK:
		return false
	var imported: String = remap.get_value("remap", "path", "")
	var fingerprint := FileAccess.get_file_as_string(imported.get_basename() + ".md5")
	return fingerprint.contains('source_md5="%s"' % FileAccess.get_md5(path))


func _sample_bus() -> Dictionary:
	capture.clear_buffer()
	await create_timer(0.25).timeout
	var frames := capture.get_frames_available()
	var energy := 0.0
	var peak := 0.0
	for frame: Vector2 in capture.get_buffer(frames):
		energy += frame.length_squared()
		peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
	var rms := sqrt(energy / maxf(1.0, 2.0 * frames))
	return {"frames": frames, "rms": snappedf(rms, 0.0000001), "peak": snappedf(peak, 0.0000001)}


func _stable_skews(deck: AudioStreamPlayer, bed: AudioStreamPlayer) -> Array[float]:
	var observations: Array[float] = []
	# Discard positions read across a mixer update. A persistent block shift remains measurable.
	for i in 5:
		AudioServer.lock()
		var before := deck.get_playback_position()
		var pressure_pos := bed.get_playback_position()
		if before == deck.get_playback_position():
			observations.append(snappedf((before - pressure_pos) * 1000.0, 0.01))
		AudioServer.unlock()
		await create_timer(0.045).timeout
	return observations


func _track(track: StringName) -> Dictionary:
	music.play(track, 0.0)
	await create_timer(0.16).timeout
	var deck: AudioStreamPlayer = music._players[music._active]
	var bed: AudioStreamPlayer = music._rhythm[music._active]
	var path := "res://assets/music/%s.ogg" % track
	var bed_path := "res://assets/music/%s_pressure.ogg" % track
	var loaded := deck.playing and bed.playing and deck.stream is AudioStreamOggVorbis and bed.stream is AudioStreamOggVorbis
	_check(loaded, "%s: both Vorbis players must start" % track)
	if not loaded:
		return {"track": track, "loaded": false}
	_check(music.playing_track() == track and deck.stream.resource_path == path and bed.stream.resource_path == bed_path,
			"%s: requested and loaded assets disagree" % track)
	_check(_import_matches(path) and _import_matches(bed_path), "%s: stale or missing Godot import" % track)
	_check(deck.stream.loop and bed.stream.loop, "%s: both players must loop" % track)
	var length := deck.stream.get_length()
	_check(length > 58.0 and absf(length - bed.stream.get_length()) < 0.001, "%s: stem length mismatch" % track)
	var skews := await _stable_skews(deck, bed)
	_check(skews.size() >= 3, "%s: fewer than three same-block observations" % track)
	for skew in skews:
		_check(absf(skew) <= 2.0, "%s: same-block startup positions differ by %.2f ms" % [track, skew])
	# Repeated room entry must not restart a playing cue. Compare live playback objects.
	var playback := deck.get_stream_playback()
	var bed_playback := bed.get_stream_playback()
	music.play(track)
	_check(deck.get_stream_playback() == playback and bed.get_stream_playback() == bed_playback,
			"%s: repeated play restarted a stream" % track)
	# Seek only after checking the natural start, to sample a body rather than an opening rest.
	deck.seek(6.0)
	bed.seek(6.0)
	await create_timer(0.10).timeout
	var audio := await _sample_bus()
	_check(audio.frames > 0 and audio.rms > 0.00001, "%s: no decoded music on the mixer bus" % track)
	return {"track": track, "base_sha256": FileAccess.get_sha256(path), "pressure_sha256": FileAccess.get_sha256(bed_path),
			"length_s": snappedf(length, 0.00001), "startup_skew_ms": skews, "pcm": audio}


func _levels() -> Dictionary:
	var deck: AudioStreamPlayer = music._players[music._active]
	var bed: AudioStreamPlayer = music._rhythm[music._active]
	return {"pressure": snappedf(music.pressure_level(), 0.001), "deck_dB": snappedf(deck.volume_db, 0.01),
			"stem_dB": snappedf(bed.volume_db, 0.01), "position_s": snappedf(deck.get_playback_position(), 0.001)}


func _exercise_pressure(state: Variant) -> Dictionary:
	var control := {"quiet": _levels()}
	_check(control.quiet.deck_dB == -9.0 and control.quiet.stem_dB == -60.0 and control.quiet.pressure == 0.0,
			"quiet: expected shipped deck level and parked pressure layer")
	var crowd: Array[Node] = []
	for index in 12:
		var enemy := Node.new()
		root.add_child(enemy)
		enemy.add_to_group(&"enemy")
		crowd.append(enemy)
	state.vigor = 1
	await create_timer(3.0).timeout
	control.danger = _levels()
	_check(control.danger.pressure == 1.0 and absf(control.danger.stem_dB - control.danger.deck_dB + 3.0) < 0.05,
			"high danger: max pressure must reach -3 dB relative to the main deck")
	paused = true
	music.set_ducked(true)
	for enemy in crowd:
		enemy.free()
	await create_timer(1.0).timeout
	control.paused = _levels()
	_check(control.paused.pressure == control.danger.pressure and control.paused.position_s > control.danger.position_s,
			"pause: pressure must freeze while playback advances")
	_check(absf(control.paused.deck_dB - control.danger.deck_dB + 10.0) < 0.05
			and absf(control.paused.stem_dB - control.danger.stem_dB + 10.0) < 0.05,
			"pause: both buses must duck by the shipped 10 dB")
	paused = false
	music.set_ducked(false)
	await create_timer(3.0).timeout
	control.resume = _levels()
	_check(control.resume.pressure == 0.0 and absf(control.resume.stem_dB + 60.0) < 0.05
			and absf(control.resume.deck_dB - control.danger.deck_dB) < 0.05,
			"resume: the absent crowd should now register and the main level should recover")
	state.music_on = false
	music.refresh()
	var released := true
	for bank: Array in [music._players, music._rhythm]:
		for player: AudioStreamPlayer in bank:
			released = released and not player.playing and player.stream == null
	await create_timer(0.10).timeout
	control.muted_pcm = await _sample_bus()
	_check(released and control.muted_pcm.frames > 0 and control.muted_pcm.peak == 0.0,
			"mute: all four decks must release and the capture must contain digital silence")
	var pending: StringName = music.current
	state.music_on = true
	music.refresh()
	await create_timer(0.55).timeout
	control.unmuted_pcm = await _sample_bus()
	_check(music.playing_track() == pending and control.unmuted_pcm.rms > 0.00001,
			"unmute: remembered loop must restart audibly")
	return control


func _run() -> void:
	await process_frame
	music = root.get_node("Music")
	var state := root.get_node("GameState")
	state.music_on = true
	var flow: Variant = load("res://game/flow/main.tscn").instantiate()
	flow.music = music
	var bus := AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus, &"ChapterScoreProbe")
	capture = AudioEffectCapture.new()
	capture.buffer_length = 1.0
	AudioServer.add_bus_effect(bus, capture)
	for bank: Array in [music._players, music._rhythm]:
		for player: AudioStreamPlayer in bank:
			player.bus = &"ChapterScoreProbe"
	var rows: Array[Dictionary] = []
	for chapter in range(1, 7):
		flow.chapter = load("res://data/levels/chapter_%d.tres" % chapter)
		var suffix := "" if chapter == 1 else "_%d" % chapter
		var rooms: Array[StringName] = []
		for i in flow.chapter.level_count():
			var level: LevelData = flow.chapter.get_level(i)
			var actual: StringName = flow._level_track(level)
			rooms.append(actual)
			_check(actual == StringName(("boss" if level.is_boss else "field") + suffix), "chapter %d room %d misrouted" % [chapter, i + 1])
		var boss: StringName = flow._chapter_boss_track()
		_check(boss == StringName("boss" + suffix) and rooms.size() == 6, "chapter %d mid-boss or room-count mismatch" % chapter)
		rows.append({"chapter": chapter, "room_tracks": rooms, "midboss": boss,
				"field_playback": await _track(rooms[0]), "boss_playback": await _track(rooms[-1])})
	var controls := await _exercise_pressure(state)
	music.stop(0.02)
	await create_timer(0.08).timeout
	AudioServer.remove_bus(bus)
	flow.free()
	print("CHAPTER_SCORE_PROBE ", JSON.stringify({"engine": Engine.get_version_info()["string"],
			"driver": AudioServer.get_driver_name(), "mix_rate": AudioServer.get_mix_rate(),
			"playback_source_sha256": FileAccess.get_sha256("res://ui/audio/music.gd"),
			"probe_sha256": FileAccess.get_sha256("res://tools/audio/probe_chapter_score.gd"),
			"chapters": rows, "controls": controls, "failures": failures}))
	quit(0 if failures.is_empty() else 1)
