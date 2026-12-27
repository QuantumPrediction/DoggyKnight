class_name RoundTableHeroes
extends RefCounted
## Playable Multi-Breed Round Table Hero service & ART_ORDER_03 Batch 2 loader
## (Sir Lancelot Shiba Inu Lancer & Sir Tristan Corgi Bard Knight).
## The side file keeps the active vanguard and legacy unlocks. New purchases
## persist the grant with the gem debit in the existing v13 profile.

const CODEX_DIR := "res://assets/illustrated/class_codex"
const MANIFEST_PATH := "res://assets/illustrated/class_codex/art_round_table_heroes.json"
const STATE_PATH := "user://round_table_heroes.cfg"
const HERO_IDS: Array[StringName] = [&"lancelot_shiba", &"tristan_corgi"]
const DEFAULT_PORTRAIT_RECT := Rect2(110, 6, 230, 126)

const SPECS: Dictionary = {
	&"lancelot_shiba": {
		"id": &"lancelot_shiba",
		"achievement": "recruit_lancelot",
		"actor_code": "lancelot",
		"companion_id": &"lancelot",
		"archetype": &"knight",
		"unlock_chapter": 2,
		"early_gems": 180,
		"move_speed_mult": 1.12,
		"range_mult": 1.28,
		"attack_cd_mult": 1.0,
		"pierce_line": true,
		"ult_heal": 0,
		"accent": Color("86c6ff"),
		"name_key": "UI_RT_LANCELOT_NAME",
		"short_key": "UI_RT_LANCELOT_SHORT",
		"desc_key": "UI_RT_LANCELOT_DESC",
		"tactic_key": "UI_RT_LANCELOT_TACTIC",
		"ult_key": "UI_RT_LANCELOT_ULT",
	},
	&"tristan_corgi": {
		"id": &"tristan_corgi",
		"achievement": "recruit_tristan",
		"actor_code": "tristan",
		"companion_id": &"tristan",
		"archetype": &"mage",
		"unlock_chapter": 4,
		"early_gems": 240,
		"move_speed_mult": 1.04,
		"range_mult": 1.0,
		"attack_cd_mult": 0.90,
		"pierce_line": false,
		"ult_heal": 10,
		"accent": Color("7ad9ff"),
		"name_key": "UI_RT_TRISTAN_NAME",
		"short_key": "UI_RT_TRISTAN_SHORT",
		"desc_key": "UI_RT_TRISTAN_DESC",
		"tactic_key": "UI_RT_TRISTAN_TACTIC",
		"ult_key": "UI_RT_TRISTAN_ULT",
	},
}

static var _manifest_loaded: bool = false
static var _entries: Dictionary = {}
static var _state_loaded: bool = false
static var _active_id: StringName = &""
static var _early_unlocked: Dictionary = {}


static func clear_cache() -> void:
	_manifest_loaded = false
	_entries.clear()
	_state_loaded = false
	_active_id = &""
	_early_unlocked.clear()


static func _ensure_manifest(manifest_path: String = MANIFEST_PATH) -> Dictionary:
	if manifest_path == MANIFEST_PATH and _manifest_loaded:
		return _entries
	var out: Dictionary = {}
	if FileAccess.file_exists(manifest_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
		if parsed is Dictionary:
			for item: Variant in parsed.get("assets", []):
				if item is Dictionary:
					var cid := str(item.get("character_id", item.get("id", ""))).strip_edges()
					if cid.is_empty():
						continue
					out[StringName(cid)] = item.duplicate(true)
	if manifest_path == MANIFEST_PATH:
		_entries = out
		_manifest_loaded = true
	return out


static func _load_cfg(state_path: String = STATE_PATH) -> ConfigFile:
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(state_path):
		cfg.load(state_path)
	return cfg


static func _ensure_state(state_path: String = STATE_PATH) -> void:
	if state_path != STATE_PATH:
		return
	if _state_loaded:
		return
	var cfg := _load_cfg(state_path)
	var raw_active := StringName(str(cfg.get_value("vanguard", "active_hero", "")))
	_active_id = raw_active if SPECS.has(raw_active) else &""
	_early_unlocked.clear()
	for id in HERO_IDS:
		if bool(cfg.get_value("unlocked", String(id), false)):
			_early_unlocked[id] = true
	_state_loaded = true


static func _read_state(state_path: String = STATE_PATH) -> Dictionary:
	if state_path == STATE_PATH:
		_ensure_state(state_path)
		return {"active": _active_id, "unlocked": _early_unlocked.duplicate()}
	var cfg := _load_cfg(state_path)
	var raw_active := StringName(str(cfg.get_value("vanguard", "active_hero", "")))
	var unlocked: Dictionary = {}
	for id in HERO_IDS:
		if bool(cfg.get_value("unlocked", String(id), false)):
			unlocked[id] = true
	return {"active": raw_active if SPECS.has(raw_active) else &"", "unlocked": unlocked}


static func _write_state(active: StringName, unlocked: Dictionary, state_path: String = STATE_PATH) -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("vanguard", "active_hero", String(active) if SPECS.has(active) else "")
	for id in HERO_IDS:
		cfg.set_value("unlocked", String(id), bool(unlocked.get(id, false)))
	var abs_path := ProjectSettings.globalize_path(state_path)
	DirAccess.make_dir_recursive_absolute(abs_path.get_base_dir())
	if cfg.save(state_path) != OK:
		return false
	if state_path == STATE_PATH:
		_active_id = active if SPECS.has(active) else &""
		_early_unlocked = unlocked.duplicate()
		_state_loaded = true
	return true


static func spec(hero_id: StringName) -> Dictionary:
	return SPECS.get(hero_id, {})


static func known(hero_id: StringName) -> bool:
	return SPECS.has(hero_id)


static func actor_code(hero_id: StringName) -> String:
	return str(spec(hero_id).get("actor_code", ""))


static func companion_id(hero_id: StringName) -> StringName:
	return spec(hero_id).get("companion_id", &"")


static func archetype(hero_id: StringName) -> StringName:
	return spec(hero_id).get("archetype", &"knight")


static func accent_color(hero_id: StringName) -> Color:
	return spec(hero_id).get("accent", Color("ffe39b"))


static func display_name(hero_id: StringName) -> String:
	var key := str(spec(hero_id).get("name_key", ""))
	return TranslationServer.translate(key) if not key.is_empty() else String(hero_id)


static func short_name(hero_id: StringName) -> String:
	var key := str(spec(hero_id).get("short_key", ""))
	return TranslationServer.translate(key) if not key.is_empty() else display_name(hero_id)


static func ultimate_name(hero_id: StringName) -> String:
	var key := str(spec(hero_id).get("ult_key", ""))
	return TranslationServer.translate(key) if not key.is_empty() else ""


static func is_unlocked(hero_id: StringName, chapters_cleared: int = -1, state_path: String = STATE_PATH,
		profile: Dictionary = GameState.profile) -> bool:
	if not SPECS.has(hero_id):
		return false
	var cleared := chapters_cleared if chapters_cleared >= 0 else GameState.chapters_cleared
	if cleared >= int(SPECS[hero_id].get("unlock_chapter", 99)):
		return true
	if state_path == STATE_PATH and profile.get("reward_grants", {}).get("rt_unlock:" + String(hero_id), false):
		return true
	var st := _read_state(state_path)
	return bool((st.unlocked as Dictionary).get(hero_id, false))


static func can_deploy(hero_id: StringName, character: Variant, state_path: String = STATE_PATH,
		profile: Dictionary = GameState.profile) -> bool:
	# Match the exact loadout, not every hero sharing its class (e.g. Storm Weaver).
	return known(hero_id) and Characters.known(character) \
		and Characters.valid_id(archetype(hero_id)) == StringName(character) \
		and is_unlocked(hero_id, GameState.chapters_cleared, state_path, profile)


static func active_hero(state_path: String = STATE_PATH) -> StringName:
	if state_path == STATE_PATH:
		_ensure_state()
		return _active_id
	return _read_state(state_path).active


static func set_active_hero(hero_id: StringName, chapters_cleared: int = -1, state_path: String = STATE_PATH) -> Dictionary:
	if hero_id == &"":
		if not clear_active(state_path):
			return {"ok": false, "reason": "save_failed"}
		return {"ok": true, "active": &""}
	if not SPECS.has(hero_id):
		return {"ok": false, "reason": "unknown_hero"}
	if not is_unlocked(hero_id, chapters_cleared, state_path):
		return {"ok": false, "reason": "locked"}
	var st := _read_state(state_path)
	if not _write_state(hero_id, st.unlocked, state_path):
		return {"ok": false, "reason": "save_failed"}
	if state_path == STATE_PATH:
		GameCenterService.sync_roster(chapters_cleared, GameState.profile)
	return {"ok": true, "active": hero_id}


static func clear_active(state_path: String = STATE_PATH) -> bool:
	var st := _read_state(state_path)
	if st.active == &"":
		return true
	return _write_state(&"", st.unlocked, state_path)


static func prepare_unlock(snapshot: Dictionary, hero_id: StringName, chapters_cleared: int = -1,
		state_path: String = STATE_PATH) -> Dictionary:
	if not SPECS.has(hero_id):
		return {"ok": false, "reason": "unknown_hero"}
	if is_unlocked(hero_id, chapters_cleared, state_path):
		return {"ok": false, "reason": "already_owned"}
	var cost := int(SPECS[hero_id].get("early_gems", 180))
	var equip: Dictionary = snapshot.get("equipment", {})
	var gems := int(equip.get("gems", 0))
	if gems < cost:
		return {"ok": false, "reason": "insufficient_gems", "need": cost, "have": gems}
	equip["gems"] = gems - cost
	snapshot["equipment"] = equip
	return {"ok": true, "hero_id": hero_id, "cost_gems": cost}


static func commit_unlock(res: Dictionary, state_path: String = STATE_PATH) -> void:
	if not bool(res.get("ok", false)):
		return
	var hero_id := StringName(str(res.get("hero_id", "")))
	if not SPECS.has(hero_id):
		return
	var st := _read_state(state_path)
	var unlocked: Dictionary = st.unlocked
	# A save-backed purchase belongs to its profile, including in mock sessions.
	if state_path != STATE_PATH or not GameState.profile.reward_grants.has("rt_unlock:" + String(hero_id)):
		unlocked[hero_id] = true
	if not _write_state(hero_id, unlocked, state_path):
		res.ok = false
		res.reason = "save_failed"
		return
	if state_path == STATE_PATH:
		GameCenterService.sync_roster(GameState.chapters_cleared, GameState.profile)


static func unlock_early(snapshot: Dictionary, hero_id: StringName, chapters_cleared: int = -1,
		state_path: String = STATE_PATH) -> Dictionary:
	var res := prepare_unlock(snapshot, hero_id, chapters_cleared, state_path)
	if bool(res.get("ok", false)):
		commit_unlock(res, state_path)
		if not res.ok:
			snapshot.equipment.gems += int(res.cost_gems)
	return res


static func banner_path(hero_id: StringName, manifest_path: String = MANIFEST_PATH) -> String:
	var entries := _ensure_manifest(manifest_path)
	if entries.has(hero_id):
		var item: Dictionary = entries[hero_id]
		var repo_path := str(item.get("repository_path", ""))
		if not repo_path.is_empty():
			return repo_path if (repo_path.begins_with("res://") or repo_path.begins_with("user://")) else "res://" + repo_path
		var fname := str(item.get("file", ""))
		if not fname.is_empty():
			return "%s/%s" % [CODEX_DIR, fname]
	return "%s/%s.webp" % [CODEX_DIR, String(hero_id)]


static func has_art(hero_id: StringName, manifest_path: String = MANIFEST_PATH) -> bool:
	if not HERO_IDS.has(hero_id):
		return false
	var path := banner_path(hero_id, manifest_path)
	return ResourceLoader.exists(path) or FileAccess.file_exists(path)


static func banner_texture(hero_id: StringName, manifest_path: String = MANIFEST_PATH) -> Texture2D:
	if not has_art(hero_id, manifest_path):
		return null
	if manifest_path == MANIFEST_PATH:
		var hd := HdArt.hero_codex(hero_id)
		if hd != null:
			return hd
	var path := banner_path(hero_id, manifest_path)
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	return ImageTexture.create_from_image(img) if img != null and not img.is_empty() else null


static func portrait_region(hero_id: StringName, manifest_path: String = MANIFEST_PATH) -> Rect2:
	var entries := _ensure_manifest(manifest_path)
	if entries.has(hero_id):
		var arr: Variant = (entries[hero_id] as Dictionary).get("portrait_xywh_in_asset", [])
		if arr is Array and arr.size() == 4:
			return Rect2(float(arr[0]), float(arr[1]), float(arr[2]), float(arr[3]))
	return DEFAULT_PORTRAIT_RECT


static func portrait_texture(hero_id: StringName, manifest_path: String = MANIFEST_PATH) -> Texture2D:
	var sheet := banner_texture(hero_id, manifest_path)
	if sheet == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = HdArt.scale_region(portrait_region(hero_id, manifest_path), HdArt.LEGACY_PHASE_HERO_SIZE, sheet)
	atlas.filter_clip = true
	return atlas


static func available_heroes(manifest_path: String = MANIFEST_PATH) -> Array[StringName]:
	var out: Array[StringName] = []
	for id in HERO_IDS:
		if has_art(id, manifest_path):
			out.append(id)
	return out
