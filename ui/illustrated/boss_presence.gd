class_name BossPresence
extends Node2D
## 頭目的「存在感」:柔邊的落地陰影、身後一團屬於牠的光,以及在牠身邊飄的小東西
## (火星、霜花、落葉、魔光、泡泡、暗霧、稻草)。有了這一層,頭目是站在戰場裡,而不是貼在畫面上。
## 純演出:不用亂數(位置由編號與時鐘算出),不碰戰鬥狀態;「減少動態」時粒子停住不畫。

const KINDS: Array[String] = ["embers", "frost", "leaves", "sparkles", "bubbles", "wisps", "straw"]

var body: Node2D
var sprite: CanvasItem
var front := false
var kind := "embers"
var tint := Color.WHITE
var strength := 0.14
var count := 10
var clock := 0.0
var _frame := Vector2(48, 64)
var _base := Vector2.ZERO
var _feet := Vector2(0, 24)


## 在頭目身上掛兩層:一層在角色圖後面(陰影、光、遠處的粒子),一層在前面(近處的粒子)。
static func attach(target: Node2D, target_sprite: CanvasItem, aura: Dictionary) -> Array[BossPresence]:
	var layers: Array[BossPresence] = []
	for is_front: bool in [false, true]:
		var layer := BossPresence.new()
		layer.name = "BossPresenceFront" if is_front else "BossPresence"
		layer.body = target
		layer.sprite = target_sprite
		layer.front = is_front
		layer.kind = String(aura.get("kind", "embers"))
		layer.tint = Color(String(aura.get("color", "#ffffff")))
		layer.strength = float(aura.get("strength", 0.14))
		layer.count = int(aura.get("count", 10))
		layer.clock = float(absi(hash(target.name)) % 613) * 0.017
		target.add_child(layer)
		# 後面那一層排在角色圖之前(先畫),前面那一層排在最後。
		if not is_front:
			target.move_child(layer, 0)
		layers.append(layer)
	# 有了柔邊陰影,本體的硬邊圓影與場地的像素影子就不再畫(兩邊都認這個記號)。
	target.set_meta(&"soft_shadow", true)
	target.queue_redraw()
	return layers


func _process(delta: float) -> void:
	if not is_instance_valid(body) or not is_instance_valid(sprite):
		return
	var frame: Variant = body.get(&"_frame_size")
	if frame is Vector2:
		_frame = frame
	var base: Variant = body.get(&"_sprite_base_offset")
	if base is Vector2:
		_base = base
	# 腳底的位置與場地影子(actor_shadows.gd)用同一條算式,影子才會貼著畫出來的腳。
	var frames := sprite as AnimatedSprite2D
	if frames != null and frames.sprite_frames != null and frames.sprite_frames.has_animation(&"idle"):
		var first := frames.sprite_frames.get_frame_texture(&"idle", 0)
		if first != null:
			var lift := float(frames.sprite_frames.get_meta(&"foot_lift", 0.0))
			# 飄在半空的頭目(水母女皇):身體往上抬,影子留在地上。
			var ground := frames.position
			if body.has_meta(&"hover_height"):
				ground = Vector2(frames.position.x, -float(body.get_meta(&"art_lift", 0.0)))
			_feet = ground + Vector2(0, (first.get_height() * 0.5 - lift) * absf(frames.scale.y) - 2.0)
	if not ControlsConfig.reduce_motion():
		clock += delta * CombatFx.time_scale
	# 跟著本體的淡入淡出(登場、倒下、分身)。
	modulate.a = sprite.modulate.a if sprite.is_visible_in_tree() else 0.0
	queue_redraw()


func _draw() -> void:
	var glow := LightPools.glow_texture()
	var centre := Vector2(0, -_frame.y * 0.08) + _base
	var foot := _feet
	var still := ControlsConfig.reduce_motion()
	if not front:
		# 柔邊陰影:中間深、邊緣化開。兩層疊起來,腳下最實。
		var reach := Vector2(_frame.x * 0.6, _frame.x * 0.17)
		draw_texture_rect(glow, Rect2(foot - reach, reach * 2.0), false, Color(0.04, 0.05, 0.02, 0.5))
		draw_texture_rect(glow, Rect2(foot - reach * 0.62, reach * 1.24), false, Color(0.02, 0.03, 0.01, 0.4))
		# 身後的光:很淡,慢慢起伏。
		var swell := 1.0 if still else 1.0 + 0.06 * sin(clock * 1.3)
		var span := Vector2(_frame.x * 1.25, _frame.y * 1.15) * swell
		var soft := strength * (1.0 if still else 0.85 + 0.15 * sin(clock * 0.9 + 1.0))
		draw_texture_rect(glow, Rect2(centre - span * 0.5, span), false, Color(tint, soft))
		# 腳下一圈同色的光,像是牠的氣息照在地上。
		var pool := Vector2(_frame.x * 0.9, _frame.x * 0.3)
		draw_texture_rect(glow, Rect2(foot - pool, pool * 2.0), false, Color(tint, soft * 0.8))
	if still:
		return
	for index in count:
		# 單數在前、雙數在後,前後都有東西在飄才有深度。
		if (index % 2 == 1) != front:
			continue
		_draw_mote(glow, index, centre, foot)


func _draw_mote(glow: Texture2D, index: int, centre: Vector2, foot: Vector2) -> void:
	var seed := float(index) * 12.9898
	var a := fposmod(sin(seed) * 43758.5453, 1.0)
	var b := fposmod(sin(seed * 1.37 + 4.1) * 24634.6345, 1.0)
	var c := fposmod(sin(seed * 2.11 + 9.7) * 13579.2468, 1.0)
	var life := fposmod(clock * (0.16 + 0.12 * a) + b, 1.0)
	var fade := sin(life * PI)
	var width := _frame.x * 0.62
	var height := _frame.y * 0.95
	var at := Vector2.ZERO
	var size := 1.2 + 1.6 * c
	var colour := tint
	match kind:
		"embers":
			at = foot + Vector2((a - 0.5) * 2.0 * width + sin(clock * 1.7 + seed) * 2.5, -life * height)
			colour = tint.lerp(Color(1.0, 0.95, 0.7), 0.5 * (1.0 - life))
		"wisps":
			at = foot + Vector2((a - 0.5) * 2.0 * width + sin(clock * 0.9 + seed) * 4.0, -life * height * 0.8)
			size *= 2.2
			fade *= 0.55
		"bubbles":
			at = foot + Vector2((a - 0.5) * 2.0 * width + sin(clock * 1.2 + seed) * 3.0, -life * height * 1.05)
			colour = tint.lerp(Color.WHITE, 0.55)
		"frost":
			at = centre + Vector2((a - 0.5) * 2.2 * width + sin(clock * 0.8 + seed) * 4.0, (life - 0.55) * height)
			colour = tint.lerp(Color.WHITE, 0.6)
		"leaves", "straw":
			at = centre + Vector2((a - 0.5) * 2.2 * width + sin(clock * 1.1 + seed) * 7.0, (life - 0.6) * height)
		_:
			# sparkles:繞著身體慢慢轉的魔光。
			var turn := clock * (0.35 + 0.3 * a) + b * TAU
			at = centre + Vector2(cos(turn) * width * (0.7 + 0.4 * c), sin(turn) * height * 0.32 + (b - 0.5) * height * 0.5)
			fade = 0.55 + 0.45 * sin(clock * 3.0 + seed)
			colour = tint.lerp(Color.WHITE, 0.5)
	if kind == "leaves" or kind == "straw":
		# 細長的小片,邊飄邊轉。
		var spin := clock * (1.4 + 2.0 * b) + seed
		var piece := Vector2(2.6, 1.0) if kind == "leaves" else Vector2(3.2, 0.5)
		var shade := colour.lerp(Color(0.95, 0.55, 0.2) if kind == "leaves" else Color(1.0, 0.92, 0.6), c * 0.6)
		draw_set_transform(at, spin, Vector2(1.0, 0.45 + 0.55 * absf(sin(spin * 0.7))))
		draw_rect(Rect2(-piece * 0.5, piece), Color(shade, 0.85 * fade))
		draw_set_transform(Vector2.ZERO)
		return
	draw_texture_rect(glow, Rect2(at - Vector2(size, size), Vector2(size, size) * 2.0), false, Color(colour, 0.85 * fade))
	if kind == "bubbles":
		draw_arc(at, size * 0.8, 0.0, TAU, 10, Color(1, 1, 1, 0.5 * fade), 0.35)
