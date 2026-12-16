class_name FormLightTuning
extends Resource
## 角色「立體受光」的數值(v1.4)。資料檔:data/levels/form_light.tres。
## 受光圖由既有的畫推算(tools/art/build_form_light.py);這裡只管光從哪裡來、多強、甚麼顏色。

## 總開關。關掉後角色不帶受光圖,畫面回到加入這個功能之前。
@export var enabled: bool = true
## 主光來的方向(畫面座標,x 向右、y 向下;預設左上方)。
@export var key_direction: Vector2 = Vector2(-0.55, -0.62)
## 背光面壓暗的份量(0 至 1)。
@export_range(0.0, 1.0) var shade: float = 0.62
## 迎光面提亮的份量。
@export_range(0.0, 1.0) var highlight: float = 0.24
## 背光面的色調(沒有指定章節時)。
@export var shadow_tint: Color = Color(0.55, 0.52, 0.78)
## 從另一側後方打來的輪廓光(a = 強度;沒有指定章節時)。
@export var rim: Color = Color(0.75, 0.9, 1.0, 0.68)
## 第 1 至 6 章各自的輪廓光:草原的暖陽、城堡的天光、湖畔的水色、海邊的日光、雪地的冷光、卡姆蘭的餘燼。
@export var chapter_rims: Array[Color] = [
	Color(1.0, 0.93, 0.72, 0.68), Color(0.78, 0.9, 1.0, 0.68), Color(0.62, 1.0, 0.9, 0.68),
	Color(1.0, 0.9, 0.74, 0.68), Color(0.8, 0.93, 1.0, 0.72), Color(1.0, 0.62, 0.55, 0.68),
]
## 第 1 至 6 章各自的背光面色調。
@export var chapter_shadows: Array[Color] = [
	Color(0.58, 0.52, 0.72), Color(0.55, 0.52, 0.74), Color(0.5, 0.5, 0.8),
	Color(0.5, 0.56, 0.8), Color(0.52, 0.56, 0.82), Color(0.5, 0.44, 0.7),
]
