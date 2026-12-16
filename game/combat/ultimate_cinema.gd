class_name UltimateCinema
extends Node2D
## 大招的電影感演出(v1.4):鏡頭推近、能量光效、閃電、飛散的光屑、衝擊波扭曲與徑向模糊。
##
## 只管「怎樣畫」:不碰傷害、出招時間、碰撞與存檔。場地每幀向它問鏡頭要推多近(camera_zoom / camera_focus)。
## 「減少動態」時鏡頭不動、畫面不模糊也不扭曲;「減少閃爍」(專案約定它同時減少動態)時只剩一圈淡光,
## 沒有提亮、色散、閃電、光屑與速度線。
## 數值在 data/player/ultimate_cinema.tres。

enum Stage { IDLE, CHARGE, BURST }

const TUNING_PATH := "res://data/player/ultimate_cinema.tres"
const ENERGY_SHADER: Shader = preload("res://game/combat/ult_energy.gdshader")
const POST_SHADER: Shader = preload("res://game/combat/ult_post.gdshader")
const STYLES := {&"knight": 0.0, &"mage": 1.0, &"archer": 2.0}
const CHARGE_TIMEOUT := 3.0
const POST_LAYER := 5                       ## 世界(0)之上、HUD(10)之下

static var enabled: bool = true             ## 測試與對照實拍用的總開關

var tuning: UltimateCinemaTuning
var stage: Stage = Stage.IDLE
var plays: int = 0
var strikes: int = 0

var _archetype: StringName = &"knight"
var _at := Vector2.ZERO
var _facing := Vector2.RIGHT
var _windup := 0.32
var _reach := 80.0
var _age := 0.0
var _clock := 0.0
var _zoom := 1.0
var _focus := Vector2.ZERO
var _rng := RandomNumberGenerator.new()     ## 自己的亂數:不動到遊戲共用的亂數序列
var _energy: ColorRect
var _sparks: Node2D
var _post_layer: CanvasLayer
var _post: ColorRect
var _bolts: Array[PackedVector2Array] = []
var _bolt_tick := 0
var _shards: Array[Dictionary] = []


static func of(host: Node) -> UltimateCinema:
	var arena := CombatFx.find_arena(host)
	if arena == null:
		return null
	return arena.get(&"ultimate_cinema") as UltimateCinema


## 大招開始蓄力。role 是職業或尊爵角色的代號。
static func begin(host: Node2D, role: StringName, windup: float, facing: Vector2) -> void:
	var cinema := of(host)
	if cinema != null:
		cinema.start(host.global_position, role, windup, facing)


## 大招出手。at 是爆發點,radius 是大招的作用半徑。
static func strike(host: Node2D, at: Vector2, radius: float) -> void:
	var cinema := of(host)
	if cinema != null:
		cinema.release(at, radius)


func _ready() -> void:
	tuning = load(TUNING_PATH) as UltimateCinemaTuning if ResourceLoader.exists(TUNING_PATH) else UltimateCinemaTuning.new()
	_rng.seed = 20261216
	z_index = 40
	_energy = ColorRect.new()
	_energy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_energy.material = ShaderMaterial.new()
	(_energy.material as ShaderMaterial).shader = ENERGY_SHADER
	_energy.hide()
	add_child(_energy)
	_sparks = Node2D.new()
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_sparks.material = add
	_sparks.draw.connect(_draw_sparks)
	add_child(_sparks)
	_post_layer = CanvasLayer.new()
	_post_layer.layer = POST_LAYER
	add_child(_post_layer)
	_post = ColorRect.new()
	_post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_post.set_anchors_preset(Control.PRESET_FULL_RECT)
	_post.material = ShaderMaterial.new()
	(_post.material as ShaderMaterial).shader = POST_SHADER
	_post.hide()
	_post_layer.add_child(_post)
	set_process(false)


func is_active() -> bool:
	return stage != Stage.IDLE


func start(at: Vector2, role: StringName, windup: float, facing: Vector2) -> void:
	if not enabled or tuning == null or not tuning.enabled:
		return
	_archetype = UltimateArt.archetype(role)
	if not STYLES.has(_archetype):
		_archetype = &"knight"
	_at = at
	_facing = facing if facing != Vector2.ZERO else Vector2.RIGHT
	_windup = maxf(windup, 0.01)
	_reach = tuning.min_reach
	_age = 0.0
	_clock = 0.0
	_shards.clear()
	_bolts.clear()
	stage = Stage.CHARGE
	plays += 1
	_place(at, tuning.min_reach)
	var palette: Array = tuning.palettes.get(_archetype, tuning.palettes[&"knight"])
	for target: ShaderMaterial in [_energy.material as ShaderMaterial, _post.material as ShaderMaterial]:
		target.set_shader_parameter(&"tint", palette[0])
		target.set_shader_parameter(&"seed", _rng.randf() * 40.0)
	var energy := _energy.material as ShaderMaterial
	energy.set_shader_parameter(&"fringe", palette[1])
	energy.set_shader_parameter(&"style", STYLES[_archetype])
	energy.set_shader_parameter(&"facing", _facing.normalized())
	energy.set_shader_parameter(&"burst", -1.0)
	set_process(true)
	_apply(0.0)


func release(at: Vector2, radius: float) -> void:
	if stage == Stage.IDLE:
		# 沒有蓄力(windup 為 0)就直接出手:補上開場。
		if not enabled or tuning == null or not tuning.enabled:
			return
		start(at, _archetype, 0.01, _facing)
	_at = at
	_reach = maxf(tuning.min_reach, radius * tuning.energy_reach)
	_age = 0.0
	stage = Stage.BURST
	strikes += 1
	_place(at, _reach)
	_bolts.clear()
	_spawn_shards()
	_apply(0.0)


func stop() -> void:
	stage = Stage.IDLE
	_zoom = 1.0
	_energy.hide()
	_post.hide()
	_shards.clear()
	_bolts.clear()
	_sparks.queue_redraw()
	set_process(false)


## 場地每幀問:鏡頭現在要推多近(1 = 不變)。
func camera_zoom() -> float:
	return _zoom


## 推近時鏡頭對準的位置(場地座標)。已經限制在不推近時看得到的範圍內,不會拍到場地外面。
func camera_focus() -> Vector2:
	return _focus


func _place(at: Vector2, reach: float) -> void:
	_energy.size = Vector2.ONE * reach * 2.0
	_energy.position = to_local(at) - _energy.size * 0.5
	_energy.show()


func _process(delta: float) -> void:
	_age += delta
	_clock += delta
	if stage == Stage.CHARGE and _age > _windup + CHARGE_TIMEOUT:
		stop()
		return
	if stage == Stage.BURST and _age >= tuning.burst_seconds:
		stop()
		return
	_apply(delta)


func _apply(delta: float) -> void:
	var calm := ControlsConfig.reduce_flashes()
	var still := ControlsConfig.reduce_motion()
	var energy := _energy.material as ShaderMaterial
	var post := _post.material as ShaderMaterial
	var charge := clampf(_age / _windup, 0.0, 1.0) if stage == Stage.CHARGE else 1.0
	var burst := clampf(_age / tuning.burst_seconds, 0.0, 1.0) if stage == Stage.BURST else -1.0
	energy.set_shader_parameter(&"charge", charge)
	energy.set_shader_parameter(&"burst", burst)
	energy.set_shader_parameter(&"clock", _clock)
	energy.set_shader_parameter(&"power", 0.3 if calm else 1.0)
	# --- 鏡頭 ---
	var push := 0.0
	if not still:
		if stage == Stage.CHARGE:
			push = (tuning.zoom_in - 1.0) * (1.0 - pow(1.0 - charge, 3.0))
		else:
			var hold := 1.0 - smoothstep(0.1, tuning.zoom_release, _age)
			push = (tuning.zoom_in - 1.0 + tuning.zoom_kick * exp(-_age * 16.0)) * hold
	_zoom = 1.0 + push
	var half := SafeArea.GAME_CENTER * (1.0 - 1.0 / _zoom)
	var wanted := _at + Vector2(0, -8) - SafeArea.GAME_CENTER
	_focus = SafeArea.GAME_CENTER + Vector2(clampf(wanted.x, -half.x, half.x), clampf(wanted.y, -half.y, half.y))
	# --- 整個畫面 ---
	var view := get_viewport()
	var shown := not (calm and still) and view != null
	_post.visible = shown
	if shown:
		var span := view.get_visible_rect().size
		var on_screen := view.get_canvas_transform() * _at
		post.set_shader_parameter(&"center", on_screen / span)
		post.set_shader_parameter(&"aspect", span.x / maxf(span.y, 1.0))
		var wave := 0.0
		var wave_power := 0.0
		var blur := 0.0
		var chroma := 0.0
		var flash := 0.0
		var lines := 0.0
		var dark := tuning.vignette * charge
		if stage == Stage.CHARGE:
			blur = 0.25 * tuning.radial_blur * charge
			chroma = 0.3 * tuning.fringe * charge
		else:
			var front := 1.0 - pow(1.0 - burst, 3.0)
			wave = front * 0.55
			wave_power = tuning.shock_refraction * pow(1.0 - burst, 2.0)
			blur = tuning.radial_blur * exp(-_age * 9.0)
			chroma = tuning.fringe * exp(-_age * 6.0)
			flash = tuning.flash * exp(-_age * 13.0)
			lines = tuning.speed_lines * exp(-_age * 7.0)
			dark = tuning.vignette * (1.0 - smoothstep(0.2, 1.0, burst))
		if calm:
			wave_power = 0.0
			chroma = 0.0
			flash = 0.0
			lines = 0.0
		if still:
			blur = 0.0
			wave_power = 0.0
		post.set_shader_parameter(&"wave", wave)
		post.set_shader_parameter(&"wave_power", wave_power)
		post.set_shader_parameter(&"blur", blur)
		post.set_shader_parameter(&"chroma", chroma)
		post.set_shader_parameter(&"flash", flash)
		post.set_shader_parameter(&"lines", lines)
		post.set_shader_parameter(&"vignette", dark)
	# --- 閃電與光屑 ---
	if not calm:
		_bolt_tick += 1
		if _bolt_tick % 3 == 0 or _bolts.is_empty():
			_forge_bolts(charge, burst)
	else:
		_bolts.clear()
	for shard in _shards:
		shard.at += shard.speed * delta
		shard.speed *= pow(0.04, delta)
	_sparks.queue_redraw()


func _forge_bolts(charge: float, burst: float) -> void:
	_bolts.clear()
	var live := burst < 0.0 or burst < 0.3
	if not live:
		return
	var length := lerpf(14.0, 34.0, charge) if burst < 0.0 else _reach * lerpf(0.5, 0.95, burst / 0.3)
	var count := tuning.bolt_count if burst < 0.0 else tuning.bolt_count + 3
	var origin := to_local(_at) + Vector2(0, -7)
	for i in count:
		var angle := _rng.randf() * TAU
		if _archetype == &"archer" and burst >= 0.0:
			angle = _facing.angle() + _rng.randf_range(-0.9, 0.9)
		var heading := Vector2.from_angle(angle)
		var side := heading.orthogonal()
		var points := PackedVector2Array()
		var joints := 6
		for j in joints + 1:
			var along := float(j) / joints
			var sway := 0.0 if j == 0 else _rng.randf_range(-1.0, 1.0) * length * 0.13
			points.append(origin + heading * (2.0 + length * along) + side * sway)
		_bolts.append(points)
		if i % 2 == 0:
			# 分岔。
			var fork := PackedVector2Array()
			var root := points[3]
			var veer := heading.rotated(_rng.randf_range(0.5, 0.9) * (1.0 if _rng.randf() < 0.5 else -1.0))
			fork.append(root)
			fork.append(root + veer * length * 0.2 + side * _rng.randf_range(-1.0, 1.0) * length * 0.06)
			fork.append(root + veer * length * 0.38)
			_bolts.append(fork)


func _spawn_shards() -> void:
	_shards.clear()
	if ControlsConfig.reduce_flashes():
		return
	var origin := to_local(_at) + Vector2(0, -5)
	var face := _facing.angle()
	for i in tuning.shard_count:
		var angle := _rng.randf() * TAU
		if _archetype == &"archer":
			angle = face + _rng.randf_range(-0.8, 0.8)
		var pace := _rng.randf_range(0.55, 1.5) * _reach * 2.6
		_shards.append({"at": origin, "speed": Vector2.from_angle(angle) * pace, "size": _rng.randf_range(0.5, 1.3),
			"edge": _rng.randf() < 0.35})


func _draw_sparks() -> void:
	if stage == Stage.IDLE:
		return
	var palette: Array = tuning.palettes.get(_archetype, tuning.palettes[&"knight"])
	var main: Color = palette[0]
	var edge: Color = palette[1]
	var fade := 1.0
	if stage == Stage.BURST:
		fade = 1.0 - smoothstep(0.0, 0.3, _age / tuning.burst_seconds)
	for points in _bolts:
		# 逐段畫:整條折線在急轉角會冒出很大的尖角。
		for j in points.size() - 1:
			var thin := 1.0 - 0.55 * float(j) / points.size()
			_sparks.draw_line(points[j], points[j + 1], Color(main, 0.3 * fade), 3.4 * thin, true)
			_sparks.draw_line(points[j], points[j + 1], Color(edge, 0.55 * fade), 1.7 * thin, true)
			_sparks.draw_line(points[j], points[j + 1], Color(1, 1, 1, 0.95 * fade), 0.7 * thin, true)
	if stage != Stage.BURST:
		return
	var life := 1.0 - smoothstep(0.35, 1.0, _age / tuning.burst_seconds)
	for shard in _shards:
		var velocity: Vector2 = shard.speed
		var tail: Vector2 = (shard.at as Vector2) - velocity * 0.035
		var tone := edge if bool(shard.edge) else main
		_sparks.draw_line(tail, shard.at, Color(tone, 0.65 * life), float(shard.size) * 1.4, true)
		_sparks.draw_line(tail.lerp(shard.at, 0.5), shard.at, Color(1, 1, 1, 0.9 * life), float(shard.size) * 0.5, true)
