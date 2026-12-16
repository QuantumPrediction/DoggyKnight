# 整合合約：大招的電影感演出（2026-12-16 · INT）

**來由**：擁有人附了一段螢幕錄影（社群平台上的 AI 生成動畫短片，兩隻別家公司的角色在森林裡對打），要求遊戲達到那種畫面與特效水準。

**這份合約做甚麼**：在既有的大招（`GoldiePlayer.use_ultimate()` → `_ultimate_strike()`）上加一層**只管畫面**的演出。

| 項目 | 內容 |
| --- | --- |
| 新節點 | `UltimateCinema`（[`game/combat/ultimate_cinema.gd`](../../game/combat/ultimate_cinema.gd)），由 `CombatArena._ready()` 建立，掛在場地下 |
| 新資料 | [`data/player/ultimate_cinema.tres`](../../data/player/ultimate_cinema.tres)（`UltimateCinemaTuning`）：鏡頭推近倍率、各效果強度、三個職業的顏色、總開關 |
| 新著色器 | `game/combat/ult_energy.gdshader`（能量光效，全部用算的，沒有貼圖）、`game/combat/ult_post.gdshader`（整個畫面：衝擊波扭曲、徑向模糊、色散、提亮、壓暗、速度線） |
| 玩家端 | `player.gd` 只多兩行呼叫：`UltimateCinema.begin(...)`、`UltimateCinema.strike(...)` |
| 場地端 | `arena.gd` 的 `_update_camera()` 多一條鏡頭通道（頭目出場演出優先）；`clear()` 會把演出收掉 |

**不變的事（有測試守住）**：傷害、蓄力與出手的時間、命中範圍、忠誠度、存檔 v13、`EventBus` 訊號、遊戲共用的亂數序列（演出用自己的亂數產生器，不產生粒子節點）。整個畫面的效果畫在第 5 層，HUD（第 10 層）不會被糊掉。鏡頭推近後看到的範圍永遠在平常看得到的範圍之內。

**舒適設定**：「減少動態」→ 鏡頭不動、畫面不模糊不扭曲；「減少閃爍」（專案約定它同時減少動態）→ 沒有提亮、色散、閃電、光屑與速度線，只剩一圈調暗的光。

**沒有用到**：任何外部素材、貼圖或第三方外掛；沒有複製參考影片裡的角色、造型或畫面。

**沒有做（需要擁有人決定，見 `docs/PROJECT_STATE.md`）**：動畫電影水準的角色本身。參考影片是預先算好的 AI 影片，不是即時遊戲畫面；要接近它的角色質感，需要新畫（或新生成）的角色圖與大招短片，這個工作階段沒有繪圖／影片生成工具。

## 第二批補充（同日）：大招特寫、脈衝、共用光源

擁有人回覆「yes pls do」並要求提升角色的畫面細節後追加。仍然**只管畫面**，上面「不變的事」全部照舊。

| 項目 | 內容 |
| --- | --- |
| 大招特寫 | `game/combat/ult_cutin.gdshader`；畫在第 5 層、整個畫面效果之上、HUD 之下。畫由 `UltimateArt.cutin(role)` 提供（`HdArt.cutin(id)` → `assets/illustrated/hd/cutins/<id>.webp`，沒有就退回原本的職業圖鑑圖） |
| 短片位置 | `UltimateArt.cutin_clip(role)`：若存在 `res://assets/cinematics/ultimate_<id>.ogv` 就用短片取代那張畫。目前沒有任何短片；放進去之前要先在 `docs/licenses.md` 記下來源與授權 |
| 脈衝 | `UltimateCinema.pulse(at, radius, colours, power, zoom)`：只有爆發、沒有蓄力與特寫；大招進行中一律不播。來源：`arena.gd` 的 `_on_boss_phase_changed`（第二階段以後）與 `_on_level_completed`（沿用既有的 `EventBus.level_completed`，沒有新訊號）；`boss_base.gd` 的 `die()` 多一行 `UltimateCinema.boss_falls(self)` |
| 共用光源 | `project.godot` 新增 `[shader_globals]`：`dk_energy_light`（世界座標、半徑、強度）、`dk_energy_color`、`dk_scene_light`；共用片段 `ui/illustrated/scene_light.gdshaderinc`，由 `hit_flash.gdshader`（小怪、同伴）、`hero_ink.gdshader`、`boss_living.gdshader` 引用。只有 `UltimateCinema` 會寫入，結束與離開場景時歸零 |
| 同伴材質 | `actor_skin.gd`：沒有自己材質的同伴改用一份共用的 `hit_flash` 材質，才吃得到光 |
| 新數值 | `UltimateCinemaTuning` 新增脈衝強度、角色受光強度、特寫的位置／高度／時間，以及 `boss`、`boss_late`、`clear` 三組顏色；都有預設值，可在 `data/player/ultimate_cinema.tres` 覆寫 |
| 新資產 | 8 張特寫畫，由 `tools/art/build_ultimate_cutins.py` 從既有的 `class_codex/*.webp` 重建成 2 倍；原圖沒有動；清單批次 `planb_batch_5_v140_cutins` |

**舒適設定**：「減少動態」→ 特寫不滑動、脈衝沒有鏡頭與扭曲；「減少閃爍」→ 沒有特寫，角色受光降到約三分之一。

**沒有做**：沒有新畫的角色圖；沒有把任何圖或資料送到外部服務；沒有任何短片進 repo。
