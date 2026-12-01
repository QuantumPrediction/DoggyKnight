extends "probe.gd"
## Adversarial but plausible press/release boundary. The previous physical gesture
## originates in PLAYING. The new key has a down, normal OS echoes and one release.
## The unlimited camp makes accidental re-entry observable without a reward cap.

func held_case(i: int) -> void:
	var name: String = ACTIVITIES[i]
	var command: String = ["enter","space","pad_a"][i]
	data.chapter = CHAPTERS[i]
	data.level_index = 1
	data.vigor = 5
	data.satisfaction = 10
	data.snacks = 11
	data.next_level_bonus = 0.0
	var camp := (load("res://game/camp/camp.tscn") as PackedScene).instantiate()
	camp.config = camp.config.duplicate()
	camp.config.minigame_plays_per_visit = 0
	root.add_child(camp)
	await frames(3)
	camp.skip_story()
	while camp.is_story_playing(): await frames(1)
	await frames(48)
	counts={"opened":0,"finished":0,"closed":0}
	transitions=[]
	camp.minigame_opened.connect(note_open)
	camp.minigame_closed.connect(func(_s,_g):counts.closed+=1)
	await click("enter")
	var mini: Node = camp.get_minigame()
	var row := {"activity":name,"fresh_command":command}
	cases.append(row)
	if mini==null:
		faults.append(name+" enter failed"); persist();quit(2);return
	while int(mini.state)!=ACTIVE or float(mini.time_left)>.034:
		await frames(1)
	row["held_from_play_seconds_left"] = snappedf(mini.time_left,0.0001)
	var play_at: Vector2 = SAFE.get_safe_rect().get_center()
	input("touch",true,play_at)
	while int(mini.state)!=RESULTS:
		await frames(1)
	row["bank_at_result"]=bank()
	row["score"]=mini.score
	row["grade"]=mini.grade
	while float(mini.get_state_time()) < float(mini.config.results_min_sec)-0.023:
		await frames(1)
	row["early_fresh_sec"]=snappedf(mini.get_state_time(),0.0001)
	input(command,true,Vector2.ZERO)
	input(command,false,Vector2.ZERO)
	var still_open: bool = camp.get_minigame()==mini
	row["early_fresh_rejected"] = still_open
	if not still_open:
		faults.append(name+" premature new press");persist();quit(2);return
	while float(mini.get_state_time()) < float(mini.config.results_min_sec)+0.001:
		await frames(1)
	row["late_release_sec"]=snappedf(mini.get_state_time(),0.0001)
	var btn := mini.find_child("ReturnToCamp",true,false) as Control
	var at := btn.get_global_rect().get_center() if btn!=null else play_at
	input("touch",false,at)
	await frames(1)
	row["previous_playing_touch_released_on_action_kept_open"] = camp.get_minigame()==mini
	if camp.get_minigame()!=mini:
		faults.append(name+" previous playing touch released into results");persist();quit(2);return
	row["next_down_sec"]=snappedf(mini.get_state_time(),0.0001)
	input(command,true,Vector2.ZERO)
	await frames(3)
	row["closed_on_down"] = counts.closed>0
	for n in 3:
		if command!="pad_a": input(command,true,Vector2.ZERO,true)
		await frames(4)
	row["during_echo"]=counts.duplicate()
	input(command,false,Vector2.ZERO)
	await frames(10)
	row["after_release"]=counts.duplicate()
	row["fresh_return_works"] = (camp.get_minigame()==null)
	if not row.fresh_return_works and counts.opened==1:
		await click("touch",SAFE.get_safe_rect().position+Vector2(4,4))
	row["before_fresh_reentry"]=counts.duplicate()
	row["focus_on_menu"]=focus_name()
	row["bank_on_menu"]=bank()
	await click("enter")
	row["after_fresh_press"]=counts.duplicate()
	row["bank_after_reentry"]=bank()
	print("HELD_ROW ",name," early=",row.early_fresh_sec," release=",row.late_release_sec," new=",row.next_down_sec," return=",row.fresh_return_works," opens=",counts.opened)
	camp.queue_free()
	await frames(8)

func run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME")
	if not out.is_absolute_path() or not profile.is_absolute_path() or not OS.get_user_data_dir().begins_with(profile+"/"):
		push_error("Isolated data home required");quit(2);return
	TranslationServer.set_locale("zh_TW")
	root.size=Vector2i(360,640)
	width=360
	SAFE.simulate_notch=false
	await frames(3)
	data=root.get_node("GameState")
	data.music_on=false
	data.sound_on=false
	data.haptics_on=false
	node_added.connect(func(n:Node):
		var sc:=n.get_script() as Script
		if sc and sc.resource_path.begins_with("res://game/minigames/") and sc.resource_path.ends_with("_minigame.gd"):
			var cfg: Resource=n.config.duplicate()
			cfg.rng_seed=461
			n.config=cfg)
	for i in 3: await held_case(i)
	persist()
	print("HELD_OBSERVED ",edition," ",cases.size(), " problems=",faults)
	quit(0 if faults.is_empty() else 2)
