class_name WardrobeService
extends RefCounted
## Commercial non-pay-to-win cosmetic wardrobe system for all 6 Golden Knight heroes.
## Provides the legacy file adapter for migration, plus the shared catalogue and
## bespoke painted skin sheets from ART_ORDER_02 (res://assets/illustrated/skins/<id>.webp)
## while rendering royal mantle tint & aura accents immediately.

const STATE_PATH := "user://wardrobe.cfg"
const SKIN_ART_DIR := "res://assets/illustrated/skins"

const SKINS: Array[Dictionary] = [
	{
		"id": "default",
		"name_key": "UI_SKIN_DEFAULT",
		"desc_key": "UI_SKIN_DEFAULT_DESC",
		"gems": 0,
		"pass_hint_key": "",
		"tint": Color(1.0, 1.0, 1.0, 1.0),
		"accent": Color("3b6ea5"),
		"aura": "",
	},
	{
		"id": "royal_coronation",
		"name_key": "UI_SKIN_CORONATION",
		"desc_key": "UI_SKIN_CORONATION_DESC",
		"gems": 180,
		"pass_hint_key": "UI_SKIN_HINT_PASS_FREE",
		"tint": Color(1.08, 1.02, 0.86, 1.0),
		"accent": Color("e8bd55"),
		"aura": "gold",
	},
	{
		"id": "sakura_samurai",
		"name_key": "UI_SKIN_SAKURA",
		"desc_key": "UI_SKIN_SAKURA_DESC",
		"gems": 240,
		"pass_hint_key": "",
		"tint": Color(1.08, 0.92, 0.97, 1.0),
		"accent": Color("f28db2"),
		"aura": "sakura",
	},
	{
		"id": "starlight_astral",
		"name_key": "UI_SKIN_ASTRAL",
		"desc_key": "UI_SKIN_ASTRAL_DESC",
		"gems": 320,
		"pass_hint_key": "UI_SKIN_HINT_PASS_GOLD",
		"tint": Color(0.90, 0.96, 1.12, 1.0),
		"accent": Color("86c5ff"),
		"aura": "starlight",
	},
]


static func _load_cfg(path: String) -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(path)
	return cfg


static func skin_data(skin_id: String) -> Dictionary:
	for s in SKINS:
		if str(s.id) == skin_id:
			return s
	return SKINS[0]


static func skin_ids() -> Array[String]:
	var ids: Array[String] = []
	for s in SKINS:
		ids.append(str(s.id))
	return ids


static func owned_skins(path: String = STATE_PATH) -> Array[String]:
	var cfg := _load_cfg(path)
	var raw: Variant = cfg.get_value("wardrobe", "owned", ["default"])
	var out: Array[String] = ["default"]
	if raw is Array:
		for item in raw:
			var sid := str(item)
			if not out.has(sid) and _has_skin(sid):
				out.append(sid)
	return out


static func _has_skin(skin_id: String) -> bool:
	for s in SKINS:
		if str(s.id) == skin_id:
			return true
	return false


static func owns(skin_id: String, path: String = STATE_PATH) -> bool:
	return owned_skins(path).has(skin_id)


static func grant_skin(skin_id: String, path: String = STATE_PATH) -> bool:
	if not _has_skin(skin_id):
		return false
	var cfg := _load_cfg(path)
	var owned := owned_skins(path)
	if not owned.has(skin_id):
		owned.append(skin_id)
	cfg.set_value("wardrobe", "owned", owned)
	return cfg.save(path) == OK


static func equipped_skin(hero_id: StringName, path: String = STATE_PATH) -> String:
	var cfg := _load_cfg(path)
	var key := Characters.equipment_key(hero_id)
	var sid := str(cfg.get_value("equipped", key, "default"))
	return sid if owns(sid, path) else "default"


static func equip_skin(hero_id: StringName, skin_id: String, path: String = STATE_PATH) -> Dictionary:
	if not _has_skin(skin_id):
		return {"ok": false, "reason": "invalid_skin"}
	if not owns(skin_id, path):
		return {"ok": false, "reason": "skin_locked"}
	var cfg := _load_cfg(path)
	var key := Characters.equipment_key(hero_id)
	cfg.set_value("equipped", key, skin_id)
	if cfg.save(path) != OK:
		return {"ok": false, "reason": "save_failed"}
	if path == STATE_PATH and skin_id != "default":
		GameCenterService.unlock("royal_wardrobe")
	return {"ok": true, "hero": key, "skin_id": skin_id}


static func prepare_unlock(snapshot: Dictionary, skin_id: String, path: String = STATE_PATH) -> Dictionary:
	if not _has_skin(skin_id):
		return {"ok": false, "reason": "invalid_skin"}
	if owns(skin_id, path):
		return {"ok": false, "reason": "already_owned"}
	var data := skin_data(skin_id)
	var cost := int(data.gems)
	var eq: Dictionary = snapshot.get("equipment", {})
	if cost > 0 and int(eq.get("gems", 0)) < cost:
		return {"ok": false, "reason": "insufficient_gems"}
	if cost > 0:
		eq["gems"] = int(eq.get("gems", 0)) - cost
	return {"ok": true, "kind": "skin_unlock", "skin_id": skin_id, "cost_gems": cost}


static func commit_unlock(res: Dictionary, path: String = STATE_PATH) -> bool:
	return grant_skin(str(res.skin_id), path)


static func unlock_skin(snapshot: Dictionary, skin_id: String, path: String = STATE_PATH) -> Dictionary:
	var res := prepare_unlock(snapshot, skin_id, path)
	if res.get("ok", false) and not commit_unlock(res, path):
		snapshot.equipment.gems += int(res.cost_gems)
		return {"ok": false, "reason": "save_failed"}
	return res


static func visual_tint(hero_id: StringName, path: String = STATE_PATH) -> Color:
	var sid := equipped_skin(hero_id, path)
	return skin_data(sid).tint as Color


static func accent_color(skin_id: String) -> Color:
	return skin_data(skin_id).accent as Color


const SKINS_MANIFEST_PATH := "res://assets/illustrated/skins/skins_art.json"
static var _skin_portraits: Dictionary = {}
static var _skin_portraits_loaded: bool = false


static func custom_art_texture(skin_id: String) -> Texture2D:
	if skin_id == "default":
		return null
	var hd := HdArt.skin(skin_id)
	if hd != null:
		return hd
	var full_path := "%s/%s.webp" % [SKIN_ART_DIR, skin_id]
	return load(full_path) as Texture2D if ResourceLoader.exists(full_path) else null


static func portrait_region(skin_id: String) -> Rect2:
	if not _skin_portraits_loaded:
		_skin_portraits_loaded = true
		if FileAccess.file_exists(SKINS_MANIFEST_PATH):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SKINS_MANIFEST_PATH))
			if parsed is Dictionary:
				for item: Variant in parsed.get("assets", []):
					if item is Dictionary and item.has("skin_id") and item.has("portrait_xywh_in_asset"):
						var arr: Array = item.portrait_xywh_in_asset
						if arr.size() == 4:
							_skin_portraits[str(item.skin_id)] = Rect2(float(arr[0]), float(arr[1]), float(arr[2]), float(arr[3]))
	return _skin_portraits.get(skin_id, Rect2(80, 0, 244, 134)) as Rect2


static func portrait_texture(skin_id: String) -> Texture2D:
	var sheet := custom_art_texture(skin_id)
	if sheet == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = HdArt.scale_region(portrait_region(skin_id), HdArt.LEGACY_SKIN_SIZE, sheet)
	atlas.filter_clip = true
	return atlas
