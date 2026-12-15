class_name PhaseVignette
extends Node2D
## 頭目進入下一階段時,畫面四邊短暫亮起的一圈顏色(v1.4 Phase 2)。
##
## 只畫在畫面邊緣(中間完全透明),不蓋住戰鬥區;「減少閃光」開啟時由場地決定不建立。
## 用畫面時間計時(不跟慢動作),不影響任何戰鬥計時。

const GROUP: StringName = &"combat_fx"
const MARGIN: float = 28.0             ## 向畫面外多畫一點(鏡頭震動時不露邊)
const INSET_SHARE: float = 0.2         ## 顏色由邊緣向內延伸多少(畫面短邊的比例)
const ATTACK: float = 0.09

var color := Color(1.0, 0.48, 0.28)
var peak: float = 0.5
var dark_peak: float = 0.6
var duration: float = 0.95
var _age: float = 0.0


func _ready() -> void:
	add_to_group(GROUP)
	z_as_relative = false
	z_index = 40


func strength() -> float:
	if _age < ATTACK:
		return _age / ATTACK
	var fall := clampf((_age - ATTACK) / maxf(duration - ATTACK, 0.001), 0.0, 1.0)
	return (1.0 - fall) * (1.0 - fall)


func _process(delta: float) -> void:
	_age += delta
	if _age >= duration:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var power := strength()
	if power <= 0.003:
		return
	var screen := SafeArea.get_screen_size()
	var outer := Rect2(SafeArea.GAME_CENTER - screen * 0.5, screen).grow(MARGIN)
	var inset := minf(screen.x, screen.y) * INSET_SHARE + MARGIN
	# 外圈壓暗、內圈帶顏色:不論背景是亮是暗、是暖是冷都看得出來。
	_band(outer, inset, Color(color.darkened(0.82), dark_peak * power))
	_band(outer.grow(-MARGIN), inset * 0.62, Color(color, peak * power))


func _band(outer: Rect2, inset: float, edge: Color) -> void:
	var inner := outer.grow(-inset)
	var clear := Color(edge, 0.0)
	var o := [outer.position, Vector2(outer.end.x, outer.position.y), outer.end, Vector2(outer.position.x, outer.end.y)]
	var n := [inner.position, Vector2(inner.end.x, inner.position.y), inner.end, Vector2(inner.position.x, inner.end.y)]
	for side in 4:
		var next := (side + 1) % 4
		draw_polygon(PackedVector2Array([o[side], o[next], n[next], n[side]]),
				PackedColorArray([edge, edge, clear, clear]))
