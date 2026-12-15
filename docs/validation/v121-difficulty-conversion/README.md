# 《黃金騎士》`v1.2.1` — 漸進難度曲線與付費轉換閉環驗收紀錄

2026-12-15 · 分支 `antigravity/v1.2.1-difficulty-and-conversion`（基準 `claude/sleepy-hawking-8cvkvl` @ `87e9a0a`）· Godot `4.7.2.stable.official.ed1daf0bf`

**狀態：Draft PR 待審核（未合併、5 大 live SDK 旗標全數維持 `false`）。**

---

## 一、核心交付

1. **六章漸進難度倍率（[`data/enemies/difficulty_scaling.tres`](../../../data/enemies/difficulty_scaling.tres)＋[`difficulty_scaling.gd`](../../../game/combat/difficulty_scaling.gd)）**：
   - 第 1 章嚴格鎖定 `1.00× / 1.00×`（完整保留前 15 分鐘蜜月留存與既有確定性基準）。
   - 第 2–6 章漸進階梯調升為：`chapter_hp_mult = [1.00, 1.35, 1.80, 2.35, 3.00, 3.75]`、`chapter_damage_mult = [1.00, 1.25, 1.45, 1.68, 1.92, 2.18]`，讓純無課仍可靠訓練與操作通關、同時讓付費解鎖對策英雄或強化裝備帶來立即且明顯的破關優勢。
2. **戰力診斷與轉換建議 SSOT（[`game/commerce/conversion_advisor.gd`](../../../game/commerce/conversion_advisor.gd)）**：
   - `player_power()` / `recommended_power()`：由 `DifficultyScaling`、`EquipmentInventory.bonuses()`、`RoyalSynergies` 與永久訓練實算目前戰力與本關建議戰力。
   - `piggy_bank_summary()`：直接複用 `OfferValue.fund()` 與 `OfferValue.pass_track()`，即時計算玩家已通過進度累積、解鎖即可立刻領取的成長基金／黃金通行證寶石數。
   - `defeat_prescription()`：第 1 章前 3 關（1-1～1-3）嚴格零推銷；Ch.2 推薦「免費試玩聖盾守衛 45 秒」、Ch.3 推薦「免費試玩風暴術士 45 秒」、高已賺獎池推薦立即領取成長基金、其餘依戰力差推薦軍械工坊。
3. **首屏免捲動戰敗復盤＋已賺寶石金徽閉環**：
   - [`ui/screens/failure.gd`](../../../ui/screens/failure.gd)＋[`game/flow/flow_main.gd`](../../../game/flow/flow_main.gd)＋[`ui/practice/hero_practice.gd`](../../../ui/practice/hero_practice.gd)：將 `PowerDiagnosisBox` 與 `TacticalCoachCard` 置於首屏免捲動位置，一鍵直達 45 秒對策英雄練習（`HeroPractice.open_candidate()`）、指定商店分頁或軍械工坊，完整保留 `RetryButton` 初始焦點與既有動作鍵位置。
   - [`ui/screens/title.gd`](../../../ui/screens/title.gd)＋[`ui/shop/shop_panel.gd`](../../../ui/shop/shop_panel.gd)：主畫面「王室商店」鈕右上角新增動態 `+%d` 寶石金徽（`ShopPiggyBadge`），商店精選與旅程分頁置頂顯示「已累積進度寶石可立即領取」`PiggyBankCard`。

---

## 二、全量實測證據

| 驗證項目 | 實測結果 |
| :--- | :--- |
| **Godot 全 8 個測試目錄逐組驗收** | **0 失敗、0 損壞檔案** ✅（`core 79`＋`equipment 67`＋`line_a 320`＋`line_b 248`＋`line_c 232`＋`line_d 203`＋`mobile 211` 含 6 項 `test_v121_difficulty_and_conversion.gd`＋`routes 14`） |
| **Web 測試（`tests/web/*.test.cjs`）** | **`32 / 32 PASS`** ✅ |
| **原生手機上架預檢（`preflight_mobile.py`）** | **`7 / 7 PASS`** ✅（三語 **`1,934 / 1,934`** 鍵、重建 Noto CJK 字型 2,259 字碼 0 缺字、5 大 SDK 旗標全數 `false`） |
| **實機匯出 Android／iOS PCK（< `80 MiB`）** | **Android `80,413,808 B`（`76.6886 MiB`）／iOS `80,413,856 B`（`76.6886 MiB`）** ✅（尚餘 `+3.31 MiB`），均通過外部隔離 `PACK_OK`＋`ART04_PCK_OK`＋`OFFLINE_REWARDS_PCK_OK`＋`V12_SOUL_PCK_OK` |
| **實機 OpenGL 視覺審計（`390×844`）** | 3 張實圖目視零重疊通過：[`failure_ch2_advisor_zh.png`](failure_ch2_advisor_zh.png)、[`title_piggy_badge_zh.png`](title_piggy_badge_zh.png)、[`shop_piggy_card_zh.png`](shop_piggy_card_zh.png) |
