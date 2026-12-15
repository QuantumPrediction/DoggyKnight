class_name ChibiFigure
extends Node3D
## 一隻立體 Q 版公仔:由配方(data/stage3d/chibi.json)決定造型,動作全部即時算出來。
## 單位:公仔身高約 1.0;Y 朝上;臉朝 +Z(轉身角度由外面設定 rotation.y)。
## 只負責「長相與動作」,不碰任何戰鬥狀態。

const TOON: Shader = preload("res://game/stage3d/chibi_toon.gdshader")
const OUTLINE: Shader = preload("res://game/stage3d/chibi_outline.gdshader")

## 姿勢欄位。每一格是一個角度(弧度)或位移;兩個姿勢之間逐格內插。
enum P { BODY_Y, BODY_Z, BODY_PITCH, BODY_ROLL, CHEST_YAW, CHEST_PITCH, HEAD_PITCH, HEAD_YAW, HEAD_ROLL,
	ARM_R_F, ARM_R_OUT, ARM_L_F, ARM_L_OUT, LEG_R, LEG_L, TAIL_UP, TAIL_SIDE, EARS, CAPE, SQUASH, WING, TOOL, COUNT }

const BLEND_TIME := 0.11

static var _materials: Dictionary[String, ShaderMaterial] = {}

var recipe: Dictionary = {}
var plan: String = "dog"
var tool_kind: String = ""
var _joints: Dictionary[StringName, Node3D] = {}
var _rest: Dictionary[StringName, Vector3] = {}
var _state: StringName = &""
var _clock := 0.0
var _state_clock := 0.0
var _blend := 1.0
var _from := PackedFloat32Array()
var _now := PackedFloat32Array()
var _outline := 0.011
var _blink := 0.0
var _eyes: Array[MeshInstance3D] = []
var _eye_rest: Array[Vector3] = []


static func clear_cache() -> void:
	_materials.clear()
	ChibiMesh.clear_cache()


static func build(data: Dictionary) -> ChibiFigure:
	var figure := ChibiFigure.new()
	figure.recipe = data
	figure.plan = String(data.get("plan", "dog"))
	figure._outline = float(data.get("outline", 0.011))
	figure._from.resize(P.COUNT)
	figure._now.resize(P.COUNT)
	match figure.plan:
		"bird":
			figure._build_bird()
		"scarecrow":
			figure._build_scarecrow()
		_:
			figure._build_dog()
	return figure


# --- 材質與零件 -----------------------------------------------------------------------------

func _colour(key: String, fallback: String) -> Color:
	return Color.html(String(recipe.get(key, fallback)))


func _mat(colour: Color, kind: String = "soft") -> ShaderMaterial:
	var key := "%s:%s:%.4f" % [colour.to_html(false), kind, _outline]
	if _materials.has(key):
		return _materials[key]
	var material := ShaderMaterial.new()
	material.shader = TOON
	material.set_shader_parameter(&"tint", colour)
	var shade := Color(colour.r * 0.60, colour.g * 0.55, colour.b * 0.70)
	if kind == "metal":
		shade = Color(colour.r * 0.50, colour.g * 0.52, colour.b * 0.68)
		material.set_shader_parameter(&"gloss", 1.0)
	elif kind == "eye":
		material.set_shader_parameter(&"gloss", 1.0)
	elif kind == "glow":
		material.set_shader_parameter(&"glow", 1.0)
	material.set_shader_parameter(&"shade", shade)
	if kind != "bare" and kind != "glow":
		var line := ShaderMaterial.new()
		line.shader = OUTLINE
		line.set_shader_parameter(&"ink", Color(colour.r * 0.22 + 0.03, colour.g * 0.17 + 0.02, colour.b * 0.22 + 0.05))
		line.set_shader_parameter(&"width", _outline * (0.55 if kind == "eye" else 1.0))
		material.next_pass = line
	_materials[key] = material
	return material


func _joint(id: StringName, parent: Node3D, at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = String(id)
	node.position = at
	parent.add_child(node)
	_joints[id] = node
	_rest[id] = at
	return node


func _part(parent: Node3D, mesh: Mesh, material: ShaderMaterial, at: Vector3 = Vector3.ZERO, turn: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = at
	node.rotation = turn
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node


func _ball(parent: Node3D, radius: Vector3, material: ShaderMaterial, at: Vector3, turn: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	return _part(parent, ChibiMesh.ellipsoid(radius), material, at, turn)


func joint(id: StringName) -> Node3D:
	return _joints.get(id)


# --- 狗(站立的 Q 版狗騎士)----------------------------------------------------------------

func _build_dog() -> void:
	var fur := _mat(_colour("fur", "#e9b35c"))
	var fur_light := _mat(_colour("fur_light", "#f8e3b0"))
	var fur_dark := _mat(_colour("fur_dark", "#c98a3a"))
	var wide := float(recipe.get("build", 1.0))
	var outfit := String(recipe.get("outfit", "plate"))
	var metal := _mat(_colour("metal", "#cdd5de"), "metal")
	var trim := _mat(_colour("trim", "#e2b23c"), "metal")
	var cloth := _mat(_colour("cloth", "#3f66b0"))
	var leather := _mat(_colour("leather", "#7a4a2a"))
	var body := _joint(&"body", self, Vector3(0, 0.25, 0))
	var chest := _joint(&"chest", body, Vector3(0, 0.08, 0))

	# 軀幹
	match outfit:
		"robe":
			_part(chest, ChibiMesh.lathe(PackedVector2Array([Vector2(0.215, -0.20), Vector2(0.20, -0.12), Vector2(0.165, 0.0),
				Vector2(0.15, 0.12), Vector2(0.12, 0.2), Vector2(0.07, 0.24)]), 16, Vector2(wide, 0.88)), cloth)
			_part(chest, ChibiMesh.torus(0.208, 0.016, Vector2(wide, 0.88)), trim, Vector3(0, -0.185, 0))
			_part(chest, ChibiMesh.torus(0.168, 0.02, Vector2(wide, 0.88)), leather, Vector3(0, -0.02, 0))
			_ball(chest, Vector3(0.03, 0.035, 0.02), trim, Vector3(0, -0.02, 0.15))
			_part(chest, ChibiMesh.torus(0.115, 0.035, Vector2(wide, 0.95)), cloth, Vector3(0, 0.215, 0.0))
		"ranger":
			_part(chest, ChibiMesh.lathe(PackedVector2Array([Vector2(0.185, -0.13), Vector2(0.175, -0.05), Vector2(0.155, 0.04),
				Vector2(0.15, 0.13), Vector2(0.12, 0.2), Vector2(0.07, 0.24)]), 16, Vector2(wide, 0.86)), leather)
			_part(chest, ChibiMesh.torus(0.162, 0.02, Vector2(wide, 0.86)), _mat(_colour("belt", "#5a3520")), Vector3(0, -0.02, 0))
			_ball(chest, Vector3(0.028, 0.032, 0.02), trim, Vector3(0, -0.02, 0.145))
			_part(chest, ChibiMesh.torus(0.118, 0.04, Vector2(wide, 0.95)), cloth, Vector3(0, 0.21, 0.0))
			# 箭筒
			var quiver := _part(chest, ChibiMesh.capsule(0.045, 0.05, 0.26), _mat(_colour("belt", "#5a3520")), Vector3(-0.07, 0.0, -0.17), Vector3(0.2, 0, 0.35))
			for i in 3:
				_part(quiver, ChibiMesh.capsule(0.012, 0.012, 0.1), fur_light, Vector3(-0.02 + 0.02 * i, 0.24, 0.01 * (i - 1)))
		_:
			_part(chest, ChibiMesh.lathe(PackedVector2Array([Vector2(0.15, -0.09), Vector2(0.175, -0.02), Vector2(0.185, 0.08),
				Vector2(0.17, 0.16), Vector2(0.12, 0.215), Vector2(0.07, 0.24)]), 16, Vector2(wide, 0.86)), metal)
			# 裙甲、皮帶、領口金邊、胸前徽記
			_part(chest, ChibiMesh.lathe(PackedVector2Array([Vector2(0.192, -0.135), Vector2(0.18, -0.09), Vector2(0.155, -0.04)]), 16, Vector2(wide, 0.88)), metal)
			_part(chest, ChibiMesh.torus(0.19, 0.013, Vector2(wide, 0.88)), trim, Vector3(0, -0.132, 0))
			_ball(chest, Vector3(0.06, 0.075, 0.02), cloth, Vector3(0, -0.11, 0.158), Vector3(-0.18, 0, 0))
			# 腰包
			_part(chest, ChibiMesh.block(Vector3(0.04, 0.04, 0.03), 0.6), leather, Vector3(0.12 * wide, -0.075, 0.1), Vector3(0, 0.6, 0))
			_part(chest, ChibiMesh.torus(0.16, 0.022, Vector2(wide, 0.88)), leather, Vector3(0, -0.055, 0))
			_ball(chest, Vector3(0.032, 0.036, 0.02), trim, Vector3(0, -0.055, 0.142))
			_part(chest, ChibiMesh.torus(0.112, 0.022, Vector2(wide, 0.95)), trim, Vector3(0, 0.205, 0.0))
			_ball(chest, Vector3(0.04, 0.05, 0.02), trim, Vector3(0, 0.09, 0.155))
	# 胸口的毛(領口露出來的一撮)
	_ball(chest, Vector3(0.09, 0.07, 0.07), fur_light, Vector3(0, 0.23, 0.07))

	# 披風
	if recipe.has("cape"):
		var cape := _joint(&"cape", chest, Vector3(0, 0.235, -0.085))
		var cape_mat := _mat(_colour("cape", "#3f66b0"))
		_part(cape, ChibiMesh.cloth(0.27 * wide, 0.5 * wide, float(recipe.get("cape_length", 0.44)), 0.55, 0.16, 0.02), cape_mat, Vector3.ZERO, Vector3(0, PI, 0))
		_part(chest, ChibiMesh.torus(0.125, 0.03, Vector2(wide, 0.9), 16, 8), cape_mat, Vector3(0, 0.222, -0.01))

	# 手臂
	for side: float in [-1.0, 1.0]:
		var id: StringName = &"arm_r" if side < 0.0 else &"arm_l"
		var arm := _joint(id, chest, Vector3(0.185 * wide * side, 0.165, 0.0))
		var sleeve := metal if outfit == "plate" else cloth
		_part(arm, ChibiMesh.capsule(0.05, 0.058, 0.2), sleeve, Vector3(0, -0.19, 0))
		if outfit == "plate":
			_ball(arm, Vector3(0.082, 0.07, 0.085), metal, Vector3(0.012 * side, 0.01, 0))
			_part(arm, ChibiMesh.torus(0.07, 0.012, Vector2(1, 1.05), 14, 6), trim, Vector3(0.012 * side, -0.035, 0))
		else:
			_ball(arm, Vector3(0.07, 0.06, 0.075), cloth, Vector3(0.006 * side, 0.0, 0))
		var hand := _joint(StringName(String(id) + "_hand"), arm, Vector3(0, -0.215, 0.0))
		_ball(hand, Vector3(0.06, 0.058, 0.062), leather if recipe.get("gloves", true) else fur, Vector3.ZERO)

	# 腿與靴
	for side: float in [-1.0, 1.0]:
		var id: StringName = &"leg_r" if side < 0.0 else &"leg_l"
		var leg := _joint(id, body, Vector3(0.088 * wide * side, 0.0, 0.0))
		_part(leg, ChibiMesh.capsule(0.062, 0.072, 0.19), fur if outfit != "robe" else cloth, Vector3(0, -0.17, 0))
		_ball(leg, Vector3(0.078, 0.064, 0.115), leather, Vector3(0, -0.188, 0.032))
		_part(leg, ChibiMesh.torus(0.068, 0.017, Vector2(1, 1), 14, 6), _mat(_colour("fur_light", "#f8e3b0")) if outfit != "plate" else trim, Vector3(0, -0.125, 0.0))

	# 尾巴
	var tail := _joint(&"tail", body, Vector3(0, 0.07, -0.13))
	match String(recipe.get("tail", "plume")):
		"curl":
			_part(tail, ChibiMesh.torus(0.06, 0.045, Vector2.ONE, 14, 8), fur_light, Vector3(0, 0.07, -0.03), Vector3(0, 0, PI * 0.5))
		"stub":
			_ball(tail, Vector3(0.045, 0.045, 0.05), fur, Vector3(0, 0.01, -0.03))
		_:
			_ball(tail, Vector3(0.065, 0.075, 0.13), fur, Vector3(0, 0.04, -0.1), Vector3(-0.6, 0, 0))
			_ball(tail, Vector3(0.06, 0.08, 0.1), fur_light, Vector3(0, 0.12, -0.19), Vector3(-1.0, 0, 0))

	_build_dog_head(chest, fur, fur_light, fur_dark)
	_build_tools(metal, trim, leather, cloth)


func _build_dog_head(chest: Node3D, fur: ShaderMaterial, fur_light: ShaderMaterial, fur_dark: ShaderMaterial) -> void:
	var size := float(recipe.get("head", 1.0))
	var head := _joint(&"head", chest, Vector3(0, 0.27, 0.0))
	var skull := Node3D.new()
	skull.scale = Vector3.ONE * size
	head.add_child(skull)
	var snout := float(recipe.get("snout", 1.0))
	_ball(skull, Vector3(0.245, 0.215, 0.225), fur, Vector3(0, 0.2, 0))
	# 臉頰的毛
	for side: float in [-1.0, 1.0]:
		_ball(skull, Vector3(0.085, 0.08, 0.09), fur, Vector3(0.185 * side, 0.12, 0.05))
	# 口鼻
	var muzzle := fur_light if recipe.get("muzzle_light", true) else fur
	_ball(skull, Vector3(0.115, 0.085, 0.105 * snout), muzzle, Vector3(0, 0.135, 0.175 + 0.03 * (snout - 1.0)))
	_ball(skull, Vector3(0.042, 0.032, 0.03), _mat(Color.html("#2a1c1c"), "eye"), Vector3(0, 0.175, 0.268 + 0.12 * (snout - 1.0)))
	if recipe.get("smile", true):
		_ball(skull, Vector3(0.062, 0.03, 0.06), _mat(Color.html("#5a2430")), Vector3(0, 0.073, 0.165))
		_ball(skull, Vector3(0.04, 0.018, 0.05), _mat(Color.html("#f08a94")), Vector3(0, 0.062, 0.19))
	else:
		# 垂下來的嘴邊肉(鬥牛犬、聖伯納)
		for side: float in [-1.0, 1.0]:
			_ball(skull, Vector3(0.07, 0.075, 0.08), muzzle, Vector3(0.062 * side, 0.095, 0.185))
	if recipe.has("blaze"):
		_ball(skull, Vector3(0.07, 0.12, 0.05), _mat(_colour("blaze", "#ffffff")), Vector3(0, 0.265, 0.185))
	# 眼睛(可以眨)與高光
	var eye_mat := _mat(Color.html("#2b1a16"), "eye")
	for side: float in [-1.0, 1.0]:
		var eye := _ball(skull, Vector3(0.034, 0.045, 0.022), eye_mat, Vector3(0.098 * side, 0.235, 0.192), Vector3(0, 0.3 * side, 0))
		_ball(eye, Vector3(0.011, 0.013, 0.008), _mat(Color.WHITE, "bare"), Vector3(-0.008 * side, 0.016, 0.017))
		_eyes.append(eye)
		_eye_rest.append(eye.scale)
		# 眉毛
		_ball(skull, Vector3(0.036, 0.012, 0.012), fur_dark, Vector3(0.1 * side, 0.318, 0.176), Vector3(0, 0.3 * side, 0.04 * side))
	# 耳朵
	var ears := String(recipe.get("ears", "flop"))
	for side: float in [-1.0, 1.0]:
		var id: StringName = &"ear_r" if side < 0.0 else &"ear_l"
		match ears:
			"prick":
				var ear := _joint(id, skull, Vector3(0.14 * side, 0.36, 0.0))
				_part(ear, ChibiMesh.lathe(PackedVector2Array([Vector2(0.075, 0.0), Vector2(0.05, 0.08), Vector2(0.012, 0.16)]), 10, Vector2(1.0, 0.5)), fur, Vector3.ZERO, Vector3(0, 0, -0.25 * side))
				_part(ear, ChibiMesh.lathe(PackedVector2Array([Vector2(0.045, 0.0), Vector2(0.03, 0.06), Vector2(0.008, 0.115)]), 8, Vector2(1.0, 0.3)), _mat(Color.html("#f3b7a8"), "bare"), Vector3(0.004 * side, 0.01, 0.03), Vector3(0, 0, -0.25 * side))
			"fold":
				var ear := _joint(id, skull, Vector3(0.17 * side, 0.36, 0.02))
				_ball(ear, Vector3(0.075, 0.03, 0.07), fur_dark, Vector3(0.03 * side, -0.02, 0.03), Vector3(0.3, 0, -0.5 * side))
			_:
				var ear := _joint(id, skull, Vector3(0.2 * side, 0.31, -0.01))
				_ball(ear, Vector3(0.05, 0.135, 0.095), fur_dark, Vector3(0.02 * side, -0.115, 0.0), Vector3(0, 0, 0.14 * side))
	# 頭頂的毛
	if recipe.get("tuft", true):
		_ball(skull, Vector3(0.09, 0.055, 0.085), fur, Vector3(-0.03, 0.39, 0.05), Vector3(0, 0, 0.3))
		_ball(skull, Vector3(0.08, 0.05, 0.08), fur, Vector3(0.06, 0.385, 0.02), Vector3(0, 0, -0.35))
		_ball(skull, Vector3(0.07, 0.045, 0.07), fur, Vector3(0.0, 0.392, 0.11), Vector3(0.5, 0, 0))
	# 頭盔/帽子
	match String(recipe.get("hat", "")):
		"helm":
			var metal := _mat(_colour("metal", "#cdd5de"), "metal")
			_part(skull, ChibiMesh.lathe(PackedVector2Array([Vector2(0.25, 0.27), Vector2(0.245, 0.34), Vector2(0.19, 0.42), Vector2(0.08, 0.46)]), 16, Vector2(1.0, 0.95)), metal)
			_part(skull, ChibiMesh.torus(0.248, 0.016, Vector2(1.0, 0.95)), _mat(_colour("trim", "#e2b23c"), "metal"), Vector3(0, 0.275, 0))
			_ball(skull, Vector3(0.04, 0.16, 0.1), _mat(_colour("plume", "#3f66b0")), Vector3(0, 0.52, -0.06), Vector3(-0.5, 0, 0))
		"cap":
			var cloth := _mat(_colour("cloth", "#3f66b0"))
			_ball(skull, Vector3(0.2, 0.07, 0.19), cloth, Vector3(0.02, 0.4, 0.0), Vector3(0, 0, -0.15))
			_ball(skull, Vector3(0.035, 0.16, 0.07), _mat(_colour("plume", "#f4ead2")), Vector3(-0.13, 0.5, -0.03), Vector3(-0.4, 0, 0.35))
		"hood":
			_part(skull, ChibiMesh.lathe(PackedVector2Array([Vector2(0.262, 0.1), Vector2(0.27, 0.22), Vector2(0.23, 0.36), Vector2(0.12, 0.44)]), 16, Vector2(1.0, 0.98)), _mat(_colour("cloth", "#3f66b0")), Vector3(0, 0, -0.045))


func _build_tools(metal: ShaderMaterial, trim: ShaderMaterial, leather: ShaderMaterial, cloth: ShaderMaterial) -> void:
	tool_kind = String(recipe.get("weapon", ""))
	var right := _joints.get(&"arm_r_hand") as Node3D
	var left := _joints.get(&"arm_l_hand") as Node3D
	if right == null:
		return
	var grip := _joint(&"tool", right, Vector3.ZERO)
	match tool_kind:
		"sword":
			grip.rotation = Vector3(-0.5, -0.45, 0)
			_part(grip, ChibiMesh.lathe(PackedVector2Array([Vector2(0.034, 0.0), Vector2(0.038, 0.3), Vector2(0.026, 0.41), Vector2(0.004, 0.47)]), 4, Vector2(0.5, 1.75)), metal, Vector3(0, 0, 0.06), Vector3(PI * 0.5, 0, 0))
			_ball(grip, Vector3(0.026, 0.115, 0.028), trim, Vector3(0, 0, 0.06))
			_part(grip, ChibiMesh.capsule(0.02, 0.02, 0.11), leather, Vector3(0, 0, -0.045), Vector3(PI * 0.5, 0, 0))
			_ball(grip, Vector3(0.028, 0.028, 0.028), trim, Vector3(0, 0, -0.06))
		"staff":
			grip.rotation = Vector3(0.25, 0, 0)
			_part(grip, ChibiMesh.capsule(0.02, 0.022, 0.7), leather, Vector3(0, -0.3, 0))
			_part(grip, ChibiMesh.torus(0.045, 0.014, Vector2.ONE, 12, 6), trim, Vector3(0, 0.4, 0), Vector3(PI * 0.5, 0, 0))
			_part(grip, ChibiMesh.lathe(PackedVector2Array([Vector2(0.03, 0.0), Vector2(0.07, 0.06), Vector2(0.03, 0.15)]), 6), _mat(_colour("gem", "#ffb43a"), "glow"), Vector3(0, 0.4, 0))
		"hammer":
			grip.rotation = Vector3(-0.3, 0, 0)
			_part(grip, ChibiMesh.capsule(0.024, 0.024, 0.5), leather, Vector3(0, 0, -0.12), Vector3(PI * 0.5, 0, 0))
			_part(grip, ChibiMesh.block(Vector3(0.09, 0.14, 0.085), 0.8), metal, Vector3(0, 0, 0.4))
			_ball(grip, Vector3(0.03, 0.03, 0.012), trim, Vector3(0, 0, 0.49))
		"lance":
			grip.rotation = Vector3(-0.15, 0, 0)
			_part(grip, ChibiMesh.capsule(0.018, 0.018, 0.8), leather, Vector3(0, 0, -0.3), Vector3(PI * 0.5, 0, 0))
			_part(grip, ChibiMesh.lathe(PackedVector2Array([Vector2(0.04, 0.0), Vector2(0.03, 0.1), Vector2(0.004, 0.2)]), 4, Vector2(1.3, 0.5)), metal, Vector3(0, 0, 0.5), Vector3(PI * 0.5, 0, 0))
		"fork":
			grip.rotation = Vector3(-0.2, 0, 0)
			_part(grip, ChibiMesh.capsule(0.016, 0.016, 0.72), leather, Vector3(0, 0, -0.28), Vector3(PI * 0.5, 0, 0))
			_part(grip, ChibiMesh.capsule(0.014, 0.014, 0.16), metal, Vector3(-0.08, 0, 0.45), Vector3(0, 0, PI * 0.5))
			for i in 3:
				_part(grip, ChibiMesh.capsule(0.012, 0.006, 0.16), metal, Vector3(-0.07 + 0.07 * i, 0, 0.45), Vector3(PI * 0.5, 0, 0))
		"bow":
			pass
	if left == null:
		return
	match String(recipe.get("offhand", "bow" if tool_kind == "bow" else "")):
		"bow":
			var bow := _joint(&"offhand", left, Vector3.ZERO)
			var wood := _mat(_colour("bow", "#9a6a3a"))
			# 弓臂:沿一段圓弧接起來的短木節;弓弦在握把後面
			var radius := 0.3
			var steps := 6
			for i in steps:
				var a0 := deg_to_rad(-62.0 + 124.0 * float(i) / float(steps))
				var a1 := deg_to_rad(-62.0 + 124.0 * float(i + 1) / float(steps))
				var p0 := Vector3(0, sin(a0) * radius, cos(a0) * radius - radius)
				var p1 := Vector3(0, sin(a1) * radius, cos(a1) * radius - radius)
				var thick := 0.022 - 0.008 * absf(float(i) + 0.5 - steps * 0.5) / (steps * 0.5)
				var piece := _part(bow, ChibiMesh.capsule(thick, thick, p0.distance_to(p1) + thick * 1.6), wood, p0 - (p1 - p0).normalized() * thick * 0.8)
				piece.rotation.x = atan2(p1.z - p0.z, p1.y - p0.y)
			var tip := sin(deg_to_rad(62.0)) * radius
			_part(bow, ChibiMesh.capsule(0.005, 0.005, tip * 2.0), _mat(Color.html("#f4ead2"), "bare"), Vector3(0, -tip, cos(deg_to_rad(62.0)) * radius - radius))
		"shield":
			var shield := _joint(&"offhand", left, Vector3(0.05, 0.02, 0.05))
			shield.rotation = Vector3(0, 0.5, 0)
			_part(shield, ChibiMesh.lathe(PackedVector2Array([Vector2(0.2, 0.0), Vector2(0.19, 0.02), Vector2(0.1, 0.045)]), 18), cloth, Vector3.ZERO, Vector3(PI * 0.5, 0, 0))
			_part(shield, ChibiMesh.torus(0.195, 0.02, Vector2.ONE, 18, 6), trim, Vector3(0, 0, 0.008), Vector3(PI * 0.5, 0, 0))
			_ball(shield, Vector3(0.05, 0.075, 0.02), trim, Vector3(0, 0, 0.045))
		"harp":
			var harp := _joint(&"offhand", left, Vector3(0, 0.05, 0.06))
			_part(harp, ChibiMesh.torus(0.1, 0.02, Vector2(0.75, 1.0), 14, 6), trim, Vector3.ZERO, Vector3(0, 0, PI * 0.5))


# --- 稻草人 ---------------------------------------------------------------------------------

func _build_scarecrow() -> void:
	var straw := _mat(_colour("straw", "#e2b24a"))
	var sack := _mat(_colour("sack", "#e8b756"))
	var coat := _mat(_colour("coat", "#3d4f86"))
	var patch := _mat(_colour("patch", "#b8442e"))
	var wood := _mat(_colour("wood", "#7a5232"))
	var dark := _mat(Color.html("#2a1a14"), "eye")
	var body := _joint(&"body", self, Vector3(0, 0.26, 0))
	var chest := _joint(&"chest", body, Vector3(0, 0.06, 0))
	# 破外套(下襬鋸齒用幾片布表示)
	_part(chest, ChibiMesh.lathe(PackedVector2Array([Vector2(0.17, -0.14), Vector2(0.14, -0.04), Vector2(0.125, 0.08), Vector2(0.11, 0.17), Vector2(0.06, 0.21)]), 14, Vector2(1.0, 0.8)), coat)
	for i in 6:
		var a := TAU * float(i) / 6.0 + 0.3
		_part(chest, ChibiMesh.lathe(PackedVector2Array([Vector2(0.004, -0.1), Vector2(0.045, 0.0)]), 5, Vector2(1.0, 0.4)), coat if i % 2 == 0 else patch, Vector3(sin(a) * 0.15, -0.13, cos(a) * 0.12), Vector3(0, a, 0))
	_ball(chest, Vector3(0.04, 0.045, 0.015), patch, Vector3(0.05, 0.03, 0.105), Vector3(0, 0.4, 0.3))
	_part(chest, ChibiMesh.torus(0.128, 0.018, Vector2(1.0, 0.8), 14, 6), wood, Vector3(0, -0.04, 0))
	# 圍巾
	_part(chest, ChibiMesh.torus(0.085, 0.04, Vector2(1.0, 0.9), 14, 8), patch, Vector3(0, 0.2, 0))
	var scarf := _joint(&"cape", chest, Vector3(0.07, 0.2, -0.05))
	_part(scarf, ChibiMesh.cloth(0.06, 0.09, 0.24, 0.3, 0.1, 0.02, 5, 3), patch, Vector3.ZERO, Vector3(0, PI, 0))
	# 手:木棍 + 稻草
	for side: float in [-1.0, 1.0]:
		var id: StringName = &"arm_r" if side < 0.0 else &"arm_l"
		var arm := _joint(id, chest, Vector3(0.13 * side, 0.15, 0.0))
		_part(arm, ChibiMesh.capsule(0.04, 0.05, 0.14), coat, Vector3(0, -0.12, 0))
		_part(arm, ChibiMesh.capsule(0.02, 0.022, 0.12), wood, Vector3(0, -0.2, 0))
		var hand := _joint(StringName(String(id) + "_hand"), arm, Vector3(0, -0.215, 0.0))
		for i in 4:
			_part(hand, ChibiMesh.lathe(PackedVector2Array([Vector2(0.018, 0.0), Vector2(0.004, -0.08)]), 5), straw, Vector3.ZERO, Vector3(0.5 * cos(i * 1.6), 0, 0.5 * sin(i * 1.6)))
	# 腿:木棍 + 稻草腳
	for side: float in [-1.0, 1.0]:
		var id: StringName = &"leg_r" if side < 0.0 else &"leg_l"
		var leg := _joint(id, body, Vector3(0.06 * side, -0.04, 0.0))
		_part(leg, ChibiMesh.capsule(0.024, 0.026, 0.2), wood, Vector3(0, -0.2, 0))
		_ball(leg, Vector3(0.05, 0.035, 0.08), straw, Vector3(0, -0.2, 0.03))
	# 頭:布袋臉 + 大尖帽
	var head := _joint(&"head", chest, Vector3(0, 0.24, 0.0))
	_ball(head, Vector3(0.2, 0.185, 0.19), sack, Vector3(0, 0.16, 0))
	for side: float in [-1.0, 1.0]:
		var eye := _ball(head, Vector3(0.035, 0.04, 0.018), dark, Vector3(0.075 * side, 0.19, 0.165), Vector3(0, 0.35 * side, -0.35 * side))
		_eyes.append(eye)
		_eye_rest.append(eye.scale)
	_ball(head, Vector3(0.022, 0.02, 0.02), patch, Vector3(0, 0.145, 0.19))
	# 縫出來的笑嘴
	for i in 5:
		var t := float(i) / 4.0 - 0.5
		_ball(head, Vector3(0.016, 0.012, 0.01), dark, Vector3(t * 0.15, 0.09 + 0.07 * t * t, 0.168 - 0.05 * t * t))
	for i in 7:
		var a := TAU * float(i) / 7.0
		_part(head, ChibiMesh.lathe(PackedVector2Array([Vector2(0.03, 0.0), Vector2(0.005, -0.12)]), 5), straw, Vector3(sin(a) * 0.17, 0.25, cos(a) * 0.16), Vector3(0.9 * cos(a), 0, -0.9 * sin(a)))
	var hat := _mat(_colour("hat", "#5a4a8e"))
	_part(head, ChibiMesh.lathe(PackedVector2Array([Vector2(0.27, 0.285), Vector2(0.25, 0.305), Vector2(0.17, 0.32)]), 16), hat, Vector3(0, 0.02, -0.035), Vector3(-0.16, 0, 0))
	_part(head, ChibiMesh.lathe(PackedVector2Array([Vector2(0.175, 0.3), Vector2(0.13, 0.4), Vector2(0.075, 0.5)]), 14), hat, Vector3(0, 0.02, -0.035), Vector3(-0.16, 0, 0))
	_part(head, ChibiMesh.torus(0.17, 0.022, Vector2.ONE, 14, 6), patch, Vector3(0, 0.335, 0.015), Vector3(-0.16, 0, 0))
	_part(head, ChibiMesh.lathe(PackedVector2Array([Vector2(0.078, 0.0), Vector2(0.045, 0.1), Vector2(0.008, 0.2)]), 10), hat, Vector3(0, 0.5, -0.11), Vector3(-1.0, 0, 0.3))
	_ball(head, Vector3(0.045, 0.012, 0.04), patch, Vector3(0.1, 0.42, 0.075), Vector3(0.35, 0, -0.4))
	var metal := _mat(Color.html("#b9c1c9"), "metal")
	_build_tools(metal, metal, wood, coat)


# --- 鳥(烏鴉)------------------------------------------------------------------------------

func _build_bird() -> void:
	var feather := _mat(_colour("feather", "#2f2c5e"))
	var feather_light := _mat(_colour("feather_light", "#4a4590"))
	var beak := _mat(_colour("beak", "#3a3340"), "metal")
	var trim := _mat(_colour("trim", "#e2b23c"), "metal")
	var body := _joint(&"body", self, Vector3(0, 0.3, 0))
	var chest := _joint(&"chest", body, Vector3.ZERO)
	_ball(chest, Vector3(0.2, 0.19, 0.27), feather, Vector3(0, 0.02, -0.02), Vector3(-0.35, 0, 0))
	_ball(chest, Vector3(0.15, 0.13, 0.16), feather_light, Vector3(0, -0.02, 0.1))
	# 背帶與小燈籠
	_part(chest, ChibiMesh.torus(0.19, 0.018, Vector2(1.0, 1.0), 16, 6), trim, Vector3(0, 0.05, 0.03), Vector3(PI * 0.5 - 0.5, 0, 0.5))
	_ball(chest, Vector3(0.04, 0.04, 0.02), trim, Vector3(0.06, 0.08, 0.2))
	var lantern := _joint(&"tool", chest, Vector3(-0.07, -0.08, 0.2))
	_part(lantern, ChibiMesh.block(Vector3(0.04, 0.05, 0.04), 0.5), trim, Vector3(0, -0.05, 0))
	_ball(lantern, Vector3(0.028, 0.034, 0.028), _mat(Color.html("#ffe9a0"), "glow"), Vector3(0, -0.05, 0.016))
	# 頭
	var head := _joint(&"head", chest, Vector3(0, 0.19, 0.17))
	_ball(head, Vector3(0.165, 0.155, 0.165), feather, Vector3(0, 0.05, 0))
	_part(head, ChibiMesh.lathe(PackedVector2Array([Vector2(0.065, 0.0), Vector2(0.045, 0.09), Vector2(0.006, 0.2)]), 10, Vector2(0.8, 1.0)), beak, Vector3(0, 0.03, 0.12), Vector3(PI * 0.5 + 0.15, 0, 0))
	for side: float in [-1.0, 1.0]:
		var eye := _ball(head, Vector3(0.032, 0.036, 0.02), _mat(_colour("eye", "#ffc93a"), "glow"), Vector3(0.095 * side, 0.085, 0.115), Vector3(0, 0.7 * side, 0))
		_ball(eye, Vector3(0.014, 0.018, 0.01), _mat(Color.html("#1c1420"), "bare"), Vector3(0, 0, 0.014))
		_eyes.append(eye)
		_eye_rest.append(eye.scale)
		_part(head, ChibiMesh.lathe(PackedVector2Array([Vector2(0.035, 0.0), Vector2(0.006, 0.07)]), 5, Vector2(1.0, 0.5)), feather, Vector3(0.035 * side, 0.17, -0.07), Vector3(-1.0, 0, -0.2 * side))
	# 翅膀
	var wing_shape := PackedVector2Array([Vector2(0.0, 0.05), Vector2(0.0, -0.07), Vector2(0.14, -0.13), Vector2(0.3, -0.12),
		Vector2(0.44, -0.04), Vector2(0.4, 0.04), Vector2(0.24, 0.08), Vector2(0.1, 0.09)])
	for side: float in [-1.0, 1.0]:
		var id: StringName = &"wing_r" if side < 0.0 else &"wing_l"
		var wing := _joint(id, chest, Vector3(0.15 * side, 0.1, -0.02))
		var blade := _part(wing, ChibiMesh.leaf(wing_shape, 0.03), feather_light, Vector3.ZERO, Vector3(-PI * 0.5, 0, 0))
		blade.scale = Vector3(side, 1, 1)
	# 尾羽
	var tail := _joint(&"tail", chest, Vector3(0, 0.0, -0.24))
	_part(tail, ChibiMesh.leaf(PackedVector2Array([Vector2(-0.05, 0.0), Vector2(-0.1, -0.2), Vector2(0.0, -0.26), Vector2(0.1, -0.2), Vector2(0.05, 0.0)]), 0.025), feather, Vector3.ZERO, Vector3(PI * 0.5 - 0.3, 0, 0))
	# 腳
	for side: float in [-1.0, 1.0]:
		var id: StringName = &"leg_r" if side < 0.0 else &"leg_l"
		var leg := _joint(id, body, Vector3(0.07 * side, -0.12, 0.02))
		_part(leg, ChibiMesh.capsule(0.014, 0.016, 0.17), beak, Vector3(0, -0.17, 0))
		_ball(leg, Vector3(0.04, 0.014, 0.06), beak, Vector3(0, -0.17, 0.03))


# --- 動作 -----------------------------------------------------------------------------------

## 每幀呼叫一次。state:idle/run/attack/cast/guard/hurt/cheer/down;
## progress:該動作的進度 0–1(不知道就傳 -1,由內部計時);hold:停在蓄力姿勢。
func animate(state: StringName, progress: float, delta: float, calm: bool = false, hold: bool = false) -> void:
	if state != _state:
		for i in P.COUNT:
			_from[i] = _now[i]
		_blend = 0.0
		_state = state
		_state_clock = 0.0
	_clock += delta
	_state_clock += delta
	_blend = minf(1.0, _blend + delta / BLEND_TIME)
	var target := _pose(state, progress, hold, calm)
	var w := smoothstep(0.0, 1.0, _blend)
	for i in P.COUNT:
		_now[i] = lerpf(_from[i], target[i], w)
	_apply()
	# 眨眼
	_blink -= delta
	if _blink < -3.2 - fmod(get_instance_id() * 0.37, 2.0):
		_blink = 0.14
	var shut := (_blink > 0.0 or state == &"down") and not _eyes.is_empty()
	for i in _eyes.size():
		_eyes[i].scale = Vector3(_eye_rest[i].x, _eye_rest[i].y * (0.12 if shut else 1.0), _eye_rest[i].z)


func current_state() -> StringName:
	return _state


func _pose(state: StringName, progress: float, hold: bool, calm: bool) -> PackedFloat32Array:
	var p := PackedFloat32Array()
	p.resize(P.COUNT)
	var t := _clock
	var bird := plan == "bird"
	var sway := 0.0 if calm else 1.0
	# 待機的基本姿勢
	p[P.BODY_Y] = 0.012 * sin(t * 2.6) * sway
	p[P.HEAD_PITCH] = 0.03 * sin(t * 2.6 + 0.8) * sway
	p[P.HEAD_ROLL] = 0.04 * sin(t * 1.3) * sway
	p[P.TAIL_SIDE] = 0.55 * sin(t * 7.0) * sway
	p[P.TAIL_UP] = 0.15
	p[P.ARM_R_F] = 0.38
	p[P.ARM_R_OUT] = 0.22
	p[P.ARM_L_F] = 0.12
	p[P.ARM_L_OUT] = 0.2
	p[P.EARS] = 0.03 * sin(t * 2.6) * sway
	p[P.CAPE] = 0.06 + 0.03 * sin(t * 2.1) * sway
	p[P.WING] = -1.25
	var tool_rest := -0.2
	match tool_kind:
		"sword":
			tool_rest = 0.75
			p[P.ARM_R_F] = 0.5
			p[P.ARM_R_OUT] = 0.42
		"staff":
			tool_rest = 0.2
		"hammer":
			tool_rest = 0.9
			p[P.ARM_R_OUT] = 0.4
	p[P.TOOL] = tool_rest
	if tool_kind == "staff":
		p[P.ARM_R_F] = 0.55
	if tool_kind == "bow":
		p[P.ARM_L_F] = 0.5
		p[P.ARM_R_F] = 0.15
	match state:
		&"run":
			var phase := (progress if progress >= 0.0 else fmod(_state_clock * 2.2, 1.0)) * TAU
			var s := sin(phase)
			if bird:
				p[P.WING] = 0.15 + 0.75 * sin(_state_clock * 16.0)
				p[P.BODY_Y] = 0.16 + 0.03 * sin(_state_clock * 16.0 + 1.0)
				p[P.BODY_PITCH] = 0.3
				p[P.LEG_R] = -0.9
				p[P.LEG_L] = -0.9
				p[P.TAIL_UP] = 0.2
			else:
				p[P.LEG_R] = 0.95 * s
				p[P.LEG_L] = -0.95 * s
				p[P.ARM_L_F] = 0.15 + 0.85 * s
				p[P.ARM_R_F] = 0.5 - 0.35 * s
				p[P.TOOL] = tool_rest - 0.3
				p[P.ARM_L_OUT] = 0.28
				p[P.BODY_Y] = 0.035 * absf(s)
				p[P.BODY_PITCH] = 0.2
				p[P.BODY_ROLL] = 0.05 * s
				p[P.CHEST_YAW] = 0.14 * s
				p[P.HEAD_PITCH] = -0.1
				p[P.TAIL_UP] = 0.75
				p[P.TAIL_SIDE] = 0.3 * sin(phase * 2.0)
				p[P.EARS] = 0.28 + 0.14 * sin(phase * 2.0)
				p[P.CAPE] = 0.85 + 0.12 * sin(phase * 2.0)
		&"attack":
			var a := progress if progress >= 0.0 else minf(1.0, _state_clock / 0.36)
			if hold:
				a = 0.22
			if bird:
				p[P.WING] = lerpf(0.9, -0.5, smoothstep(0.2, 0.6, a))
				p[P.BODY_PITCH] = 0.7 * sin(a * PI)
				p[P.BODY_Y] = 0.14
				p[P.BODY_Z] = 0.12 * sin(a * PI)
				p[P.HEAD_PITCH] = -0.3 * sin(a * PI)
			elif tool_kind == "bow":
				var draw := smoothstep(0.0, 0.45, a) * (1.0 - smoothstep(0.55, 0.7, a))
				p[P.CHEST_YAW] = 0.75
				p[P.HEAD_YAW] = -0.7
				p[P.ARM_L_F] = 1.5
				p[P.ARM_L_OUT] = 0.75
				p[P.ARM_R_F] = 1.35
				p[P.ARM_R_OUT] = lerpf(-0.75, 0.55, draw)
				p[P.BODY_PITCH] = 0.04
				p[P.CAPE] = 0.3
			elif tool_kind == "staff":
				var lift := sin(clampf(a, 0.0, 1.0) * PI)
				p[P.ARM_R_F] = lerpf(0.6, 2.2, lift)
				p[P.ARM_L_F] = lerpf(0.2, 1.5, lift)
				p[P.ARM_L_OUT] = 0.5
				p[P.BODY_Y] = 0.03 * lift
				p[P.HEAD_PITCH] = -0.2 * lift
				p[P.CAPE] = 0.5 * lift
				p[P.TOOL] = tool_rest - 0.5 * lift
			else:
				var wind := smoothstep(0.0, 0.26, a)
				var cut := smoothstep(0.26, 0.5, a)
				var settle := smoothstep(0.62, 1.0, a)
				p[P.ARM_R_F] = lerpf(lerpf(lerpf(0.38, 2.75, wind), 0.75, cut), 0.38, settle)
				p[P.ARM_R_OUT] = lerpf(lerpf(0.22, 0.7, wind), -0.25, cut) * (1.0 - settle) + 0.22 * settle
				p[P.CHEST_YAW] = lerpf(lerpf(0.0, 0.6, wind), -0.65, cut) * (1.0 - settle)
				p[P.CHEST_PITCH] = lerpf(lerpf(0.0, -0.12, wind), 0.3, cut) * (1.0 - settle)
				p[P.BODY_Z] = lerpf(lerpf(0.0, -0.04, wind), 0.1, cut) * (1.0 - settle)
				p[P.LEG_R] = -0.5 * cut * (1.0 - settle)
				p[P.LEG_L] = 0.55 * cut * (1.0 - settle)
				p[P.ARM_L_F] = lerpf(0.12, -0.6, cut) * (1.0 - settle) + 0.12 * settle
				p[P.ARM_L_OUT] = 0.5
				p[P.CAPE] = 0.6 * cut * (1.0 - settle)
				p[P.EARS] = 0.5 * cut * (1.0 - settle)
				p[P.TOOL] = lerpf(lerpf(lerpf(tool_rest, -0.7, wind), 0.15, cut), tool_rest, settle)
		&"cast":
			var lift := sin(clampf(progress if progress >= 0.0 else _state_clock / 0.6, 0.0, 1.0) * PI)
			p[P.ARM_R_F] = lerpf(0.5, 2.3, lift)
			p[P.ARM_L_F] = lerpf(0.2, 2.1, lift)
			p[P.ARM_L_OUT] = 0.5
			p[P.ARM_R_OUT] = 0.5
			p[P.BODY_Y] = 0.05 * lift
			p[P.HEAD_PITCH] = -0.28 * lift
			p[P.CAPE] = 0.6 * lift
			p[P.WING] = lerpf(-1.25, 0.7, lift)
		&"guard":
			p[P.ARM_L_F] = 1.35
			p[P.ARM_L_OUT] = -0.35
			p[P.BODY_PITCH] = 0.12
			p[P.BODY_Y] = -0.03
			p[P.LEG_R] = 0.35
			p[P.LEG_L] = -0.3
			p[P.CHEST_YAW] = -0.3
		&"hurt":
			var k := 1.0 - smoothstep(0.0, 0.35, _state_clock)
			p[P.BODY_PITCH] = -0.35 * k
			p[P.HEAD_PITCH] = -0.25 * k
			p[P.SQUASH] = -0.12 * k
			p[P.ARM_R_OUT] = 0.22 + 0.9 * k
			p[P.ARM_L_OUT] = 0.2 + 0.9 * k
			p[P.EARS] = 0.4 * k
			p[P.WING] = lerpf(-1.25, 0.5, k)
		&"cheer":
			var hop := absf(sin(_state_clock * 6.0))
			p[P.BODY_Y] = 0.1 * hop
			p[P.ARM_R_F] = 2.7
			p[P.ARM_L_F] = 2.6
			p[P.ARM_L_OUT] = 0.35
			p[P.ARM_R_OUT] = 0.3
			p[P.HEAD_PITCH] = -0.25
			p[P.TAIL_SIDE] = 0.8 * sin(t * 14.0)
			p[P.TAIL_UP] = 0.7
			p[P.EARS] = 0.3 * hop
			p[P.CAPE] = 0.4 * hop
			p[P.LEG_R] = -0.2 * hop
			p[P.LEG_L] = -0.2 * hop
			p[P.WING] = 0.6 * hop
		&"down":
			# 可愛地趴下睡著:不是受傷
			p[P.BODY_PITCH] = 1.35
			p[P.BODY_Y] = -0.1 + 0.006 * sin(t * 1.6)
			p[P.BODY_Z] = -0.1
			p[P.HEAD_PITCH] = -1.05
			p[P.HEAD_ROLL] = 0.35
			p[P.ARM_R_F] = 2.4
			p[P.ARM_L_F] = 2.5
			p[P.ARM_R_OUT] = 0.5
			p[P.ARM_L_OUT] = 0.5
			p[P.LEG_R] = -1.2
			p[P.LEG_L] = -1.3
			p[P.TAIL_SIDE] = 0.1 * sin(t * 1.6)
			p[P.TAIL_UP] = -0.2
			p[P.EARS] = 0.2
			p[P.CAPE] = -0.2
	return p


func _apply() -> void:
	var body := _joints.get(&"body") as Node3D
	if body != null:
		var rest: Vector3 = _rest[&"body"]
		body.position = rest + Vector3(0, _now[P.BODY_Y], _now[P.BODY_Z])
		body.rotation = Vector3(_now[P.BODY_PITCH], 0, _now[P.BODY_ROLL])
		body.scale = Vector3(1.0 - _now[P.SQUASH] * 0.5, 1.0 + _now[P.SQUASH], 1.0 - _now[P.SQUASH] * 0.5)
	_turn(&"chest", Vector3(_now[P.CHEST_PITCH], _now[P.CHEST_YAW], 0))
	_turn(&"head", Vector3(_now[P.HEAD_PITCH], _now[P.HEAD_YAW], _now[P.HEAD_ROLL]))
	_turn(&"arm_r", Vector3(-_now[P.ARM_R_F], 0, -_now[P.ARM_R_OUT]))
	_turn(&"arm_l", Vector3(-_now[P.ARM_L_F], 0, _now[P.ARM_L_OUT]))
	_turn(&"leg_r", Vector3(-_now[P.LEG_R], 0, 0))
	_turn(&"leg_l", Vector3(-_now[P.LEG_L], 0, 0))
	_turn(&"tail", Vector3(_now[P.TAIL_UP], _now[P.TAIL_SIDE], 0))
	_turn(&"cape", Vector3(_now[P.CAPE], 0, 0))
	var ears := String(recipe.get("ears", "flop"))
	var lift := _now[P.EARS] * (1.0 if ears == "flop" else 0.25)
	_turn(&"ear_r", Vector3(0, 0, -lift))
	_turn(&"ear_l", Vector3(0, 0, lift))
	# 翅膀:正值是張開拍動,負值逐漸收攏貼在身側
	var open := Vector3(0, 0.25, maxf(0.0, _now[P.WING]))
	var folded := Vector3(0.2, 1.3, -0.3)
	var wing := open.lerp(folded, clampf(-_now[P.WING] / 1.25, 0.0, 1.0))
	_turn(&"wing_r", Vector3(wing.x, wing.y, -wing.z))
	_turn(&"wing_l", Vector3(wing.x, -wing.y, wing.z))
	# 弓不跟著手臂倒下:手臂往前舉多少,弓就往回轉多少,保持直立
	if _joints.has(&"offhand") and (tool_kind == "bow"):
		_joints[&"offhand"].rotation = Vector3(_now[P.ARM_L_F], 0, -_now[P.ARM_L_OUT])
	if _joints.has(&"tool") and plan != "bird":
		var grip := _joints[&"tool"]
		grip.rotation.x = _now[P.TOOL]
		if tool_kind == "sword":
			grip.rotation.y = -0.5 * clampf(_now[P.TOOL] / 0.75, 0.0, 1.0)


func _turn(id: StringName, angles: Vector3) -> void:
	var node := _joints.get(id) as Node3D
	if node != null:
		node.rotation = angles
