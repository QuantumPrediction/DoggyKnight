class_name BiomeWeather
extends Node2D
## 六章的天氣層(v1.4 Phase 2):花瓣、光塵、霧、螢火、浪花閃光、氣泡、斜雪、溫泉蒸氣、餘燼、水晶閃光。
##
## - 畫在場地背景上(角色、預警與 HUD 之下),所以不會蓋住任何戰鬥資訊;戰鬥區中央再調淡。
## - 每一粒的位置由「編號 + 時間」直接算出,不保存狀態、不建立節點、不使用任何亂數。
## - 「減少動態」開啟時:數量減半、完全靜止、不閃爍。
## - 只是演出:不讀取也不改動戰鬥、流程或存檔。

enum Kind { PETALS, DUST, MIST, FIREFLIES, SPRAY, BUBBLES, SNOW, STEAM, EMBERS, GLINTS }

## 每一章預設的天氣(第 1 至 6 章)。
const CHAPTER_KIND: Array[Kind] = [Kind.PETALS, Kind.DUST, Kind.MIST, Kind.SPRAY, Kind.SNOW, Kind.EMBERS]
## 個別關卡的天氣(室內、海底、火山等與該章預設不同的地方)。
const STAGE_KIND: Dictionary = {
	"magic_garden": Kind.PETALS,
	"green_chapel": Kind.FIREFLIES,
	"fairy_forest": Kind.FIREFLIES,
	"crystal_cave": Kind.GLINTS,
	"morgana_tower": Kind.DUST,
	"coral_reef": Kind.BUBBLES,
	"sunken_city": Kind.BUBBLES,
	"sunken_palace": Kind.BUBBLES,
	"ice_cave": Kind.GLINTS,
	"hot_springs": Kind.STEAM,
	"volcano": Kind.EMBERS,
	"dragon_nest": Kind.EMBERS,
	"avalon_gate": Kind.GLINTS,
	"avalon_hill": Kind.PETALS,
}
const COUNTS: Dictionary = {
	Kind.PETALS: 22, Kind.DUST: 30, Kind.MIST: 8, Kind.FIREFLIES: 20, Kind.SPRAY: 24,
	Kind.BUBBLES: 22, Kind.SNOW: 34, Kind.STEAM: 9, Kind.EMBERS: 26, Kind.GLINTS: 22,
}
const MAX_PARTICLES: int = 36
## 戰鬥區中央的天氣只剩這個比例的不透明度。
const CENTER_ALPHA: float = 0.4
const FIELD_MARGIN: float = 12.0

var chapter: int = 1
var stage: String = ""
var kind: Kind = Kind.PETALS

var _time: float = 0.0
var _reduced: bool = false


func _ready() -> void:
	name = "BiomeWeather"
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	kind = kind_for(chapter, stage)
	_reduced = ControlsConfig.reduce_motion()


## 這一章、這一關用哪一種天氣。
static func kind_for(chapter_number: int, stage_id: String) -> Kind:
	if STAGE_KIND.has(stage_id):
		return STAGE_KIND[stage_id] as Kind
	return CHAPTER_KIND[clampi(ChapterLooks.of(chapter_number) - 1, 0, CHAPTER_KIND.size() - 1)]


## 這一刻要畫幾粒(減少動態時減半)。
func particle_count() -> int:
	var count := mini(int(COUNTS.get(kind, 12)), MAX_PARTICLES)
	return ceili(count * 0.5) if _reduced else count


## 天氣涵蓋的範圍:整個畫面再向外一點(長螢幕與平板也鋪滿)。
static func field_rect() -> Rect2:
	var screen := SafeArea.get_screen_size()
	var size := screen + Vector2.ONE * FIELD_MARGIN * 2.0
	return Rect2(SafeArea.GAME_CENTER - size * 0.5, size)


## 0 至 1 的固定雜湊(由編號決定,每次執行都一樣)。
static func hash01(index: int, salt: int) -> float:
	return fposmod(sin(float(index) * 127.1 + float(salt) * 311.7) * 43758.5453, 1.0)


## 越靠近戰鬥區中央越淡(CENTER_ALPHA 至 1)。
static func calm(pos: Vector2, field: Rect2) -> float:
	var center := Layout.ARENA_RECT.get_center()
	var distance := ((pos - center) / (field.size * 0.5)).length()
	return lerpf(CENTER_ALPHA, 1.0, smoothstep(0.3, 0.85, distance))


## 第 index 粒在時間 t 的位置。velocity 像素/秒;sway 左右擺動的像素。
static func drift(index: int, t: float, field: Rect2, velocity: Vector2, sway: float) -> Vector2:
	var phase := hash01(index, 3) * TAU
	var x := hash01(index, 1) * field.size.x + velocity.x * t + sin(t * 0.9 + phase) * sway
	var y := hash01(index, 2) * field.size.y + velocity.y * t
	return field.position + Vector2(fposmod(x, field.size.x), fposmod(y, field.size.y))


func _process(delta: float) -> void:
	var reduced := ControlsConfig.reduce_motion()
	if reduced != _reduced:
		_reduced = reduced
		queue_redraw()
	if _reduced:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	var field := field_rect()
	var t := 0.0 if _reduced else _time
	var count := particle_count()
	match kind:
		Kind.PETALS:
			_draw_petals(field, t, count)
		Kind.DUST:
			_draw_dust(field, t, count)
		Kind.MIST:
			_draw_soft(field, t, count, Color("d4fff0"), Vector2(3.5, 0.0), Vector2(132, 34), 0.26)
		Kind.FIREFLIES:
			_draw_fireflies(field, t, count)
		Kind.SPRAY:
			_draw_glints(field, t, count, Color("fff6d8"), Vector2(2.0, 0.6))
		Kind.BUBBLES:
			_draw_bubbles(field, t, count)
		Kind.SNOW:
			_draw_snow(field, t, count)
		Kind.STEAM:
			_draw_soft(field, t, count, Color("fff7ec"), Vector2(0.8, -7.0), Vector2(46, 40), 0.24)
		Kind.EMBERS:
			_draw_embers(field, t, count)
		Kind.GLINTS:
			_draw_glints(field, t, count, _glint_color(), Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)


func _twinkle(index: int, t: float, speed: float) -> float:
	if _reduced:
		return 0.7
	return 0.5 + 0.5 * sin(t * speed + hash01(index, 5) * TAU)


func _glint_color() -> Color:
	match chapter:
		3: return Color("b9f4ff")     # 水晶洞
		5: return Color("d6f2ff")     # 冰洞
		6: return Color("ffe9a8")     # 阿瓦隆之門
		_: return Color("fff6d8")


# 花瓣:旋轉的小橢圓,一邊飄一邊翻面。
func _draw_petals(field: Rect2, t: float, count: int) -> void:
	var golden := ChapterLooks.of(chapter) == 6
	var outer := Color("ffe6a0") if golden else Color("ffd9e2")
	var inner := Color("fff7d6") if golden else Color("fff4f0")
	for i in count:
		var pos := drift(i, t, field, Vector2(9.0, 13.0), 5.0)
		var alpha := (0.7 + 0.25 * hash01(i, 6)) * calm(pos, field)
		var flutter := 0.72 if _reduced else 0.32 + 0.5 * absf(sin(t * 2.2 + hash01(i, 4) * TAU))
		var angle := hash01(i, 7) * TAU + t * (0.6 + hash01(i, 8))
		var size := 1.0 + 0.5 * hash01(i, 9)
		draw_set_transform(pos, angle, Vector2(size, size * flutter))
		draw_circle(Vector2(0.25, 0.35), 2.3, Color(0.25, 0.16, 0.2, alpha * 0.22), true, -1.0, true)
		draw_circle(Vector2.ZERO, 2.3, Color(outer, alpha * 0.9), true, -1.0, true)
		draw_circle(Vector2(0.5, 0.0), 1.15, Color(inner, alpha), true, -1.0, true)


# 光塵:光束裡緩緩浮動的小亮點。
func _draw_dust(field: Rect2, t: float, count: int) -> void:
	var tint := Color("fff0c4")
	for i in count:
		var pos := drift(i, t, field, Vector2(1.2, -1.0), 2.5)
		var alpha := (0.3 + 0.5 * _twinkle(i, t, 1.6)) * calm(pos, field)
		var radius := 0.6 + 0.6 * hash01(i, 6)
		draw_circle(pos, radius * 2.6, Color(tint, alpha * 0.22), true, -1.0, true)
		draw_circle(pos, radius, Color(tint, alpha), true, -1.0, true)


# 霧與蒸氣:寬而柔的光團。
func _draw_soft(field: Rect2, t: float, count: int, tint: Color, velocity: Vector2, size: Vector2, strength: float) -> void:
	var glow := LightPools.glow_texture()
	for i in count:
		var pos := drift(i, t, field, velocity, 4.0)
		var grow := 0.75 + 0.6 * hash01(i, 6)
		var alpha := strength * (0.6 + 0.4 * _twinkle(i, t, 0.5)) * calm(pos, field)
		var half := size * grow * 0.5
		draw_texture_rect(glow, Rect2(pos - half, half * 2.0), false, Color(tint, alpha))


# 螢火:帶光暈、會明滅的小光點。
func _draw_fireflies(field: Rect2, t: float, count: int) -> void:
	var glow := LightPools.glow_texture()
	var tint := Color("d8ff9a")
	for i in count:
		var pos := drift(i, t, field, Vector2(1.4, -0.8), 7.0)
		pos.y += 0.0 if _reduced else sin(t * 1.3 + hash01(i, 9) * TAU) * 4.0
		var blink := _twinkle(i, t, 2.4)
		var alpha := (0.2 + 0.75 * blink * blink) * calm(pos, field)
		draw_texture_rect(glow, Rect2(pos - Vector2(6.5, 6.5), Vector2(13, 13)), false, Color(tint, alpha * 0.75))
		draw_circle(pos, 0.95, Color(1.0, 1.0, 0.86, alpha), true, -1.0, true)


# 閃光:十字形的亮點(浪花、水晶、冰與阿瓦隆的金光)。
func _draw_glints(field: Rect2, t: float, count: int, tint: Color, velocity: Vector2) -> void:
	for i in count:
		var pos := drift(i, t, field, velocity, 0.0)
		var spark := _twinkle(i, t, 1.1 + hash01(i, 6))
		var alpha := (0.12 + 0.8 * spark * spark * spark) * calm(pos, field)
		var reach := 1.8 + 2.6 * spark
		draw_line(pos - Vector2(reach, 0), pos + Vector2(reach, 0), Color(tint, alpha), 0.7, true)
		draw_line(pos - Vector2(0, reach), pos + Vector2(0, reach), Color(tint, alpha), 0.7, true)
		draw_circle(pos, 0.8, Color(1, 1, 1, alpha), true, -1.0, true)


# 氣泡:向上浮的小圓環。
func _draw_bubbles(field: Rect2, t: float, count: int) -> void:
	var tint := Color("c9f3ff")
	for i in count:
		var pos := drift(i, t, field, Vector2(0.0, -11.0 - 6.0 * hash01(i, 6)), 3.0)
		var radius := 1.4 + 2.0 * hash01(i, 7)
		var alpha := (0.5 + 0.25 * hash01(i, 8)) * calm(pos, field)
		draw_circle(pos, radius, Color(tint, alpha * 0.16), true, -1.0, true)
		draw_arc(pos, radius, 0.0, TAU, 14, Color(tint, alpha), 0.6, true)
		draw_circle(pos + Vector2(-radius * 0.35, -radius * 0.35), 0.45, Color(1, 1, 1, alpha), true, -1.0, true)


# 斜雪:遠近兩層,近的較大較快並帶一小段拖尾。
func _draw_snow(field: Rect2, t: float, count: int) -> void:
	for i in count:
		var near := i % 3 == 0
		var velocity := Vector2(-11.0, 30.0) if near else Vector2(-6.0, 16.0)
		var pos := drift(i, t, field, velocity, 2.0)
		var alpha := (0.95 if near else 0.7) * calm(pos, field)
		var radius := 1.5 if near else 0.85
		# 雪地是白的:每片雪花下面墊一點藍灰色的影子,才看得出來。
		draw_circle(pos + Vector2(0.5, 0.7), radius * 1.25, Color(0.2, 0.34, 0.56, alpha * 0.3), true, -1.0, true)
		if near and not _reduced:
			draw_line(pos, pos - velocity.normalized() * 3.6, Color(0.9, 0.97, 1.0, alpha * 0.45), 0.9, true)
		draw_circle(pos, radius, Color(0.97, 0.99, 1.0, alpha), true, -1.0, true)


# 餘燼:向上飄、忽明忽暗的火星。
func _draw_embers(field: Rect2, t: float, count: int) -> void:
	for i in count:
		var pos := drift(i, t, field, Vector2(1.6, -9.0 - 5.0 * hash01(i, 6)), 3.5)
		var flicker := 0.7 if _reduced else 0.55 + 0.45 * sin(t * 9.0 + hash01(i, 5) * TAU)
		var alpha := (0.35 + 0.6 * flicker) * calm(pos, field)
		var size := 0.75 + 0.5 * hash01(i, 7)
		draw_circle(pos, 2.6 * size, Color(1.0, 0.42, 0.14, alpha * 0.26), true, -1.0, true)
		draw_circle(pos, 0.95 * size, Color(1.0, 0.82, 0.42, alpha), true, -1.0, true)
