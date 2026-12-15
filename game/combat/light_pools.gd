class_name LightPools
extends Node2D
## 地面光暈(v1.4 Phase 2)。揮劍、法術、箭矢命中、完美閃避與必殺技在地面留下一圈柔和的加色光。
##
## - 一個節點、一張共用的放射漸層圖、固定上限的光暈;施放時不建立任何節點。
## - 放在場地的地面層(在預警與角色之下),所以不會蓋住敵人的預警或金毛。
## - 只是演出:不讀取、不改動任何戰鬥數值,也不使用全域亂數。
## - 「減少閃光」開啟時完全不顯示。
## - 壽命跟著 CombatFx.time_scale(慢動作時光暈也慢下來)。

const MAX_POOLS: int = 12
const TEXTURE_SIZE: int = 64
## 地面是斜看的,所以光暈壓扁成橢圓。
const GROUND_SQUASH: float = 0.62
const ATTACK_SHARE: float = 0.16       ## 壽命的前 16% 用來亮起
const MAX_ALPHA: float = 0.6           ## 單一光暈最亮的不透明度(加色)
const MAX_RADIUS: float = 96.0

static var _glow: GradientTexture2D

var _pools: Array[Dictionary] = []


func _ready() -> void:
	name = "LightPools"
	z_index = -1
	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = additive
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


## 共用的放射漸層(中心亮、邊緣透明)。
static func glow_texture() -> GradientTexture2D:
	if _glow == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
		gradient.colors = PackedColorArray([
			Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.0),
		])
		_glow = GradientTexture2D.new()
		_glow.gradient = gradient
		_glow.width = TEXTURE_SIZE
		_glow.height = TEXTURE_SIZE
		_glow.fill = GradientTexture2D.FILL_RADIAL
		_glow.fill_from = Vector2(0.5, 0.5)
		_glow.fill_to = Vector2(1.0, 0.5)
	return _glow


## 在世界座標 world_pos 亮起一圈光。傳回有沒有真的亮起。
## strength 0 至 1:光有多亮;life 秒:由亮到完全消失。
func cast(world_pos: Vector2, radius: float, color: Color, life: float = 0.35, strength: float = 1.0) -> bool:
	if ControlsConfig.reduce_flashes() or radius <= 0.5 or life <= 0.0 or strength <= 0.0:
		return false
	if _pools.size() >= MAX_POOLS:
		_pools.pop_front()
	_pools.append({
		"pos": world_pos,
		"radius": minf(radius, MAX_RADIUS),
		"color": Color(color.r, color.g, color.b),
		"peak": clampf(strength, 0.0, 1.0) * MAX_ALPHA,
		"age": 0.0,
		"life": life,
	})
	queue_redraw()
	return true


func clear_pools() -> void:
	if not _pools.is_empty():
		_pools.clear()
		queue_redraw()


func active_count() -> int:
	return _pools.size()


## 這一刻某個光暈的不透明度(測試與除錯用)。
func alpha_of(index: int) -> float:
	if index < 0 or index >= _pools.size():
		return 0.0
	return _alpha(_pools[index])


static func envelope(progress: float) -> float:
	var t := clampf(progress, 0.0, 1.0)
	if t < ATTACK_SHARE:
		return t / ATTACK_SHARE
	var fall := (t - ATTACK_SHARE) / (1.0 - ATTACK_SHARE)
	return pow(1.0 - fall, 1.5)


func _alpha(pool: Dictionary) -> float:
	return float(pool.peak) * envelope(float(pool.age) / maxf(float(pool.life), 0.001))


func _process(delta: float) -> void:
	if _pools.is_empty():
		return
	var step := delta * CombatFx.time_scale
	for i in range(_pools.size() - 1, -1, -1):
		_pools[i].age = float(_pools[i].age) + step
		if float(_pools[i].age) >= float(_pools[i].life):
			_pools.remove_at(i)
	queue_redraw()


func _draw() -> void:
	if _pools.is_empty():
		return
	var tex := glow_texture()
	for pool in _pools:
		var alpha := _alpha(pool)
		if alpha <= 0.004:
			continue
		var progress := float(pool.age) / maxf(float(pool.life), 0.001)
		# 光亮起後慢慢向外散開一點,比較像真的光打在地上。
		var radius := float(pool.radius) * lerpf(0.82, 1.08, progress)
		var half := Vector2(radius, radius * GROUND_SQUASH)
		var center := to_local(pool.pos as Vector2)
		var tint: Color = pool.color
		draw_texture_rect(tex, Rect2(center - half, half * 2.0), false, Color(tint.r, tint.g, tint.b, alpha))
