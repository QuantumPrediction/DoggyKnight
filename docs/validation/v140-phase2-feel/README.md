# v1.4.0 Phase 2 — 手感打磨第一批（光影、天氣、腳步聲、節奏震動、戰敗畫面、手把）

- **版本**：`1.4.0`（分支 `claude/keen-darwin-op0wyz`，基準 `claude/sleepy-hawking-8cvkvl` @ `ac6a368`，即已合併的 [PR #80](https://github.com/QuantumPrediction/DoggyKnight/pull/80)）
- **範圍**：只改演出與介面。戰鬥時間、傷害數值、存檔格式、`EventBus` 訊號、`Sfx.IDS` 都沒有動；5 個 live SDK 旗標仍是 `false`。
- **沒有做**：Plan B Batch 2–4 的新圖（這個工作階段沒有繪圖工具，沒有任何新畫作）；實機手感與真人試玩（見文末「還不能宣稱的事」）。

## 這一批做了甚麼

| # | 項目 | 玩家會看到／聽到甚麼 | 主要檔案 |
| :-- | :-- | :-- | :-- |
| 1 | 地面光暈 | 揮劍、法術命中、完美閃避、護陣反擊、必殺技蓄力與斬下時，地面亮起一圈柔和的光。最多同時 12 圈，共用一張貼圖，不加全螢幕特效。 | [`light_pools.gd`](../../../game/combat/light_pools.gd)、[`combat_fx.gd`](../../../game/combat/combat_fx.gd)、[`player.gd`](../../../game/actors/player/player.gd)、[`hero_projectile.gd`](../../../game/combat/hero_projectile.gd) |
| 2 | 各地天氣 | 36 關各有一種：花瓣、微塵、霧、螢火、海霧、泡泡、斜飄的雪、溫泉蒸氣、火星、晶光。戰場中央會自動變淡，不擋預警。 | [`biome_weather.gd`](../../../ui/illustrated/biome_weather.gd)、[`world_skin.gd`](../../../ui/illustrated/world_skin.gd) |
| 3 | 頭目轉階段 | 頭目進入第二階段時：鏡頭輕推一下、畫面四邊亮一圈（第六章紫色，其餘暖橘）、頭目腳下一圈光、配樂的壓力伴奏推到最滿再回落。 | [`arena.gd`](../../../game/combat/arena.gd)、[`phase_vignette.gd`](../../../game/combat/phase_vignette.gd)、[`music.gd`](../../../ui/audio/music.gd) |
| 4 | 分地形腳步聲 | 草地、石板、木橋、沙地、雪地、淺水六種，音量壓在音樂之下。 | [`footsteps.gd`](../../../ui/audio/footsteps.gd)、[`assets/sfx/steps/`](../../../assets/sfx/steps/)、[`make_footsteps.py`](../../../tools/audio/make_footsteps.py) |
| 5 | 節奏震動 | 完美閃避＝清脆兩下；護陣反擊＝一輕一重；必殺技蓄力＝四拍漸強，斬下時再一下重的。 | [`haptics.gd`](../../../core/haptics.gd) |
| 6 | 戰敗畫面修正 | 「戰力評估＋對策建議」在矮螢幕與 iPad 上不必捲動就看得到；英文標題不再被裁掉一半；英文在單字之間換行。 | [`failure.gd`](../../../ui/screens/failure.gd) |
| 7 | 手把走得到每一顆按鈕 | 戰敗畫面的對策按鈕、選角畫面的圓桌英雄按鈕，原本用手把十字鍵走不到，現在可以。 | [`failure.gd`](../../../ui/screens/failure.gd)、[`class_select.gd`](../../../ui/screens/class_select.gd) |

「減少閃光」開啟時：不亮地面光暈、不亮畫面邊緣。「減少動態」開啟時：天氣粒子減半並靜止、鏡頭不推。

### 一項刻意沒有照交接文件做的事

交接文件寫頭目轉階段要「3 幀停頓（hit-stop）」。這裡**沒有**真的讓戰鬥時間停下，只用鏡頭輕推來表現。原因：停頓會改變戰鬥的時間軸，令現有的重播基準與節奏測試全部漂移；用演出取代可以保證戰鬥結果與之前完全一樣（測試會檢查轉場期間 `CombatFx.time_scale` 維持 `1.0`）。

## 實拍證據（Xvfb＋軟體 OpenGL，`540×960`，獨立使用者資料夾）

| 圖 | 內容 |
| :-- | :-- |
| [`weather_six_chapters.jpg`](weather_six_chapters.jpg) | 八個代表關卡的天氣（六章各至少一關） |
| [`ground_light_pools.jpg`](ground_light_pools.jpg) | 揮劍、必殺技蓄力與斬下、法術命中、完美閃避的地面光暈 |
| [`boss_phase_beat_and_reduce_motion.jpg`](boss_phase_beat_and_reduce_motion.jpg) | 第一章（暖橘）與第六章（紫）頭目轉階段；「減少動態」下的雪原 |
| [`defeat_advisor_after.jpg`](defeat_advisor_after.jpg) | 修正後的戰敗畫面（三種尺寸、三種語言抽樣） |

重拍指令：

```bash
XDG_DATA_HOME=$(mktemp -d) PHASE2_CAPTURE_DIR=/tmp/phase2 xvfb-run -a godot --rendering-driver opengl3 --windowed --resolution 540x960 --path . res://tools/capture_phase2_feel.tscn
```

## 量測結果

### 戰敗畫面排版檢查（[`check_defeat_advisor_layout.gd`](../../../tools/check_defeat_advisor_layout.gd)，第 2–6 章 × 繁中／英／日＝每個尺寸 15 個畫面）

| 視窗 | 修正前的問題數 | 修正後 |
| :-- | :-- | :-- |
| `390×844`（iPhone） | 0（另有英文標題被裁，舊版檢查看不到，補上檢查後才抓到） | **0** |
| `360×640`（矮螢幕 Android） | 35 | **0** |
| `1024×1366`（iPad Pro） | 15 | **0** |

```bash
XDG_DATA_HOME=$(mktemp -d) xvfb-run -a godot --rendering-driver opengl3 --windowed --resolution 1024x1366 --path . res://tools/check_defeat_advisor_layout.tscn
```

### 手把與旁白稽核（[`audit_controller_voiceover.gd`](../../../tools/audit_controller_voiceover.gd)，10 個畫面 × 繁中／英）

檢查：一打開就有按鈕拿到焦點；十字鍵走得到每一顆看得見的按鈕；每一顆按鈕都有旁白讀得出的名字。

- 修正前：戰敗畫面的對策按鈕不能取得焦點；選角畫面兩顆圓桌英雄按鈕十字鍵走不到。
- 修正後：20 個畫面 **0 個問題**（標題、選角、暫停、過關、戰敗、製作名單、商店、旅程、軍械庫、畫冊）。沒有發現沒有名字的按鈕。

```bash
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . res://tools/audit_controller_voiceover.tscn
```

這只檢查程式內的焦點與名稱。實體手把的手感、VoiceOver 的實際朗讀，要在真機上確認。

### 開場節奏（`tools/first_minute/intro.tscn`，`390×844`、固定 60 fps、每 1.2 秒點一下、不跳過）

- 按下「開始冒險」到可以操作：**11.0 秒**（目標 12 秒內）。
- 到第一隻敵人倒下：**13.27 秒**。
- 這是機器人的節拍，不是真人；真人數字要等 F2 試玩。

## 回歸測試

在最終程式碼上重跑（Godot 4.7.2，headless）：

| 檢查 | 結果 |
| :-- | :-- |
| `godot --headless --import` | 結束碼 0 |
| `python3 export/preflight_mobile.py` | **8 / 8 PASS** |
| `tests/mobile` | 231 項，0 失敗（含 16 項 [`test_v140_phase2_game_feel.gd`](../../../tests/mobile/test_v140_phase2_game_feel.gd)） |
| `tests/core` | 69 項，0 失敗 |
| `tests/line_a` | 320 項，0 失敗 |
| `tests/line_b` | 248 項，0 失敗 |
| `tests/line_c` | 232 項，0 失敗 |
| `tests/line_d` | 203 項，0 失敗 |
| `tests/integration` | 61 項，0 失敗 |
| `tests/equipment` | 67 項，0 失敗 |
| `tests/routes` | 14 項，0 失敗 |
| **Godot 合計** | **1,445 項，0 失敗，0 個壞檔**（PR #80 為 1,429；新增 16 項） |
| Web（`node --test tests/web/*.test.cjs`） | **32 / 32 PASS** |
| Android PCK | `109,582,176 B`（`104.51 MiB`）< 500 MiB，隔離讀回結束碼 0 |
| iOS PCK | `109,582,240 B`（`104.51 MiB`）< 500 MiB，隔離讀回結束碼 0 |

兩個 PCK 在專案資料夾以外讀回，都印出 `PACK_OK`、`PLANB_HD_PCK_OK`、`JOURNAL_OK` 與新增的 `PHASE2_FEEL_PCK_OK`（36 關都有腳步聲地面、6 個腳步聲檔、光暈貼圖、10 種天氣、3 種節奏震動）。比 PR #80 的包大約多 33 KB。

GitHub 上的 CI 尚未在這個分支跑過（推送後才會跑）。

過程中發現並修好的問題：

1. 節奏震動的第一拍原本會佔用一般震動的合併間隔，令必殺技斬下的重震被吃掉（既有測試 `test_comfort_controls` 抓到）。現在節奏震動不佔用合併間隔。
2. 讀回腳本直接寫類別名稱會在 autoload 載入前編譯失敗；改為在檢查時才載入。

## 還不能宣稱的事

- **實機手感沒有驗證**：節奏震動在電腦上只記錄拍子，不會真的震；腳步聲的音量平衡、120 Hz 下的光暈與天氣流暢度，都要等 TestFlight 真機（[`docs/IMPOSSIBLE.md`](../../IMPOSSIBLE.md) F1）。
- **沒有真人數據**：沒有試玩分數、留存或付費率。截圖全部是軟體 OpenGL 實拍，不是手機畫面。
- **Plan B Batch 2–4 未開始**：其餘 29 個戰場、37 張劇情圖、7 位英雄、營地與商店圖需要繪圖工具。
- **Phase 2 其餘項目的狀態**：拾取（輕）、受擊與頭目重擊（中／重）的震動沿用既有設定，本批沒有改；iCloud 與 Game Center 的程式仍關閉（旗標 `false`），只能等擁有人下令開啟後在實機驗證。
