class_name Stage3D
extends RefCounted
## 立體戰鬥外觀(試作):戰場與玩法仍是 2D,只有角色改成即時算圖的立體 Q 版公仔。
## 預設關閉;開啟後,有配方的角色換成公仔,沒有配方的維持繪本圖。
## 不改任何戰鬥數值、存檔或 EventBus。

const DATA_PATH := "res://data/stage3d/chibi.json"
const SETTING := "doggy_knight/display/stage3d"

static var _loaded := false
static var _figures: Dictionary = {}
static var _view: Dictionary = {}
static var _forced: int = -1


## 是否啟用立體公仔。測試與擷取工具可用 force() 覆寫。
static func enabled() -> bool:
	if _forced >= 0:
		return _forced == 1
	return bool(ProjectSettings.get_setting(SETTING, false)) or OS.get_environment("DOGGY_STAGE3D") == "1"


static func force(on: Variant) -> void:
	_forced = -1 if on == null else (1 if bool(on) else 0)


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		_figures = (parsed as Dictionary).get("figures", {})
		_view = (parsed as Dictionary).get("view", {})


static func reload() -> void:
	_loaded = false
	_figures = {}
	_view = {}
	ChibiFigure.clear_cache()


static func view(key: String, fallback: float) -> float:
	_load()
	return float(_view.get(key, fallback))


## 畫面上的角色代號 → 配方鍵。主角依職業分。
static func recipe_key(actor_code: String) -> String:
	if actor_code == "goldie":
		return "goldie:" + String(HeroClasses.valid_id(GameState.hero_class))
	return actor_code


static func has_figure(actor_code: String) -> bool:
	_load()
	return _figures.has(recipe_key(actor_code))


static func recipe(actor_code: String) -> Dictionary:
	_load()
	return _figures.get(recipe_key(actor_code), {})


static func figure_codes() -> Array:
	_load()
	return _figures.keys()
