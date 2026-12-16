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
