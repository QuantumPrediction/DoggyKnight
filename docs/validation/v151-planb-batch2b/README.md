# `v1.5.1` Plan B Batch 2B — 全 8／8 英雄 2K 圖鑑立繪 ＋ 第 4 章沉沒之國 5／6 戰場（實機 OpenGL 驗證報告）

- **分支**：`feat/v151-planb-batch2b-heroes-and-ch4`（疊加於 PR #85 `feat/v150-arc2-king-without-sword`）
- **新增超高清 2K 資產（12 張，WebP Q94 `method=6`，`mipmaps/generate=true`，Git 總增量 `+6.55 MiB`）**：
  - **7 張英雄圖鑑 2K 立繪（`1440×810`，6.75×–8.90× 像素躍升）**：`archer`、`mage`、`dawn_knight`、`shield_warden`、`storm_weaver`、`lancelot_shiba`、`tristan_corgi` → **全遊戲 8／8 英雄圖鑑 100% 2K Retina 達成**。
  - **5 張第 4 章「沉沒之國」2K 戰場（`1080×1920`，7.93× 像素躍升）**：`golden_beach`、`sea_cliffs`、`pirate_ship`、`coral_reef`、`sunken_city` → **全遊戲累計 24／36 戰場 2K Retina**（含第二部《無劍之王》第 7–10 章全部 4 個章節戰場 100% 2K！）。
  - [`docs/HD_ART_MANIFEST.json`](../../HD_ART_MANIFEST.json) 更新至 **`184` 筆（`45.28 MiB`）**。
- **英雄選單零黑邊打磨（[`ui/screens/class_select.gd`](../../../ui/screens/class_select.gd)）**：修正 `_scaled_portrait_crop()` 於 `16:9` 2K 立繪保持原頭像寬高比，徹底消除 6 位主力英雄分頁頭像左右黑邊（連帶修復 Batch 1 `knight.webp`），並將完整插畫區由 `34px` 擴增至 `44px`。
- **實機 OpenGL 540×960 前後並排對比**：
  - [`compare_01_hero_storm_weaver.png`](compare_01_hero_storm_weaver.png) — 六大英雄分頁零黑邊 2K 頭像 ＋ 風暴術士 2K 完整立繪
  - [`compare_02_hero_lancelot_shiba.png`](compare_02_hero_lancelot_shiba.png) — 圓桌傳說英雄蘭斯洛特柴犬 2K 銀槍立繪
  - [`compare_03_ch4_pirate_ship.png`](compare_03_ch4_pirate_ship.png) — 第 4-3 關「海盜船」2K 夕陽甲板戰場
  - [`compare_04_ch4_sunken_city.png`](compare_04_ch4_sunken_city.png) — 第 4-5 關／第二部第 9 章「沉沒之城」2K 彩虹泡泡廣場（水母女皇＋崔斯坦＋高文）
- **自動化驗證**：
  - `test_v130_planb_hd_visuals`：`4 / 4 PASS`
  - `test_story_and_class_input`：`4 / 4 PASS`
  - `test_v150_arc2_story`：`5 / 5 PASS`
  - `python3 export/preflight_mobile.py`：**`8 / 8 PASS`**（`2,040 / 2,040` 三語鍵、估算 PCK `171.95 MiB < 500 MiB`、5 大 live SDK 旗標皆 `false`）
