extends Node
## Live OpenGL Flagship App Store Showcase, Visual Audit & App Preview Frame Capturer.
## Captures:
## 1) Sprint 14 Visual Audit frames at 360x640 & 390x844 notched -> docs/validation/dual-ai-foundation/frames/
## 2) 15 native 1080x1920 App Store showcase sources (5 diverse biomes/screens x 3 locales)
##    with authentic touch-only mobile HUD (force_touch_hints=true, compact_hud=true).
## 3) Sequential live OpenGL motion frames for the 20s App Store Preview video.

const AUDIT_DIR := "res://docs/validation/dual-ai-foundation/frames"
const STORE_TMP := "/tmp/doggyknight_flagship_store"
const VIDEO_TMP := "/tmp/doggyknight_preview_frames"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(AUDIT_DIR))
	DirAccess.make_dir_recursive_absolute(STORE_TMP)
	DirAccess.make_dir_recursive_absolute(VIDEO_TMP)
	_run.call_deferred()


func _set_window(sz: Vector2i, notch: bool) -> void:
	get_tree().root.size = sz
	SafeArea.simulate_notch = notch
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame


func _snap_abs(path: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_tree().root.get_texture().get_image()
	img.save_png(path)


func _snap_audit(name: String) -> void:
	var full := ProjectSettings.globalize_path(AUDIT_DIR + "/" + name)
	await _snap_abs(full)
	print("AUDIT ", name)


func _build_combat_climax_scene(colorblind: bool, toast_ach: String = "", bg_path: String = "res://assets/backgrounds/meadow.tscn", stage_ch: int = 1, stage_num: int = 1) -> Dictionary:
	GameState.reset_run()
	GameState.select_character(&"golden_knight")
	RoundTableHeroes.clear_active()
	ControlsConfig.set_colorblind_safe(colorblind)

	var arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	arena.spawn_telegraph_time = 0.0
	add_child(arena)
	arena.set_background(load(bg_path) as PackedScene)
	arena.setup_stage_props(stage_ch, stage_num)

	var hud := preload("res://ui/hud/hud.tscn").instantiate() as Control
	add_child(hud)

	var p := arena.player as GoldiePlayer
	p.global_position = Vector2(88, 206)
	p.facing = Vector2(0.7, -0.7).normalized()
	p.sprite.play(&"attack")

	# Spawn lively enemy crowd around the knight (instantly active, zero spawn arrival rings!)
	var foe_spots: Array[Vector2] = [
		Vector2(114, 182), Vector2(128, 168), Vector2(96, 162), Vector2(68, 174),
		Vector2(132, 198), Vector2(76, 148), Vector2(118, 146), Vector2(56, 192),
	]
	for pt in foe_spots:
		var e := arena.spawn_enemy(&"scarecrow", pt) as Node2D
		if e != null:
			e.set_physics_process(false)
			for child in e.get_children():
				if child is AttackTelegraph:
					child.queue_free()

	# Add painted crescent SwingTrail + vivid Chain Rune / Comet Seal / Gale Disc synergy volley!
	var trail := SwingTrail.new()
	trail.facing_angle = p.facing.angle()
	trail.arc = deg_to_rad(175.0)
	trail.inner_radius = 10.0
	trail.outer_radius = 34.0
	trail.color = Color("fff2b8")
	trail.sweep_time = 0.25
	trail.fade_time = 0.25
	arena.fx_layer.add_child(trail)
	trail.set_process(false)
	trail.global_position = p.global_position
	trail._age = 0.20
	trail.queue_redraw()

	var volley := TechniqueVolley.new()
	volley.caster = weakref(p)
	volley.ranks = Vector3i(3, 3, 3)
	volley.heading = p.facing
	volley.age = 0.08
	volley.travel_left = 26.0
	volley.blade_at = Vector2(124, 172)
	volley.arcs = [
		{"from": Vector2(104, 192), "to": Vector2(114, 182), "until": 0.24, "pair": &"arc_star"},
		{"from": Vector2(114, 182), "to": Vector2(128, 168), "until": 0.24, "pair": &"arc_gale"},
		{"from": Vector2(114, 182), "to": Vector2(96, 162), "until": 0.24, "pair": &""},
	]
	volley.stars = [
		{"at": Vector2(96, 162), "due": 0.03, "echo": false, "struck": true, "pair": &"gale_star"},
		{"at": Vector2(128, 168), "due": 0.20, "echo": false, "struck": false, "pair": &""},
	]
	arena.fx_layer.add_child(volley)
	volley.set_physics_process(false)
	volley.global_position = Vector2(104, 192)
	var brush := preload("res://ui/hud/technique_brush.gd").new()
	volley.add_child(brush)

	# Crisp damage pop numbers & colorblind telegraph if requested
	CombatFx.damage_number(p, 48, Vector2(114, 172), DamageNumber.Style.CRIT)
	CombatFx.damage_number(p, 32, Vector2(96, 152), DamageNumber.Style.ULTIMATE)
	CombatFx.damage_number(p, 24, Vector2(128, 158), DamageNumber.Style.NORMAL)
	arena.spawn_exp_orb(Vector2(74, 196), 2)
	arena.spawn_exp_orb(Vector2(102, 214), 5)

	if colorblind:
		var t_circle := AttackTelegraph.make_circle(24.0)
		t_circle.progress = 0.72
		arena.ground_layer.add_child(t_circle)
		t_circle.global_position = Vector2(68, 174)
		var t_line := AttackTelegraph.make_line(Vector2(0.0, 1.0), 74.0, 18.0)
		t_line.progress = 0.68
		arena.ground_layer.add_child(t_line)
		t_line.global_position = Vector2(118, 128)

	EventBus.vigor_changed.emit(92, 100)
	EventBus.exp_changed.emit(65, 100)
	EventBus.loyalty_changed.emit(100.0, 100.0)
	EventBus.combo_changed.emit(24)
	EventBus.player_tactics_changed.emit({
		"hero": &"knight", "phase": &"ready", "attack_left": 0.0, "attack_total": 0.5,
		"warning_count": 1 if colorblind else 0, "locked_warning_count": 1 if colorblind else 0,
		"roll": &"absent", "dash_left": 0.0, "dash_total": 2.2, "dash_active": false,
	})
	if toast_ach != "":
		hud.achievement_toast.enqueue(GameCenterService.spec_for(toast_ach))
	return {"arena": arena, "hud": hud, "volley": volley, "trail": trail}


func _build_boss_throne_scene() -> Dictionary:
	GameState.reset_run()
	GameState.select_character(&"golden_knight")
	RoundTableHeroes.clear_active()
	var arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	arena.spawn_telegraph_time = 0.0
	add_child(arena)
	arena.set_background(load("res://assets/backgrounds/throne_hall.tscn") as PackedScene)
	arena.setup_stage_props(6, 6)

	var hud := preload("res://ui/hud/hud.tscn").instantiate() as Control
	add_child(hud)

	var p := arena.player as GoldiePlayer
	p.global_position = Vector2(90, 232)
	p.facing = Vector2.UP
	arena.spawn_companion(&"bulldog")
	arena.spawn_companion(&"lancelot")
	arena.spawn_companion(&"tristan")
	arena.spawn_companion(&"gawain")

	var boss := arena.spawn_enemy(&"mordred", Vector2(90, 134)) as Node2D
	if boss != null:
		boss.set_physics_process(false)
		for child in boss.get_children():
			if child is AttackTelegraph:
				child.queue_free()

	var cleave := AttackTelegraph.make_sector(68.0, Vector2(0.0, 1.0), deg_to_rad(36.0))
	cleave.progress = 0.68
	arena.ground_layer.add_child(cleave)
	cleave.global_position = Vector2(90, 140)

	var lance_l := AttackTelegraph.make_line(Vector2(-0.34, 0.94).normalized(), 92.0, 18.0)
	lance_l.progress = 0.56
	arena.ground_layer.add_child(lance_l)
	lance_l.global_position = Vector2(68, 138)

	var lance_r := AttackTelegraph.make_line(Vector2(0.34, 0.94).normalized(), 92.0, 18.0)
	lance_r.progress = 0.56
	arena.ground_layer.add_child(lance_r)
	lance_r.global_position = Vector2(112, 138)

	EventBus.boss_appeared.emit(&"mordred")
	EventBus.boss_hp_changed.emit(680, 1000)
	EventBus.vigor_changed.emit(86, 100)
	EventBus.loyalty_changed.emit(100.0, 100.0)
	EventBus.companion_guard_state.emit(&"ready", 0.0, 0.0)
	EventBus.player_tactics_changed.emit({
		"hero": &"knight", "phase": &"ready", "attack_left": 0.0, "attack_total": 0.5,
		"warning_count": 0, "locked_warning_count": 0,
		"roll": &"absent", "dash_left": 0.0, "dash_total": 2.2, "dash_active": false,
	})
	return {"arena": arena, "hud": hud, "telegraphs": [cleave, lance_l, lance_r]}


func _build_camp_scene() -> Node:
	GameState.reset_run()
	GameState.vigor = 85
	GameState.satisfaction = 60
	GameState.level_index = 3
	var camp := preload("res://game/camp/camp.tscn").instantiate()
	add_child(camp)
	return camp


func _free_scene(dict: Dictionary) -> void:
	for k in ["hud", "arena"]:
		if dict.has(k):
			var raw: Variant = dict[k]
			if is_instance_valid(raw):
				(raw as Node).queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _skip_camp_story(camp: Node) -> void:
	for _i in 60:
		if not camp.has_method(&"is_story_playing") or not bool(camp.call(&"is_story_playing")):
			return
		if camp.has_method(&"skip_story"):
			camp.call(&"skip_story")
		await get_tree().process_frame


func _run() -> void:
	GameState.profile = ProfileState.defaults()
	GameState.profile.journey.seen_stages = ["1-1", "1-2", "1-3", "1-4", "1-5", "1-6", "2-1"]
	GameState.profile.hero_shards = 45
	GameState.profile.store.all_heroes = true
	GameState.profile.store.verified = true
	GameState.equipment = EquipmentInventory.defaults()
	GameState.equipment.coins = 1280
	GameState.equipment.gems = 640
	GameState.chapters_cleared = 5
	GameState.endless_best = 24
	var audit_gc := "user://flagship_audit_gc.cfg"
	if FileAccess.file_exists(audit_gc):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(audit_gc))
	GameCenterService.sync_from_state(5, 24, audit_gc)
	GameCenterService.unlock("excalibur_drawn", audit_gc)
	GameCenterService.unlock("combo_25", audit_gc)
	GameCenterService.unlock("synergy_spark", audit_gc)

	# -------------------------------------------------------------------------
	# PART 1: SPRINT 14 LIVE OPENGL VISUAL AUDIT FRAMES (360x640 & 390x844)
	# -------------------------------------------------------------------------
	UiKit.force_touch_hints = true
	LocaleService.apply_locale("zh_TW", false)
	await _set_window(Vector2i(360, 640), false)

	# 1a. Keynote Excalibur Pull with Sunburst God-Rays & Embers (72%)
	var pull := ExcaliburPullOverlay.new()
	pull.achievement_state_path = audit_gc
	add_child(pull)
	await get_tree().process_frame
	pull.set_preview_progress(0.72)
	pull._time = 1.4
	pull._gauge_canvas.queue_redraw()
	await _snap_audit("flagship_excalibur_keynote_360x640.png")
	pull.queue_free()
	await get_tree().process_frame

	# 1b. JourneyPanel 4th "Trophies" Tab (30 Game Center Achievements)
	var jp := JourneyPanel.new()
	jp.gc_state_path = audit_gc
	add_child(jp)
	await get_tree().process_frame
	jp.select_tab("trophies")
	await _snap_audit("flagship_trophies_360x640.png")
	jp.queue_free()
	await get_tree().process_frame

	# 1c. PurchaseSettings Accessibility & 120Hz Row on Notched 390x844
	await _set_window(Vector2i(390, 844), true)
	var store := CommerceMockSaveStore.new()
	store.delete()
	var svc := PurchaseService.new(
		store,
		func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment},
		func(_d: Dictionary) -> void: pass
	)
	var settings := PurchaseSettings.new()
	settings.service = svc
	add_child(settings)
	await get_tree().process_frame
	await _snap_audit("flagship_settings_a11y_390x844.png")
	settings.queue_free()
	await get_tree().process_frame

	# 1d. Colorblind-Safe Telegraphs + Achievement Toast in Live Combat (360x640)
	await _set_window(Vector2i(360, 640), false)
	ControlsConfig.set_compact_hud(true)
	var cb_scene := _build_combat_climax_scene(true, "combo_25")
	await get_tree().create_timer(0.28).timeout
	await _snap_audit("flagship_colorblind_toast_360x640.png")
	await _free_scene(cb_scene)
	ControlsConfig.set_colorblind_safe(false)

	# 1e. ART_ORDER_04 Field Buff Medallions Live Audit (Healing Fountain + Elite/Boss Chests)
	var fb_arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	fb_arena.spawn_telegraph_time = 0.0
	add_child(fb_arena)
	fb_arena.set_background(load("res://assets/backgrounds/misty_lake.tscn") as PackedScene)
	fb_arena.setup_stage_props(3, 1)
	var fb_hud := preload("res://ui/hud/hud.tscn").instantiate() as Control
	add_child(fb_hud)
	var chest_s := preload("res://game/combat/chest.tscn").instantiate() as TreasureChest
	chest_s.tier = 1
	fb_arena.fx_layer.add_child(chest_s)
	chest_s.global_position = Vector2(68, 178)
	chest_s.set_physics_process(false)
	chest_s.queue_redraw()
	var chest_p := preload("res://game/combat/chest.tscn").instantiate() as TreasureChest
	chest_p.tier = 2
	fb_arena.fx_layer.add_child(chest_p)
	chest_p.global_position = Vector2(114, 178)
	chest_p.set_physics_process(false)
	chest_p.queue_redraw()
	await _snap_audit("flagship_field_buffs_360x640.png")
	fb_hud.queue_free()
	fb_arena.queue_free()
	await get_tree().process_frame

	if "--audit-only" in OS.get_cmdline_user_args():
		print("FLAGSHIP_AUDIT_ONLY_DONE")
		get_tree().quit(0)
		return

	# -------------------------------------------------------------------------
	# PART 2: 15 NATIVE 1080x1920 STOREFRONT SHOWCASE SOURCES (zh_TW / en / ja)
	# -------------------------------------------------------------------------
	await _set_window(Vector2i(1080, 1920), false)
	ControlsConfig.set_compact_hud(true)
	ControlsConfig.set_colorblind_safe(false)

	for loc: String in ["zh_TW", "en", "ja"]:
		LocaleService.apply_locale(loc, false)
		var ldir: String = STORE_TMP + "/" + loc
		DirAccess.make_dir_recursive_absolute(ldir)

		# Card 1: Explosive Combat + Synergy Burst (ZERO debug box, ZERO PC Q key!)
		var s1 := _build_combat_climax_scene(false, "")
		await get_tree().process_frame
		await _snap_abs(ldir + "/combat.png")
		await _free_scene(s1)

		# Card 2: 8 Legendary Dog Heroes & Royal Wardrobe (all 6 base unlocked + Lancelot Shiba banner)
		RoundTableHeroes.set_active_hero(&"lancelot_shiba", 5)
		var picker := HeroClassSelect.new()
		add_child(picker)
		await get_tree().process_frame
		await _snap_abs(ldir + "/heroes.png")
		picker.queue_free()
		RoundTableHeroes.clear_active()
		await get_tree().process_frame

		# Card 3: Roguelite Trick Synergy Cards on dedicated CanvasLayer 20 above 2K Enchanted Misty Lake
		var bg_arena := _build_combat_climax_scene(false, "", "res://assets/backgrounds/misty_lake.tscn", 3, 1)
		var modal_layer := CanvasLayer.new()
		modal_layer.layer = 20
		add_child(modal_layer)
		var trick_menu := preload("res://ui/trick_choice/trick_choice.tscn").instantiate() as TrickChoiceMenu
		modal_layer.add_child(trick_menu)
		trick_menu.show_options([
			TrickDeck.load_trick(&"arc_rune"),
			TrickDeck.load_trick(&"starfall"),
			TrickDeck.load_trick(&"gale_disc"),
		])
		await get_tree().create_timer(0.12).timeout
		await _snap_abs(ldir + "/tricks.png")
		modal_layer.queue_free()
		await _free_scene(bg_arena)

		# Card 4: Epic 2K Throne Hall Living Boss Climax (all 5 Dog Knights vs Living Boss Mordred!)
		var s4 := _build_boss_throne_scene()
		await get_tree().create_timer(0.10).timeout
		await _snap_abs(ldir + "/boss.png")
		await _free_scene(s4)

		# Card 5: Starlit Cozy Campfire Petting Goldie under Shooting Star (post-dialogue!)
		var camp := _build_camp_scene()
		await get_tree().process_frame
		await get_tree().process_frame
		await _skip_camp_story(camp)
		for _f in 20:
			await get_tree().process_frame
		if camp.has_method(&"finish_intro"):
			camp.call(&"finish_intro")
		if camp.has_method(&"spawn_shooting_star"):
			camp.call(&"spawn_shooting_star")
		for _f in 8:
			await get_tree().process_frame
		if camp.has_method(&"pet_goldie"):
			camp.call(&"pet_goldie")
		for _f in 12:
			await get_tree().process_frame
		await _snap_abs(ldir + "/camp.png")
		camp.queue_free()
		await get_tree().process_frame
		print("STORE_LOCALE_DONE ", loc)

	if "--store-only" in OS.get_cmdline_user_args():
		UiKit.force_touch_hints = false
		ControlsConfig.set_compact_hud(false)
		ControlsConfig.set_colorblind_safe(false)
		LocaleService.apply_locale("zh_TW", false)
		if FileAccess.file_exists(audit_gc):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(audit_gc))
		store.delete()
		print("FLAGSHIP_STORE_ONLY_DONE")
		get_tree().quit(0)
		return

	# -------------------------------------------------------------------------
	# PART 3: LIVE OPENGL MOTION SEQUENCES FOR APP PREVIEW VIDEO (720x1280)
	# -------------------------------------------------------------------------
	LocaleService.apply_locale("en", false)
	await _set_window(Vector2i(720, 1280), false)
	var frame_idx := 0

	# Beat 1 (36 frames @ 12fps = 3.0s): Keynote Excalibur Pull 12% -> 100%
	var vp := ExcaliburPullOverlay.new()
	vp.achievement_state_path = audit_gc
	add_child(vp)
	await get_tree().process_frame
	for i in 36:
		var prog := clampf(0.12 + float(i) / 31.0 * 0.88, 0.0, 1.0)
		vp.set_preview_progress(prog)
		vp._time = float(i) * 0.08
		if i == 31:
			vp._flash.color.a = 0.72
		elif i > 31:
			vp._flash.color.a = maxf(0.0, 0.72 - float(i - 31) * 0.16)
		vp._gauge_canvas.queue_redraw()
		await _snap_abs("%s/frame_%04d.png" % [VIDEO_TMP, frame_idx])
		frame_idx += 1
	vp.queue_free()
	await get_tree().process_frame

	# Beat 2 (48 frames @ 12fps = 4.0s): Explosive 2K Meadow Combat + Rotating Synergies
	var v2 := _build_combat_climax_scene(false, "combo_25")
	var v2_volley := v2["volley"] as TechniqueVolley
	var v2_trail := v2["trail"] as SwingTrail
	var v2_player := (v2["arena"] as CombatArena).player as GoldiePlayer
	for i in 48:
		var t := float(i) * 0.08
		v2_trail._age = fmod(t, 0.42)
		v2_trail.facing_angle = -0.9 + sin(t * 2.2) * 0.65
		v2_trail.queue_redraw()
		v2_volley.age = fmod(t * 0.45, 0.24)
		v2_volley.blade_at = Vector2(102.0 + fmod(t * 36.0, 42.0), 186.0 - fmod(t * 24.0, 32.0))
		v2_volley.queue_redraw()
		v2_player.global_position = Vector2(88.0 + sin(t * 2.5) * 6.0, 206.0 + cos(t * 2.0) * 3.0)
		if i % 6 == 0:
			EventBus.combo_changed.emit(12 + i / 2)
		await _snap_abs("%s/frame_%04d.png" % [VIDEO_TMP, frame_idx])
		frame_idx += 1
	await _free_scene(v2)

	# Beat 3 (42 frames @ 12fps = 3.5s): 2K Throne Hall Living Boss Mordred Climax
	var v3 := _build_boss_throne_scene()
	var v3_telegraphs: Array = v3.get("telegraphs", [])
	for i in 42:
		var pulse := fmod(0.28 + float(i) * 0.032, 0.96)
		for tg in v3_telegraphs:
			if is_instance_valid(tg):
				(tg as AttackTelegraph).progress = pulse
		await get_tree().process_frame
		await _snap_abs("%s/frame_%04d.png" % [VIDEO_TMP, frame_idx])
		frame_idx += 1
	await _free_scene(v3)

	# Beat 4 (36 frames @ 12fps = 3.0s): Cozy Campfire Petting Goldie (post-dialogue!)
	var v4 := _build_camp_scene()
	await get_tree().process_frame
	await get_tree().process_frame
	await _skip_camp_story(v4)
	for _f in 12:
		await get_tree().process_frame
	if v4.has_method(&"finish_intro"):
		v4.call(&"finish_intro")
	if v4.has_method(&"spawn_shooting_star"):
		v4.call(&"spawn_shooting_star")
	for i in 36:
		if i == 8 and v4.has_method(&"pet_goldie"):
			v4.call(&"pet_goldie")
		await get_tree().process_frame
		await _snap_abs("%s/frame_%04d.png" % [VIDEO_TMP, frame_idx])
		frame_idx += 1
	v4.queue_free()
	await get_tree().process_frame

	# Restore clean defaults
	UiKit.force_touch_hints = false
	ControlsConfig.set_compact_hud(false)
	ControlsConfig.set_colorblind_safe(false)
	LocaleService.apply_locale("zh_TW", false)
	if FileAccess.file_exists(audit_gc):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(audit_gc))
	store.delete()
	print("FLAGSHIP_CAPTURE_DONE video_frames=", frame_idx)
	get_tree().quit(0)
