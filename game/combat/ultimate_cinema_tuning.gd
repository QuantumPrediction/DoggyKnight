class_name UltimateCinemaTuning
extends Resource
## 大招電影感演出的可調數值(資料在 data/player/ultimate_cinema.tres)。只影響畫面,不影響傷害與時間。

@export var enabled: bool = true
@export_group("鏡頭")
@export var zoom_in: float = 1.42                ## 蓄力結束時鏡頭推近的倍數
@export var zoom_kick: float = 0.16              ## 斬下那一刻再多推一點
@export var zoom_release: float = 0.62           ## 斬下後幾秒回到原本的鏡頭
@export_group("能量")
@export var burst_seconds: float = 0.8           ## 爆發光效持續秒數
@export var energy_reach: float = 1.25           ## 光效範圍 = 大招半徑 × 這個倍數
@export var min_reach: float = 58.0
@export var bolt_count: int = 6
@export var shard_count: int = 34
@export_group("畫面")
@export var flash: float = 0.3                   ## 斬下瞬間畫面提亮
@export var shock_refraction: float = 0.028      ## 衝擊波把畫面推開的幅度(畫面高度的比例)
@export var radial_blur: float = 0.11
@export var fringe: float = 0.006                ## 色散(紅藍錯開)
@export var vignette: float = 0.42
@export var speed_lines: float = 0.5
@export_group("顏色")
## 職業原型 → [主色, 邊緣色]
@export var palettes: Dictionary = {
	&"knight": [Color(1.0, 0.76, 0.28), Color(1.0, 0.42, 0.16)],
	&"mage": [Color(0.56, 0.36, 1.0), Color(0.42, 0.95, 1.0)],
	&"archer": [Color(0.42, 1.0, 0.66), Color(1.0, 0.95, 0.45)],
}
