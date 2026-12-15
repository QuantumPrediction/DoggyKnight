# 《黃金騎士》`v1.2.0` — Soul & Depth Leap ＋ PR #72–#77 完整合流驗收紀錄

2026-12-15 · 分支 `antigravity/v1.2-soul-and-depth`（完整整併主線 `#72–#76` @ `854c89b`、草稿 `#77` @ `2041f3f` 與 `v1.2.0` 三大支柱）· Godot `4.7.2.stable.official.ed1daf0bf`

**狀態：PR #78 已依擁有人授權合併至主線 `claude/sleepy-hawking-8cvkvl`（5 大 live SDK 旗標全數維持 `false`，未變更線上試玩站）。**

---

## 一、三大支柱與 PR #72–#77 合流實作清單

### 整合 ChatGPT PR #72–#77 全量成果
- 鍛造十抽保底隔離與失效商品卡防重扣（#73）、統一戰鬥閃避／反擊提示與數字分離（#74）、圓桌免費雙英雄練習場（#75）、戰後自選新手包／商品進度比價／月卡與通行證扣款確認（#76），以及衣櫃同動作試穿、戰鬥外觀繪製、主檔原子扣款穿戴與重複通行證權益保障（#77）。

### Pillar A — 構築深度與長期重玩（Build Depth & Replayability）
- **10 種全新跨把戲與三招共鳴（[`game/progression/royal_synergies.gd`](../../../game/progression/royal_synergies.gd)，與既有 3 組雙招連攜合計 `13` 種實戰共鳴）**：
  - `thunder_pounce`（弧電符＋撲擊）、`solar_howl`（星隕＋吠叫）、`cyclone_counter`（疾風刃＋打滾）、`storm_orbit`（弧電符＋轉圈）、`comet_quake`（星隕＋握手）、`tempest_trail`（疾風刃＋跑酷）、`volt_magnet`（弧電符＋撿球）、`sanctuary_star`（星隕＋坐下）、`tailwind_blessing`（疾風刃＋搖尾巴）、`avalon_overdrive`（弧電符＋星隕＋疾風刃三招超載 `+25%` 傷害）。
- **4 種元素共鳴實戰觸發＋四格滿裝大騎士印（`RoyalSynergies.ELEMENT_PROCS` & `has_full_kit_seal()`）**：
  - 大地「磐石反震」（受擊範圍反震擊退）、水系「潮汐甦生」（極限閃避喚起水環回復 4% 活力，完整保留既有水系清波／必殺契約）、烈焰「日曜爆炎」（暴擊範圍爆炎）、疾風「疾風步韻」（極限閃避返還 45% 衝刺冷卻＋氣旋擊退）；穿滿四格裝備額外啟用「大騎士滿裝印」（`+8%` 忠誠獲取、`+5%` 暴擊），`EquipmentInventory.bonuses()` 基礎數值與 18 件裝備契約 100% 零改動。
- **18 件王室聖遺物圖鑑（`RoyalSynergies.RELICS`）**＋**每日固定種子試煉（Daily Seeded Trial）**＋**六大頭目連戰（6-Boss Rush Gauntlet）**（[`game/progression/kingdom_trials.gd`](../../../game/progression/kingdom_trials.gd)，獨立存於 `user://kingdom_trials.cfg`，零改動 `core/game_state.gd` 與 v13 主存檔）：
  - 每日以 UTC 日期透過 FNV-1a 產生固定 6 碼種子（如 `DK-2119B9`）與 2 組詞綴（8 種詞綴輪替）、6 波精選關卡、銅／銀／金／王冠四階勳章與連勝紀錄。
  - 六大頭目連戰依序迎戰黑騎士→綠騎士→摩根娜→海怪→紅白雙龍→莫德雷德，每戰間回復 35% 活力並賜予王室聖遺物，記錄最佳擊破數與最速通關 PB。
  - [`ui/characters/journey_panel.gd`](../../../ui/characters/journey_panel.gd) 新增第 5 頁籤「試煉／Trials」（排序 `Rewards | Quests | Pass | Trophies | Trials`，完整保留 LB/RB 手把肩鍵循環契約），並直通 [`game/flow/flow_main.gd`](../../../game/flow/flow_main.gd) 完整戰鬥／勝利／重試閉環。

### Pillar B — 活繪本靈魂演出（Living Storybook Soul）
- **8 品種狗狗情感語音引擎（[`ui/audio/canine_voice.gd`](../../../ui/audio/canine_voice.gd)＋`assets/sfx/voices/canine_{attack,cheer,pet,alert,sleepy}.wav`，總計僅 `59.9 KB`）**：
  - 依 8 位犬種英雄（金毛三職、聖盾守衛、風暴術士、黎明騎士、柴犬蘭斯洛特、柯基崔斯坦）與鍛造師鬥牛犬映射專屬音高與溫潤共振峰，採用獨立 `_voice_rng`（零全局 RNG 漂移）、內建靜音與冷卻節流，且不改動既有鎖定的 `Sfx.IDS`。
- **頭目進場 1.2 秒電影運鏡變焦（[`game/combat/arena.gd`](../../../game/combat/arena.gd) `play_boss_entrance_cinema()`＋[`game/actors/enemies/boss_base.gd`](../../../game/actors/enemies/boss_base.gd)）**：平滑聚焦頭目再還原，自動尊重 `ControlsConfig.reduce_motion()`。
- **2.5D 繪本 Ken Burns 緩移縮放＋飄浮羊皮紙金色微塵（[`ui/dialogue/dialogue_box.gd`](../../../ui/dialogue/dialogue_box.gd)）**：翻頁淡入過渡期間維持像素精準對齊，過渡結束後平滑緩移縮放 `1.0 → 1.055`，自動尊重 `reduce_motion()`。
- **物件池式戰場生物群系染色腳印軌跡（[`game/combat/paw_trail.gd`](../../../game/combat/paw_trail.gd)）**：最多 24 枚重用池零節點配置，依第 1–6 章地形色票染色。
- **營地「活體榮譽牆」（[`game/camp/camp.gd`](../../../game/camp/camp.gd)）**：依已解鎖成就於營火旁展示手繪彩釉勳章（`trophy_medallions.webp` 透過 `FlagshipArt.retain_for()` 持有，記憶體快取零每幀讀碟）。

### Pillar C — Apple 旗艦平板與雲端收斂（Apple Flagship Polish）
- **iPad／寬屏全景繪本排版（[`core/display_profile.gd`](../../../core/display_profile.gd) `storybook_panel_rect()` 與 `tablet_hud_inset()`）**：接線至旅途手記、軍械工坊、石中劍演出、繪本對白框與 HUD 頂部內縮；**手機寬度比例下嚴格回傳 0 偏差像素一致**。
- **雲端跨裝置單調衝突合併（[`platform/cloud_save_bridge.gd`](../../../platform/cloud_save_bridge.gd) `merge_sidecars()`）**：對 `game_center` 成就／高分與 `kingdom_trials` 勳章／連勝／最速紀錄／已發掘共鳴執行可交換、單調遞增聯集合併；`LIVE_CLOUD_ENABLED` 嚴格維持 `false`。

---

## 二、合流後全量實測驗證數據

| 驗證項目 | 實測結果 | 備註 |
| :--- | :--- | :--- |
| **Godot 完整回歸（`tools/run_tests.sh`）** | **`1,419 / 1,419 PASS`** ✅ | 含 PR #73–#77 全部專項測試＋12 項 `test_v12_soul_and_depth.gd`；0 失敗、0 損壞 |
| **Web 傳輸與試玩回歸（`tests/web/*.test.cjs`）** | **`32 / 32 PASS`** ✅ | 無跳過 |
| **原生手機上架預檢（`preflight_mobile.py`）** | **`7 / 7 PASS`** ✅ | 5 大 live SDK 旗標全數 `false`；估算 PCK `77.21 MiB` |
| **三語本地化與字型（`zh_TW`／`en`／`ja`）** | **`1,915 / 1,915`** ✅ | `1,504` 介面鍵＋`411` 劇情鍵；`StorySans`/`StorySerif` 重建 2,255 字碼、**0 缺字** |
| **實機匯出 Android PCK** | **`80,390,624 B`（`76.6665 MiB`）** ✅ | `< 80 MiB` 上限（尚餘 `+3.33 MiB`），外部隔離讀回 `PACK_OK`＋`ART04_PCK_OK`＋`OFFLINE_REWARDS_PCK_OK`＋`V12_SOUL_PCK_OK` |
| **實機匯出 iOS PCK** | **`80,390,672 B`（`76.6665 MiB`）** ✅ | `< 80 MiB` 上限（尚餘 `+3.33 MiB`），外部隔離讀回四項探針全通過 |
| **實機 OpenGL 目視審計（Xvfb `:99` + Mesa 4.5）** | **6 張 `v1.2` 實圖＋PR #74–#77 紀錄全保留** ✅ | 涵蓋 `390×844` iPhone（EN／JA／營地榮譽牆／頭目運鏡腳印）與 `1024×768` iPad（旅途手記／軍械工坊） |

---

## 三、實機 OpenGL 視覺證據（存檔於本目錄）

- [`iphone_trials_en.png`](iphone_trials_en.png) — `390×844` 英文版旅途手記 5 頁籤零截斷（`Rewards | Quests | Pass | Trophies | Trials`）、每日種子試煉、六大頭目連戰與王室共鳴圖鑑。
- [`iphone_trials_ja.png`](iphone_trials_ja.png) — `390×844` 日文版旅途手記 5 頁籤與試煉卡片。
- [`iphone_camp_trophy_hall.png`](iphone_camp_trophy_hall.png) — `390×844` 營地活體榮譽牆（彩釉勳章列於營火旁）。
- [`iphone_boss_cinema_paws.png`](iphone_boss_cinema_paws.png) — `390×844` 頭目進場運鏡特寫與雪地腳印軌跡。
- [`ipad_1024x768_trials.png`](ipad_1024x768_trials.png) — `1024×768` iPad 橫屏置中繪本比例旅途手記。
- [`ipad_1024x768_armory_seal.png`](ipad_1024x768_armory_seal.png) — `1024×768` iPad 橫屏置中軍械工坊與元素共鳴。

---

## 四、誠實邊界（仍須外部硬體與真人完成）
- **F1**：填入 4 組 GitHub Apple Secrets 並執行 `.github/workflows/ios-testflight.yml`（預設版本已升至 `1.2.0`）進行實體 iPhone 120Hz／CoreHaptics／MFi 手把與 iPad 實機 QA。
- **F2**：招募 6–8 名首次接觸玩家進行 G1 無提示真人盲測（`docs/validation/first-minute/PLAYTEST_KIT_ZH.md`）。
- **F4／F5**：於正式發布分支啟用 5 大 SDK 進行 StoreKit 2 沙盒驗證、軟發售 D1/D7 留存驗證與遞交 Apple 編輯自薦信。
