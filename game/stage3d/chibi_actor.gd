class_name ChibiActor
extends Node2D
## 把一隻立體公仔即時算成圖,貼在原本的角色位置上。
## 掛在角色的 AnimatedSprite2D 底下(和繪本外觀 IllustratedActor 同一層),
## 所以排序、受擊閃白、出場與倒下的縮放都沿用原本的 2D 做法;戰鬥邏輯完全不知道它存在。

const WORLD_WIDTH := 2.4        ## 小視窗裝得下的世界寬度(公仔身高 1.0)
const WORLD_HEIGHT := 2.2
const FEET_FROM_BOTTOM := 0.5   ## 腳底離小視窗底邊的世界距離(留給往下揮的武器)

var actor_code: String = ""
var figure: ChibiFigure
var sprite: AnimatedSprite2D
var _viewport: SubViewport
var _camera: Camera3D
var _body: Node2D
var _player: GoldiePlayer
var _yaw := 0.6
var _unit_px := 40.0
var _feet := Vector2.ZERO
var _pitch := 0.44
var _ring_colour := Color(0.35, 0.9, 1.0, 0.0)
var _ring_clock := 0.0


func _ready() -> void:
	sprite = get_parent() as AnimatedSprite2D
	var data := Stage3D.recipe(actor_code)
	if sprite == null or data.is_empty():
		queue_free()
		return
	_body = sprite.get_parent() as Node2D
	_player = _body as GoldiePlayer
	use_parent_material = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_pitch = deg_to_rad(Stage3D.view("pitch_deg", 25.0))
	_unit_px = float(data.get("px", 40.0))
	# 腳底:沿用繪本圖的落點(格子底邊往上一點)
	var size := Vector2(64, 64)
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(&"idle") and sprite.sprite_frames.get_frame_count(&"idle") > 0:
		var tex := sprite.sprite_frames.get_frame_texture(&"idle", 0)
		if tex != null:
			size = tex.get_size()
	_feet = sprite.offset + Vector2(0, size.y * 0.5 * float(data.get("feet", 0.86)))
	if _player != null:
		_feet = sprite.offset + Vector2(0, size.y * 0.5 * float(data.get("feet", 0.62)))

	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	# 依實際螢幕倍率決定小視窗解析度,公仔才不會糊
	var density := clampf(_screen_scale() * (sprite.scale.x if sprite.scale.x > 0.0 else 1.0), 2.0, 8.0) * Stage3D.view("supersample", 1.0)
	_viewport.size = Vector2i(int(WORLD_WIDTH * _unit_px * density), int(WORLD_HEIGHT * _unit_px * density))
	add_child(_viewport)
	var stage := Node3D.new()
	_viewport.add_child(stage)
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT
	_camera.size = WORLD_HEIGHT
	_camera.near = 0.1
	_camera.far = 60.0
	stage.add_child(_camera)
	# 鏡頭:從正前上方往下看;讓原點(腳底)落在小視窗底邊往上 FEET_FROM_BOTTOM 的地方
	var forward := Vector3(0, -sin(_pitch), -cos(_pitch))
	var up := Vector3(0, cos(_pitch), -sin(_pitch))
	var centre := up * (WORLD_HEIGHT * 0.5 - FEET_FROM_BOTTOM)
	_camera.position = centre - forward * 20.0
	_camera.look_at(centre, Vector3.UP)
	figure = ChibiFigure.build(data)
	stage.add_child(figure)
	_yaw = deg_to_rad(Stage3D.view("idle_turn_deg", 38.0)) * (-1.0 if sprite.flip_h else 1.0)
	figure.rotation.y = _yaw
	if Stage3D.view("ring", 1.0) > 0.0 and _body != null:
		_ring_colour = Color(1.0, 0.45, 0.3, 0.75) if _body.is_in_group(&"enemy") else Color(0.35, 0.92, 1.0, 0.8)
	figure.animate(&"idle", -1.0, 0.0)


func _screen_scale() -> float:
	var window := get_window()
	if window == null:
		return 4.0
	var base := Vector2(window.content_scale_size)
	if base.x <= 0.0:
		return 1.0
	return maxf(1.0, float(window.size.x) / base.x)


func _process(delta: float) -> void:
	if figure == null or sprite == null:
		return
	var step := delta * CombatFx.time_scale
	var anim := sprite.animation
	var state := state_for(anim)
	var progress := -1.0
	var hold := false
	var heading := Vector2.ZERO
	var velocity := Vector2.ZERO
	if _body is CharacterBody2D:
		velocity = (_body as CharacterBody2D).velocity
	if _player != null:
		heading = _player.facing
		if _player.stride_moving:
			state = &"run"
			progress = _player.stride_cycle
		elif state == &"run":
			state = &"idle"
		if _player.illustrated_revive_phase() >= 0.0:
			state = &"down" if _player.illustrated_revive_phase() < 0.6 else &"idle"
		hold = anim == &"attack" and sprite.frame == 0 and not sprite.is_playing()
	else:
		if velocity.length_squared() > 4.0:
			heading = velocity
			if state == &"idle":
				state = &"run"
		elif state == &"run":
			state = &"idle"
		if heading == Vector2.ZERO and state in [&"attack", &"cast"]:
			heading = _toward_foe()
	if state == &"attack" and not hold and sprite.sprite_frames != null:
		var count := sprite.sprite_frames.get_frame_count(anim)
		if count > 1 and sprite.is_playing():
			progress = clampf((sprite.frame + sprite.frame_progress) / float(count), 0.0, 1.0)
	figure.animate(state, progress, step, ControlsConfig.reduce_motion(), hold)
	# 轉身:有明確方向就轉過去,否則維持左右的四分之三側面
	var target := _yaw
	if heading.length_squared() > 0.01:
		target = atan2(heading.x, heading.y / maxf(0.2, sin(_pitch) * 1.6))
	elif absf(sin(_yaw)) < 0.2:
		target = deg_to_rad(Stage3D.view("idle_turn_deg", 38.0)) * (-1.0 if sprite.flip_h else 1.0)
	_yaw = lerp_angle(_yaw, target, clampf(step * Stage3D.view("turn_speed", 11.0), 0.0, 1.0))
	figure.rotation.y = _yaw
	# 繪本外觀會把原本的像素圖調成透明;立體模式下一樣不顯示它
	sprite.self_modulate.a = 0.0
	if _ring_colour.a > 0.0:
		_ring_clock += step
	queue_redraw()


func _toward_foe() -> Vector2:
	if _body == null or not is_inside_tree():
		return Vector2.ZERO
	var group: StringName = &"player" if _body.is_in_group(&"enemy") else &"enemy"
	var best := Vector2.ZERO
	var best_d := INF
	for node in get_tree().get_nodes_in_group(group):
		var other := node as Node2D
		if other == null:
			continue
		var d := other.global_position.distance_squared_to(_body.global_position)
		if d < best_d:
			best_d = d
			best = other.global_position - _body.global_position
	return best


## 原本的動畫名稱 → 公仔的動作。
static func state_for(anim: StringName) -> StringName:
	var text := String(anim)
	if text in ["run", "walk", "dash", "fly"]:
		return &"run"
	if text in ["attack", "slash", "slam", "throw", "swing", "peck", "dive", "shoot"]:
		return &"attack"
	if text in ["cast", "magic", "heal", "zap", "summon", "play", "breath", "roar", "ink", "ultimate"]:
		return &"cast"
	if text == "guard":
		return &"guard"
	if text in ["hurt", "hit"]:
		return &"hurt"
	if text in ["victory", "cheer"]:
		return &"cheer"
	if text in ["sleep", "sleepy", "defeat", "down", "enemy_down"]:
		return &"down"
	return &"idle"


func _draw() -> void:
	if _viewport == null:
		return
	# 腳下的光環(隊伍色),畫在公仔下面
	if _ring_colour.a > 0.0:
		var pulse := 0.85 + 0.15 * sin(_ring_clock * 3.0)
		var radius := _unit_px * 0.36
		draw_set_transform(_feet, 0.0, Vector2(1.0, 0.46))
		draw_circle(Vector2.ZERO, radius, Color(_ring_colour.r, _ring_colour.g, _ring_colour.b, 0.10 * pulse))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 40, Color(_ring_colour.r, _ring_colour.g, _ring_colour.b, _ring_colour.a * pulse), 0.9, true)
		draw_arc(Vector2.ZERO, radius * 0.72, _ring_clock * 0.8, _ring_clock * 0.8 + PI * 1.2, 24, Color(_ring_colour.r, _ring_colour.g, _ring_colour.b, 0.4 * pulse), 0.5, true)
		draw_set_transform(Vector2.ZERO)
	var size := Vector2(WORLD_WIDTH, WORLD_HEIGHT) * _unit_px
	var rect := Rect2(_feet + Vector2(-size.x * 0.5, -size.y + FEET_FROM_BOTTOM * _unit_px), size)
	draw_texture_rect(_viewport.get_texture(), rect, false)
	_draw_plate()


## 頭頂的小血條(分格):敵人紅、同伴青。主角的活力已經在畫面上方,這裡不重複。
func _draw_plate() -> void:
	var foe := _body as EnemyBase
	if foe == null or foe.max_hp <= 0 or foe.hp <= 0 or foe is BossBase or Stage3D.view("plates", 1.0) <= 0.0:
		return
	var ratio := clampf(float(foe.hp) / float(foe.max_hp), 0.0, 1.0)
	var width := clampf(_unit_px * 0.5, 14.0, 26.0)
	var top := _feet + Vector2(-width * 0.5, -_unit_px * cos(_pitch) * 1.12 - 5.0)
	# 縮放時(出場、倒下)血條不跟著變形
	var undo := Vector2(1.0 / maxf(0.05, absf(sprite.scale.x)), 1.0 / maxf(0.05, absf(sprite.scale.y)))
	draw_set_transform(top, 0.0, undo)
	draw_rect(Rect2(-0.6, -0.6, width + 1.2, 3.2), Color(0.05, 0.08, 0.13, 0.85))
	draw_rect(Rect2(0, 0, width * ratio, 2.0), Color(1.0, 0.38, 0.3))
	draw_rect(Rect2(0, 0, width * ratio, 0.7), Color(1.0, 0.68, 0.55))
	var cells := clampi(int(ceil(float(foe.max_hp) / 20.0)), 2, 8)
	for i in range(1, cells):
		draw_rect(Rect2(width * float(i) / float(cells) - 0.15, 0, 0.3, 2.0), Color(0.05, 0.08, 0.13, 0.8))
	draw_set_transform(Vector2.ZERO)


## 公仔腳底在角色本地座標的位置(測試與擷取用)。
func feet_point() -> Vector2:
	return _feet
