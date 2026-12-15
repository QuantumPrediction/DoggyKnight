extends SceneTree
## Run externally against each exported PCK with a new XDG_DATA_HOME.
## This process deliberately exercises isolated local profile writes.

func _initialize() -> void:
	_verify.call_deferred()


func _verify() -> void:
	var art := {
		"combat/field_buff_medallions": Vector2(512, 128),
		"ui/hud_storybook_plate": Vector2(256, 128),
		"vfx/flagship_combat_vfx": Vector2(512, 512),
		"ui/trophy_medallions": Vector2(512, 256)
	}
	for key: String in art:
		var sheet := load("res://assets/illustrated/" + key + ".webp") as Texture2D
		if not sheet or sheet.get_size() != art[key]:
			push_error("Unexpected or missing packed sheet " + key)
			quit(1)
			return
	print("ART04_PCK_OK")
	var state := root.get_node("GameState")
	var gc := load("res://platform/game_center_service.gd")
	var rt := load("res://core/round_table_heroes.gd")
	if not gc.load_state().unlocked.is_empty() or FileAccess.file_exists(rt.STATE_PATH):
		push_error("Use a fresh isolated profile")
		quit(1)
		return
	state.chapter = 1
	state.level_index = 1
	state.satisfaction = 28
	var camp = load("res://game/camp/camp.tscn").instantiate()
	camp.story_override = load("res://core/data/dialogue_script.gd").new()
	root.add_child(camp)
	await process_frame
	await process_frame
	var earned: bool = camp.pet_goldie() and state.satisfaction == 30 and gc.is_unlocked("campfire_pats")
	print("PET ", earned, " satisfaction=", state.satisfaction)
	for pair in [["lancelot_shiba", "recruit_lancelot", 2], ["tristan_corgi", "recruit_tristan", 4]]:
		state.chapters_cleared = pair[2]
		var chosen: Dictionary = rt.set_active_hero(pair[0], state.chapters_cleared)
		var recorded: bool = chosen.ok and rt.active_hero() == StringName(pair[0]) and gc.is_unlocked(pair[1])
		gc.sync_from_state(state.chapters_cleared, 0)
		earned = earned and recorded and gc.load_state().pending.count(pair[1]) == 1
		print("RECRUIT ", pair[0], " ", recorded)
	camp.free()
	for i in 120:
		await process_frame
	if not earned or gc.is_unlocked("full_roster"):
		quit(1)
		return
	print("OFFLINE_REWARDS_PCK_OK")
	for cue: String in ["attack", "cheer", "pet", "alert", "sleepy"]:
		var wav := load("res://assets/sfx/voices/canine_%s.wav" % cue) as AudioStream
		if wav == null:
			push_error("Missing packed canine voice cue: " + cue)
			quit(1)
			return
	var syn := load("res://game/progression/royal_synergies.gd")
	var trials := load("res://game/progression/kingdom_trials.gd")
	if syn == null or trials == null or syn.CROSS_SYNERGIES.size() != 10 or syn.RELICS.size() != 18:
		push_error("Missing packed v1.2 RoyalSynergies or KingdomTrials")
		quit(1)
		return
	var rush_lvl = trials.build_boss_rush_level()
	if rush_lvl == null or rush_lvl.waves.size() != 6:
		push_error("Packed 6-Boss Rush level failed to build")
		quit(1)
		return
	print("V12_SOUL_PCK_OK 5 canine voices, 10 cross-synergies, 18 relics, 6-Boss Rush")
	quit(0)
