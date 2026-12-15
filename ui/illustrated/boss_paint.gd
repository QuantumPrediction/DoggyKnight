class_name BossPaint
extends RefCounted
## 頭目「活畫」:同一張畫,讓披風、翅膀、尾巴、觸手自己擺動,身體會呼吸,並吃進場上的光。
## 純演出:不碰戰鬥狀態、碰撞、時間與數值,不用亂數。「減少動態」開啟時畫面靜止,只保留光影。
## 部位資料在 data/bosses/living_paint.json(可調),畫法在 boss_living.gdshader。

const DATA_PATH := "res://data/bosses/living_paint.json"
const SHADER: Shader = preload("res://ui/illustrated/boss_living.gdshader")
const MAX_BONES := 6
const MAX_GLINTS := 3

static var enabled: bool = true
static var _data: Dictionary = {}
static var _loaded := false

var code: String = ""
var material: ShaderMaterial
var clock := 0.0
var _profile: Dictionary = {}
var _light: Dictionary = {}
var _pose := -2
var _cells: Dictionary = {}


static func data() -> Dictionary:
	if not _loaded:
		_loaded = true
		if FileAccess.file_exists(DATA_PATH):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
			if parsed is Dictionary:
				_data = parsed
	return _data


static func has_profile(actor: String) -> bool:
	return enabled and (data().get("bosses", {}) as Dictionary).has(actor)


static func profile(actor: String) -> Dictionary:
	return (data().get("bosses", {}) as Dictionary).get(actor, {}) as Dictionary


static func clear_cache() -> void:
	_data = {}
	_loaded = false


func _init(actor: String) -> void:
	code = actor
	_profile = profile(actor)
	_light = data().get("light", {}) as Dictionary
	material = ShaderMaterial.new()
	material.shader = SHADER
	# 每隻頭目的擺動錯開,兩隻同場時不會同步得像機器。
	clock = float(absi(hash(actor)) % 997) * 0.013
	material.set_shader_parameter(&"feet", float(_light.get("feet", 0.97)))
	material.set_shader_parameter(&"breath_speed", float(_light.get("breath_speed", 0.28)))
	material.set_shader_parameter(&"shade", float(_light.get("shade", 0.16)))
	var rim := Color(String(_profile.get("rim", "#fff0c8")))
	rim.a = float(_light.get("rim_strength", 0.3))
	material.set_shader_parameter(&"rim", rim)
	var ground := Color(String(_light.get("ground_tint", "#9aa684")))
	ground.a = float(_light.get("ground_strength", 0.55)) * float(_profile.get("ground", 1.0))
	material.set_shader_parameter(&"ground", ground)


## 每一幀推進時鐘,並把頭目本體的受擊閃白抄過來(本體的材質仍由戰鬥程式控制)。
func tick(delta: float, source: ShaderMaterial, still: bool) -> void:
	if not still:
		clock += delta
	material.set_shader_parameter(&"clock", clock)
	material.set_shader_parameter(&"breath", 0.0 if still else float(_profile.get("breath", 0.01)))
	if source != null:
		material.set_shader_parameter(&"flash", source.get_shader_parameter(&"flash"))
		material.set_shader_parameter(&"flash_color", source.get_shader_parameter(&"flash_color"))


## 這張圖是這隻頭目的第幾個姿勢(0 站、1–2 走、3 出招);不是那四格(例如橋上的特寫)就傳回 -1。
func pose_of(tex: Texture2D) -> int:
	if tex == null:
		return -1
	if not _cells.has(tex):
		var found := -1
		for index in 4:
			if StoryArt.actor(code, index) == tex:
				found = index
				break
		_cells[tex] = found
	return int(_cells[tex])


## 這個姿勢的部位(已換算成著色器用的數值)。測試與截圖工具也用它。
func bones(pose: int) -> Array:
	var poses: Array = _profile.get("poses", [])
	if pose < 0 or pose >= poses.size():
		return []
	return ((poses[pose] as Dictionary).get("bones", []) as Array).slice(0, MAX_BONES)


func glints(pose: int) -> Array:
	var poses: Array = _profile.get("poses", [])
	if pose < 0 or pose >= poses.size():
		return []
	return ((poses[pose] as Dictionary).get("glints", []) as Array).slice(0, MAX_GLINTS)


## 畫的時候四邊多留一點空間,擺動的披風與發光點才不會被格子邊緣切掉。
func padded(rect: Rect2) -> Rect2:
	var pad: Array = data().get("padding", [0.1, 0.1, 0.1, 0.03])
	return Rect2(rect.position - Vector2(float(pad[0]), float(pad[1])) * rect.size,
		rect.size * Vector2(1.0 + float(pad[0]) + float(pad[2]), 1.0 + float(pad[1]) + float(pad[3])))


func draw(canvas: CanvasItem, tex: Texture2D, rect: Rect2, rig: Transform2D) -> void:
	var cell := StoryArt.fine(tex) as AtlasTexture
	if cell == null or cell.atlas == null:
		canvas.draw_set_transform_matrix(rig)
		canvas.draw_texture_rect(StoryArt.fine(tex), rect, false)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	_apply(cell, pose_of(tex))
	var wide := padded(rect)
	var grow := cell.region.size / rect.size
	var source := Rect2(cell.region.position + (wide.position - rect.position) * grow, wide.size * grow)
	canvas.draw_set_transform_matrix(rig)
	canvas.draw_texture_rect_region(cell.atlas, wide, source)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func _apply(cell: AtlasTexture, pose: int) -> void:
	var sheet := cell.atlas.get_size()
	var region := cell.region
	material.set_shader_parameter(&"cell", Vector4(region.position.x / sheet.x, region.position.y / sheet.y,
		region.size.x / sheet.x, region.size.y / sheet.y))
	material.set_shader_parameter(&"aspect", region.size.x / maxf(region.size.y, 1.0))
	if pose == _pose:
		return
	_pose = pose
	var kinds: Dictionary = data().get("kinds", {})
	var spans: Array[Vector4] = []
	var feels: Array[Vector4] = []
	var index := 0
	for bone: Array in bones(pose):
		var kind: Dictionary = kinds.get(String(bone[0]), {})
		spans.append(Vector4(float(bone[1]), float(bone[2]), float(bone[3]), float(bone[4])))
		feels.append(Vector4(float(bone[5]), float(kind.get("amplitude", 0.01)), float(kind.get("speed", 0.5)), float(index) * 1.7))
		index += 1
	material.set_shader_parameter(&"bone_count", spans.size())
	while spans.size() < MAX_BONES:
		spans.append(Vector4.ZERO)
		feels.append(Vector4.ZERO)
	material.set_shader_parameter(&"bone_span", spans)
	material.set_shader_parameter(&"bone_feel", feels)
	var spots: Array[Vector4] = []
	var tints: Array[Vector4] = []
	for glint: Array in glints(pose):
		var tint := Color(String(glint[3]))
		spots.append(Vector4(float(glint[0]), float(glint[1]), float(glint[2]), float(glint[5]) if glint.size() > 5 else 0.5))
		tints.append(Vector4(tint.r, tint.g, tint.b, float(glint[4]) if glint.size() > 4 else 0.8))
	material.set_shader_parameter(&"glint_count", spots.size())
	while spots.size() < MAX_GLINTS:
		spots.append(Vector4.ZERO)
		tints.append(Vector4.ZERO)
	material.set_shader_parameter(&"glint_at", spots)
	material.set_shader_parameter(&"glint_color", tints)
	var fade: Array = []
	var poses: Array = _profile.get("poses", [])
	if pose >= 0 and pose < poses.size():
		fade = (poses[pose] as Dictionary).get("fade", [])
	material.set_shader_parameter(&"fade", Vector4(float(fade[0]), float(fade[1]), float(fade[2]), float(fade[3])) if fade.size() == 4 else Vector4.ZERO)
