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
@export_group("照在角色身上的光")
@export var actor_light: float = 1.1             ## 大招的光照亮附近角色的強度(0 = 不照)
@export var actor_light_reach: float = 1.5       ## 照得到的範圍 = 光效範圍 × 這個倍數
@export_group("特寫")
@export var cutin_enabled: bool = true           ## 出手前滑入角色畫作的特寫橫帶
@export var cutin_center: float = 0.34           ## 橫帶中心在畫面高度的位置(0 = 頂、1 = 底);在大招名稱牌之下
@export var cutin_center_low: float = 0.7        ## 主角在場地上半部時改放在下面,不蓋住主角
@export var cutin_height: float = 0.21           ## 橫帶高度(畫面高度的比例)
@export var cutin_slant: float = -0.1            ## 斜切的程度(負數 = 右邊較高)
@export var cutin_open_time: float = 0.1         ## 打開花的秒數
@export var cutin_linger: float = 0.26           ## 出手後再停留的秒數
@export var cutin_close_time: float = 0.16
@export var cutin_pan: float = 0.6               ## 停留期間畫作平移的幅度(0 至 1)
@export_group("頭目與過關")
@export var pulse_radius: float = 70.0           ## 頭目與過關那一下的光效半徑
@export var boss_phase_power: float = 0.7        ## 頭目進入下一階段(0 = 沒有、1 = 與大招一樣強)
@export var boss_defeat_power: float = 1.0
@export var boss_defeat_zoom: float = 0.2        ## 頭目倒下時鏡頭輕推的幅度
@export var clear_power: float = 0.55            ## 過關那一刻
@export var clear_zoom: float = 0.14
@export_group("顏色")
## 職業原型 → [主色, 邊緣色]
@export var palettes: Dictionary = {
	&"knight": [Color(1.0, 0.76, 0.28), Color(1.0, 0.42, 0.16)],
	&"mage": [Color(0.56, 0.36, 1.0), Color(0.42, 0.95, 1.0)],
	&"archer": [Color(0.42, 1.0, 0.66), Color(1.0, 0.95, 0.45)],
	&"boss": [Color(1.0, 0.5, 0.28), Color(1.0, 0.86, 0.5)],
	&"boss_late": [Color(0.86, 0.42, 0.98), Color(1.0, 0.7, 0.95)],
	&"clear": [Color(1.0, 0.84, 0.42), Color(1.0, 0.97, 0.8)],
}
