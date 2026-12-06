class_name RoundTableHeroes
extends RefCounted
## Zero-conflict auto-wire loader for ART_ORDER_03 Batch 2 multi-breed playable heroes
## (lancelot_shiba.webp & tristan_corgi.webp + art_round_table_heroes.json).
## Preserves Characters.IDS (size == 6) until the art PR passes live OpenGL acceptance.

const CODEX_DIR := "res://assets/illustrated/class_codex"
const MANIFEST_PATH := "res://assets/illustrated/class_codex/art_round_table_heroes.json"
const HERO_IDS: Array[StringName] = [&"lancelot_shiba", &"tristan_corgi"]
const DEFAULT_PORTRAIT_RECT := Rect2(110, 6, 230, 126)

static var _manifest_loaded: bool = false
static var _entries: Dictionary = {}


static func clear_cache() -> void:
	_manifest_loaded = false
	_entries.clear()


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
	atlas.region = portrait_region(hero_id, manifest_path)
	atlas.filter_clip = true
	return atlas


static func available_heroes(manifest_path: String = MANIFEST_PATH) -> Array[StringName]:
	var out: Array[StringName] = []
	for id in HERO_IDS:
		if has_art(id, manifest_path):
			out.append(id)
	return out
