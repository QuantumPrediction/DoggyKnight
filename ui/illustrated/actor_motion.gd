class_name ActorMotion
extends RefCounted
## 角色的動作補間(v1.4):在一張張畫好的姿勢之間,補上彈性的前傾、起伏與壓縮伸展。
##
## 只影響「畫出來的樣子」:不改碰撞、不改戰鬥時間、不用亂數。
## ActorSkin 每一幀呼叫 step(),再用 matrix() 把整個角色(連同身上的裝備)一起變形。
## 三個量各是一條彈簧:
## - lean    前傾(起跑時身體跟在腳後面,停下時往前晃一下再回正)
## - stretch 壓縮(負)與伸展(正),寬度反向變化,看起來體積不變
## - lift    踏步時身體的起伏(畫面單位,負的是往上)
## 「減少動態」開啟時 ActorSkin 不會呼叫這裡,角色維持原本的畫法。

## 跑到全速時的前傾(約 4 度);衝刺時加倍。
const LEAN_RUN := 0.07
const LEAN_DASH := 0.15
## 用來把速度換算成 0 至 1 的參考速度(畫面單位/秒)。
const FULL_SPEED := 70.0
## 踏步:身體起伏的高度、每一步的壓縮伸展。
const STEP_LIFT := 0.8
const STEP_STRETCH := 0.018
## 出招:蓄力時下壓的幅度、往後收的角度;放出去那一下的伸展與前衝。
const WINDUP_SQUASH := 0.06
const WINDUP_LEAN := 0.035
const RELEASE_KICK := 2.0
const RELEASE_LEAN_KICK := 1.3
## 受擊時被壓扁一下;敵人出招前先縮一下再彈出去。
const HURT_KICK := -2.4
const FOE_ACTION_KICK := -1.7
const CHEER_KICK := 2.0
## 彈簧的硬度與阻尼(阻尼比約 0.55 至 0.6:會過頭一點再回來)。
const LEAN_K := 220.0
const LEAN_C := 18.0
const STRETCH_K := 420.0
const STRETCH_C := 23.0
const LIFT_RATE := 30.0
## 安全上限:再怎麼疊加也不會變形得太誇張。
const MAX_LEAN := 0.22
const MAX_STRETCH := 0.14
const REST_EPS := 0.0004

var lean: float = 0.0
var stretch: float = 0.0
var lift: float = 0.0
var _lean_v: float = 0.0
var _stretch_v: float = 0.0
var _lean_target: float = 0.0
var _stretch_target: float = 0.0
var _lift_target: float = 0.0


## 設定這一幀想要的姿態。vx 是水平速度(畫面單位/秒);cycle 是步伐週期 0 至 1(沒有在走就給負數)。
func aim(vx: float, cycle: float, dashing: bool = false) -> void:
	var pace := clampf(vx / FULL_SPEED, -1.0, 1.0)
	_lean_target = pace * (LEAN_DASH if dashing else LEAN_RUN)
	if dashing:
		_stretch_target = -0.05
		_lift_target = 0.0
	elif cycle >= 0.0:
		_lift_target = -STEP_LIFT * absf(sin(cycle * TAU))
		_stretch_target = STEP_STRETCH * sin(cycle * TAU * 2.0)
	else:
		_lift_target = 0.0
		_stretch_target = 0.0


## 蓄力:身體下壓、稍微往後收。side 是面向(+1 向右,-1 向左)。
func wind_up(side: float) -> void:
	_stretch_target = -WINDUP_SQUASH
	_lean_target = -side * WINDUP_LEAN
	_lift_target = 0.0


## 出招的那一下:往上伸展、往前衝。
func release(side: float) -> void:
	_stretch_v += RELEASE_KICK
	_lean_v += side * RELEASE_LEAN_KICK


## 一次性的衝擊(受擊、敵人出招前的預備、勝利時的雀躍)。
func kick(stretch_speed: float, lean_speed: float = 0.0) -> void:
	_stretch_v += stretch_speed
	_lean_v += lean_speed


## 前進一小段時間。傳回 true 表示姿態有變(需要重畫)。
func step(delta: float) -> bool:
	if delta <= 0.0:
		return false
	var dt := minf(delta, 1.0 / 30.0)
	var before := Vector3(lean, stretch, lift)
	_lean_v += ((_lean_target - lean) * LEAN_K - _lean_v * LEAN_C) * dt
	lean = clampf(lean + _lean_v * dt, -MAX_LEAN, MAX_LEAN)
	_stretch_v += ((_stretch_target - stretch) * STRETCH_K - _stretch_v * STRETCH_C) * dt
	stretch = clampf(stretch + _stretch_v * dt, -MAX_STRETCH, MAX_STRETCH)
	lift = move_toward(lift, _lift_target, LIFT_RATE * dt)
	if at_rest_target() and absf(lean) < REST_EPS and absf(stretch) < REST_EPS and absf(lift) < REST_EPS \
			and absf(_lean_v) < REST_EPS * 20.0 and absf(_stretch_v) < REST_EPS * 20.0:
		reset()
	return not before.is_equal_approx(Vector3(lean, stretch, lift))


func at_rest_target() -> bool:
	return _lean_target == 0.0 and _stretch_target == 0.0 and _lift_target == 0.0


## 完全靜止(沒有任何變形)。
func is_still() -> bool:
	return lean == 0.0 and stretch == 0.0 and lift == 0.0


func reset() -> void:
	lean = 0.0
	stretch = 0.0
	lift = 0.0
	_lean_v = 0.0
	_stretch_v = 0.0
	_lean_target = 0.0
	_stretch_target = 0.0
	_lift_target = 0.0


## 變形矩陣。anchor 是腳底中央(角色的局部座標),整個變形以這一點為準,腳不會滑。
## side 是畫面上的左右鏡像(+1 或 -1):節點被鏡像時,前傾的方向要跟著反過來。
func matrix(anchor: Vector2, side: float = 1.0) -> Transform2D:
	if is_still():
		return Transform2D.IDENTITY
	var tall := 1.0 + stretch
	var wide := 1.0 - stretch * 0.55
	var out := Transform2D(Vector2(wide, 0.0), Vector2(-lean * side, tall), Vector2.ZERO)
	out.origin = anchor + Vector2(0.0, lift) - out.basis_xform(anchor)
	return out
