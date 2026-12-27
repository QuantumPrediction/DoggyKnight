# 《黃金騎士》目前進度

## 2026-12-27 · 1.5.2 · 六流派與劍星反擊

[草稿 #97](https://github.com/QuantumPrediction/DoggyKnight/pull/97) 延續 `fix/ios-release-readiness-152` 的 960a479。[本輪驗證及實拍](validation/knight-tempo/README.md)記錄兩階段的操作、配樂與測試範圍。下文 12 月 26 日的旅途事件及升級統計為舊版基準。

- 出征可預選流派，跨章延續。戰鬥時升級、進化及免費補給直接套用。需要付出代價的選項只在前一關結算時主動選取。
- 六流派各十二組固定獎勵通過。六章頭目各有反擊窗口，已檢查兩個直屏尺寸。新配樂覆蓋王城、營火、麥田、石橋、琉璃湖及終章頭目。完整關卡及回歸以本次提交的 CI 結果為準。
- 試玩範圍包括原公開站及限定站，維持原權限。保留舊版指定驗收入口。未合併、未簽署、未上架。待真人試玩校準難度與聽感，實機及商店前置條件沿用下方紀錄。

## 2026-12-26 · 1.5.2 · 戰鬥自動進化

[草稿 PR #97](https://github.com/QuantumPrediction/DoggyKnight/pull/97) · `fix/ios-release-readiness-152` · 遊戲版本 [2d35209](https://github.com/QuantumPrediction/DoggyKnight/commit/2d352094c6fee4870a85a17726cf2952d1412a13) · [畫面、逐關記錄和重跑方法](validation/ios-offline-152/README.md) · [發行清單](status/LINE_INT.md)

- 升級、戰鬥寶箱及事件選定後的把戲自動套用。進化圖示移入左上角盾牌，名稱在零食旁顯示約 1.6 秒。走位與閃避繼續，玩家仍可暫停、選流派和決定旅途事件。復起和重試的教學次序已分開。旅途圖鑑及 12 張商店截圖同步更新。
- [自動遊玩](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51963383716/job/160661525078)的三職業六條流派各完成首章。全新騎士連續通過 36 關、6 個頭目和片尾，118 次把戲發放含 2 次進化，手動選卡 0 次。另用新程序驗證存檔。兩種手機尺寸的 OpenGL 對照和無盡試煉見上方紀錄。提交的測試也涵蓋待播提示及過往波次不會再次發獎。
- [iPhone 工作](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51963383716/job/160661525373)和 [Linux 檢查](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51963383716/job/160661525078)的範圍分列於發行清單。維持離線 8/12，暫緩送審。主線、公開試玩站和既有下載均未變動。未啟用正式服務，未簽署或上傳。下一步須確認 Apple 團隊、App 記錄、候選識別碼及正式客服，再進入簽署、真機及真人驗證，最後核對後台申報。

## 2026-12-26 · 1.5.2 · iPhone 首次遊玩

[草稿 PR #97](https://github.com/QuantumPrediction/DoggyKnight/pull/97) 的 `fix/ios-release-readiness-152` 分支以 [d020120](https://github.com/QuantumPrediction/DoggyKnight/commit/d0201200205ba38e31cabb5d6b7ec3251a0dcb0f) 作為本輪遊戲版本。沒有合併、改動試玩站、啟用線上服務、簽署或上傳。候選識別碼 `com.quantumprediction.doggyknight` 及正式客服聯絡均待確認。

- 渲染畫面推翻了故事背景覆蓋按鈕的推測，確認窄螢幕的翻譯換行會把拔劍按鈕推到畫面外。面板現依實際字寬重排並保留按鈕高度。24 組版面檢查涵蓋三語、兩個尺寸、模擬瀏海與成功狀態。另從遊戲包用模擬觸控驗證[首次遊玩與重開進度](validation/ios-offline-152/README.md)。
- 最初 Intel 模擬器的四張圖全部只見啟動插畫。已將驗收從程序存活改為每次啟動連續兩張選單畫面。[首次通過加強檢查](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51867719293/job/160357258344)後，d020120 亦通過未簽署原生編譯和模擬器兩次開啟。見[模擬器重開原圖](validation/ios-offline-152/iphone17-relaunch.png)。原生建置、模擬器、桌面遊玩和真機各自記錄。見[最新驗收與待辦](status/LINE_INT.md)及[GitHub 檢查](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51872799414)。
- 英日文商店名改用短標籤，移動教學讓路給危險警告。主選單不再為插畫後三個隱藏角色載入戰鬥圖。[匯出包對照](validation/ios-offline-152/title-memory.json)中，Linux 的 Godot 記憶體讀數在主選單減少 128.2 MiB，第一波時減少 26.0 MiB。真機差異未知。
- [本輪驗收](status/LINE_INT.md)完成 8/12 項，繼續暫緩送審。簽署前需確認 Apple 團隊、正式 App 記錄與識別碼及四項 Actions 密鑰。公開客服仍待指定。其後按[實機檢查](../export/IOS.md)驗收安裝、首局、切換、音訊、長局效能與新手體驗，核對私隱、授權、分級和後台申報。

## 2026-12-25 · 1.5.2 · iPhone 離線送審準備

工作分支 `fix/ios-release-readiness-152` 的[草稿 PR #97](https://github.com/QuantumPrediction/DoggyKnight/pull/97)整合 #91 與 #96（含先前美術、劇情、營地及音訊）。最後遊戲程式修正 `1f7baf1` 已通過 iPhoneOS 原生編譯。其後調整模擬器架構檢查，結果見草稿 PR。預設分支與試玩站不變。沒有上傳 TestFlight、送審或啟用付款。

- [12 項驗收及證據](status/LINE_INT.md)已完成 8 項，暫緩送審。復活存檔失敗可重試、背景不會誤恢復、無盡試煉不重複發獎，高清場景和故事各只快取兩張。另修正同意與撤回分析、模擬付款入口、字幕物件釋放、三語商店內容及匯出驗收。
- [全新騎士連續 36 關、獨立四場邊境戰和存檔](validation/ios-offline-152)均通過自動遊玩檢查。片尾修正後 Godot 1,563 項、Python 26 項、Web 32 項及手機預檢 8 項全數通過。機器人、桌面算繪和模擬器各有測試限制。
- [準備簽署](../export/IOS.md)前確認 Apple 帳號、App 記錄與識別碼、四項 Actions secrets 和客服聯絡。其後需簽署封存、TestFlight 分發、iPhone 實機驗收、真人試玩及[後台聲明](../store/app_privacy_answers.md)。嚴禁在 PR 和存檔內放入私人聯絡或金鑰。

## 2026-12-24 · 1.5.2 · 首次離線 TestFlight 候選版

修復分支 `fix/priority-1-testflight` 基於預設分支的 `aeb9657`，待草稿 PR 審查。美術工單 05 的第一批繪本另見 [PR #90](https://github.com/QuantumPrediction/DoggyKnight/pull/90)，未包含在本次匯出。

- 修復崔斯坦在月光賢者尚未解鎖時無法出發的問題。提前解鎖需明確確認，存檔 v13 會一併保存支出和解鎖。進場失敗後可留在標題重試。
- iPhone 首次啟動會依裝置選擇繁中、英文或日文，保留玩家手動設定。離線版可用遊戲資源兌換物品。通過第 1、2、3 章後，依序開放聖盾守衛、風暴術士、黎明騎士，此規則不會寫入付費權益。
- 本機驗收通過 Godot 1544 項、Web 32 項、封裝測試 6 項及行動版預檢 8 項。已在 Linux 匯出未簽署 Xcode 專案並驗讀 180.72 MiB 的 iOS 資料包。[交接與驗證細節](status/LINE_INT.md)。
- [下一步](../export/LAUNCH_RUNBOOK.md)為確認 Apple 帳號、App 紀錄及四項 GitHub Actions 密鑰，先在 macOS 簽署封存。上傳和 SDK 選項預設關閉。尚未簽署、上傳或完成 iPhone 真機驗收。

## 2026-12-24 · 關閉時的音訊釋放與交叉淡出 · `fix/audio-shutdown-and-crossfade`

從 [#95](https://github.com/QuantumPrediction/DoggyKnight/pull/95)（`1ac8a88`）分支，修正離開遊戲時混音器仍持有播放物件、零秒停播延遲，以及淡出剛好到達終點時的釋放時序。手機切到背景仍同步存檔，回到前景可繼續遊戲。詳見[整合紀錄](status/LINE_INT.md)。

Godot 全套 1,538/1,538 通過。另跑接魚測試 12 輪、音樂測試 8 輪、主選單與關窗等退出檢查 15 次，均未重現殘留警告。下一步由擁有人審閱獨立草稿，再於 iPhone 驗證背景恢復、音訊中斷和快速切換場景。未啟用正式 SDK，未上傳 TestFlight，未合併。

## 2026-12-24 · 接住跳跳魚與四位舊王頭像 · `fix/fish-catch-and-portrait-validation`

從 [三語劇情 #94](https://github.com/QuantumPrediction/DoggyKnight/pull/94)（`6b6aabf`）分支。金毛沿岸跑動、躍起接魚，暫停與結算都以金魚作標記。營地網頁已換圖，舊版畫面留在驗收紀錄供對照。四位舊王保留繪本原色，依原畫和頭像檔案驗證。其餘 81 張像素圖繼續逐像素檢查。

[24 組畫面對比](validation/fish-catch/README.md)與[整合紀錄](status/LINE_INT.md)已備妥。Godot 分組測試重跑後共 1,537/1,537 通過，繪本 39/39、行動預檢 8/8、網頁測試 32/32 通過。下一步由擁有人審閱獨立草稿，並在實機確認接魚手感與安全區。未合併、未啟用正式 SDK，未簽署或上傳 TestFlight。

## 2026-12-24 · 第 4–5 章三語劇情 · `fix/story-shared-feast-i18n`

以 [Wave 3 #93](https://github.com/QuantumPrediction/DoggyKnight/pull/93)（`65d9eb8`）為基準，修訂繁中、英文、日文各 8 句劇情與 1 則接魚提示。金毛分出最後一根骨頭，章魚王歸還食物，大家在海邊分享。貝德維爾留下守城，金毛與蘭斯洛特上山。現行劇本、工單 05 的三格場景說明及營地網頁已同步。

三語四種視窗的 96 次對白與 12 次提示檢查通過，插畫 39/39、行動預檢 8/8、網頁 32/32 通過。Godot 全套 1533/1534 通過，既有四張頭像的調色盤測試在 #93 同樣失敗，詳見[整合紀錄](status/LINE_INT.md)。下一步由擁有人審閱獨立文字草稿，另處理頭像檢查與接魚舊圖。尚未合併或在 iOS 裝置上驗收。

## 2026-12-24 · `1.5.2` · Art Work Order 05 — ChatGPT 2K 繪本插畫完整指揮框架交件（分支 `feat/v153-art-order-05-story-2k-framework`，基準 `claude/sleepy-hawking-8cvkvl` @ `aeb9657`，Draft PR 待審未合併）

依擁有人視覺審閱裁決：先前試產之 Batch 4A（PR #88，淡彩墨線水彩風）與 ChatGPT 原先於 `story_1..6.png`、`round_table_homecoming.webp` 及 `ending_3.webp` 建立的「**溫潤金色厚塗水粉／油畫童話繪本風**」風格未對齊，已即時關閉並刪除 PR #88；並將 **PR #87（`v1.5.2` 全 36／36 戰場 2K 制霸）** 合併至主線（`@ aeb9657`），同時建立整套 **ChatGPT 專屬 2K 繪本自動化執行框架（Art Work Order 05）**，讓 ChatGPT 可零誤差完成剩餘全部 **38 張繪本原畫（含 `story_1..6.png` 37 格＋終幕 `round_table_homecoming`，達成全遊戲 39／39 繪本 100% 2K）**：

- **單一事實來源規格與工單（[`docs/collab/ART_ORDER_05_STORY_2K_CANON.md`](collab/ART_ORDER_05_STORY_2K_CANON.md) ＋ [`docs/collab/art_order_05_spec.json`](collab/art_order_05_spec.json)）**：
  - 鎖定完整 **風格基準聖經（Style Canon Bible）**、11 位主角／頭目造型連續性表（嚴禁人類五指手掌、`prologue_4` 農家金毛僅戴藍星領巾、嚴格保留 `ART_ORDER_03` 無劇透陣容），並規劃 3 波精準批次（**Wave 1 第 1–2 章 13 張** → **Wave 2 第 3–4 章 12 張** → **Wave 3 第 5–6 章與終幕 13 張**），工單頂端即附可直接複製貼上給 ChatGPT 的三波指揮 Prompt。
- **一鍵自動化管線（[`tools/art/story_2k_pipeline.py`](../tools/art/story_2k_pipeline.py)）**：
  - `--extract-refs` 自動由既有 `story_1..6.png` 與 `round_table_homecoming.webp` 裁出全部 38 格原圖參考（`<id>_ref.png`）＋風格基準圖 `_STYLE_ANCHOR_ending_3.png`＋各波 Prompt 清單；
  - `--install` 自動檢核尺寸、以 `LANCZOS` 裁縮為精確 `1344×1008` RGB WebP Q94、產生 `mipmaps/generate=true` `.import` 檔並原子更新 `docs/HD_ART_MANIFEST.json`；
  - `--audit` 除核對解析度／SHA-256／Manifest 外，並針對原畫比對色彩飽和度與明暗對比，防止再次漂移為淡彩風格；`--stitch` 一鍵合成前後對比圖。
- **全章實機 OpenGL 擷取器與資料驅動回歸測試**：
  - 新增 [`tools/capture_story_2k_audit.tscn`](../tools/capture_story_2k_audit.tscn)／[`.gd`](../tools/capture_story_2k_audit.gd) 讀取 `art_order_05_spec.json` 直接實機拍攝任意波次（涵蓋開場互動 `ExcaliburPullOverlay` 與第 1–6 章對話框）；
  - [`tests/mobile/test_v130_planb_hd_visuals.gd`](../tests/mobile/test_v130_planb_hd_visuals.gd) 新增資料驅動測試 `test_art_order_05_spec_and_installed_hd_story_panels()`，往後 ChatGPT 每交一波即自動驗證全部已安裝 2K 繪本解析度與 Manifest，免動任何 GDScript 測試程式！
- **驗證與安全狀態**：`story_2k_pipeline.py` `--extract-refs`（`13 + 12 + 13 = 38` 參考圖）與 `--audit`、`capture_story_2k_audit.tscn --wave=all` 實機 OpenGL 擷取、`test_v130_planb_hd_visuals`（`5/5 PASS`）、`preflight_mobile.py`（`8/8 PASS`）全數通過；**5 大 live SDK 旗標全數維持 `false`**。

## 2026-12-23 · `1.5.2` · Plan B Batch 3 — 最終 12 張戰場交件，全遊戲 36／36（100%）2K Retina 戰場制霸！（[PR #87](https://github.com/QuantumPrediction/DoggyKnight/pull/87) 已合併至 `claude/sleepy-hawking-8cvkvl` @ `aeb9657`）

依擁有人核可，已先將前輪 **Track 1（[PR #84](https://github.com/QuantumPrediction/DoggyKnight/pull/84) @ `6625f0c`）** 與 **Track 2＋Track 3（[PR #86](https://github.com/QuantumPrediction/DoggyKnight/pull/86) @ `727e784`）** 於 CI 全綠後安全合併至主線 `claude/sleepy-hawking-8cvkvl`；隨即完成 **Plan B Batch 3（`v1.5.2`）** 並於 Quality Gate CI（`51360412800`）綠燈後合併至 `aeb9657`（**5 大 live SDK 旗標全數維持 `false`**，v13 存檔與 `ART_ORDER_01`–`04` 零更動）：

- **最後 12 張 2K 戰場全制霸（`1080×1920`，WebP Q94 `method=6`，`mipmaps/generate=true`，Git 增量 `+7.36 MiB`）**：
  - **第 4 章終章補齊（6／6）**：`sunken_palace`（海怪王座神殿）。
  - **第 5 章雪山熔岩全制霸（6／6）**：`snowfield`、`ice_cave`、`hot_springs`、`avalanche_pass`、`volcano`、`dragon_nest`（冰火雙龍聖殿）。
  - **第 6 章卡姆蘭與阿瓦隆全制霸（6／6，含 Batch 1 `throne_hall`）**：`camlann_field`、`shadow_camp`、`occupied_town`、`avalon_gate`、`avalon_hill`（莫德雷德終局蘋果花聖丘）。
  - 全遊戲 **第 1–6 章全 36／36 關（100%）** ＋ **第二部《無劍之王》第 7–10 章 4／4 關（100%）** ＋ **8／8 可操作英雄（100%）** 全面達成原生 2K Retina！[`docs/HD_ART_MANIFEST.json`](HD_ART_MANIFEST.json) 更新至 **`196` 筆（`52.64 MiB`）**。
- **自動化回歸與實機 OpenGL 對比（[`docs/validation/v152-planb-batch3/README.md`](validation/v152-planb-batch3/README.md)）**：
  - [`tests/mobile/test_v130_planb_hd_visuals.gd`](../tests/mobile/test_v130_planb_hd_visuals.gd) 升格為遍歷全 6 章 × 6 關強制驗證 **36／36 戰場原生 `1080×1920`** 與 `batch_3 == 12`（`4/4 PASS`）。
  - `export/preflight_mobile.py` **`8 / 8 PASS`**（`2,040 / 2,040` 三語鍵，估算 PCK **`181.18 MiB < 500 MiB`**，尚餘 `318.8 MiB` 餘裕）、`test_export_presets` **`11 / 11 PASS`**、Web **`32 / 32 PASS`**、Godot `core` + `mobile` 全綠；4 組 `540×960` 實機 OpenGL 前後並排對比存檔於 `docs/validation/v152-planb-batch3/compare_*.png`。
- **剩餘 Plan B 2K 清單**：僅餘 37 格舊版劇情繪本插畫（可依後續配額分批升級）；外部實機與上架閘門（F1–F5：Apple Developer 4 組 Secrets → TestFlight 真機 QA → 6–8 人盲測 → 授權開啟 5 大 SDK）維持紀錄於 [`docs/IMPOSSIBLE.md`](IMPOSSIBLE.md)。

## 2026-12-23 · `1.5.1` · Track 3 — Plan B Batch 2B：全 8／8 英雄 2K 圖鑑立繪 ＋ 第 4 章 5／6 戰場 2K 升級（[PR #86](https://github.com/QuantumPrediction/DoggyKnight/pull/86) 已合併至 `claude/sleepy-hawking-8cvkvl` @ `727e784`）

依擁有人指示依序推進 **1 → 2 → 3**，配額重置後立即執行 **Track 3（Plan B Batch 2B）**，一口氣用滿 12 張配額補齊 **全遊戲剩餘 7 位英雄 2K 立繪（達成 8／8 英雄 100% 2K）** 與 **第 4 章沉沒之國 5 張 2K 戰場**（**5 大 live SDK 旗標維持 `false`**，v13 存檔與 `ART_ORDER_01`–`04` 零更動；隨同補建 `StorySans.otf`／`StorySerif.otf` +42 個第二部字形達 0 Tofu，並更新 Card 2 商店截圖與 Sprint 11 2K 斷言，Quality Gate CI `51301352309` 綠燈後已併入 `727e784`）：

- **12 張全新手繪 2K 原畫（WebP Q94 `method=6`，`mipmaps/generate=true`，Git 增量僅 `+6.55 MiB`）**：
  - **全 8／8 英雄圖鑑 100% 2K（`1440×810`，6.75×–8.90× 像素躍升）**：新增 `archer`、`mage`、`dawn_knight`、`shield_warden`、`storm_weaver`、`lancelot_shiba`、`tristan_corgi`（連同 Batch 1 `knight` 全數 2K）。
  - **第 4 章「沉沒之國」5／6 戰場 2K（`1080×1920`，7.93× 像素躍升）**：`golden_beach`、`sea_cliffs`、`pirate_ship`、`coral_reef`、`sunken_city` → 全遊戲累計 **24／36 戰場（66.7%）2K Retina**，且 **第二部《無劍之王》（第 7–10 章）全 4 個戰場 100% 2K**！[`docs/HD_ART_MANIFEST.json`](HD_ART_MANIFEST.json) 更新至 **`184` 筆（`45.28 MiB`）**。
- **英雄選單零黑邊裁切修復（[`ui/screens/class_select.gd`](../ui/screens/class_select.gd)）**：修正 `_scaled_portrait_crop()` 於 `16:9` 2K 立繪自動維持原頭像寬高比，徹底消除 6 大主力英雄分頁頭像左右黑邊（連帶修復 Batch 1 `knight.webp`），並將插畫預覽高度由 `34px` 擴增至 `44px`；版本同步 `1.5.1`。
- **實測驗證（[`docs/validation/v151-planb-batch2b/README.md`](validation/v151-planb-batch2b/README.md)）**：`test_v130_planb_hd_visuals`（`4/4`）、`test_story_and_class_input`（`4/4`）、`test_v150_arc2_story`（`5/5`）、`preflight_mobile.py`（**`8 / 8 PASS`**，`2,040 / 2,040` 三語鍵，估算 PCK `171.95 MiB < 500 MiB`）；4 組 `540×960` 實機 OpenGL 前後並排對比存檔於 `docs/validation/v151-planb-batch2b/compare_*.png`。
- **剩餘 Plan B 2K 清單**：已由上述 `v1.5.2` Plan B Batch 3 全數完成最後 12 張戰場。

## 2026-12-23 · `1.5.0` · Track 2 — 第二部《無劍之王》（第 7–10 章完整劇情、伏筆、舊王頭像與六英雄圖鑑來歷，已隨 [PR #86](https://github.com/QuantumPrediction/DoggyKnight/pull/86) 合併至 `claude/sleepy-hawking-8cvkvl` @ `727e784`）

依擁有人核准解除原訂第 7 章門檻並依序推進 **1 → 2 → 3**，本分支完成 **Track 2（第二部《無劍之王》第 7–10 章）**，將現有四位邊境頭目完整編織成有頭有尾的四章故事，**零更動 v13 存檔結構與第一部 `CHAPTER_COUNT = 6`，5 大 live SDK 旗標維持 `false`**：

- **定案故事腳本與三語對白（[`docs/STORY_ARC2.md`](STORY_ARC2.md)、`data/story/arc2/*.tres`、`i18n/story.csv`）**：
  - 全新撰寫並編譯 **8 段共 78 句三語對白**（`zh_TW`／`en`／`ja` 全數補齊，每句繁中嚴格 ≤ 26 字、零血腥、全數以「邀請與和解」收尾）：第 7 章〈鴉王的帳本〉（貝德維爾）、第 8 章〈月狼王的嚎叫〉（貝德維爾＋蘭斯洛特）、第 9 章〈水母女皇與泡泡之國〉（崔斯坦＋高文）、第 10 章〈蒼焰與空盔甲〉（圓桌四同伴全員，收束老犬王空盔甲遺書、梅林與摩根娜百年心結與莫德雷德空位）。
  - 於第一部 [`docs/STORY.md`](STORY.md) 補入 **4 句跨章伏筆**（`l5_before`、`c3l3_after`、`c4_camp1`、`c4l4_after`）並以 `build_story.tscn` 完整重編全部 96 段第一部腳本。
- **四位舊王頭像、語音音高與六英雄圖鑑來歷**：
  - 由四位舊王手繪頭目原畫裁切並製作 4 張 `48×48` RGB 對話頭像（`assets/portraits/{crow_king,moon_wolf,jellyfish_queen,azure_salamander}/normal.png`，工具 [`tools/art/build_arc2_portraits.py`](../tools/art/build_arc2_portraits.py)），補齊 [`dialogue_config.tres`](../ui/dialogue/dialogue_config.tres) 全體說話者語音音高與三語名牌。
  - 為 6 位主力可選角色補上第二部和解贈予的圖鑑來歷（[`character_data.gd`](../core/data/character_data.gd) `lore_key`＋`data/player/characters/*.tres`＋[`class_select.gd`](../ui/screens/class_select.gd) `HeroLoreNote`，不更動任何數值或售價）。
- **流程與介面整合**：[`kingdom_trials.gd`](../game/progression/kingdom_trials.gd) 與 [`flow_main.gd`](../game/flow/flow_main.gd) 接上各章開打前／和解後對白播放（重試自動略過開打前對白）與章節專屬同伴陣容；[`journey_panel.gd`](../ui/characters/journey_panel.gd) 升級邊境卡片為「第二部《無劍之王》（第 7–10 章）」；版本同步至 `1.5.0`（`project.godot` 與雙處 `ios-testflight.yml`）。
- **實測驗證**：新增 [`tests/mobile/test_v150_arc2_story.gd`](../tests/mobile/test_v150_arc2_story.gd) 全數通過，同步通過 `test_frontier_hunt_flow`、`test_story_data`、`test_story_ui`、`test_v140_frontier_hunts` 與 `export/preflight_mobile.py` **`8 / 8 PASS`**。

## 2026-12-23 · `1.4.2` · Track 1 — 全三語商店 18 圖與 16 秒 2K 預告片翻新（[草稿 PR #84](https://github.com/QuantumPrediction/DoggyKnight/pull/84)，分支 `feat/v142-storefront-2k-refresh`，基準 `45fbbc3`，未合併）

依擁有人指示依序推進 **1 → 2 → 3**，本分支完成 **Track 1（全商店 2K 視覺升級）**，並同步修復 1080p 實機 HUD 底部護陣字標裁切細節（**5 大 live SDK 旗標維持 `false`**，存檔 v13 與 `ART_ORDER_01`–`04` 不動）：

- **18 張三語商店宣傳圖全面換新（[`store/screenshots/generated/{zh_TW,en,ja}/`](../store/screenshots/generated/)）**：
  - 以實機 OpenGL `1080×1920` 原生重拍 5 大不同 2K 場景：Card 1（2K 晨曦草地連擊爆發）、Card 2（八大犬騎士與蘭斯洛特柴犬圖鑑）、Card 3（Batch 2A 2K 迷霧湖畔＋肉鴿把戲三選一）、Card 4（2K 王座廳決戰 Living Boss 莫德雷德＋圓桌四夥伴）、Card 5（星夜營火摸摸金毛），套用 `promo_frame_portrait.webp` 金葉繪本框，100% 不透明 RGB、零缺字（0 Tofu）。
  - 同步更新三語 `1024×500` Excalibur 橫幅（標註「八大犬騎士 / 8 Dog Heroes / 8人の犬騎士」）與 5 張活體 OpenGL 審計截圖。
- **16.0 秒 `1080×1920` App Preview 預告片升級（[`store/preview/app_preview_1080x1920.mp4`](../store/preview/app_preview_1080x1920.mp4)，`4.39 MiB`）**：擷取解析度由 `540×960` 提升至 `720×1280` 並改用 `LANCZOS` 縮放，Beat 3 全面切換至 2K 王座廳 Living Boss 莫德雷德動態預警決戰，產出 8 格檢查表 [`app_preview_contact_sheet.png`](validation/dual-ai-foundation/frames/app_preview_contact_sheet.png)。
- **實機 1080p HUD 視覺細節修復（[`ui/hud/hud.gd`](../ui/hud/hud.gd)）**：將 `CompanionGuardControl` 底部留白由 `49.0` 調為 `52.0` 並在 `_show_ultimate()` 補呼叫 `relayout()`，徹底消除 `1080×1920` 下「呼喚護陣／Call Guard」底部微裁切；`tools/capture_flagship_showcase.gd` 新增 `--store-only` 快速模式。
- **實測驗證**：`tools/run_tests.sh line_c` **`232 / 232 PASS`**、`python3 export/preflight_mobile.py` **`8 / 8 PASS`**（三語鍵 `1,947 / 1,947`、估算 PCK `163.65 MiB < 500 MiB`）、逐圖目視驗收繁中／英文／日文卡片與預告片檢查表。

## 2026-12-23 · `1.4.1` · Plan B Batch 2A — 第 2、3 章全 12／12 戰場 2K 原畫升級（[PR #83](https://github.com/QuantumPrediction/DoggyKnight/pull/83) 已合併至 `claude/sleepy-hawking-8cvkvl` @ `45fbbc3`）

依擁有人指示同步最新 `v1.4.0` 主線（含 PR #80–#82 全數成果）並啟動 **Plan B Batch 2**，本批已完成 **第 2、3 章全部 12 張獨立 2K 戰場** 與英雄圖鑑 HD 管線預接線，CI 綠燈後已依指示合併（**5 大 live SDK 旗標維持 `false`**，既有 `ART_ORDER_01`–`04` 原畫與 v13 存檔 100% 鎖定不動）：

- **12 張全新手繪水彩 2K 戰場（`1080×1920`，WebP Q94，`mipmaps/generate=true`，Git 總增量僅 `+7.78 MiB`）**：
  - **第 2 章（6／6 全制霸）**：`castle_town`、`castle_courtyard`、`royal_library`、`castle_wall`、`magic_garden`、`green_chapel`。
  - **第 3 章（6／6 全制霸）**：`misty_lake`、`fairy_forest`、`stone_circle`、`crystal_cave`、`morgana_tower`、`tower_top`。
  - 單關像素由舊 `321×814` 圖集切片提升 **`7.9×`**，全遊戲累計 **19／36 戰場（第 1–3 章 100%＋第 6 章王座大廳）** 達原生 2K Retina；[`docs/HD_ART_MANIFEST.json`](HD_ART_MANIFEST.json) 增至 **`172` 筆**（`38.73 MiB`）。
- **英雄圖鑑 HD 預接線（供 Batch 2B 即插即用）**：修正 [`class_select.gd`](../ui/screens/class_select.gd) `_scaled_portrait_crop()` 使 6 位主力英雄皆以 `720×240` 等比裁切、於 [`round_table_heroes.gd`](../core/round_table_heroes.gd) 接線 `HdArt.hero_codex()`＋等比頭像裁切；版本同步至 `1.4.1`（`project.godot` 與雙處 `ios-testflight.yml`）。
- **實測驗證（[`docs/validation/v141-planb-batch2a/README.md`](validation/v141-planb-batch2a/README.md)）**：Godot 全 9 測試目錄 0 失敗、Web **`32 / 32 PASS`**、`preflight_mobile.py` **`8 / 8 PASS`**、雙平台實機 PCK **Android `171,110,856 B`／iOS `171,110,920 B`（`163.18 MiB`）< `500 MiB`** 雙雙通過全 17 項隔離探針（含 `PLANB_HD_PCK_OK: 25/25`、`FORM_LIGHT_PCK_OK`、`BOSS_LIVING_PCK_OK`、`ULTIMATE_CINEMA_PCK_OK`、`PACK_OK`）；4 組 `540×960` 實機 OpenGL 前後並排對比圖存檔於 `docs/validation/v141-planb-batch2a/compare_*.png`。
- **下一步**：依序推進 Track 1（商店 2K 翻新）→ Track 2（第二部《無劍之王》第 7–10 章）→ Track 3（Batch 2B 剩餘 7 位英雄 2K 圖鑑立繪與 Batch 3 第 4–6 章戰場）。

## 2026-12-16 · `1.4.0` · 角色的立體受光（分支 `claude/keen-darwin-op0wyz`，[PR #82](https://github.com/QuantumPrediction/DoggyKnight/pull/82) 已合併至 `claude/sleepy-hawking-8cvkvl` @ `9dcf81f`）

擁有人說明：角色造型是我們自己的，要達到的是參考影片（寶可夢動畫）那種**構建角色外觀的水準與質感**，不是抄造型；並說「請你完成其他的部份」。處理：做了不需要新圖就能做的質感提升；**沒有**把這句話當成合併 PR #82、動工故事續篇或改鏡頭的指示（都列在下面待決）。這一輪曾彈出金鑰表單（Gemini 繪圖／影片），結果是沒有填，之後沒有再彈；沒有任何東西送到外部服務。

- **做了甚麼（只改畫面；傷害、出招時間、存檔 v13、`EventBus`、亂數序列不變）**：替 77 張戰鬥角色圖各推算一張「受光圖」（身體的起伏；資料，不是畫，工具 [`tools/art/build_form_light.py`](../tools/art/build_form_light.py)），主角／同伴／小怪／頭目的著色器用它打光：左上方的主光、帶冷色的暗面、另一側的輪廓光；大招與爆發的光照亮朝向它的那一面。六章各有自己的光色（[`data/levels/form_light.tres`](../data/levels/form_light.tres)，可調、可關）。合約 [`docs/requests/20261216-INT-form-light.md`](requests/20261216-INT-form-light.md)。
- **實測（[`docs/validation/v140-form-light/README.md`](validation/v140-form-light/README.md)）**：Godot **`1,528` 項 0 失敗**（新增 `test_v140_form_light.gd` 9 項，含「開關受光，出手幀數、傷害、亂數完全一樣」）、Web **`32 / 32`**、手機預檢 **`8 / 8`**（高清清單 160 筆）；雙平台 PCK **Android `158,260,388 B`／iOS `158,260,452 B`（`150.93 MiB`）< `500 MiB`**，隔離讀回新增 `FORM_LIGHT_PCK_OK`；iPhone 解析度實拍前後對比；5 個 live SDK 旗標維持 `false`。
- **誠實的落差**：這是**打光，不是重畫**——角色的畫一筆都沒有改。受光圖是由輪廓推算的，不是真的立體模型，所以強度壓得保守。平常對戰時角色在畫面上只有約 200 像素高，差別主要是輪廓那一圈光；頭目較明顯。**仍然不是參考影片的水準**；要達到，需要用我們自己的角色設計重新生成或重畫整套角色圖。
- **還不能宣稱**：手機 GPU 上的幀率、貼圖記憶體與真人觀感未驗證（F1）。
- **下一步／需要擁有人決定**：(1) 重畫角色與大招短片要有繪圖／影片服務：擁有人自己生成後交檔，或在環境設定裡加上金鑰並指明服務；(2) 是否把戰鬥鏡頭拉近、讓角色在畫面上變大（對觀感影響最大，但會動到走位與預警的可見範圍，需要另立合約）；(3) 故事方向（續寫成 10 章／維持現狀）；(4) PR #82 何時合併（未合併，等明確指示）；(5) TestFlight 真機確認。

## 2026-12-16 · `1.4.0` · 大招特寫、頭目與過關瞬間、角色光影（分支 `claude/keen-darwin-op0wyz`，[草稿 PR #82](https://github.com/QuantumPrediction/DoggyKnight/pull/82)）

擁有人看過大招演出後回覆「yes pls do」，並要求把角色的畫面細節往參考影片靠近。解讀與處理：開始監看 PR #82；做大招特寫；把演出推到頭目與過關；提升角色光影。**沒有**把這句話當成合併 PR #82、選定故事方向、或同意把圖送到外部服務的指示。

- **大招特寫（只改畫面）**：按下大招時，一條斜光帶橫過畫面，裡面是該角色的大幅插畫（從左刷開、速度線、掃光），出手後收掉。畫是遊戲自己的職業圖鑑插畫重建成 2 倍（8 張，`assets/illustrated/hd/cutins/`，工具 [`tools/art/build_ultimate_cutins.py`](../tools/art/build_ultimate_cutins.py)）。另留了短片位置 `res://assets/cinematics/ultimate_<職業>.ogv`，用合成測試片確認會播；repo 裡沒有任何短片。
- **頭目與過關**：頭目進入第二階段以後、頭目倒下、過關，各有一次調低強度的光與衝擊波（「脈衝」）；不會打斷大招。
- **角色光影**：大招與脈衝的光會照到主角、同伴、小怪、頭目身上（`project.godot` 新增三個共用著色器參數）；小怪與同伴平常多一層很淡的受光與陰影；氣焰改畫在主角後面。
- **實測（[`docs/validation/v140-ultimate-cinema/README.md`](validation/v140-ultimate-cinema/README.md) 第二批）**：Godot **`1,519` 項 0 失敗**（`test_v140_ultimate_cinema.gd` 10 → 19 項）、Web **`32 / 32`**、手機預檢 **`8 / 8`**（高清清單 83 筆）；雙平台 PCK **Android `149,959,368 B`／iOS `149,959,416 B`（`143.01 MiB`）< `500 MiB`**，隔離讀回 `ULTIMATE_CINEMA_PCK_OK` 擴充；iPhone 解析度、固定 60 幀實拍；5 個 live SDK 旗標維持 `false`。
- **誠實的落差**：角色「升級」做的是**打光，不是重畫**——戰鬥角色一張都沒有新畫；平常那層受光很細微。大招特寫是靜態的畫加動態效果，不是動畫短片。仍然不是參考影片的水準；參考影片的角色屬於別家公司，沒有、也不會搬進遊戲。
- **還不能宣稱**：手機 GPU 上的幀率與真人觀感未驗證（F1）；沒有任何東西送到外部服務。
- **下一步／需要擁有人決定**：(1) 大招短片與角色重畫走哪條路：擁有人自己用 AI 服務生成後把檔案交給我（規格見驗證紀錄），或指定一個服務、明確同意把遊戲的圖送過去，並經安全表單提供金鑰；(2) 故事方向（續寫成 10 章／維持現狀）；(3) PR #82 何時合併（未合併，等明確指示）；(4) TestFlight 真機確認。

## 2026-12-16 · `1.4.0` · 大招的電影感演出（分支 `claude/keen-darwin-op0wyz`，[草稿 PR #82](https://github.com/QuantumPrediction/DoggyKnight/pull/82)）

擁有人附了一段螢幕錄影，要求遊戲達到那種畫面與特效水準。逐格看過：那是社群平台上的 **AI 生成動畫短片**（預先算好的影片，不是即時遊戲），主角是別家公司的角色。

- **做了甚麼（只改畫面；傷害、出招時間、存檔 v13、`EventBus`、亂數序列不變）**：大招加上一層演出——蓄力時鏡頭推向主角、四周壓暗、光絲與閃電聚在身上；出手時白熱核心、放射光芒、衝擊波把畫面推開、徑向模糊、色散、速度線、飛散光屑。騎士（金色月牙劍光）、法師（紫藍光球與星屑）、弓箭手（綠金光扇）各一套，全部在引擎裡即時算，沒有外部素材。程式 [`game/combat/ultimate_cinema.gd`](../game/combat/ultimate_cinema.gd)，數值 [`data/player/ultimate_cinema.tres`](../data/player/ultimate_cinema.tres)，合約 [`docs/requests/20261216-INT-ultimate-cinema.md`](requests/20261216-INT-ultimate-cinema.md)。
- **舒適設定**：「減少動態」鏡頭不動、畫面不模糊不扭曲；「減少閃爍」只剩一圈調暗的光。
- **實測（[`docs/validation/v140-ultimate-cinema/README.md`](validation/v140-ultimate-cinema/README.md)）**：Godot **`1,510` 項 0 失敗**（新增 `test_v140_ultimate_cinema.gd` 10 項，包含「開關演出，出手幀數、傷害、亂數完全一樣」）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `146,521,016 B`／iOS `146,521,080 B`（`139.73 MiB`）< `500 MiB`**，隔離讀回新增 `ULTIMATE_CINEMA_PCK_OK`；iPhone 解析度、固定 60 幀實拍三個職業，附前後對比；5 個 live SDK 旗標維持 `false`。
- **誠實的落差**：特效與鏡頭這一半拉近了很多，**但還不是參考影片的水準**。影片最搶眼的是角色本身（動畫電影等級的作畫、每個鏡頭換角度），那是每一格另外生成的影片；即時遊戲的 2D 角色只有畫好的那幾個姿勢。參考影片的角色是別家公司的，不能照抄，這一輪沒有用到它任何畫面。
- **還不能宣稱**：手機 GPU 上的幀率與真人觀感未驗證（F1）；頭目招式、普通攻擊、同伴招式沒有加演出；角色造型沒有變。
- **下一步／需要擁有人決定**：(1) 要不要走「大招特寫短片」這條路——用外部 AI 繪圖／影片服務為每個角色做 1–2 秒的預錄短片，出手時全螢幕播放；這需要擁有人明確同意把遊戲的圖送到外部服務，並經安全表單提供金鑰（或由擁有人自己生成後把檔案交給我整合）；(2) 是否把同一套演出推到頭目的大招與過關瞬間；(3) 先前未決的事項照舊：故事方向、PR #82 合併時機、TestFlight。

## 2026-12-16 · `1.4.0` · 同伴、小怪、尊爵角色的順暢跑步＋故事續篇提案（分支 `claude/keen-darwin-op0wyz`，[草稿 PR #82](https://github.com/QuantumPrediction/DoggyKnight/pull/82)）

擁有人要求：(1) 開 PR，並把補幀做法推到尊爵角色、同伴和小怪；(2) 問「是不是 10 關」，並要求深入思考故事該重寫還是續寫；(3) 表示戰鬥中的角色仍然不如宣傳圖好看。

- **PR**：已開[草稿 PR #82](https://github.com/QuantumPrediction/DoggyKnight/pull/82)（邊境討伐＋順暢動作圖＋本批），目標分支 `claude/sleepy-hawking-8cvkvl`。**未合併**，等擁有人指示。
- **補幀推廣（只改「畫哪一張」；數值、存檔 v13、`EventBus` 不變；舊圖沒有刪）**：4 位同伴、13 種小怪、尊爵 3 位角色（側面／正面／背面）的跑步由 2 個姿勢輪流變成 6 個相位；3 個會斜向走位的角色的斜向兩步也補了。工具 [`tools/art/build_cast_flow.py`](../tools/art/build_cast_flow.py)，新圖 11 組，高清清單 72 → 75 筆。「減少動態」、停格動畫、有活畫的頭目照原姿勢。
- **實測（[`docs/validation/v140-motion-flow/README.md`](validation/v140-motion-flow/README.md) 第二批）**：Godot **`1,500` 項 0 失敗**（新增 `test_v140_cast_flow.gd` 10 項）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `146,499,456 B`／iOS `146,499,520 B`（`139.71 MiB`）< `500 MiB`**，隔離讀回新增 `CAST_FLOW_PCK_OK`；固定 60 幀、iPhone 解析度實拍 27 段跑步全部畫在補間圖上；5 個 live SDK 旗標維持 `false`。
- **「是不是 10 關」**：主線是 6 章 × 6 關 = 36 關；另有 4 個沒有劇情的邊境討伐頭目關。大頭目剛好 6 + 4 = 10 個，但故事只有 6 章。
- **故事提案（[`docs/requests/20261216-INT-story-arc2-proposal.md`](requests/20261216-INT-story-arc2-proposal.md)，只是提案，`docs/STORY.md`、對白、關卡、存檔都沒有動）**：建議不重寫前六章，續寫第二部《無劍之王》——老犬王當年靠石中劍和邊境四位舊王立約，金毛把劍還給湖之後約定失效，四位舊王（就是現有的四個邊境頭目）依次來問「沒有劍還算不算國王」，成為第 7–10 章；順便收掉空盔甲、梅林與摩根娜決裂、里昂尼斯、黑狼紋章、烏鴉等十條沒收的線。前六章只補四句伏筆。
- **「角色不如宣傳圖好看」的誠實回答**：(a) 這個工作階段**沒有繪圖工具**，做不出宣傳圖那種新造型；補幀、高清重建、墨線都是在既有的畫上加工。(b) 實拍量到主角在手機畫面上只有約 200 像素高（畫面高 2,532），宣傳圖裡角色佔半張圖——**角色太小**是觀感落差的一大部分。附了鏡頭拉近的試拍（`12_camera_closeup_test.jpg`，遊戲裡沒有這個功能）。
- **還不能宣稱**：沒有新畫的圖；黎明騎士背面、稻草人弓兵正面走位沒有補；尊爵角色的出招沒有補；故事續篇一個字都還沒進遊戲；真機觀感與幀率未驗證（F1）。
- **下一步／需要擁有人決定**：(1) PR #82 何時轉正式、合併；(2) 故事方向（續寫成 10 章／維持現狀）、每章幾關、是否解除 `QUALITY_9_ROADMAP_ZH.md`「第一章未證明有趣前不新增第七章」的規則；(3) 角色觀感走哪條路：重畫（需要擁有人同意把圖送到外部繪圖服務並提供金鑰，或交給有繪圖工具的工作階段）／把鏡頭拉近做成正式功能（會動到敵人預警與走位，需要另立合約）／兩者都做；(4) TestFlight 真機確認。

## 2026-12-16 · `1.4.0` · 順暢動作圖：跑步與出招的中間畫格、騎士墨線加工（分支 `claude/keen-darwin-op0wyz`，接續 `33c134f`；之後併入[草稿 PR #82](https://github.com/QuantumPrediction/DoggyKnight/pull/82)）

擁有人先要求戰鬥外觀參照一款立體 Q 版遊戲，看過試作（`909aca3`，預設關閉）後改為「回到之前的版本，角色更精緻、動作更流暢、高清、走路與戰鬥更高品質更多細節，並提供樣本照片」。立體試作已整個撤回（`8867853`，歷史保留）。

- **找到的原因**：側面跑步一圈只有 8 個姿勢（上下跑步 4 個），每個姿勢停約 3 幀再跳；之前用兩張姿勢疊在一起來磨圓，換姿勢時有殘影。騎士的動作圖放大後偏軟。
- **做了甚麼（只改「畫哪一張」；移動、出招時間、數值、存檔 v13、`EventBus` 不變；舊圖沒有刪）**：
  - 用補幀模型在既有姿勢之間算出真正的中間畫格（[`tools/art/build_motion_flow.py`](../tools/art/build_motion_flow.py)）：側面跑步 8 → **24 張**、上下跑步各 4 → **8 張**、斜向 3 → 5 張、出招到收招之間各補 1 張。15 組新圖，高清清單 57 → 72 筆。
  - 騎士 7 張高清動作圖做墨線加工（[`tools/art/ink_finish.py`](../tools/art/ink_finish.py)）：加強原有的線條與盔甲、毛髮層次。
  - 遊戲端改用中間畫格，不再疊兩張姿勢；裝備外觀的掛點跟著走；「減少動態」沿用原本的姿勢。
- **實測（[`docs/validation/v140-motion-flow/README.md`](validation/v140-motion-flow/README.md)）**：Godot **`1,490` 項 0 失敗**（新增 `test_v140_motion_flow.gd` 7 項）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `140,935,360 B`／iOS `140,935,424 B`（`134.41 MiB`）< `500 MiB`**，隔離讀回新增 `MOTION_FLOW_PCK_OK`；固定 60 幀、iPhone 解析度的新舊逐幀實拍 7 張與一張慢動作示意動畫；5 個 live SDK 旗標維持 `false`。
- **還不能宣稱**：**沒有新畫的圖**（中間畫格由既有姿勢補幀而來，墨線是加強不是重畫）；雙腿交錯的幾處腿部沿用原姿勢；尊爵三位角色的側面／上下跑步、小怪、同伴、頭目這一輪沒有動；真機觀感、幀率與記憶體未驗證（F1）。
- **下一步／需要擁有人決定**：(1) 是否為這個分支（邊境討伐＋順暢動作圖）開 PR；(2) 若要真正「更精緻的新造型／新動作」，需要繪圖工具（提供繪圖服務金鑰，或交給有繪圖工具的工作階段）；(3) 是否把同一套補幀做法推到尊爵角色、同伴與小怪；(4) TestFlight 真機看過後再調。

## 2026-12-15 · `1.4.0` · 邊境討伐：四個新頭目關卡（分支 `claude/keen-darwin-op0wyz`，接續已合併的 [PR #81](https://github.com/QuantumPrediction/DoggyKnight/pull/81) `98e26dd`；這一批尚未開 PR）

擁有人要求「請你合併，並設計多四關關卡的頭目」。

- **合併**：[PR #81](https://github.com/QuantumPrediction/DoggyKnight/pull/81)（Phase 2 手感、戰鬥角色高清與動作、頭目活畫）在 CI 通過後依擁有人指示合併進預設分支 `claude/sleepy-hawking-8cvkvl`（`98e26dd`）。
- **新增四個關卡「邊境討伐」**（標題 → 旅途手記 → 試煉 → 邊境討伐；依次解鎖；每關先清一波小怪再打頭目）：
  - 鴉王（俯衝、羽刃扇、呼喚小烏鴉）、月狼王（連撲、嚎月、月光碎片）、水母女皇（雷鏈、泡泡雨、電場）、蒼焰蜥王（吐息、流星、衝撞）。
  - 共同骨架 [`FrontierBoss`](../game/actors/enemies/frontier_boss.gd)：招式照表輪流出、每招先預警再出手、半血怒吼換第二階段招式表、倒下時可愛地化成光點。數值在場景屬性欄與 `data/enemies/*.tres`。
  - 關卡、解鎖與最佳時間在 [`kingdom_trials.gd`](../game/progression/kingdom_trials.gd)（存 `user://kingdom_trials.cfg`）；**劇情 36 關、存檔 v13、`EventBus` 都沒有動**。
- **圖的來源要說清楚**：四隻頭目的圖是把既有小怪插畫（烏鴉、影狼、水母、火蜥蜴）放大、重新上色而來（[`tools/art/build_frontier_bosses.py`](../tools/art/build_frontier_bosses.py)），**不是新畫的**；輪廓與姿勢和原本的小怪相同。高清清單由 53 筆變 57 筆。
- **實測（[`docs/validation/v140-frontier-hunts/README.md`](validation/v140-frontier-hunts/README.md)）**：Godot **`1,482` 項 0 失敗**（新增 17 項）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `129,082,548 B`／iOS `129,082,612 B`（`123.10 MiB`）< `500 MiB`**，隔離讀回新增 `FRONTIER_HUNT_PCK_OK`；軟體 OpenGL 實拍（`1170×2532`）四隻頭目的戰鬥、姿勢與選關卡片；機器人各關兩個種子都一次打贏（約 54–77 秒、沒有倒下）。
- **還不能宣稱**：圖不是新設計；每隻只有 4 個姿勢；難度與手感只有機器人數字，沒有真人或實機驗證（F1）；沒有新音效、配樂或劇情。
- **下一步／需要擁有人決定**：(1) 是否為這一批開 PR；(2) 頭目造型是否重畫（提供繪圖服務金鑰，或交給有繪圖工具的工作階段）；(3) 這四關維持可選挑戰，還是改成通關後才出現／接進劇情；(4) TestFlight 真機試玩後再調數值。

## 2026-12-15 · `1.4.0` · 頭目「活畫」：去掉剪貼感（分支 `claude/keen-darwin-op0wyz`，接續 `d30a804`，[草稿 PR #81](https://github.com/QuantumPrediction/DoggyKnight/pull/81)）

擁有人要求「重新設計那些 big boss 的 graphics，要精美，不要像一張圖畫中截圖出來的生硬感覺」。

- **找到的原因**：四隻阿瓦隆頭目（紅龍、白龍、莫德雷德、稻草人隊長）的去背留著一整格薄霧，放進戰場就是看得見的方框；所有頭目站著時完全靜止、不吃場上的光；腳下是位置偏低的硬邊圓盤；噴出去的火被格子邊緣切成直線；胸口疊著對不上位置的像素光點。
- **做了甚麼（只改「怎樣畫」；碰撞、出招時間、數值、存檔、`EventBus` 不變；原圖 0 張被改動）**：
  - 重新去背 `bosses_avalon` 高清圖 16 格（[`tools/art/clean_boss_mattes.py`](../tools/art/clean_boss_mattes.py)，離線工具），半透明像素比例由 `0.44–0.60` 降到 `0.2` 以下；對話頭像也改用乾淨的高清格。
  - 活畫著色器 [`boss_living.gdshader`](../ui/illustrated/boss_living.gdshader)＋[`BossPaint`](../ui/illustrated/boss_paint.gd)：披風、翅膀、尾巴、頭髮、觸手、羽毛逐部位擺動，身體呼吸，迎光邊／背光邊，腳邊壓暗，護目鏡／水晶／魔劍發光，被切掉的火焰淡出。部位資料在 [`data/bosses/living_paint.json`](../data/bosses/living_paint.json)（8 隻 × 4 個姿勢）。
  - [`BossPresence`](../ui/illustrated/boss_presence.gd)：貼腳的柔邊陰影取代硬邊圓盤與像素影子；每隻頭目有自己的氣場與飄浮物（火星、落葉、魔光、泡泡、霜花、暗霧、稻草），分前後兩層。
  - 「減少動態」開啟時不擺動、不呼吸、沒有飄浮物，只保留光影。
- **實測（[`docs/validation/v140-boss-living-paint/README.md`](validation/v140-boss-living-paint/README.md)）**：Godot **`1,465` 項 0 失敗**（新增 10 項 `test_v140_boss_living_paint.gd`）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `125,730,476 B`／iOS `125,730,540 B`（`119.91 MiB`）< `500 MiB`**，隔離讀回新增 `BOSS_LIVING_PCK_OK`；5 張軟體 OpenGL 前後對比（`1170×2532`）。
- **還不能宣稱**：這**不是重新繪製**——造型與每隻 4 個姿勢都和之前一樣，是同一張畫被修乾淨、動起來、放進光裡；擺動的觀感與手機上的幀率沒有實機驗證（F1）；只在草地戰場拍過。
- **下一步／需要擁有人決定**：(1) 要有新姿勢或新造型的頭目仍需繪圖工具——是否提供繪圖服務金鑰（頭目圖會送到該服務），或交給有繪圖工具的工作階段；(2) TestFlight 真機看過後再調擺動幅度與速度；(3) PR #81 是否合併由擁有人決定。

## 2026-12-15 · `1.4.0` · 戰鬥中角色的畫質與動作（分支 `claude/keen-darwin-op0wyz`，接續 `927271e`，[草稿 PR #81](https://github.com/QuantumPrediction/DoggyKnight/pull/81)）

擁有人回饋「截圖很出色，但遊戲進行中的角色畫面水準低」，要求提升戰鬥中角色的畫質與動作流暢度。

- **原因**：主角原圖每格只有約 130 像素高，在手機上被放大約 1.6 倍顯示，所以邊緣是糊的；姿勢之間直接跳格，身體沒有慣性。
- **做了甚麼（只改「怎樣畫」；碰撞、戰鬥時間、數值、存檔、`EventBus` 不變；原圖 0 張被改動）**：
  - 40 張戰鬥角色圖（三職業全部動作、六位角色的斜向／起身／醒來、圓桌出招、夥伴與小兵特寫、兩張頭目圖）重建成 2 倍高清版，放在 [`assets/illustrated/hd/sprites/`](../assets/illustrated/hd/sprites/)（共 `11.00 MiB`）；遊戲只在繪製時換成高清格（[`StoryArt.fine()`](../ui/illustrated/art_catalog.gd)）。
  - 動作補間 [`ActorMotion`](../ui/illustrated/actor_motion.gd)：跑步前傾與踏步起伏、急停時身體跟隨、出招蓄力下壓與放出伸展、受擊壓扁、勝利雀躍；敵人與頭目出招前先縮一下。跑步姿勢之間加上一兩幀的交融。「減少動態」開啟時全部關閉。
- **實測（[`docs/validation/v140-character-fidelity/README.md`](validation/v140-character-fidelity/README.md)）**：Godot **`1,455` 項 0 失敗**（新增 10 項）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `128,211,372 B`／iOS `128,211,436 B`（`122.27 MiB`）< `500 MiB`**，隔離讀回新增 `CHARACTER_HD_PCK_OK`；4 張軟體 OpenGL 前後對比（`1170×2532`）。
- **還不能宣稱**：這**不是重新設計**——造型沒有變，是同一張畫變清晰、動作變順，和宣傳圖的華麗程度仍有差距；動作的實際觀感與低階 Android 機的記憶體表現沒有實機驗證（F1）。
- **下一步／需要擁有人決定**：(1) 真正重繪角色需要繪圖工具——是否提供繪圖服務金鑰讓本工作階段重繪（角色圖會送到該服務），或交給有繪圖工具的工作階段；(2) 草稿 PR #81 已開；(3) TestFlight 真機確認觀感後再調整動作幅度。

## 2026-12-15 · `1.4.0` · Phase 2 手感打磨第一批（分支 `claude/keen-darwin-op0wyz`，基準 `ac6a368`，尚未開 PR）

擁有人選擇「先做 Phase 2 打磨」，並指示「[PR #80](https://github.com/QuantumPrediction/DoggyKnight/pull/80) 複驗通過才合併」。

- **PR #80 已合併**：在 `1cc039e` 上獨立重跑全部檢查（Godot `1,429` 項 0 失敗、Web `32 / 32`、手機預檢 `8 / 8`、雙平台 PCK `104.47 MiB` 隔離讀回通過、5 個 live SDK 旗標皆 `false`）後，合併至 `claude/sleepy-hawking-8cvkvl` @ `ac6a368`。
- **本批內容（只改演出與介面；戰鬥時間、數值、存檔、`EventBus`、`Sfx.IDS` 不變）**：
  - 地面光暈 [`LightPools`](../game/combat/light_pools.gd)：揮劍、法術命中、完美閃避、護陣反擊、必殺技蓄力與斬下。
  - 36 關各地天氣 [`BiomeWeather`](../ui/illustrated/biome_weather.gd)：花瓣、微塵、霧、螢火、海霧、泡泡、雪、蒸氣、火星、晶光；戰場中央自動變淡。
  - 頭目轉階段演出（[`arena.gd`](../game/combat/arena.gd)＋[`PhaseVignette`](../game/combat/phase_vignette.gd)＋[`music.gd`](../ui/audio/music.gd)）：鏡頭輕推、四邊亮一圈、腳下光、配樂推升。**沒有**真的停頓戰鬥時間，重播結果不變。
  - 六種地形腳步聲 [`Footsteps`](../ui/audio/footsteps.gd)（程式合成，約 28 KB，來源記於 [`docs/licenses.md`](licenses.md)）。
  - 三種節奏震動（[`core/haptics.gd`](../core/haptics.gd)）：完美閃避、護陣反擊、必殺技蓄力。
  - 戰敗畫面（[`failure.gd`](../ui/screens/failure.gd)）：矮螢幕與 iPad 上對策建議不必捲動、英文標題不再被裁、英文按單字換行。
  - 手把：戰敗畫面的對策按鈕與選角畫面的圓桌英雄按鈕，十字鍵現在走得到（[`class_select.gd`](../ui/screens/class_select.gd)）。
  - 版本號升為 `1.4.0`（`project.godot` 與 TestFlight 工作流程的預設值）。
- **實測（[`docs/validation/v140-phase2-feel/README.md`](validation/v140-phase2-feel/README.md)）**：Godot **`1,445` 項 0 失敗**（新增 16 項 `test_v140_phase2_game_feel.gd`）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `109,582,176 B`／iOS `109,582,240 B`（`104.51 MiB`）< `500 MiB`**，隔離讀回通過 `PACK_OK`＋`PLANB_HD_PCK_OK`＋`PHASE2_FEEL_PCK_OK`；戰敗畫面排版三尺寸 × 三語 0 問題（修正前 `360×640` 有 35 個、iPad 有 15 個）；手把／旁白稽核 20 個畫面 0 問題；開場到可操作 `11.0` 秒（機器人節拍）；4 張軟體 OpenGL 實拍。
- **還不能宣稱**：實機手感（震動、音量、120 Hz）、真人試玩數字、Plan B Batch 2–4 新畫作（此工作階段沒有繪圖工具，一張都沒畫）。見 [`docs/IMPOSSIBLE.md`](IMPOSSIBLE.md)。
- **下一步／需要擁有人決定**：(1) 是否為本分支開草稿 PR；(2) Batch 2–4 的畫作由哪個有繪圖工具的工作階段製作；(3) 填入 4 組 Apple Secrets 後跑 TestFlight，在真機確認本批手感（F1）。

## 2026-12-15 · `1.3.0` · Plan B 全遊戲超高清升級 Batch 1／4（草稿 PR 分支 `feat/v130-planb-batch1-hd-visuals`，基準 `c75b0fb`，未合併）

依擁有人拍板啟動 **Plan B 全遊戲超高清升級（`500 MiB` 容量上限，分批交付並附實機 OpenGL 前後對比）**，以獨立超高清層 [`assets/illustrated/hd/`](../assets/illustrated/hd/)＋[`HdArt`](../ui/illustrated/hd_art.gd) SSOT 完整保留先前 `ART_ORDER_01`–`04` 全量原畫與既有 SHA-256 契約，**5 大 live SDK 旗標維持 `false`**：

- **全域渲染與顯示引擎升級**：全部 169 張既有繪本＋13 張新 Plan B 超高清資源啟用 `mipmaps/generate=true` 並於 [`WorldSkin`](../ui/illustrated/world_skin.gd)、[`TextureSurface`](../ui/illustrated/texture_surface.gd)、[`ActorSkin`](../ui/illustrated/actor_skin.gd)、[`ChapterJournal`](../ui/illustrated/art_gallery.gd)、[`DialogueBox`](../ui/dialogue/dialogue_box.gd)、[`OutfitFitting`](../ui/characters/outfit_fitting.gd)、[`HeroClassSelect`](../ui/screens/class_select.gd) 全面啟用 `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`；新增 6 章節專屬 2D 體積光束／動態必殺＆頭目氛圍著色器 [`arena_atmosphere.gdshader`](../ui/illustrated/arena_atmosphere.gdshader)（含可讀性中區保護與分層粒子）、升級 [`hero_ink.gdshader`](../ui/illustrated/hero_ink.gdshader) 暖金輪廓光，並開啟 `window/ios/allow_high_refresh_rate=true`（預設仍維持 `max_fps=60` 控電，設定頁可實切真 120Hz ProMotion）。
- **Batch 1 實裝 13 張超高清原畫（[`docs/HD_ART_MANIFEST.json`](HD_ART_MANIFEST.json)，Git 總增量僅 `7.60 MiB`）**：主標題 `title_art.webp`（`1080×1920`）、**第一章全 6／6 戰場**（`sword_stone`、`wheat_field`、`meadow`、`farm_fence`、`crow_forest`、`bridge`）＋第六章頭目戰場 `throne_hall`（`1080×1920`，較舊 `321×814` 單關切片提升 **`7.9×`** 像素並與 `Layout.ARENA_RECT` 牆線精準對齊）、第一章高潮繪本 `ending_3.webp`（`1344×1008`，**`6.9×`**）、**全 3／3 付費時裝**（`royal_coronation`、`sakura_samurai`、`starlight_astral`，`1536×768`，**`9.0×`** 且修復試穿窗桂冠裁切）與騎士圖鑑立繪 `knight.webp`（`1440×810`，**`6.8×`**）。同步修復先前 `v1.2.1` 寫入 `i18n/strings.csv` 時遺失換行的 17 筆多行譯文（`UI_SHIELD_ECHO_OFF/ON` 等）。
- **實測驗證（[`docs/validation/v130-planb-batch1/README.md`](validation/v130-planb-batch1/README.md)）**：Godot 全 8 測試目錄全數 0 失敗（含 4 項 `test_v130_planb_hd_visuals.gd`）、Web **`32 / 32 PASS`**、`preflight_mobile.py` **`8 / 8 PASS`**（新增 Plan B `HD_ART_MANIFEST` 閘門，三語 `1,934 / 1,934` 鍵）、雙平台實機 PCK **Android `104.47 MiB`（`109,548,676 B`）／iOS `104.47 MiB`（`109,548,740 B`）< `500 MiB`** 雙雙通過外部隔離 `PLANB_HD_PCK_OK`＋`PACK_OK`＋`JOURNAL_OK`；5 組 `540×960` 實機 OpenGL 前後並排對比圖存檔於 `docs/validation/v130-planb-batch1/compare_*.png`。
- **下一步與接棒總計畫**：已備妥完整接棒與衝刺 App Store 最佳遊戲藍圖 [`docs/handoff/CLAUDE_FABLE_5_2_HIGH_MASTER_HANDOFF.md`](handoff/CLAUDE_FABLE_5_2_HIGH_MASTER_HANDOFF.md) 供 **Claude Fable 5.2 High** 無縫接手；待擁有人核可合併 PR #80 後，依序完成 **Batch 2–4（其餘 29 戰場＋37 劇情＋7 英雄＋營地＋2× 動態圖集＋商店 18 圖翻新）** → **Phase 2（v1.4.0 Apple Design Award 光影／音效／觸感打磨）** → **Phase 3（F1 TestFlight、F2 盲測、F3–F5 上架與蘋果編輯自薦）**。

## 2026-12-15 · `1.2.1` · 六章漸進難度曲線 × 付費轉換閉環（[PR #79](https://github.com/QuantumPrediction/DoggyKnight/pull/79) 已合併至 `claude/sleepy-hawking-8cvkvl` @ `c75b0fb`）

依擁有人核准實作並合併「技術能通關、付費變爽遊」漸進難度曲線與 3 大轉換閉環（**5 大 live SDK 旗標全數維持 `false`**，第 1 章 `1.00× / 1.00×` 與 v13 存檔 100% 鎖定不動）：

- **漸進難度倍率**：[`data/enemies/difficulty_scaling.tres`](../data/enemies/difficulty_scaling.tres)（同步 `difficulty_scaling.gd`）將第 2–6 章調升為 `HP [1.0, 1.35, 1.8, 2.35, 3.0, 3.75]`、`DMG [1.0, 1.25, 1.45, 1.68, 1.92, 2.18]`，第 1 章維持 `1.00×` 零漂移。
- **戰力診斷與已賺獎池閉環**：新增 [`game/commerce/conversion_advisor.gd`](../game/commerce/conversion_advisor.gd) SSOT（複用 `OfferValue.fund()`／`pass_track()`），於戰敗復盤首屏免捲動位置顯示「戰力評估進度條＋對策英雄 45 秒試玩／成長基金領取／軍械工坊」一鍵入口（[`failure.gd`](../ui/screens/failure.gd)＋[`flow_main.gd`](../game/flow/flow_main.gd)＋[`hero_practice.gd`](../ui/practice/hero_practice.gd)），並於主畫面「王室商店」鈕顯示 `+%d` 寶石金徽（[`title.gd`](../ui/screens/title.gd)）及商店置頂 `PiggyBankCard`（[`shop_panel.gd`](../ui/shop/shop_panel.gd)）。
- **實測驗證（[`docs/validation/v121-difficulty-conversion/README.md`](validation/v121-difficulty-conversion/README.md)）**：Godot 8 大測試目錄全數 0 失敗（含 6 項 `test_v121_difficulty_and_conversion.gd`）、Web **`32 / 32 PASS`**、`preflight_mobile.py` **`7 / 7 PASS`**、雙平台實機 PCK **Android／iOS `76.69 MiB`** 通過四探針隔離讀回、3 張 `390×844` OpenGL 實圖目視通過，並已合併至 `c75b0fb`。

## 2026-12-15 · `1.2.0` · Stage 2「靈魂與深度躍遷」＋ PR #72–#77 完整合流並合入主線（[PR #78](https://github.com/QuantumPrediction/DoggyKnight/pull/78) 合併至 `claude/sleepy-hawking-8cvkvl`，0 筆開放 PR）

依擁有人明確授權將 Stage 2（`v1.2.0` 三大支柱）與已合入之 [#72–#77](https://github.com/QuantumPrediction/DoggyKnight/pull/77)（`5c7e4f9`）完整整併並合併至預設分支 `claude/sleepy-hawking-8cvkvl`，**5 大 live SDK 旗標全數維持 `false`**，v13 主存檔、`core/game_state.gd`、`Sfx.IDS` 與 18 件 `EquipmentInventory.bonuses()` 基礎數值 100% 鎖定不動：

- **整合 ChatGPT PR #72–#77 全量成果**：鍛造十抽保底隔離與失效卡防重扣（#73）、統一戰鬥閃避／反擊提示與數字分離（#74）、圓桌免費雙英雄練習場與離線比價（#75）、戰後自選新手包／進度比價／月卡與通行證扣款確認（#76），以及衣櫃同動作試穿、戰鬥外觀繪製、主檔原子扣款穿戴與重複通行證權益保障（#77）。
- **Pillar A — 構築深度與長期重玩**：[`game/progression/royal_synergies.gd`](../game/progression/royal_synergies.gd)（10 種跨把戲／三招實戰共鳴→合計 `13` 種、4 元素共鳴實戰觸發、4 格滿裝大騎士印與 18 件王室聖遺物）＋[`game/progression/kingdom_trials.gd`](../game/progression/kingdom_trials.gd)（每日固定種子試煉＋六大頭目連戰，獨立存於 `user://kingdom_trials.cfg`），接線至 [`ui/characters/journey_panel.gd`](../ui/characters/journey_panel.gd) 第 5 頁籤「試煉／Trials」與 [`game/flow/flow_main.gd`](../game/flow/flow_main.gd)。
- **Pillar B — 活繪本靈魂演出**：8 品種狗狗情感語音引擎（[`ui/audio/canine_voice.gd`](../ui/audio/canine_voice.gd)＋5 支共振峰 WAV 共 `59.9 KB`，獨立 `_voice_rng`）、頭目進場 1.2s 電影運鏡（`arena.gd`＋`boss_base.gd`）、2.5D 繪本 Ken Burns 與金色微塵（`dialogue_box.gd`）、物件池染色腳印軌跡（[`game/combat/paw_trail.gd`](../game/combat/paw_trail.gd)）、營地活體榮譽牆（`camp.gd`）。
- **Pillar C — Apple 旗艦平板與雲端收斂**：[`core/display_profile.gd`](../core/display_profile.gd) iPad 全景置中繪本比例（手機像素 0 偏差）、[`platform/cloud_save_bridge.gd`](../platform/cloud_save_bridge.gd) `merge_sidecars()` 單調衝突合併，並同步將 `.github/workflows/ios-testflight.yml`（及 `export/ci/ios-testflight.yml`）預設版本升至 `1.2.0`。
- **全量實測驗證（[`docs/validation/v12-soul-and-depth/README.md`](validation/v12-soul-and-depth/README.md)）**：
  - Godot 完整回歸 **`1,419 / 1,419 PASS`**（含 PR #73–#77 全部專項測試與 12 項 `test_v12_soul_and_depth.gd`，0 失敗、0 損壞檔案）；Web **`32 / 32 PASS`**；`preflight_mobile.py` **`7 / 7 PASS`**（三語 **`1,915 / 1,915`** 鍵、重建 Noto CJK `StorySans`/`StorySerif` 2,255 字碼 0 缺字、5 大 live SDK 旗標全數 `false`）。
  - 雙平台實機匯出 PCK：**Android `80,390,624 B`（`76.6665 MiB`）／iOS `80,390,672 B`（`76.6665 MiB`）< `80 MiB`**（`+3.33 MiB` 餘裕），均在專案外隔離環境通過 **`PACK_OK`＋`ART04_PCK_OK`＋`OFFLINE_REWARDS_PCK_OK`＋`V12_SOUL_PCK_OK`**。
  - Xvfb `:99` + Mesa OpenGL 4.5 實拍並目視驗收 6 張 `v1.2` 實圖（`docs/validation/v12-soul-and-depth/`）＋完整保留 PR #74–#77 全部 OpenGL 實拍驗收紀錄。
- **下一步具體行動**：於 GitHub Repo Settings 填入 4 組 Apple Secrets（`APPLE_TEAM_ID`、`ASC_KEY_ID`、`ASC_ISSUER_ID`、`ASC_KEY_P8_BASE64`）→ 在主線 `claude/sleepy-hawking-8cvkvl` 觸發 `iOS TestFlight`（預設 `1.2.0`）進入實體 iPhone/iPad 真機 QA（F1）與 G1 6–8 人盲測（F2）。

## 2026-12-15 · [INT] 整合首購前五項及外觀驗收

- 預設分支 `claude/sleepy-hawking-8cvkvl` 依序合入 [#73 鍛造](https://github.com/QuantumPrediction/DoggyKnight/pull/73) `e3a44bf3`、[#74 戰鬥](https://github.com/QuantumPrediction/DoggyKnight/pull/74) `8a47b5c6`、[#75 英雄練習](https://github.com/QuantumPrediction/DoggyKnight/pull/75) `17826cff`、[#76 商品價值](https://github.com/QuantumPrediction/DoggyKnight/pull/76) `854c89ba`。較早的草稿狀態均為歷史記錄。
- [#77](https://github.com/QuantumPrediction/DoggyKnight/pull/77) 從 `854c89ba` 切出 `int/wardrobe-preview`，驗收程式 [043ae2f2](https://github.com/QuantumPrediction/DoggyKnight/commit/043ae2f21f68ee7897914763c30ee1aca2e56d78)。玩家可先比較同角色動作，確認價格及通行證路線。主檔同步保存寶石、持有及各英雄穿戴，遇到異常權益保留原檔。詳見[試穿、戰鬥與回條](validation/wardrobe/README.md)。
- [第 5 項](requests/20261214-INT-commerce-and-combat-plan.md)的程式通過 Godot 1,407/1,407、Web 32/32、手機預檢 7/7。OpenGL 專項 70 張、全遊戲巡檢 61 張、首局回條 6 張。三語兩尺寸驗收，八條戰鬥軌跡相同。保留既有 v1.1.1，未更新網站、下載包、簽署或啟用收費。
- **下一步為第 6 項**。維持暫停招募。先核對獲准試玩包及 SHA-256，在 iPhone 和 Android 驗證 1-3 回條、換機還原及寫入中斷。再依[無提示首局流程](validation/commerce-plan/PLAYTEST_ZH.md)驗 6–8 名新玩家，之後才用[外觀記錄表](validation/wardrobe/observer.csv)觀察戰鬥辨識及 D7。F1、F2、F4、F5 尚未完成。沒有付費率或收入證據。

## 2026-12-14 · [INT] 鍛造保底修復候選，桌面驗收待補

- 規劃 [#72](https://github.com/QuantumPrediction/DoggyKnight/pull/72) 已在預設分支 `claude/sleepy-hawking-8cvkvl@cefffb9`。本輪 `int/forge-pity-isolation` 的[程式 0c627d3](https://github.com/QuantumPrediction/DoggyKnight/commit/0c627d32c8f3bae71f500cd0d878d69240f1a39a)分離通關及抽取進度，保留 v13 顯示倒數，修正重複扣款風險及提前命中誤報保底。
- [驗收記錄](validation/commerce-plan/P0_ZH.md)與[原始結果](validation/commerce-plan/after.json)顯示三輪各 66 條路徑通過。Godot 1,369/1,369、Web 32/32、手機預檢 7/7 通過。三語兩尺寸共 30 幀為 WebGL 模擬商店，桌面 OpenGL 尚待覆核。
- 保留草稿，未合併、部署、收費或補發。壞標記會保護原檔並阻止寫入，須驗證復原方案。下一步跑原生視覺驗收與實機存檔中斷測試，戰鬥線另修 1-4 危險提示。F1、F2、F4、F5 尚缺實機、真人及平台證據。

## 2026-12-14 · 戰鬥與付費驗證規劃完成，鍛造保底待修

### 最新進度 · 戰鬥提示與命中演出已驗收，等待整合

- [草稿 #74](https://github.com/QuantumPrediction/DoggyKnight/pull/74) 於 `int/combat-readability-motion`，由 `claude/sleepy-hawking-8cvkvl@cefffb93` 獨立開出。驗收版本 `c77b7265`。[鍛造 #73](https://github.com/QuantumPrediction/DoggyKnight/pull/73) 另行審閱，兩者未互相合入。
- 頭目閃避及當幀腳下紅區優先，保留反擊倒數。成就通知讓出頭目欄，數字分開顯示，倒下白光移到角色及預警下層。[截圖、慢鏡與量測](validation/combat-readability/README.md)含正常及減閃兩組排演。42 組 OpenGL 三語雙尺寸檢查由 6,858/7,608 幀指令異常降至 0/7,554。1-4 提示維持 899 幀，三個職業首章 18 關重播與基準相符。
- Godot 1,363/1,363、Web 32/32、手機預檢 7/7。未更新試玩站、發行版本或收費設定。下一步由 Antigravity 覆核 #74，依[玩家驗證表](validation/commerce-plan/PLAYTEST_ZH.md)在真機核對音效及無提示閃避，再做聖盾與風暴的隔離試玩。真人意願、留存和平台交易仍未驗證。

### 原規劃紀錄

- 從預設分支 `claude/sleepy-hawking-8cvkvl` 的 `b328b67`（v1.1.1）開出 `int/commerce-and-combat-plan`。[六項工作單](requests/20261214-INT-commerce-and-combat-plan.md)及[玩家驗證表](validation/commerce-plan/PLAYTEST_ZH.md)見 `bbca2fcd`。僅新增規劃、離線診斷和交接紀錄，未變更遊戲、售價或發行版本。五項 live SDK 保持關閉。
- **P3 後續 · [草稿 #76](https://github.com/QuantumPrediction/DoggyKnight/pull/76)**　`int/offer-value` 從 `cefffb93` 獨立開出。[商品與扣款驗證](validation/offer-value/README.md)涵蓋戰後自選、免費解鎖、角色比價、基金補發、月卡與通行證確認。`b804fc21` 留存三語兩尺寸 OpenGL 對照。九組測試共 1,369 項通過，分組退出資源提示及首次整批中止見紀錄。沒有合併、部署或啟用付款。下一步 P4 先核對外觀雙重取得、跨檔恢復與實際預覽。
- [獨立鍛造測試](validation/commerce-plan/README.md)三次結果一致。63 條普通獎勵與單抽交錯的路徑均有倒數異常，其中 7 條十次單抽沒有史詩。現行回歸仍通過（Godot 1,356、Web 32、手機預檢 7），不能據此放行收費。
- 下一步由 Antigravity 先分離鍛造與通關計數，驗證 v13 遷移及失敗重試，並行處理 1-4 危險時的矛盾提示。F1、F2、F4、F5 仍待實機、真人與平台證據。本輪未部署或啟動招募。

## 2026-12-14 · 圓桌練習場已完成離線驗收

- [草稿 #75](https://github.com/QuantumPrediction/DoggyKnight/pull/75) 在 `int/hero-practice`，基於 `claude/sleepy-hawking-8cvkvl@cefffb93`，程式驗收版 `afdadfeb`。沒有併入 #73 或 #74。選角頁「免費練習」提供金毛騎士與聖盾守衛、月光賢者與風暴術士各 45 秒的配對比較。
- [畫面、重現及限制](validation/hero-practice/README.md) · [驗收紀錄](validation/hero-practice/metrics.json)。獨立草稿 Godot 1,365/1,365、Web 32/32、手機預檢 7/7。三語兩尺寸的桌面 OpenGL 共 114 張。跨草稿試跑曾有按鈕動畫計時失敗，整合狀態另見 PR。
- 下一步由 Antigravity 覆核版本及真機觸控，先封存首局 A，再依[觀察表](validation/hero-practice/observer.csv)做 B。先測聖盾，見價前記錄理解和自選重玩。樣本仍為零，未招募、部署、啟動付款或上傳答案。

## 2026-12-14 · `1.1.1` · PR #71 實機 OpenGL 42 組驗收＋同源優化完成並合入主線（[PR #71](https://github.com/QuantumPrediction/DoggyKnight/pull/71) 合併至 `claude/sleepy-hawking-8cvkvl`，0 筆開放 PR）

依擁有人授權完成對 ChatGPT Astra 6.3 草稿 PR #71（`int/flagship-rewards-and-readability`）的完整實機 OpenGL 42 組像素驗收與同源補強，並正式合併至預設分支 `claude/sleepy-hawking-8cvkvl`（**5 大 live SDK 旗標全數維持 `false`**）：

- **整合內容與同源補強**：完整吸收 PR #71 之 9 項離線成就觸發（全部 **30 / 30 成就＋2 榜單**皆具執行期實觸發）、`core/warning_frame.gd` HUD 解耦、1-4 稻草人隊長階段提示與第 3 波節奏調整、`SwingTrail` 場地特效層貼圖複用（CPU p99 降 59%）、三語商店文案對齊與新版盲測指引；並補齊同源短命節點 [`ui/hud/technique_brush.gd`](../ui/hud/technique_brush.gd) 改由場地 `fx_layer` 透過 `FlagshipArt.retain_for()` 持有 `COMBAT_VFX_PATH`（新增對應測試 `test_non_overlapping_technique_brushes_share_the_arena_sheet`）。
- **42 組實機 OpenGL 像素驗收全過**：以 Xvfb `:99` + Mesa OpenGL 4.5 實跑 `flagship_checks.py --render` 全部 **42 / 42 組**（`zh_TW`/`en`/`ja` × `390×844`/`360×640` × 7 場頭目戰）：`tactic_clip = 0`、`tactic_overlap = 0`、`max_px_overlap = 0`、`clipped_frames = 0`、`warning.covered = 0`、`1-4` 三語雙尺寸皆穩定 `899` 幀，並存檔實圖 [`pr71_1_4_ja_tactic_390x844.png`](validation/flagship-rewards/pr71_1_4_ja_tactic_390x844.png) 與 [`pr71_1_4_en_warning_390x844.png`](validation/flagship-rewards/pr71_1_4_en_warning_390x844.png)。
- **退出資源警告破案與全量驗證（`v1.1.1`）**：以 `--verbose` 實證 `8 ObjectDB / 4 resources` 偶發退出警告來自 `title.ogg`＋`camp.ogg` 於無頭 `AudioDriverDummy` 關機混音執行緒競態（非實機記憶體外洩）。最終實跑 **`tools/run_tests.sh`: `1,356 / 1,356 PASS`**（0 失敗、0 腳本錯誤）、**Web `32 / 32 PASS`**、雙平台實機 PCK **Android `76.47 MiB`（`80,188,148 B`）／iOS `76.47 MiB`（`80,188,196 B`）< `80 MiB`** 全通過 **`PACK_OK`＋`ART04_PCK_OK`＋`OFFLINE_REWARDS_PCK_OK`**、**`preflight_mobile.py` 7 / 7 PASS**（`1,730 / 1,730` 三語鍵、0 缺字）。
- **誠實下階段**：倉儲與工程預檢已極完整，但距離「App Store 年度最佳遊戲」仍需外部實機 TestFlight QA（F1）、G1 6–8 人盲測（F2）、`v1.2` 構築深度與活繪本視聽躍遷（見深度評估報告）、以及軟發售留存與 5 大 SDK 通電（F4/F5）；現有線上試玩站仍為舊版 `rc21`。

## 2026-12-13 · `1.1.0` · App Store 旗艦完整版合入主線（PR #70 合併至預設分支 `claude/sleepy-hawking-8cvkvl`，已關閉整併舊 PR #63–#69，0 筆未決堆疊 PR）

依擁有人指令正式由雙 AI 分工轉為 **Antigravity 單一主權工作室全面接管**（統一掌管全端程式與 `assets/illustrated/**` 美術交付，詳見 [`docs/collab/DUAL_AI_PROTOCOL.md`](collab/DUAL_AI_PROTOCOL.md) 與 [`AGENTS.md`](../AGENTS.md)），完整保留既有 ChatGPT／Codex `ART_ORDER_01`–`03` 全部畫作，完成 `ART_ORDER_04` 全 4 張水粉繪本旗艦資產、三語營地排版修補與 iOS TestFlight CI 預檢修正，並依擁有人授權將 [PR #70](https://github.com/QuantumPrediction/DoggyKnight/pull/70) 合併至 `claude/sleepy-hawking-8cvkvl`、關閉已被整併之舊 PR `#63`–`#69`（**5 大 live SDK 旗標全數維持安全鎖閉 `false`**）：

- **`ART_ORDER_04` 四大水粉繪本資產全部交付、登錄與實機接線（`docs/ART_MANIFEST.json` 總計 `84` 張貼圖）**：
  1. [`assets/illustrated/combat/field_buff_medallions.webp`](../assets/illustrated/combat/field_buff_medallions.webp)（`512×128 RGBA`，`32.6 KB`）→ 接線 [`game/combat/chest.gd`](../game/combat/chest.gd) 與 [`game/combat/arena_prop.gd`](../game/combat/arena_prop.gd)（實機 OpenGL 證據：`flagship_field_buffs_360x640.png`）。
  2. [`assets/illustrated/ui/hud_storybook_plate.webp`](../assets/illustrated/ui/hud_storybook_plate.webp)（`256×128 RGBA`，`4.1 KB`，24px 九宮格）→ 2× HiDPI `HiDpiPlate` 接線 [`ui/hud/hud.gd`](../ui/hud/hud.gd)（保留 `_plate.get_rect()` 契約 100% 不變）。
  3. [`assets/illustrated/vfx/flagship_combat_vfx.webp`](../assets/illustrated/vfx/flagship_combat_vfx.webp)（`512×512 RGBA`，`126.7 KB`，2×2）→ 接線 [`game/combat/swing_trail.gd`](../game/combat/swing_trail.gd) 與 [`ui/hud/technique_brush.gd`](../ui/hud/technique_brush.gd)。
  4. [`assets/illustrated/ui/trophy_medallions.webp`](../assets/illustrated/ui/trophy_medallions.webp)（`512×256 RGBA`，`57.6 KB`，4×2）→ 接線 [`ui/illustrated/flagship_art.gd`](../ui/illustrated/flagship_art.gd)、[`ui/hud/achievement_toast.gd`](../ui/hud/achievement_toast.gd) 與 [`ui/characters/journey_panel.gd`](../ui/characters/journey_panel.gd)。
  - **OpenGL 監證與終極細節零瑕疵打磨**：以 `FlagshipArt.retain_for(node, path)`＋`draw_texture_rect_region()`＋線性過濾＋`mipmaps/generate=false` 根治 `_draw()` 貼圖白塊與零結束外洩；修復英文營地 [`game/camp/camp_waystation.gd`](../game/camp/camp_waystation.gd) `Continue Quest` 與 `1-5 Crow Woods` 重疊、日文營地 [`game/camp/camp.gd`](../game/camp/camp.gd) `ごきげん` 貼近數值條、[`store/preview/build_preview_video.py`](../store/preview/build_preview_video.py) 預告片結尾卡透明畫框合成黑條，以及 [`.github/workflows/ios-testflight.yml`](../.github/workflows/ios-testflight.yml)（同步 `export/ci/ios-testflight.yml`）中 `preflight_mobile.py` 與 `fonttools` 執行順序問題，更新 [`export/LAUNCH_RUNBOOK.md`](../export/LAUNCH_RUNBOOK.md) 與 [`.github/workflows/ci-quality-gate.yml`](../.github/workflows/ci-quality-gate.yml) 為 7 閘門 `v1.1.0`。
- **完整實測驗證證據（全數於 `v1.1.0` 最終修改後實跑通過）**：
  - `tools/run_tests.sh`（Godot `4.7.2-stable`）：**`1,341 / 1,341 PASS`**（`0 failed, 0 broken files, 0 script errors`）；`node --test tests/web/*.test.cjs`：**`32 / 32 PASS`**。
  - 實際匯出手機 PCK 與專案外獨立讀回（`verify_packed_game.gd` + `ART04_PCK_OK`）：**Android `76.47 MiB`（`80,184,464 B`）／iOS `76.47 MiB`（`80,184,512 B`）< `80 MiB`**（`+3.53 MiB` 餘裕），雙平台通過 **`PACK_OK`** 與 **`ART04_PCK_OK`**。
  - 新建實機 `v1.1.0` Android 16 KB 建置驗證（[`android-16k-verification.json`](validation/dual-ai-foundation/android-16k-verification.json)）：`doggyknight-debug.apk`（`129.46 MiB`）與 Gradle `doggyknight-release.aab`（`124.14 MiB`，單 ABI `arm64-v8a` 預估 **`99.43 MiB < 200 MiB`**），通過 `zipalign -c -P 16`、`check_16k.py`（`LOAD align 16384 -> OK`）與 `jarsigner -verify`（臨時金鑰與產物已立即銷毀）。
  - `preflight_mobile.py`：**PREFLIGHT PASS（7/7 全綠）**，三語鍵 **`1,728 / 1,728`**（0 缺字），5 大 live SDK 旗標皆為 `false`；全部 5 張 OpenGL 審計圖、15 張 `1080×1920` 宣傳卡與 16.0s 預告片（`2.89 MiB`）目視驗收零瑕疵。既有 Godot 結束時殘留資源警告維持原狀。
- **誠實完成度與剩餘外部關卡（詳見 [`docs/IMPOSSIBLE.md`](IMPOSSIBLE.md)）**：倉儲內所有可驗證之工程／手繪美術／三語排版／音效／手把／16 KB 實機建置／CI／商店門面已達 **100%**；以「App Store 最佳遊戲」整體計為 **~84%**，剩餘 **~16%** 全屬本雲端沙盒無法偽造之外部硬體與真人關卡（F1 實機 iPhone TestFlight QA、F2 `G1` 6–8 人盲測、F4 軟發售 StoreKit 2 沙盒與 5 大 SDK 正式開啟、F5 軟發售 D1–D7 留存與遞交蘋果編輯自薦信）。

## 2026-12-12 · 1.0.0-rc18 · 未發布

rc18 沿用 rc17 的首兩關。按圖案邊界切出角色，保留原本的大小和站位。招式提示獨立一行，地面預警穿過按鈕時只淡化交疊的介面。1-4 的稻草人分批接近，隊長招式保留。三輪調整後，法師種子 7 可以無傷通過，未達每案至少受傷 8 點的 C3 門檻。

既有公開站仍為獨立的 rc21。rc17、rc18 均未上線。未移除任何線上內容，未壓縮圖鑑。第四章字幕保持原位，仍待擁有人追認。

## 2026-12-12 · 1.0.0-rc16 · [草稿 PR #67](https://github.com/QuantumPrediction/DoggyKnight/pull/67)

由 PR #66 的 7346a3a 開出 int/first-minute-impact，程式及驗收工具 953a32d。開場 4 頁，控制時間 11.0 秒。1-1 擊倒 76 隻，兩張升級卡相隔至少 27.97 秒。路線移到 1-2。首訪回條僅供離線複製，公開站未發布此版。Godot 1,325 項、Web 31 項通過。[驗收紀錄](validation/first-minute/README.md)及[真人試玩套件](validation/first-minute/PLAYTEST_KIT_ZH.md)。章末文字與預警視線仍待修，G1 真人 0 份。

[rc15 整合版記錄](validation/recruitment/README.md)為 70/100，餘 30。rc16 沒有新的真人驗收項目可加分。rc13 的 62 點與 rc15 的 70 點之間欠缺 rc14 的獨立提交，這裡引用上次整合版記錄，並未獨立重算 70 點。

## 首章整合分支補記（2026-12-12）

- rc11 · 8477ad9 · [八位英雄必殺起手、出招與收勢](validation/ultimate-signatures/README.md)，有減少動態版本，手機體感待驗。
- rc12 · cc21e1d · [森林提燈與海崖石盤的四種解法](validation/field-objectives/README.md)，玩家能否自行發現仍待驗。
- rc13 · f99b029 · [第三至六章頭目的走位反制](validation/boss-openings/README.md)，無提示真機操作待驗。
- rc14 · 此分支沒有獨立提交。[7346a3a 的說明](validation/recruitment/README.md)及版本差異顯示從 rc13 直接升至 rc15，不能確認整合站 rc14 的內容已併入。
- rc15 · 7346a3a · [戰報碎片招募與取消、確認、讀檔](validation/recruitment/README.md)，48 組平衡測試屬整合試玩版，本分支的真人留存未驗。

**2026-12-12 · 1.0.0-rc10 · 三職業極限閃避反擊。** 分支 `int/chapter-one-counterplay`，接續 PR #66 的 rc9（13a22e9）。金毛騎士停步迴旋斬、月賢者在落點和施法處同時引爆星印、森林遊俠命中後轉射側敵。九組固定站位驗收、完整回歸 1,299/1,299、Web 25/25、三個遊戲資源包的實際反擊全部通過。新騎士存檔完成六章並在另一程序讀回。公開試玩第 40 版，製作進度由 48 升至 53/100，待完成 47 點。下一項是雙平台 6–8 位首次玩家無提示試玩。[本輪實拍、數據及限制](validation/dodge-counters/README.md)。

**1.0.0-rc9 · 首章首次試玩與手機戰鬥舒適度。** 接續 PR #66 的 rc8（e1d20f6），分支 `int/chapter-one-counterplay`。六種中斷後誤放修正，八位英雄共 32 組必殺／震動回歸，提供獨立的新玩家入口。完整製作進度 48/100，待實體雙平台與 6–8 位首次玩家驗收。[本輪驗證與前後實拍](validation/mobile-comfort/README.md)。

**2026-12-11 · 1.0.0-rc8 · 綠騎士回鞭與盾犬戰報。** 接續 PR #66 的 rc7（95a86e1），分支 `int/chapter-one-counterplay`。第二章實際藤尖、傷害及回鞭落空硬直共用 Boss 時鐘；首章戰報使用玩家該關的護陣／反擊次數。兩款手機資源包通過讀回，首次玩家與實機仍待驗。 [本輪實拍與驗證](validation/chapel-counterplay/README.md) · [正式版工作進度](status/LAUNCH_PROGRESS_ZH.md)。

**2026-12-11 · 1.0.0-rc7，第一章守橋戰。** 在 rc6（940c17d）上實作盾犬截停真身黑騎士、柴犬／柯基各四張動作原畫與專屬必殺印記、免費角色按碎片缺口顯示關數。1-6 網頁捷徑使用獨立存檔。配對重播中金毛剩餘活力由 88 變為 100。Android／iOS 資源包各 76.09 MiB。下一階段重點為首章實機與陌生玩家無提示測試。 [場景、測試與實拍](validation/bridge-guard/README.md)。

**2026-12-10 · Web playtest 1.0.0-rc6.** Integrated the current default branch (05d783e), battle clarity and performance, adaptive mobile aiming and shield counters. The Web exporter now uses the configured launcher artwork. Godot read the exported 36 rooms, the Web transport suite passed 22/22 and the browser compiled the engine and verified the six-chapter payload. [Play](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Shield timing evidence](validation/counter-window/README.md).

**2026-12-10 · Local follow-up on `int/mobile-aim-review`, parent `e9474ec`.** Borrowed-shield counters now show approach/stop guidance at actual normal attack range, and Dawn Knight’s empowered normal beam spends the guard charge on contact. 1,280 regressions passed. Both mobile packs read back successfully at 75.00 MiB. Two new-profile knight replays cleared 1-3, first counters at 29.73 and 31.22 seconds. Four matched OpenGL pairs isolate the HUD. Local commit only. Next evidence: observe whether new players release the stick at the indicated range on physical devices. [Validation and before/after images](validation/counter-window/README.md).

**2026-12-10 · Local integration candidate `int/mobile-aim-review` from `art/battle-clarity@042d86a`.** Directed ranged ultimates, adaptive thumb timing and the 500 MiB internal budget were rebuilt after the previous unpushed workspace was lost. Earlier unpushed Boss/art changes are outside this reconstruction. Nine gestures, 216 input replays, five main sweeps 24/60 → 60/60, 1,276 passing regressions, two packed readbacks at 75.00 MiB. No physical-device playtest or signed build. The preceding public push was blocked by approval review and no publication is recorded for this candidate. Next: observe first-time Chapter 1 players and compare Boss casts on physical devices. [Product review, controls and screenshots](validation/thumb-aim/REVIEW_ZH.md).

Updated: 2026-12-07 (Hong Kong). Version: **`1.0.0-rc5` Global Launch Release Candidate (MERGED on default branch `claude/sleepy-hawking-8cvkvl` — Sprints 1–13 + PR #55–#62 unified, 0 open stacked PRs)**.

On default branch **`claude/sleepy-hawking-8cvkvl`** ([PR #54 — MERGED `67e5dbf`](https://github.com/QuantumPrediction/DoggyKnight/pull/54)), integrating `codex/mobile-phase2` (`184099b` / #53), ChatGPT Art Order 01 (#55), `codex/portrait-playfeel` (#56 / v30), `codex/storybook-fieldcraft` (#57 / v31), `codex/illuminated-bestiary` (#58 / v32), `codex/camp-games-workshop` (#59 / v33, `3a6f9e7`), ChatGPT Art Order 02 Complete (#60 `35bae80` + #61 `1640558`), ChatGPT Art Order 03 Complete (#62 `00380d3`), and Antigravity Sprints 1–13 (`1c410c8`). All 32 superseded stacked PRs (`#24`–`#53`, `#55`, `#58`; `#23` auto-merged) were closed per owner authorization, ending the stacked-PR chain cleanly (`0` open PRs). [Dual-AI Protocol](collab/DUAL_AI_PROTOCOL.md) · [ASGA Playbook](collab/ASGA_PLAYBOOK.md) · [Art Order 03 (Accepted)](collab/ART_ORDER_03_STORY_AND_HEROES.md) · [Art Order 02 (Completed)](collab/ART_ORDER_02_HIT_GAME_LAUNCH.md) · [Localization Order 01 (Completed)](collab/I18N_ORDER_01_EN_JA.md) · [Launch Runbook](../export/LAUNCH_RUNBOOK.md) · [Preflight Audit](../export/preflight_mobile.py) · [Store Pack](../store/README.md) · [OpenGL Audit](validation/dual-ai-foundation/README.md) · [整合進度](status/LINE_INT.md).

- **Integrated ChatGPT PRs (#55–#62) — Live OpenGL Audited & Accepted (PASS):** All 8 ChatGPT art/gameplay PRs unified with zero conflicts (Art Order 01 #55, v30–v33 #56–#59, Art Order 02 Part 1 #60 & Part 2 #61, and Art Order 03 #62).

On `claude/sleepy-hawking-8cvkvl`:

Implemented:
- **Sprints 1–12 Complete (`v1.0.0-rc4`):** Dual-AI studio protocol, ASGA governance, visual/UI/economy/WAV/i18n/ASO/runbook foundations, 36-room `ArenaProp` + fountains, `LocaleService`, `NativeStoreBridge` (12/12 SKUs fail-closed), `RewardedAdService` VIP perks, `RetentionRewards`, `KnightPass`, `WardrobeService` + `skins_art.json` portraits & deterministic combat auras, `CutIn` solo vs. Boss Round Table climax fix, Apple 3.1.1 Forge Odds & ATT/GDPR Privacy Settings, pure dog-kingdom story lore closure, 12-SKU price sync + `$1.99` starter & Royal Forge rebalance + 30-day `MonthlyBlessing`, `ControlsConfig` (Left-Handed HUD + Double-Tap Ultimate), Universal Active Quick-Dash & Perfect Dodge Counter (`DashControl`), All-4-Companion Round Table Rally (`CompanionSpacing.publish_fallback_rally`), Weekly Mutated Endless Trials (`EndlessSeason`: 4 mutators + `W5/10/20/30/50` chests), print-grade `360×480` Victory Share Card PNG (`export_share_card_live`), PR #62 (`ART_ORDER_03`) live acceptance (`13` repainted story slots + fluffy Samoyed paws + `lancelot_shiba.webp` & `tristan_corgi.webp`), and `-5.12 MiB` real mobile PCK diet (`79.92 MiB -> 74.80 MiB`).
- **Sprint 13 — Wave 2 Finale: True Playable Multi-Breed Round Table Heroes, Interactive Excalibur Pull & Direct Title Pass Shortcut (`v1.0.0-rc5` · Real PCK `74.83 MiB < 80 MiB` · `1,612` Trilingual Keys · `64` OpenGL Frames · `1,271 / 1,271 PASS`):**
  - **S13-1 True Playable Multi-Breed Round Table Heroes (`core/round_table_heroes.gd`, `ui/illustrated/{actor_skin,worn_gear}.gd`, `game/actors/player/player.gd`, `game/flow/{level_session,flow_main}.gd`, `ui/hud/{hud,cut_in}.gd`, `ui/screens/{class_select,results,title}.gd`, `ui/characters/journey_panel.gd`):** Upgraded `Sir Lancelot` (Shiba Inu Silver-Lance Knight: Ch.2 free / `180 Gems` early, `+12%` move speed, `+28%` extended silver-lance reach + piercing corridor hitting rear aligned enemies) and `Sir Tristan` (Corgi Harp Bard Knight: Ch.4 free / `240 Gems` early, `+4%` speed, `-10%` attack CD, Sea-Breeze Ballad `+10` Vigor ultimate heal) into genuinely playable Story & Endless heroes persisted in `user://round_table_heroes.cfg` while keeping `Characters.IDS.size() == 6` and save schema v13 100% untouched. `ActorSkin` renders painted `party_sheet.png` Rows 1 & 2 sprites in combat; `LevelSession` suppresses duplicate AI companion copies; HUD, solo `CutIn`, `360×480` Victory Share Card PNG, `HeroClassSelect` `RoundTableBar` (auto-hiding Goldie Wardrobe chips when a Round Table breed is picked), and `JourneyPanel` deploy/unlock buttons all reflect the active breed seamlessly.
  - **S13-2 Interactive 15-Second Excalibur Sword-in-the-Stone Pull (`ui/screens/excalibur_pull.gd`, `game/flow/flow_main.gd`):** Added tactile hold/tap prologue ritual (`ExcaliburPullOverlay` with rising sword medallion gauge, golden glow ring, `Haptics.play(&"light"/"heavy")`, and zero-softlock `SkipPullButton`), auto-wired after Chapter 1 `prologue` on live graphical displays (auto-bypassed in headless runners to keep deterministic suites fast).
  - **S13-3 Direct Title-Screen Knight's Pass Shortcut (`ui/screens/title.gd`):** Added 3-button `CommerceRow` (`ShopButton`, golden-badged `PassShortcutButton` landing directly on `JourneyPanel` `"pass"` tab, `SettingsButton`) sized cleanly at `Vector2(44, 26)` / `7pt` for unclipped `360×640` rendering (`title_pass_shortcut_360x640.png`).
  - **Verification:** Added 17 trilingual strings + updated 2 (`1,201` strings + `411` story = **`1,612 / 1,612` keys**, rebuilt Noto CJK fonts to `2,204` code points, **0 missing glyphs** across `StorySans.otf`, `StorySerif.otf`, and `Cubic_11.ttf`), bumped `project.godot` & `export/LAUNCH_RUNBOOK.md` to **`1.0.0-rc5`**, visually audited **64 live OpenGL Xvfb frames** (`title_pass_shortcut_360x640.png`, `class_select_lancelot_shiba_360x640.png`, `combat_lancelot_shiba_360x640.png`, `combat_tristan_corgi_360x640.png`, `excalibur_pull_65pct_360x640.png`, `victory_share_card_lancelot_360x480.png`, plus refreshed `journey_round_table_heroes_360x640.png`), verified real exported mobile PCKs (**Android AAB `74.8255 MiB` / iOS `74.8256 MiB < 80 MiB`**, `+5.17 MiB` headroom), passed `/usr/bin/python3 export/preflight_mobile.py` (**PREFLIGHT PASS, 6/6 gates**), and official **`TEST_TIMEOUT=900 bash tools/run_tests.sh`: 1,271 / 1,271 PASS** (`0 failed, 0 broken files`, exit code `0`, 0 script errors). Known Godot exit resource warnings persist.
- **Launch Ops Verification & Store Console Kit (`claude/sleepy-hawking-8cvkvl`):**
  - **Real Android APK + Gradle Release AAB 16 KB Build Verified (`docs/validation/dual-ai-foundation/android-16k-verification.json`):** Installed Godot `4.7.2-stable` export templates and built real `doggyknight-debug.apk` (**`127.81 MiB`**) and Gradle `doggyknight-release.aab` (**`122.50 MiB`**, estimated single-ABI `arm64-v8a` Play download **`97.79 MiB < 200 MiB`**; ephemeral `/tmp` test keystore immediately deleted, zero secrets/binaries committed). Verified `minSdkVersion=24`, `targetSdkVersion=36`, **only `android.permission.VIBRATE`**, **`zipalign -c -P 16` PASS**, **`check_16k.py` PASS** (`arm64-v8a` `libc++_shared.so` & `libgodot_android.so` both `LOAD align 16384 -> OK`), and **`jarsigner -verify` PASS (`jar verified.`)**.
  - **iOS TestFlight CI Installed (`.github/workflows/ios-testflight.yml`, synced with `export/ci/ios-testflight.yml`):** Manual `workflow_dispatch` workflow with fail-fast Apple Secrets check, 6-gate `preflight_mobile.py` (with `--allow-live-sdk` release-branch toggle), dynamic `short_version`/`bundle_identifier` injection, automatic Xcode selection, and `upload_to_testflight` dry-run option (zero hardcoded secrets).
  - **Store Console Ready Kit (`store/`):** Upgraded `store/privacy_policy_zh-Hant.md` to full Commercial v1.0 parity, added `store/privacy_policy_ja.md`, created zero-dependency trilingual static HTTPS privacy site [`store/privacy/index.html`](../store/privacy/index.html) (`#zh-Hant`/`#en`/`#ja`, `.gdignore` = `+0.00 MiB` PCK), cleared stale `"尚待開放"` from `UI_SHOP_AD_FREE_DETAIL` (Apple Guideline 2.1 clean), added SSOT 12-SKU generator [`store/generate_sku_pack.py`](../store/generate_sku_pack.py) producing [`store/console/skus_google_play.csv`](../store/console/skus_google_play.csv) & [`store/console/skus_app_store.json`](../store/console/skus_app_store.json), and upgraded [`export/preflight_mobile.py`](../export/preflight_mobile.py) to **6/6 PASS** (`test_project_settings` + `test_export_presets` + `mobile` 111/111 PASS).

Next concrete steps (All Repo-Side Engineering, Build Verification & Store Console Kits Complete — Only External Owner Account Actions Remain):
1. Replace the placeholder support email in `store/privacy/index.html` and host `store/privacy/` on a public HTTPS URL (e.g., GitHub Pages / Cloudflare Pages); upload the 18 trilingual promo images and import `store/console/skus_google_play.csv` / `store/console/skus_app_store.json` into Google Play Console & App Store Connect (13+ General Audience).
2. Configure GitHub Actions Secrets (`APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64`) and real Android upload keystore; on the final release branch, flip the 4 live SDK flags per [`export/LAUNCH_RUNBOOK.md`](../export/LAUNCH_RUNBOOK.md) Step 3, export signed AAB & trigger `iOS TestFlight`, and run physical-device QA. All 4 live SDK flags remain strictly `false` on `claude/sleepy-hawking-8cvkvl`.

## Previous: Phase 2 shop candidate

On `codex/mobile-phase2`, based on Phase 1 head `29abb217f0f80c9613ee17276719a7e2b7e0bb4d` (draft #52). The owner explicitly asked to continue on 2026-12-04. The public v28 file diagnostic now passes; WebGL 2 rendering and physical-device checks remain open. [Continuation contract](requests/20261204-INT-mobile-phase2.md).

Implemented: schema v13, 12 products, guarded persistent mock purchases, visible Shop/Settings restore, post-victory starter invitation with a 60-second gameplay floor, ten actual-room fund milestones, late-claim recovery, cancellation/failure handling and original outfitter art. [24 improvements and evidence](validation/mobile-phase2/README.md). Full game **1,187/1,187**, mobile **56/56**, web **21/21**, 112 shop layout states and packed commerce/campaign checks passed. The public v29 hash/Wasm check passed; shutdown resource warnings remain. [Checks](validation/mobile-phase2/checks.json) · [Release](validation/mobile-phase2/release.json).

[Draft #53](https://github.com/QuantumPrediction/DoggyKnight/pull/53) contains implementation `b65c957c7fb64d63ddcaf1eee08c00eb50b70d55` (tree `fe47465c76beb4109036f8762a4993925bf427cb`). Public **v29** deployed from Site source `c2e0765b857c1519d40fb860b5fa87872050b7c3`. [Independent shop test](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?visit=shop).

End at a Phase 2 review candidate. Do not proceed to Phase 3, merge, activate real purchases or claim native/store readiness. Next gate: rendered shop/selector/combat, durable browser reload and physical phone controls, then Phase 2 review. Existing source/art/draft-PR publication authorization persists.

## Previous: Phase 1 characters and permanent progression

[Draft #52](https://github.com/QuantumPrediction/DoggyKnight/pull/52) contains implementation `a7d203529169dfbf77f95673537c69ff45fd4d60` (tree `92ff01c656dfb55dc9817ed3dd53ce46545ab75f`). Public **v28** deployed successfully from Site source `969b1f82759879483cec4e12b61d9d19a325d6b5`. [Normal game](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Isolated roster visit](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?visit=roster) · [Release receipt](validation/mobile-phase1/release.json). The final public-browser handoff could not complete because the execution/browser environment disconnected; the earlier local diagnostic is not a final public rendering check. Resume from the remote `codex/mobile-phase1` branch.

The owner approved the Phase 1 proposal and requested gradual replay motivation. `codex/mobile-phase1` implements v12 save migration, six character identities, earned unlocks, bounded daily trials, three new combat mechanics, independent presets, permanent shards/mastery and a Journey page. [24 new player-facing improvements and progression rules](validation/mobile-phase1/README.md). This continues plan commit `bd57d8fd9417e0f75ddac1a524a51551675b52e9` and draft #51; the previous 27 improvements are not recounted.

The final implementation passed **1,160/1,160 game tests**, **29/29 focused mobile tests** and **20/20 web tests**. The 24 selector bounds states, packed six-character/nine-artwork check, real disk roundtrip and all six chapters/36 rooms pass. Publication provenance is recorded in `validation/mobile-phase1/release.json`. Cloud browser file hashes and WebAssembly compilation passed, but gameplay cannot render because this browser lacks WebGL 2. No new rendered game frames or real mobile-device verification. Existing shutdown resource warnings remain.

**Phase 2 has not started.** No SDK, payment, forced advertising, store activation or merge. Normal saves unlock only Golden Knight initially; existing players keep three classes. The isolated `?visit=roster` visit provides demonstration currency and trial authorization without changing a normal save. Continue with rendered browser/device review and actual browser reload verification, then confirm Phase 1 before the shop phase.

## Camp craft and workshop navigation — 27 upgrades

[Draft #51](https://github.com/QuantumPrediction/DoggyKnight/pull/51), `codex/knight-craft-pass`, continues draft #50 at `b37be37cac62076b5ec634d8ab0c4e794babe0c2`. Six original painted props replace the remaining active-game blocks in three camp activities. Their shared header shows real seconds, next-star targets and pause; touch, keyboard and simulated controller paths share the existing mechanics. The workshop adds slot shelves, return position, contained focus, safe confirmation and actual wallet receipts. [27 implemented changes](validation/knight-craft-pass/README.md) · [Cross-game scope](validation/knight-craft-pass/surfaces.md)

Godot **1,131/1,131**, web **20/20**. Across the v25 and candidate shipped packs, **30/30 formal camp outcomes match**, all returns work and result controls have zero measured overflow. Six real Window input cases in the delivered pack pass at 360×640 and 390×844 with a simulated notch. All 14 registered scenes and 36 rooms load. [Checks](validation/knight-craft-pass/checks.json) · [Pack fingerprints](validation/knight-craft-pass/candidate-pack.json)

This session has no new rendered game frames: X11 could not create a display socket, the preview lacks WebGL 2 and subsequent CUA binding timed out. The site labels its camp screenshots as earlier-version evidence. The new art was inspected separately; in-game visual composition and physical devices still need review. Existing shutdown resource warnings remain. Next: capture these same six camp cases and test workshop focus with a real controller in a rendering-capable environment. No Windows download was produced. Public web **v27** is deployed from Site source `bced546be7b78c28fdfdb4ead5cf98af365bb4b7`; the verified implementation is `b39f9a95fdffacd41b6612998e2386231c30ef1a`. [Play](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Release receipt](validation/knight-craft-pass/release.json)

## Previous: the knight's travel desk and the road home

[Draft #50](https://github.com/QuantumPrediction/DoggyKnight/pull/50) builds on draft #49 at `fe4fa1da1603e55fa3f637e5178fda3f21b927b1`. Implementation `463d4a40acff79d135303ce49047f06e207a24f0`, tree `643156f8101ab108e214efe7d6317e59460ef991`. Public web v25 was built from `f3e96a6c5cb034d98b6270f355bf28468f7fde6c`. The pause menu now identifies the current room and usable actions. Players can see both scarecrow attacks with the sound off, compare the real hard-mode stakes, practise endless waves with any class and pause the credits to read the licenses. Both versions of the six-chapter journal now illustrate every opening enemy. [28 player-facing changes and paired frames](validation/knight-chronicle/README.md) · [Play an endless trial](https://doggy-knight-playtest.quantumprediction.chatgpt.site/trials/)

On Linux at 360×640 and 390×844, opening wave four with three waves cleared retains the trophy at three. Agreement with the saved record went from 38/58 to 58/58. All 58 wave events, twelve defeat reports and twelve save fingerprints matched v24. Across 72 journal pages, correct portraits went from 110/132 to 132/132. Returning from the attack guide holds the battle clock at 1.750 seconds. Cancelling an archer departure now returns the workshop and saved mage to the same class. Three practice visits preserve a real 4,233-byte chapter-six save. Godot 1,114/1,114, web 20/20, and 10/10 navigation checks on the packaged HTML. Shutdown resource warnings persist. [Build and tests](validation/knight-chronicle/checks.json) · [Four native views](https://doggy-knight-playtest.quantumprediction.chatgpt.site/fieldbook/#travel-desk)

The next independent visual comparison is the three background portraits behind the wake-the-knights results card. Observe how much they compete with the score as the result appears. Physical phone readability, controller and haptic use, listening, Windows, long runs, retention and independent quality review remain open. Target players in the recorded trial remain at zero. The working assessment remains 6–6.5/10.

## From the wheat field to the first camp

The campaign now shows the actual snacks earned on victory, what came from the field and from clearing, what remains after spending, and exactly where the next button goes. Real boss loot distinguishes new items, duplicates and capped currencies. Cards preview the player's next rank, evolution ingredients and post-choice vigor; chapter three shows the Lady of the Lake at her own encounter. All twelve camp stops identify their chapter, next destination, balances and usable activities. The recovery page tells the player what reviving or restarting will do, including a return to the checkpoint wallet. Class selection keeps focus inside the picker and the prologue accepts page-by-page keyboard input. [31 player-facing changes and paired evidence](validation/campaign-fieldbook/README.md) · [Three playable departures and five in-game views](https://doggy-knight-playtest.quantumprediction.chatgpt.site/fieldbook/)

[Draft #49](https://github.com/QuantumPrediction/DoggyKnight/pull/49) on `codex/campaign-fieldbook` builds on #48 at `01e4bce7909bcb1a639f472a93fd0e9a051856e8`; the tested implementation is `809540c80eda43bc0a7b8e36d57841913a71b12b`, tree `45cee6413de05293dac98f878bb3acd9f2227e3d`. Public web v24 uses site source `24553726f18a14aa52e59dcff9eeb14eef8a549f`. On two portrait viewports, all eight matched story wins kept the old reports and banked saves, 24 camp departures led to the intended rooms and 112 event-effect projections matched actual application. Godot passed 1,107/1,107 and web 19/19. Another complete run while rendering failed three timing assertions; both logs and the known shutdown warnings are retained. The tall screen now needs a swipe to reach the detailed victory footer. [Build and tests](validation/campaign-fieldbook/checks.json) · [Cross-game audit](validation/campaign-fieldbook/surfaces.md)

The next independently testable visual gap is the pause menu: sound, music and vibration change their labels while each pair still uses the same icon. Target players remain at zero. Real phones, physical controllers, Windows, listening and external quality reviews remain open. Provisional overall quality remains 6–6.5/10.

## An illustrated permanent training manual

On `codex/illustrated-training-manual`, based on draft #47 at `78473a0a6e070f646844751a0c88f97db5858710`, the title and campaign camps share a five-discipline field manual. Purchases show the true balance, current and next effect, shortfall and rank. A failed save keeps the old wallet and rank and can be retried. The training visit has its own temporary 25 snacks. [Play the visit](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?visit=training) · [Native comparison and reproduction](validation/training-manual/README.md)

The shipped pack passes 1,082/1,082 game tests and 18/18 web tests. Across 260 native rendered purchase frames both the saved balance and every pixel outside the selected emblem matched the settled state. The current browser supports the gallery fallback. Linux exit-resource warnings remain. [v23 build and frame fingerprints](validation/training-manual/checks.json)

New observations cover 14 registered interfaces, six chapters, 36 room definitions and three camp games. Four fresh first-chapter runs produced eight result screens in which earned snacks were credited correctly and omitted from the report. On the short display even the gold and next-stop footer initially require scrolling. The next bounded candidate is to show actual earnings, including the already-counted clear bonus, in the first view. The target-player count is still zero. The overall working assessment is 6–6.5/10 pending independent review and device play. [First-chapter ledger and viewport evidence](validation/training-manual/surfaces.md)

## A keepsake from each camp game

The royal scroll, the knights’ wake-up game and the jumping fish now each end with an illustrated keepsake, the player's score and the rewards actually banked. The return button stays in place throughout the reveal and restores focus to the camp game. Goldie and the piled fish remain visible as he celebrates. Each activity also has an independent browser visit through the real camp. The visit uses in-memory progress and can return to the normal camp menu. [Try the three camp games](https://doggy-knight-playtest.quantumprediction.chatgpt.site/camp/#pastimes)

[Draft #47](https://github.com/QuantumPrediction/DoggyKnight/pull/47) on `codex/fireside-keepsakes` builds on [draft #46](https://github.com/QuantumPrediction/DoggyKnight/pull/46) at `69fba46119b2f3cbed07c9a0611af6f1957f0ded`. On two portrait sizes the published game data matched 30/30 formal outcomes and six in-play captures against v20. Successful returns rose from 6 to 30, restored menu focus from 0 to 30. Result-card overflows fell from 16 to zero. In 606 consecutive result frames the final card and button stayed fixed. The wake game still has three background heads behind its result card. Godot 1,079/1,079 and web 17/17 passed. Exit resource warnings remain. The final v22 site source is `d42cadb04fc8adf07159a12f9017b44355548798`. Direct input in v21 exposed a wrong scroll label after fishing. The packed activity names now match the game before and after returning at all 12 camps, up from six. The public file check compiled the engine and verified all six chapters. On the WebGL 2 fallback, the gallery displays all three native 360×640 captures. [Paired screenshots, failed candidates and fingerprints](validation/camp-keepsakes/README.md)

Across the 14 registered player-facing scenes, permanent training is the next demonstrated problem. Five purchases and Back cannot receive keyboard focus. On the title path a confirmation can open the journal behind the training panel. Mouse purchasing correctly spent 10 snacks once and raised attack by 8%. Fix modal navigation and return focus with the existing economy as the control. Target players remain at zero. Windows, real phones and controllers, listening, long sessions and market response still need independent review. The provisional overall assessment remains 6–6.5/10. [Cross-game review and training observations](validation/camp-keepsakes/surface-audit.md)

## Morgana's mirror and moon

Branch `codex/morgana-spell-signs` continues [draft #45](https://github.com/QuantumPrediction/DoggyKnight/pull/45) at `d40b71cc55f90d820859328180298cbfe047c2e1`. Two original painted seals and short Traditional Chinese instructions share the boss name row. The tower's real phase decision now distinguishes a one-hit mirror from a sweeping beam at the start of the shift. In the staged third-chapter fight, each signal precedes its distinct floor shape by 72 physics ticks (1.2 seconds). The ordinary boss entrance banner can still briefly cover Morgana. [Watch both actual attacks](https://doggy-knight-playtest.quantumprediction.chatgpt.site/chapters/?chapter=3&room=6#spells)

Eight matched encounters across two Linux sizes gave 2,910 byte-identical physics samples between the two shipped packs. The early layout clipped its caption, and the first recording accidentally left a card in front of the fight. Both failures are indexed. All eight final encounters assert that no menu covers combat. Godot passed 1,076/1,076 and the web suite 16/16. Native shutdown warnings persist. Three camp minigames still strand keyboard and simulated controller users at the result; next, add a focused return action and restore the launching menu item. Target players remain at zero and the overall estimate stays at 6–6.5/10. [Receipts, images and next step](validation/morgana-spells/README.md)

[Draft #46](https://github.com/QuantumPrediction/DoggyKnight/pull/46) contains verified implementation `338b8611424e20bf7994333195962a5a5eaed0bd`, tree `b306537c01bc7ac6426cfc684037d864d38079b1`. Public trial v20 uses site source `1f018dc79303d61b5884188f2acb131a7bdfb2b3`. Both 360×640 takes played in Chromium. The public engine compiled and the six-chapter PCK verified. This browser lacks WebGL 2 and opened the illustrated fallback. The game captures are from native Linux using that same PCK.

## Six-chapter travel journal

The title and gallery now use the campaign's actual chapter names. Each of the 36 locations keeps the whole painting in proportion, with a new enamel chapter seal, six landscape thumbnails and the real ordinary first-wave enemy roster. The old gallery showed the chapter boss even at locations where the ordinary opening wave had only scarecrows or crabs. The last dragon encounter now shows both dragons. Opening the journal from a locked chapter preserves the adventure gate. The system Back button closes the journal and restores focus to its title button.

The control is [draft #44](https://github.com/QuantumPrediction/DoggyKnight/pull/44) at `5bfc23adcd7de1d8e23b8bd124c62e4de2eca786`. Linux/X11 and the exported PCK matched on 48 chapter choices, 288 location visits and eight real departures across four save states and two screen sizes. Godot passed 1,072/1,072 and the web suite 15/15. The lightweight illustrated web journal uses names, first waves and art regions verified against the actual exported game. The next candidate is Morgana's transition banner; two different moves currently show identical text. Native shutdown warnings remain, as do the unverified hardware, player and market gates. Provisional quality remains 6–6.5/10. [Comparison, frames and remaining evidence](validation/chapter-journal/README.md)

Public trial v19 runs Site source `a01d41259eb2e19196a428c319afb99ffd9c9323`. Each of the 36 public pages displayed its correct selected location and eventually decoded every visible image. Chromium compiled the public engine and validated the PCK. Its missing WebGL 2 path led to the illustrated book. GitHub automatic approval declined an opaque compressed raw log; readable results, failed sample IDs and fingerprints are in the repository. [Browse the six chapters](https://doggy-knight-playtest.quantumprediction.chatgpt.site/chapters/)

## Fireside companions

The companion button opens a visitor book for the people actually present in each of the twelve camps. Seven painted portraits lead to the actors already by the fire. Tristan plays his harp and speaks from his original lines; Morgana casts in silence. The chapter-four web shortcut uses the real camp in an isolated session. [Visit the camp](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?visit=camp) · [Native screenshots](https://doggy-knight-playtest.quantumprediction.chatgpt.site/camp/)

The first exported candidate dropped all eleven visitor lines for Tristan, Gawain and the Lady of the Lake while their animations still played. The corrected release retains the translation IDs. Across two portrait sizes, the shipped pack and the earlier source control matched on 78 actor reactions, 24 entry rectangles and all twelve camp rosters. Fresh and existing save fixtures survived the visit. Godot passed 1,070/1,070, including the camp tests (64/64). Web checks passed 14/14. An intermediate full regression crashed in the camp viewport test. Its unsymbolized stack and binary fingerprint are retained. The final run still reports resources at exit. [Reproduction and known limits](validation/camp-company/README.md) · [Validation](validation/camp-company/checks.json)

Next, reconcile chapter identity on the title and in the gallery. At full unlock the subtitle still refers to chapter six when selecting chapters one through five, and 24 of 36 gallery captions use other names than the campaign. The three minigames' result controls and zero-reward wording also remain open. Target-player feedback and physical-device evidence are still missing. The provisional overall score stays at 6–6.5/10. [Chapter-by-chapter observations](validation/camp-company/chapter-audit.json)

[Draft #44](https://github.com/QuantumPrediction/DoggyKnight/pull/44) contains tested implementation `9281c09111da5f41acf398286ee82211656fe4cb`, tree `c1d1a43a1e730799a0015e6bf4218246119640f9`. Public web v18 runs site source `273e6a9ec7522b2422108721b5fce024ac8dfea1`. Four 360×640 screenshots decoded and the public engine/data check passed. This Chromium session lacks WebGL 2; its gallery fallback worked.

## Endless trial records

On the endless defeat screen, the knight’s trial plaque shows waves cleared, personal best and how this run compares with the record on entry. A run that starts at a best of 41 and clears 43 says it improved by two. Reviving and clearing one more still belongs to the same run and shows a gain of three. Story defeats retain the sleeping knight and their original options. [Trial screenshots](https://doggy-knight-playtest.quantumprediction.chatgpt.site/trials/) · [Matched native runs and retained candidates](validation/endless-record/README.md)

Branch `codex/endless-trial-record` continues [draft #42](https://github.com/QuantumPrediction/DoggyKnight/pull/42) at `507518dbe882a26c7ca6af5123e5b2d363226c81`. The new audit covers all twelve chapter camps and all three camp minigame results. The companion menu returned the same placeholder twelve times despite working in-world conversations. Keyboard Enter and a simulated controller A press did not dismiss any of the three minigame results, while touch worked on all three. Next, connect the camp companion menu to the cast present at each stop. Target-player count remains zero, with an independent overall score pending. Provisional estimate remains 6–6.5/10. [Camp and minigame audit](validation/endless-record/surfaces.md)

The full Godot regression passed 1,067/1,067 and web tests passed 13/13. Nine states on two Linux viewport sizes produced 18 paired comparisons, with both story controls pixel-identical. The full suite still reports exit leaks. [Test and build receipt](validation/endless-record/checks.json)

[Draft #43](https://github.com/QuantumPrediction/DoggyKnight/pull/43) contains tested implementation `e2c8b5c418d9986e69e23d854f30f73ea00ae8fa`, tree `969da9a6e7cee77686c9946c14305044e6b4982e`. Public playtest v17 runs site source `feff3fb4cd68c5fe52f7cc51ffd3c682ec5ae602`. On the published gallery Chromium decoded all five 360×640 frames. The public engine compiled and the six-chapter data passed the file check. The browser reported WebGL 2 unavailable for live gameplay.

## Two live fittings in the royal armory

The workshop now puts the current and proposed outfit on adjacent stands. Both use the same battle idle pose. Selecting an owned item, its next forge or the cap updates the worn art, departure statistics, triggered effects and set or element changes together. On the knight’s training sword, the old Lv.5 preview still displayed 10 → 11 attack. The new preview shows 10 → 12 and a 0.500 → 0.480 second attack interval. Buying still awards Lv.1. [Play](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Compare the three native fittings](https://doggy-knight-playtest.quantumprediction.chatgpt.site/armory/)

Based on [draft #41](https://github.com/QuantumPrediction/DoggyKnight/pull/41) at `91095ce46c1471708d05c50d061ae2bf71da1765`. Two viewport sizes, three classes and 60 paired Linux screenshots. The first candidate clipped the top of the figures on six owned-item states. The final layout fits both figures in all 78 measured views. Eighteen rank changes preserved every pixel of the equipped figure while changing the projected figure. There were 46 inaccurate rank-specific stat displays on the control and zero on the candidate. An independent 84-state comparison matched all item, set and resonance effect rows. [Validation, rejected screen and repeat instructions](validation/fitting-room/README.md)

[Draft #42](https://github.com/QuantumPrediction/DoggyKnight/pull/42) publishes implementation `3954870f8103a083d454ee0f02b5bfde9f3bb0c7`, tree `df02cc2a29a9bb602085576b6de2c3cbbb98b03b`. Public playtest v16 uses site source `7c6fc590993fa2d3a137f34d21383b4c403cb23d`. All six gallery images decoded and the public engine and six-chapter data passed the browser hash checks. This Chromium session lacks WebGL 2.

Full Godot regression 1,063/1,063, workshop suite 57/57, browser checks 12/12. The web export loaded the new art and all 36 levels. The full suite still reports exit leaks. [Build receipt](validation/fitting-room/checks.json)

The presentation audit traced 14 registered screens and their subviews. Next, show the actual run wave and record when an endless run ends. The camp companion button and the chapter picker also have reproducible gaps. Real target players remain at zero, and the provisional overall estimate remains 6–6.5/10. [Surface inventory](validation/fitting-room/surfaces.md)

## Three illustrated ultimates

The knight raises a gilded blade, the mage drops a painted star at the chosen enemy, and the archer's five arrows carry their own wind wakes. Each ready button shows the matching seal. The translated skill name stays on one line above the fight. Boss intentions and usable controls retain drawing priority. [Play](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Watch all three native takes](https://doggy-knight-playtest.quantumprediction.chatgpt.site/ultimates/)

This branch starts on [draft #40](https://github.com/QuantumPrediction/DoggyKnight/pull/40) at `085e6ba4cce580be125ef2688136fce91559d957`. Across three matched 360×640 encounters, all 276 combat ticks matched. The initial build shifted experience pickup scatter on two classes. The final particle sequence restores the original pickup positions and collection on every sampled tick. All three final frames also match the control pixel for pixel. At release the enemy arrow contributes 74, 62 and 52 visible pixels near the knight, mage and archer respectively at the measured contrast threshold. The control measured zero in all three cases. Godot passed 1,062/1,062 and browser tests 11/11. Exit warnings persist. [Matched scenes, rejected attempt and repeat instructions](validation/ultimate-art/README.md) · [Eight presentation areas and remaining gaps](validation/ultimate-art/surfaces.md)

[Draft #41](https://github.com/QuantumPrediction/DoggyKnight/pull/41) contains public implementation `d1b3a7c32f737523e0299a5b3b4a93d5f3fa897a`, tree `5826722361dd504a045b31c2cc0fc600fa976874`. Public playtest v15 uses Site source `3d847aa875c0c552028c8355259802ef5fb082af`. Chromium played each 360×640 film to its 2.05-second end and compiled and verified the published six-chapter package. The cloud browser lacks WebGL 2 for normal gameplay. [Release evidence](validation/ultimate-art/checks.json)

Next external check is an unprompted cast under crossing fire on a physical phone, with the first missed warning and device recorded. The next independent visual candidate is the workshop's equipped-versus-preview silhouette at equal scale. Mobile performance and player interpretation are open. Provisional quality remains 6–6.5/10.

## Hearing the first chapter's two committed attacks

`codex/committed-attack-audio` continues [draft #39](https://github.com/QuantumPrediction/DoggyKnight/pull/39) at `efc3d34896c022e86fe027367204874c75aa269e`, tree `b583a636f857854a816fdfc1916fa2e76f44aa8e`. A nearby committed scarecrow sweep now has two dry wood contacts. An archer's drawn string sounds when its lane stops tracking. Their separate voices survive a busy effects pool. Players can practise both from pause or listen on the web. [Play](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Hear the two cues](https://doggy-knight-playtest.quantumprediction.chatgpt.site/music/#combat) · [Native guide at 360×640](validation/attack-sounds/guide.png)

Paired 1-4 cautious seed19 runs matched complete reports, all 15,989 observed ticks and attack traces. The candidate started 201 sweep and 33 bow sounds, with 31 ticks to the swing damage test and 23 to arrow launch for audible attacks that resolved. Marksman cleared 1-4 and later reached the simulation cap. Outrider still went down three times. Both cues’ strongest 50 ms clear the full-pressure field score folded to mono in the measured 300–4,000 Hz band. Their opening 50 ms can fall below the music. A hard exit 30 ms into a playing effect can list its WAV under either build. [Replay, mix measurements, tests and exit cases](validation/attack-sounds/README.md)

[Draft #40](https://github.com/QuantumPrediction/DoggyKnight/pull/40) contains the tested implementation `01bcce97ede95810df82a5e746a6cfb0686d2b9c`, tree `bc8dc736c6ddb3283c7630cb650fec586050e335`. Public playtest v14 uses Site source `616ee9fdba9ab34b7cfc2676695dd6d1dfff677a`. Godot passed 1,059/1,059 and the browser tests passed 10/10. Both public WAVs played to their ends in Chromium. The public file check compiled the engine and verified the six-chapter data. This browser lacks WebGL 2 for normal gameplay. The native Linux capture used pointer input. [Checks and retained first-run failures](validation/attack-sounds/checks.json)

Next, use the first unprompted round to capture the first missed or confused cue on a physical phone speaker and on headphones. The recorded Outrider tick window 11206–11265 contains seven starts in one second for a later repeat. Target-player and physical listening evidence are still at zero. Provisional quality remains 6–6.5/10.

## Six chapter scores and readable upgrade choices

On `codex/chapter-scores-and-upgrade-cards`, based on [draft #38](https://github.com/QuantumPrediction/DoggyKnight/pull/38) at `04da56b0eed2b94a520d2576162c96c0aa25af85`, each chapter now has an independent exploration score and a boss score. Twelve 32-bar compositions use recorded chamber instruments, with twelve sample-aligned adaptive layers. A shared mixer start fixed a persistent 56–92 ms offset found in 3/48 controlled launches, down to 0/48 with identical audio and 0/12 on the new masters. All 24 Oggs were independently rebuilt byte-for-byte and every shipped Web packet matched its source. [Listen to the full scores](https://doggy-knight-playtest.quantumprediction.chatgpt.site/music/) · [Score list, measurements and playback evidence](validation/chapter-score/README.md)

[Draft #39](https://github.com/QuantumPrediction/DoggyKnight/pull/39) records the tested game commit `c0b118b50b2b1522f4a091f250f43e38fe8a4613`, tree `9ab1e89db779d624656201c76d6045011a080011`. Web v13 is live from Site source `b481dfba644359e1112c7e02706373463c0f7863`. Godot 1,048/1,048 and web 9/9 passed. A Chromium player actually started all twelve public streams. The engine and six-chapter payload passed the public integrity check. The earlier suite timeout, translation prefix failure and original audio timing failures are recorded. [Web validation](validation/chapter-score/web-validation.json)

The mage's Handshake card now shows every 4, 3 or 2 **landed hits**, including a capped two-rank Merlin pick. The three-choice menu fits two simultaneous synergy hints and preserves the choice hit areas on a notched display. The actual chapter-one frame and the new staged 360×640 frame are linked in the evidence. Next, check whether players can hear the earliest danger cue at full musical pressure on phone speakers and headphones. Target listeners remain at zero and the provisional overall rating stays 6–6.5/10.

## Chapter one played through with ordinary controls

On branch `codex/revive-combat-controls`, based on [draft #37](https://github.com/QuantumPrediction/DoggyKnight/pull/37) at `1b00f40f88bfe50b9eba548f03b9a885cf467563` (tree `0508a35118cc9ae27ca0f3234366f1db211610c4`), a fresh normal mage cleared all six rooms of chapter one with keyboard and pointer. The settled reports gave 13/18 stars. The mage used earned snacks to revive in 1-4 and 1-5. Both times the shield button and tactical panel disappeared for the rest of the room. The ranged crossfire still happened and the keyboard could still call the dog. The Black Knight fell in 38 seconds. [Six room results and original frame hashes](validation/chapter-one-hands-on/checks.json) · [Boss](validation/chapter-one-hands-on/frames/mage-boss-guard.png) · [Chapter clear](validation/chapter-one-hands-on/frames/06-black-knight-result.png)

The confirmed revive now asks the existing HUD for current player and companion states. The two added real-flow regressions failed on #37 and passed on the candidate, including a room without a companion. The candidate passed all 1,046 tests. In a second native session a marksman cleared 1-4 without going down, then paid 47 snacks in 1-5, clicked the restored shield and received 2.7 seconds of displayed protection. The readout also returned. The public v11 file check passed. Its normal entry could not render in this cloud Chromium because WebGL 2 was unavailable. Both play sessions used Linux X11 at 360×640. [Mage after revival](validation/chapter-one-hands-on/frames/mage-ravens-revived.png) · [Marksman after the click](validation/chapter-one-hands-on/frames/archer-ravens-click-guard.png) · [Test summary and exit warnings](validation/chapter-one-hands-on/full-suite-tail.txt)

Next, make the Handshake upgrade card show its real rank-dependent landed-hit interval (4, 3, 2) and fit the full dual-partner text on a 360×640 screen. The fitting-room and campaign observations are in [the integration handoff](status/LINE_INT.md). The game log recorded −1 seconds for both rooms completed after revival. Keep the original failed entries and use the settled in-game reports for this run. Target-player count remains zero. Physical phones, listening, retention and independent review remain open. Provisional quality remains 6–6.5/10.

## Confirmed combat combinations

[Draft #37](https://github.com/QuantumPrediction/DoggyKnight/pull/37) is stacked on #36. Public implementation `7e097c6094aef82c36988ccdb8617d471f4153e9` and local tested snapshot `06b5d50a65e624444671720dd657fb009469ee0c` share tree `e1a83193f8d30d5ce236eca296d4690c5659afd7`. Web playtest version 11 is live, and its public file check passed.

Branch `codex/technique-field-guide` starts at draft #36, `bc73d06d965cadd49f552ec6f53c50cc1a271629`. Successful extra lightning hops, star discharges and echo-star impacts now carry three distinct GPT Image marks within their original battle footprints. Story victory reports count each extra attack that actually removes enemy HP. They show the illustrated technique cards and keep the animated rating stars square. Ordinary hits, blocked hits and missed echoes have separate controls.

The full suite passed 1,044/1,044 and the focused group passed 14/14. Fresh mage and archer profiles each cleared 36 rooms. They produced 152 and 48 confirmed combinations. Relative to #36, every room's combat result, action geometry and completed-save bytes matched. Only the credits and end ticks differed. Five 360×640 Linux frames were paired at the same physics ticks, including a pixel-identical ordinary hit. The initial stretched-star capture and two suite timeouts are retained in the evidence. Next, observe whether an unprompted player can recognize a combination during fighting and use the recap to choose the next upgrade. Target-player count is zero. Physical mobile results and independent quality review remain open. Provisional quality remains 6–6.5/10. [Battle frames and runs](validation/technique-confirmation/README.md) · [Web playtest](https://doggy-knight-playtest.quantumprediction.chatgpt.site/)

## Illustrated classes, forged equipment and attack combinations

[Draft #36](https://github.com/QuantumPrediction/DoggyKnight/pull/36) and the tested implementation share tree `fa91807a082da3812be811ec70190633812a9715` (public implementation `ef073bec982e5f064994ac6c0ee170ea9cbba0a7`). Branch `codex/illustrated-armory-combinations` builds on draft #35 at `b5887097e9e193e8198a814d739ff5a3a8fc2b68`. The three classes have illustrated attack previews. The optional opening challenge names the four extra enemy scarecrows in each of the first two rooms. The equipment shop opens directly, supports current/try-on/maximum views and shares its class equipment artwork with combat. Weapons and armor change separately with forging. Chapter levels 4 and 8 add personal insignia. The title credits button has been removed and the six-chapter finale still leads to the credits.

Three three-rank attack cards add lightning, delayed stars and a moving blade to the normal upgrade deck. Each pair has a distinct combat effect. Native tests cover direct hits, splash, pierce, missed targets, secondary effects and UI geometry. The entire Godot suite passed 1,039/1,039. A mage prioritizing techniques and an archer prioritizing the original route each completed 36 rooms from a fresh profile, opened the credits and verified their completed save after restart. Neither run lost a life. Three normal-combat pictures and paired equipment images document the actual render. Public playtest version 10 is live. The browser compiled the engine and verified all game data. This session's cloud browser lacks WebGL 2. Target-player count remains zero. Physical mobile performance, accessibility in motion, retention and independent review remain open. Overall provisional assessment stays at 6–6.5/10. [Frames, preserved failures and runs](validation/illustrated-armory/README.md) · [Play](https://doggy-knight-playtest.quantumprediction.chatgpt.site/)

## Six playable episodes through the final credits

The six chapters and their 36 levels now form one continuous campaign. Each of the first five boss results offers travel to the next chapter or a saved return to the title. The knight, mage or archer keeps their class and permanent rewards, with a fresh build per episode. Beating Mordred leads through the illustrated homecoming to the credits. Returning after a boss, during the next prologue or during credits retains the earned handoff without paying twice.

At #34 a long result panel stopped the matched archer at 2-6 and the mage at 4-6. Results now scroll above the controls. Chapters 4–6 have three scene-specific choices. Two new-profile 360×640 Godot combat runs (mage seed 7, archer seed 19) each cleared six bosses' encounters with seven individual boss deaths, 36 levels, 12 camps and five direct chapter handoffs. Both read the two ending lines, closed credits and verified their finished save after a process restart. Every one of the 72 primary actions and 12 additional chapter-end controls fitted the safe area. The complete regression passed 1,014/1,014 after four earlier assertions failed. Eleven actual native frames, the six chapter openings and the playable browser build are available. [Play](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Campaign evidence and screenshots](validation/six-episode-campaign/README.md)

[Draft #35](https://github.com/QuantumPrediction/DoggyKnight/pull/35) and the verified local implementation share tree `f8a0c2b883a8eea7539913803c3933759e133498` (public commit `ed50d7dff44b9a414d3e88c0abe03e3d7f4919c8`). Public web version 9 is live. Base `codex/first-shield-encounter` / #34 at `de04fd387e36f946f28f0f1f6bc6bc6e60710564`. Next validation is unprompted target-player testing of first departure, readability during the longer campaign and the ending. Target players remain 0. Native exit warnings, real mobile, Windows, gamepad, WebGL2-device play, listening, retention and independent review remain open. Overall provisional score remains 6–6.5/10.

## Previous work — borrow the shield in the opening meadow

[Draft #34](https://github.com/QuantumPrediction/DoggyKnight/pull/34) builds on #33 head `53b07837d21c4cd7f0178992f73779092e49389c`. Public implementation `217083ae126e9e401f69535a41e77910a801c4e0` and the local verified snapshot `25bffa55e6338078e85908fd09acba40534ebf7f` share full tree `820d2df679c3d2029242f7f5d9da00ce571aa97e`.

The existing 1-1 route choice now offers an optional shield echo for the second wave. Both build paths remain available. Players can face the archer and call the shield, approach a target and stop to counter, or fight their way through. Two scarecrows take the front rank and a real archer takes the rear. It replaces one scarecrow and carries one additional point of base XP. The temporary guard leaves with the room. Bedivere still meets the party in 1-3. The painted paw-shield button is new GPT Image art.

With fresh saves, all three classes and seeds 7 and 19, each of the six original response runs landed a real first-room counter at 29.87–34.27 seconds from Start. The same policies on #33 first landed one in 1-3 at 131.62–148.52 seconds. Five charges in the final group came from intercepting a projectile, one from actually reducing damage. None of the six no-command runs earned a counter. The 18 bypass runs matched the baseline battle observations. The other build path also produced a first-room counter for each class in both normal and reinforced play for seed 31. The clocks include accelerated menu reading. They describe action opportunities under recorded inputs. [Results, discarded formations and four real frames](validation/first-shield/README.md) · [Other route outcomes](validation/first-shield/other-routes.tsv)

The baseline full suite passed 1,004/1,004. The final suite passed 1,009/1,009 plus seven web checks. All 54 archived battle results matched for the 24 bypass cases, including both three-down samples. Two interrupted Linux trial processes are preserved with their original unsymbolized stacks. Serial repeats completed. Both full suites still showed 27 objects and 21 resources in use on exit. [Crash records and binary fingerprint](validation/first-shield/engine/README.md) · [Build and regression checks](validation/first-shield/release-checks.json)

Public web playtest version 8 uses source `ad841f5f04885880d59a9ef66ab48af94c71b9ca`. The deployed HTTPS diagnostic compiled the engine and verified the six-chapter pack. Production combat was rendered at 360×640 on Linux. The standard cloud browser lacked WebGL 2. The archer's ultimate banner crossed the centre of the recorded arrow-block frame. Observe whether an uncoached first-time player can notice the shield choice, distinguish a block from a dodge, and follow through on the charge. Target-player sessions remain at zero. Phone frame times, Windows, controller, listening, retention and independent ratings are open. The assessment stays at 6–6.5/10. [Play the game](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Uncoached follow-up](validation/first-shield/README.md)

## Previous work — first-fight touch precision and learning

[Draft #33](https://github.com/QuantumPrediction/DoggyKnight/pull/33) targets the unmerged #32 branch. Public implementation `2a30dba1952b3dbf798e05ab0f8df18adabdf223` and local implementation `f101cd5e38829b495ebdb5deb10a72057195dc3a` share tree `2db511a28953e33e8e39d417d38793cb49ef8169`. Both are based on #32 head `5ac568a2f118deb07730f50fd68a0c2fd7a1f3a9`.

The floating stick now lets a player ease back before stopping to attack. On all three base classes a 9-unit drag requests 50.78% speed. Full travel starts at 15.3 of the 18-unit radius, and the first 2.5 units allow the thumb to rest. A learned roll still grants protection immediately on starting to move. A short drag covers less ground during that protection.

The first room now teaches walking after one unit of actual travel and celebrates the hero's own first basic swing, cast or shot after that walk. Four seconds without a strike dismisses the hint quietly. Pausing freezes the lesson. In the 360×640 Linux build an archer could already hurt enemies while the initial movement hint was still visible. After the player moved, the stop-to-attack hint covered part of the tactical readout. Those two first-room observations are open for the uncoached trial.

Fresh #32 control 1,001/1,001, final Godot regression 1,004/1,004, web transport 7/7. A fixed retreat followed by a strike went from zero to three successful classes. Every field in 1,665 locked control frames matched, with 3,291 physics frames collected per build. Across 24 full-input opening combinations all 54 recorded attempts matched #32's gameplay fields. Both cautious archer failures and the engine's exit warnings remain in the evidence. The first candidate run had one failing check: it expected a nine-unit drag to mean full speed during the guard-success card. The final check pins the intended speed and verifies the original touch, heading and button positions survive the card expiring. [Per-trial results, source fingerprints and input trade-offs](validation/touch-precision/README.md)

The public web playtest reached v7, source `c3913b71e6db3174372d2ff9dd3e6caeeccaec5b`, with 65,876,003 bytes in the published site directory. Public HTTPS compiled the engine and verified the six-chapter data. The standard cloud browser lacked WebGL 2; the 360×640 first-room observation above used native Linux. The public evidence includes plain-text trial summaries, inputs, rebuild instructions and fingerprints. The two compressed full-frame traces stay local. [Play Golden Knight](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Build checks](validation/touch-precision/release-checks.json)

**Next.** In ordinary mode Bedivere first joins in room 1-3. In the 11 completed normal-mode controls the first two rooms already used 95–111 seconds of combat. Another control failed to reach 1-3. Time a fresh start through the first naturally blockable attack, then observe whether players choose to use guard and explain what it did. Target-player count remains zero. Ratings, mobile frame times, long sessions, retention and commercial demand still require independent evidence. [Competitive comparison, priorities and acceptance criteria](QUALITY_9_ROADMAP_ZH.md)

## Previous round — 黃金騎士 · The Golden Knight

[Draft #32](https://github.com/QuantumPrediction/DoggyKnight/pull/32) targets #31. Public implementation `19f2f7ba6441cb273e88fba38311335393e5f517` and local test commit `dddfb1a329152253d948a227862d9f4665f1a8d6` share tree `a4a564f494ee133366704d774aeee9110c12f420`. Public site v6 uses source `36a0a0c6076273f045d76c1e9727a9772077c85d` and serves 65,877,538 bytes. Two fresh Linux Chromium profiles independently recovered from the startup fetch failure without a retry click. The published HTTPS check compiled the engine and verified all six chapters. The compatible Linux browser exercised the locally served build; its HTTPS connection to the public site encountered a certificate authority error. The cloud browser verified the public payload and lacked WebGL 2 for gameplay. All seven browser tests passed. [Release checks](validation/natural-motion/release-checks.json)

The playable browser edition and three heroes share the new title. On the illustrated cover the English caption now fits its ribbon. A Linux save created on draft #31 reopened through Continue with the archer, reinforcements and settings intact. The new work branches from #31 at `9b7ed6c449087ae8a89daea997fcecde707b085e`. [Play](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Cover and save comparison](validation/natural-motion/identity/README.md)

Footfalls follow the distance the body actually travels between the start of a physics step and the arena boundary. All three classes keep their heading while braking, plant their feet at a wall and use new front and rear stopping drawings. GPT Image supplied twelve drawings. At equal ground distance each class made seven pose changes at both speeds. The old runner made seven at full speed and fifteen at half speed. Across the two reversals per class, the eighteen frames painted against the direction of travel fell to zero. All 1,656 measured physics rows matched byte for byte. The 131 attack frames retained their drawing and the 54 rolling frames also retained their transform. [Paired native pictures, data and failed candidates](validation/natural-motion/README.md)

Same-machine Godot regression was 995/995 on #31 and 1,001/1,001 here. The new test first caught an actor placed outside the arena drawing the wrong heading after the boundary correction. The final suite and its control both reported 27 ObjectDB instances and 21 resources on exit. All 54 battle records across 24 opening cases matched the archived gameplay fields. Both cautious archer losses remain in the comparison. [Usual departure](validation/natural-motion/combat/normal-31-43.json) · [Reinforcements](validation/natural-motion/combat/reinforced-7-19.json)

**Next acceptance work.** Let first-time players try starting, reversing and stopping in the opening fight and record the first confusing instant. Check whether they see the ordinary scarecrow's warning during overlapping hits and whether they can name what a companion did to help. On actual phones measure cold entry time and frame times through the first crowded wave. The touch joystick returned full speed at both half-radius and full-radius; watch whether first-time players can fine-position before committing to an attack. The existing first-chapter trial covers six to eight participants. Target-player observations currently number zero. Windows, physical phone and controller play, listening, retention and independent quality review still have open gates. The overall estimate remains 6–6.5/10. [Unprompted trial](validation/scene-lifetime/archer-trial.md) · [Twenty-four quality criteria](QUALITY_9_ROADMAP_ZH.md)

## Previous round — directional running, combat lettering and opening reinforcements

[Draft #31](https://github.com/QuantumPrediction/DoggyKnight/pull/31) · [Public tested implementation](https://github.com/QuantumPrediction/DoggyKnight/commit/47800ef8dea959dda41715269ec86e72a9372a60)

The browser playtest now offers **迎戰援軍** on the first chapter’s class screen. On this path the knight, mage and archer meet 20 enemies on Sword-in-the-Stone Hill and 28 in the wheat field, four more in each room. The usual departure still has 16 and 24. A checkpoint retains the choice. Candidate branch `codex/first-chapter-playfeel` extends draft #30 at `d2e9b2b3443cbe1ff1ca3d45f597fe3cdcd5ff98`. The tested implementation has Git tree `ab2cd9ad601ef96a0aac7964820a3cb81ff13af6`. [Play the game](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Running, damage text and enemy screenshots](validation/playfeel/README.md)

GPT Image supplied 48 running poses for the three classes. Each has eight side-running drawings and four each facing toward and away from the camera. A fixed native 360×640 comparison measured four to eight distinct side-running images over the same 429 ms cycle. All 480 side-running/attack event records and all 540 directional movement records matched their paired controls byte for byte. Chapter titles and class headings use a heavier storybook typeface. New hand-drawn figures distinguish ordinary hits, criticals and ultimates; the vigor bar shows the amount actually lost. In one fixed 42-frame ordinary swing, the damage number covered the warning outline in 32 baseline frames, 37 in the rejected first lettering pass and one in the final build. [Movement and source drawings](validation/playfeel/stride.md) · [Lettering](validation/playfeel/lettering/README.md)

Across the same 24 bot runs per mode, each normal result and active-enemy histogram matched #30, including its defeat. Reinforcements increased the first-attempt share of combat with at least three targetable enemies in 20/24 room-one and 18/24 room-two cases. The original opening finished both rooms in 23/24 cases with six downs, the opt-in fight in 22/24 with nine. Cautious archers 7 and 31 failed in the latter, and the existing 43 failure remains in the original mode. Three attempts at making density mandatory were rejected. An interim data layout also broke two normal-mode contract tests. Optional formations now live separately on each wave. [Conditions, failures and reproduction](validation/playfeel/pacing/README.md)

The unmodified #30 full regression passed 980/980. The first integration run passed 993/995. After separating the formations, the two affected suites passed 28/28, the final full regression passed 995/995, and all three JavaScript transport tests passed. Both baseline and final full runs still report 33 ObjectDB instances, 24 resources and RID warnings on exit. The final six-chapter site is 65,561,349 bytes with decoded game pack SHA-256 `57e2d07e0539966356a6454f2490d9054ddff5ab9ea27e67b0fda3a8e8efa604`. The public release is site version 5, built from site source `2978dd9a56af1815fc26c9120cf792eff4b8c8b1`. The public HTTPS file check verified both complete assets and compiled the engine. The managed browser lacks WebGL 2. A graphical Linux Chromium trial on the local release selected the mage’s reinforcements, entered 1-1, chose a roll upgrade and a route, paused, and resumed the saved class after reloading. The first local cold launch reported a fetch interruption; the file check and retry succeeded. Next record phone frame times and ask first-time target players when they lost track of a direction, a number or a safe exit. Target-player count remains zero and the provisional overall rating stays 6–6.5/10. [Existing player trial](validation/scene-lifetime/archer-trial.md)

## Previous work — play Golden Knight in a browser

[Draft #30 — browser playtest](https://github.com/QuantumPrediction/DoggyKnight/pull/30)

The browser release uses Godot 4.7.2 and the same gameplay, saves, classes and recent combat art as draft #29. Anyone with the public link can start from the real title. `codex/browser-playtest` is based on `codex/archer-draw-motion` at `5255b03d3fde6cad3aa5aa535141e47fd53099ef`. The tested public source `6e92a9a291ea251b609c4a621a0a6488cd83da0b` and local `87fad8bf8f3c7959bfad8c079fef1da767f1d2f0` share tree `7b612484923336e43db1566bcf1e9fbdec3531c0`. [Play Golden Knight](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Build and controls](../export/WEB.md)

The final website is 64,263,088 bytes. The first unoptimised export needed 114,123,420 bytes for the pack alone. The single-threaded browser build ships six chapters, 36 stages and four companions. On Linux Chromium with software WebGL 2, a fresh archer reached 1-1, moved, attacked automatically, paused and returned to the title. Reloading retained the checkpoint. The browser also accepted keyboard choices for an upgrade and the outrider route. Its route cards initially showed missing-glyph boxes for 狙, 游 and 梭. The browser build now includes all seven previously absent ideographs from the game translations in both story typefaces. [Combat](validation/browser-playtest/archer-combat.jpg) · [Original choice cards](validation/browser-playtest/archer-routes-before.jpg) · [Corrected choice cards](validation/browser-playtest/archer-routes.jpg)

Godot regression passed 980/980, with 33 ObjectDB instances, 24 resources and RID warnings still reported at exit. All three JavaScript transport tests passed, including rejection of a missing chunk and a same-length damaged file. The final pack opened outside the source project with 36 stages, four companions, 28 illustrated textures, six motion atlases and production UI. Public HTTPS loaded the launcher, compiled the delivered WebAssembly and verified both complete files. The managed browser on the public URL had no WebGL 2, and the isolated graphics-capable browser did not trust that host's certificate. Interactive battle and reload were exercised against the local web build. Final decoded SHA-256 values are `fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0` for the engine and `e520a628de36413fe91684e7b5fb8f79671a5f5e813c13f4b006dc4cd5e3284c` for the game data. [Public file check](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?check=1)

Next use a physical iPhone and Android phone to record cold-load time, touch response, and the first confusing moment during a first run. For the existing archer trial, count the actual exposure and keep retries separate. Target players observed remain zero. The provisional 6–6.5/10 assessment carries forward. [Uncoached trial](validation/scene-lifetime/archer-trial.md)

## Previous work — the enemy archer draws, locks and releases

[Draft #29](https://github.com/QuantumPrediction/DoggyKnight/pull/29) contains the tested source at `8ad38aa95469d922e62873330122e45b1061af9e` (tree `56a8c456fdfa294e07957f9b88fbfb0e107726b3`). The local tested commit `c304e2f38cf82392e9f48accf3fe1a82fe2ac0ec` has the same tree. On this host #28 passed 975/975 and produced the same exit warnings as the candidate.

`codex/archer-draw-motion` starts from draft #28 at `f082bb3de6c919dd5ce2f894f7350d7d2bc7b791`. The blue-hooded enemy used to hold its bow down throughout aiming, then showed an arrow nocked after the projectile had already left. Twelve GPT Image drawings now show tracking, full draw at the actual lock, the empty bow on release and recovery in side, front and rear views. The first vertical drawings suggested a sideways shot and were replaced. An initial failing test caught a diagonal facing the wrong way. [Native motion comparison, artwork and reproduction](validation/archer-draw-motion/README.md)

All 600 physics records across six fixed encounters match. Four stationary targets took one hit at tick 75, a target that moved after lock took none, and interrupting the windup produced zero arrows. Of 33 paired native 360×640 samples, four controls were RGB-identical and 29 differed only within the existing sprite drawing bounds. All 30,756 previously visible far-line pixel samples and all 2,112 in the locked end bracket survived. The left-facing full draw still hides 85 near-origin pixels. In rear view, the archer's drawing hand is hard to see behind the hood and the arrow briefly covers the torso as it leaves.

The full local run passed 979/979 and the focused suite passed 4/4. The first full run timed out after 830 checks at the 300-second default. The successful run used the project's existing 900-second allowance and still listed 33 ObjectDB instances, 24 resources and RID warnings at exit. The next observation is whether a player can tell tracking from lock at normal speed on a physical phone, particularly from behind. Target-player count is zero. The provisional score remains 6–6.5/10. [Existing uncoached trial](validation/scene-lifetime/archer-trial.md)

## Previous work — ordinary scarecrow swing drawings

Draft #28 contains the tested source at `8861967f615ded8d46348742d0606dab138d882e` (tree `a02bb497f20822fba88e826a10b360c93b9ede56`). [Draft pull request](https://github.com/QuantumPrediction/DoggyKnight/pull/28)

`codex/scarecrow-swing-art` starts from draft #27 at `334fd00d8cfcfa4c68ff04d2bcac4f2899216511`. Twelve GPT Image drawings show the ordinary soldier raising, loading, releasing and lowering the farm fork in side, front and rear views. The existing ground warning and sprite clock select the pictures. Six staged encounters matched all 330 baseline physics records, including a cancelled swing and an elite control. The full regression passed 975/975, including three new integration tests.

In 24 paired Linux X11 captures at 360×640, all seven controls matched pixel for pixel. Across the eleven live warnings, all 1,927 previously visible far-arc pixel samples remained visible. The front-view windup still covers 116 previously visible inner warning pixels and reveals 120 others. The orange slash partly covers the fork tip at release. Next, record the first misread at normal speed on a physical phone during the existing uncoached trial. Target-player count is zero and the provisional rating remains 6–6.5/10. [Native comparison, drawings and measurements](validation/scarecrow-swing-art/README.md)

## Previous work — field chest silhouettes and hinged lids

[Draft #27](https://github.com/QuantumPrediction/DoggyKnight/pull/27), `codex/field-chest-art`, starts from draft #26 at `b413b36bd47e8cb614210d3d714ee5154be0d5bf`. Ordinary, elite and boss field chests now have individual shells, clasps and three successive opening drawings. The production sprite clock and proximity pickup drive the pictures. At fixed 60 Hz all 414 pickup records match the baseline locally and on Ubuntu, including one reward per tier. The candidate passed 972/972 tests. Ten pairs of Linux 360×640 captures differ only inside the chest sprite bounds. The pickup ring and hero still obscure the clasp at first contact, and confetti partly covers the boss crown at tick 94. [Animation, full screenshots and verification](validation/field-chests/README.md)

Next, observe the first tier misidentification and the opening moment on a physical phone. Target-player sessions remain at zero and provisional quality stays at 6–6.5/10. A separate fresh baseline import crashed before the tests began. The retry passed 970/970. Both full suites listed 33 ObjectDB instances and 24 resources at exit on this machine. The raw stack, binary fingerprint and missing ELF build ID are recorded alongside the evidence.

## Previous work — Bedivere shield motion and permanent native evidence

[Draft #26](https://github.com/QuantumPrediction/DoggyKnight/pull/26) on `codex/storybook-combat-motion` remains stacked on #25. This continuation preserves that branch and adds one presentation-only candidate. [Registered comparison](requests/20261123-INT-companion-shield-motion.md) · [Validation](validation/companion-shield-motion/README.md)

- GPT Image produced four registered Bedivere drawings: shield raise, ready brace, real block impact and existing shield bash. The illustrated skin only reads the companion's current animation fields. It does not start or extend any guard, timer, hit, counter, collision or signal. Missing art falls back to the existing party drawing.
- Four cells have distinct silhouettes, alpha gutters and a common two-pixel baseline. The new focused checks verify all four selections and that reading them leaves cooldown, duration, block and bash counters unchanged. The first test attempt used unsupported assertion helpers and is retained as one broken-file failure; the corrected motion suite passes 10/10.
- Complete regression passes **970/970**, including the existing guard, warning, touch, save and three-minute tests. The three heroes' 480-row fixed physics record remains byte-identical to #26 at `6eceb282…408d`. Existing shutdown warnings remain: 27 ObjectDB objects, 21 resources and the listed RIDs.
- Both native-image artifacts were recovered before expiry and verified. Five final images and all ten before/after PNGs are now permanent project files under [hero-motion](validation/hero-motion/README.md), with the original archive and per-image hashes preserved.
- This host has no X11, Wayland or Xvfb, so there is no new native 360×640 candidate capture or phone frame-time evidence. Physical Windows, phone and controller input, listening, retention and human interpretation remain open. Target-player sessions total zero. Provisional quality stays at 6–6.5/10.

Next, use a matching native display to capture the four formal guard states at the fixed camera and the existing 360×640 composition. Reject any state that hides more of the enemy warning. Then run the existing 6–8-person uncoached trial when real participants are available; do not infer readability from the staged art.

## Previous work — three heroes in motion

[Draft #26](https://github.com/QuantumPrediction/DoggyKnight/pull/26) on `codex/storybook-combat-motion` stacks on [#25](https://github.com/QuantumPrediction/DoggyKnight/pull/25) at `6254f092a6c18931cb884c5f6d16d0aed713d262`. Ubuntu tested `7429b3634c19ff04dea5cbf9c461776d93dc73fb`. The corresponding game tree without the temporary verification workflow is `b0007fe639d0007225c25f127d84542d1404a099`. [Motion demo](validation/hero-motion/hero-demo.gif) · [Five native game screenshots](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/45067182880/artifacts/14772175663) · [Illustrations, tests and source fingerprints](validation/hero-motion/README.md)

- Six GPT Image atlases drive 36 individual character drawings, twelve friendly effect frames, three weapons, three treasures and three in-world objects. Each hero has four running and four ordinary attack poses. The held windup changes to the release drawing at the actual swing or shot. Friendly slashes, flying bolts and hits animate on existing nodes. The equipment workshop uses the named gear illustrations.
- An Ubuntu run with the public game exposed an overflowing roll label. The bundled font lacked 緒. Changing the message to 起步可翻滾 kept all five native screenshot cases inside their existing panel and safe area, up from one of five. The complete Ubuntu test suite passed 968/968, with motion 8/8 and warnings 9/9. Three roles produce 480 byte-identical combat event rows. Initial failures and shutdown warnings are preserved.
- Cautious seed 19 differs across hosts. On the original workstation both archers went down three times. When #25 and #26 run on the same Ubuntu host, both Marksmen go down three times and both Outriders clear the chapter after two downs. Both pairs of reports and both entry saves match byte for byte on that host. Historical parity failed; its cause is unresolved.
- Physical Windows, phone and controller input, device frame times, listening, retention and human interpretation remain open. Target-player sessions total zero. Provisional quality stays at 6–6.5/10.

The inspected native PNGs have now been archived directly in the project by the continuation above. Keep the workflow read-only. The companion candidate still needs a fixed native render and real-phone crowd observation. [Uncoached trial entry](validation/scene-lifetime/archer-trial.md)

## Previous work — keyboard choices in chapter one

[Draft #25](https://github.com/QuantumPrediction/DoggyKnight/pull/25) on `codex/keyboard-choice-cards` stacks on [draft #24](https://github.com/QuantumPrediction/DoggyKnight/pull/24) at `8859306a2c29769b02c36101d2b6104f4e91358c`. [Public implementation](https://github.com/QuantumPrediction/DoggyKnight/commit/9b9e02e37e795fd8e8839e303484e8f604643307) and the tested local commit `b255592dff62e0c787417dcd9334a3921f9bc482` share tree `71cd5438cc9ba363a1d99cf50ad696689fe045a2`.

- Event, route and upgrade cards now take keyboard focus. The arrow keys or Tab cycle through the offer. Enter or Space selects a card. Holding confirm as cards arrive cannot make a late choice. The focus outline stays inside the card, and clicking or tapping another card selects the one touched.
- On #24, five of seven new input checks failed. Enter activated a background button twice and the real chapter flow stayed paused without a route. All seven now pass, including taking Outrider and Roll, applying a chosen upgrade once, and returning to combat without triggering an ultimate. The full Godot run passed 959/959. The original shutdown warnings remain. [Registered comparisons](requests/20261123-INT-choice-card-input.md) · [Evidence and replay instructions](validation/choice-card-input/README.md)
- Both cautious seed-19 archer reports and their 1-4 saves still match the archives byte for byte, including three downs per route. Gamepad and touch coverage used engine input events. This round produced no new native capture. Total target-player sessions are zero and provisional quality remains 6–6.5/10.

Next, verify the entire keyboard and controller path from a fresh title screen through class selection, route, first upgrade and resumed battle on Windows. Check first-tap behavior on a phone. Until those devices are available, the same path can be exercised through normal GUI events to locate the first remaining break. Keep the separate [two-route uncoached trial](validation/scene-lifetime/archer-trial.md) available for 6–8 participants. Guard-warning occlusion, the historical native crash, long sessions, audio, retention and market validation remain open.

## Previous work — both archer routes in the uncoached 1-4 trial

[Draft #24](https://github.com/QuantumPrediction/DoggyKnight/pull/24) on `codex/archer-guard-trial-pair` is based on [draft #23](https://github.com/QuantumPrediction/DoggyKnight/pull/23) at `a6595b21a970c1f7b7586cb7d8e7e461863b7959`. Public implementation `9b67f1b365e98031bc96bc042e7875ae8b59f6f8` has the tested tree `7d088aebe14c1cd3bfe79296e4f5a563f14ebf20`. [Playable entries and observer sheet](validation/scene-lifetime/archer-trial.md) · [Validation](validation/archer-guard-trial/README.md)

- Players can now start 1-4 as the Outrider or the Marksman with normal dialogue and controls. Each route loads its own first committed save after clearing 1-3. The Outrider arrives with 89 vigor and Roll III. The Marksman has 97 vigor and its existing build. Both full seed-19 reports match their archives byte for byte, including all six downs. Each launch uses a fresh temporary profile.
- The observer sheet distinguishes calling the companion, earning a charge, using a counter near a warning, seeing the success card, and what the player does next. Keep every first session and record unknown or absent exposure. Balance versions within the same route and keep a voluntary retry separate.
- Godot passed 952/952 tests on the implementation tree. The same three headless trial checks passed on #22 and this branch. All four pre-existing synthetic player files survived two simultaneous launches byte for byte. The nine existing contour-tool checks also passed.
- The rejected 0.60 backplates remain withdrawn. The known guard-button and tactics-panel intersections still need human observation. Target-player sessions total zero. The native crash, cleanup warnings, long sessions, Windows, mobile, controller, listening, retention and market evidence remain open. Provisional quality remains 6–6.5/10.

Next, use the two frozen entries with 6–8 uncoached participants when available. Record the first action and the participant's own explanation after play. Use recurring, observable confusion to select one presentation or encounter change.

## Previous work — readable choices and reliable progress

Continue `codex/guard-hud-contour` and [draft PR #23](https://github.com/QuantumPrediction/DoggyKnight/pull/23), based on merged #22. Source commit `c79919cdb39636c6b3a619f31caf9f909b89634e` has complete source tree `59bde2a97f460c125745ef96eddb3edb3de8e9a5`. Subsequent commits add validation and handoff only. Recheck the live head before continuing; do not merge without owner authorization.

- Story and route cards now keep small icons within their slots, measure titles with the correct CJK font, separate titles from effect descriptions, use dark ink on parchment and wrap numbers sensibly. All eight actual story events, three class routes and three encounters are covered.
- Save replacement fallback keeps a complete backup before deleting the primary. Failed promotion or restoration can recover the committed checkpoint; uncommitted temporary data is not promoted. Desktop pause focuses Resume on opening/reopening, including an actual accept-input regression. Save schema, event costs and combat balance remain unchanged.
- Final recovered-source checks and complete output are in [detail-recovery](validation/detail-recovery/README.md). Ten disk-failure tests, one pause-input test and three card-content/contrast tests were added. Recovered-source full regression passed 950/950 with no broken files; the existing nine comparison-tool controls also passed. Existing shutdown warnings remain.
- Before an unexpected execution reset, native Linux checks observed 19 event layouts, five warning layouts and ten guard/pause layouts passing. The original captures and full local artifacts were lost; the readme labels these as observed history, not retained evidence. Six recovered source/test/showcase blobs exactly match the pre-reset tool hashes. The complete suite was rerun after recovery; use its retained result, not an interrupted earlier run.
- The single 0.60-alpha HUD candidate failed three of four critical frame gates and was withdrawn. Both HUD production files remain identical to the public baseline. The original two down-limit outcomes, native crash/cleanup issues, human playability, long sessions and actual Windows/mobile/controller/audio validation remain open. No new download or store/payment activation; provisional overall quality remains 6–6.5/10.

Next: observe the first-chapter guard-to-counter decision without coaching, then implement one encounter/readability improvement supported by that observation. Re-capture native evidence when a functioning desktop is available; do not continue adding diagnostics as a substitute for gameplay improvement. [Scope](requests/20261122-INT-detail-recovery.md) · [Validation and recovery limits](validation/detail-recovery/README.md)

## Previous work — chapter 1-4 guard-success card

The change originates on `codex/guard-success-toast` from the verified merge of [PR #21](https://github.com/QuantumPrediction/DoggyKnight/pull/21), `8d21d1bc56f73741e9fa9b003715095395421877`. Recheck the live default and open PRs before continuing. [Registered comparison](requests/20261121-INT-guard-success-toast.md) · [Evidence](validation/guard-success-toast/README.md)

- Nearby attack warnings take priority over the optional success card. It waits for a short clear window without delaying the original guard lesson completion or save. Combat controls keep their previous positions during the warning and an active joystick drag. The hidden card's own close button no longer occupies touch space; the tactical danger readout stays unchanged.
- On two 360×640 native Linux replays, both complete reports and traces matched exactly. Marksman 35/35 renders were byte-identical. In Outrider, the original and candidate both showed the card before the warning; only the lower card footprint changed on the 33 sampled draws from the warning onset. The guard button did not move, so its overlap with the warning remains.
- The guard and flow checks (21), warning/readout checks (8), EventBus contract checks (2), and the full 936-test regression passed locally. Existing shutdown warnings remain.
- No attack, balance, enemy, AI or save format change; no new download. Do not infer better human comprehension, Windows/mobile/input-device qualification, or a native crash fix. Next, observe how unfamiliar players read actual first-chapter combat without coaching and prototype the first deliberate guard-to-counter choice before widening scope.

## Previous diagnostic — chapter 1-4 rendered companion warnings

The capture evidence originates on work branch `codex/scarecrow-render-cues` at the verified merge of [PR #20](https://github.com/QuantumPrediction/DoggyKnight/pull/20), `d81716df4c7d81fd49d368c6d42262fddc6adf93`. Recheck the live default and in-progress PRs before continuing. [Registered scope](requests/20261121-INT-scarecrow-render-cues.md) · [Rendered results](validation/scarecrow-render-cues/README.md)

- On a real Linux OpenGL window, 35 completed 360×640 viewport draws per case matched the two archived control reports and tick traces byte for byte. Parts of the selected sectors appeared at their first eligible physics ticks: Marksman `20980.1` at 4961 and Outrider `17197.2` at 366. This measures produced pixels, not screen latency or human perception.
- The selected outline intersects different HUD layers in the two cases. The tactical readout covers part of the Marksman outline; the shifted companion-guard button overlaps much of the Outrider outline. Actors also cover parts of the cue. Both HUDs show the warning count transition from one to two, not which way to dodge. The two controls still reach the three-down limit; no gameplay or production UI changed and no new download was built.
- All 8 focused checks and the full 931-test suite passed. Existing object, resource and renderer cleanup warnings remain.
- Next: register a presentation-only comparison that defers the noncritical guard-success toast during nearby attacks without moving touch targets or hiding tactical warnings. Compare conflict and no-conflict views, and measure visible cue and escape space before claiming improvement. Uncoached players, the native crash, actual Windows/mobile/audio/controller and long-session checks remain separate gates. Provisional project quality remains 6–6.5/10.

## Previous diagnostic — chapter 1-4 companion-directed swing controls

The evidence originated on work branch `codex/companion-swing-lanes` and was merged in [PR #20](https://github.com/QuantumPrediction/DoggyKnight/pull/20) at `d81716df4c7d81fd49d368c6d42262fddc6adf93`, from the verified merge of #19. No download was built. [Registered scope](requests/20261121-INT-companion-swing-lanes.md) · [Replay evidence](validation/companion-swing-lanes/README.md)

- Two predeclared, previously untested ally-directed swings had four stop and seven lateral interventions with no damage, roll or immunity; one late lateral move kept the original 5 damage. The two complete original chapter reports and their per-tick streams matched #19 exactly. Both cautious runs still reached the three-down limit.
- All 23 outside-at-start hits were aligned with the last entry, actual input and other production warnings. The selected attacks were eligible to draw on their first physics tick, but no actual rendered frame was measured. No production timing, damage, AI, encounter, UI, assets or save changes.
- The actual native-window follow-up is recorded above. Uncoached player observations remain at zero; crash attribution and target platform/audio/long-session checks are separate.

## Previous implementation — chapter 1-4 scarecrow escape windows

On 2026-11-21 the default branch `claude/sleepy-hawking-8cvkvl` contained merged PRs #15–18, at `b05224258e0bdc70cfde7d0cb874a6b36d7f4617`. This round branches directly from that merge. [Registered candidate](requests/20261121-INT-scarecrow-window.md) · [Measurements, failures and replay commands](validation/scarecrow-window/README.md)

Published as [draft PR #19](https://github.com/QuantumPrediction/DoggyKnight/pull/19), then merged into the default branch at `7d63fffd4ca455837899679ca4b125b030f1f4b3`. Its complete merged tree `df6caa02e6bcc3c71123612c0363439b6ef4ffa9` equals the reviewed public head. Public implementation `562e6f622b135abd099dcbda3d1fdc4c48717f2b` has complete tree `6800b3cf03042ac87da4be675714f8983b6a5a1b`; its next commit only records the publication handoff.

- A passive probe follows the game's damage-warning filter and records every physics tick of each ordinary scarecrow warning, including paused frames, moving enemies, player velocity, roll availability, bounds and the exact pre-damage sector. All four original seed-19 chapter reports and their 1-4 damage-source tallies were reproduced. The two cautious down-limit failures remain.
- The first ordinary hits in both cautious routes came from swings aimed at the companion while the archer still stood outside the sector at cue onset. For the first directly targeted, initially covered nonimmune hit on each route, radial walking last succeeded after 25/31 ticks for marksman and 17/31 for outrider. Every later tick in that direction took the original damage. All 95 interventions and their failures are archived. The registered wind-up extension was not warranted; ordinary scarecrow timing and damage remain at the frozen settings.
- The eight focused tests and the complete 931-test suite passed. Target-player trials still total zero. Overall provisional quality remains 6–6.5/10. The next engineering pass can align the 23 outside-at-start hits with the last entry into a sector, input changes and simultaneous threats. The uncoached 1-4 session can then test whether players recognise those overlapping sectors. The native crash, device, controller, listening, retention and independent target-quality review gates remain open. [Existing playtest scenario](validation/scene-lifetime/archer-trial.md) · [24-part rubric](QUALITY_9_ROADMAP_ZH.md)

## Previous implementation — battle resource lifetime and archer 1-4

Work continues on `codex/scene-resource-lifetime` from PR #17 head `70dc412ab8e1ac330e7ecfa57cd1581ddba06f62`. The previous releases through PR #14 are merged. The current stack starts at #15. [Contract](requests/20261120-INT-scene-resource-lifetime.md) · [Measured results and reproduction](validation/scene-lifetime/README.md)

Published as [draft PR #18](https://github.com/QuantumPrediction/DoggyKnight/pull/18) on #17. Public implementation `f6e29b71fca641af2bcc862b2f90655d54615b6d` and locally tested `a6f9df089f2d54533997160c77f73fc9edc0a8f7` have the identical complete tree `2959b848d4f0826e98614a08f399c95bed40abc6`. Resume the latest #18 head, including the subsequent documentation update.

- Pause volume changes now respect a requested music stop. The two layers are released after the fade, silence or the end of a short cue. After playing all six chapters' field and boss tracks and returning to title, 0/24 chapter audio assets remain loaded, down from 24/24. Repeated synchronous track loads are slower on this host. Device frame time and listening tests remain open.
- Combat particle scenes and animation frames belong to their arena and can be reused until it exits. Three real visits removed all 21 remaining combat-effect asset paths from the verbose exit list. In 100 real combat visits on each build, every visit reached combat and left no player, enemy or orphan. Exit resource messages fell from 56 to 35. Title-only startup and exit still intermittently report two Ogg resources.
- The 930-test suite passed. Eight archer reports match #17 byte for byte. Both cautious seed-19 cases still reach the down limit on 1-4. The [playable observation scenario](validation/scene-lifetime/archer-trial.md) starts at a captured level-6 marksman checkpoint. The native Linux 360×640 input / pause / title path was exercised. Target-player observations so far total zero.
- Four supplementary observed runs reproduce the seed-19 reports. Ordinary scarecrow swings account for 91 of 101 hits and 629 of 721 damage across the six cautious failures. [All four traces](validation/scene-lifetime/trial-traces.json)
- Next, trace the last feasible exit before these ordinary swings and compare one encounter change if the trace supports it. Run the six-to-eight-player uncoached trial when participants are available. Retain the native-crash record, remaining object/RID warnings, the three two-hour runs and actual Windows/mobile tests as open items. Overall provisional quality is 6–6.5/10. [24-part rubric](QUALITY_9_ROADMAP_ZH.md#9-每一部分如何到達目標)

## Previous implementation — R03a warning priority

Current work is `codex/combat-timing-r03`, based on public PR #16 head
`3367a183599b2e1ecbb5efebec341cb7879f3965`; preserve the full #15 → #16 stack.
The owner asked to continue product work within the authorized enhancement and
public draft workflow. [Contract](requests/20261120-INT-warning-priority.md) and
[evidence](validation/r03a/README.md) describe this bounded information/UI change.

**Published as [draft PR #17](https://github.com/QuantumPrediction/DoggyKnight/pull/17), stacked on #16; not merged.**
Public implementation `9282f88a367b0268f4ad67f092109304360d56d5` and tested local
`4de053fa7efeda7c7fa6ddcb1cd80a48ea4cc77d` share complete tree
`5e536bbe2096560500d07b83121e1b9cf319b049`. [Publication mapping](validation/r03a/publication.json)
records all ten image blob hashes. Subsequent handoff updates only documentation.
Resume the latest public PR #17 head, preserving any newer local work.

- Overlapping visible enemy attack warnings now outrank the ready/moving title:
  tracking aim, committed warning or multiple warnings, with words and a steady
  triangle. Focus/roll clocks remain truthful. Ten arrival/summon sites now use
  an explicit non-attack marker; appearance and game rules are unchanged.
- The first five real renders caught a pre-existing lower-row overflow missed
  by width-only checks. Apply the compact font before sizing the row; all text
  now stays inside the same 78×42 panel. All five first renders are retained,
  alongside five final captures at standard, small and simulated-notch sizes.
- Six new warning regressions failed before implementation and passed after;
  a seventh layout regression failed before its fix and now passes. Final full regression: 922 tests, zero failed/broken, exit 0; the same
  27 ObjectDB / 21 resources plus RID shutdown messages remain. First-run 921 passes
  did not establish correct vertical layout; that evidence is kept explicitly.
- All eight final archer reports are byte-identical to PR #16 post-fix anchors,
  including both cautious seed19 failures. Neither bot, combat tuning nor save
  schema changed. This establishes anchor invariance, not improved balance,
  human comprehension or fun. The final capture run exits 0 but retains
  43 ObjectDB / 19 resource and GL texture/font RID shutdown messages.
- Draft PR #17 is published and not merged. No download build
  or store/payment activation. R02 crash/cleanup, R03/P1, broad mechanical
  grids, long sessions, actual hardware and target-player gates remain open.
  Overall provisional quality remains 6–6.5/10.
- Next bounded engineering step: isolate retained resource ownership using
  real flow transitions and verbose shutdown types, preserving the original
  crash and failures. Prepare an uncoached archer 1-4 observation scenario for
  real players without treating staged captures/bots as their feedback.

The R01/R02 and earlier sections below are historical checkpoints; resume the
latest current branch/publication above, not an older stated head.

## Previous implementation — R01/R02

The owner requested repeated development toward the quality goal. Current
work is `codex/combat-fairness-r01`, based on roadmap PR #15 public head
`f73213fbded6f346b004794307f47e227a48fcb2`; it retains the complete roadmap.
[Contract](requests/20261120-INT-pressure-lifetime.md) and
[evidence](validation/r01/README.md) define this bounded iteration.

**Published as [draft PR #16](https://github.com/QuantumPrediction/DoggyKnight/pull/16),
stacked on #15; not merged.** Public implementation commit
`b959d6569c2394a99d7d9776336af148800e2c6e` and tested local commit
`129f11838514a34aa6cd1b972044063b4cbf2509` share the complete tree
`772179eaa1018da0fc9f9ea29e26ce25c24a11aa`. The owner directly answered
"Yes, accept all request for the game enhancement" to the explicit R01/R02 public
code/tests/docs/validation and draft-PR approval request on 2026-11-20. The same
publication path then succeeded. Earlier automatic approval rejections are
history, not a current blocker; [publication record](validation/r01/publication.json)
preserves them. Subsequent handoff changes only documentation. All 627 current
source hashes, two regression-test hashes and the final test-log hash still match;
the unchanged gameplay suite was not rerun for publication. Resume the latest
public PR #16 head, preserving any newer local work, rather than default or #15 alone.

- Fixed a demonstrated flow-exit defect: the three guard-lesson callbacks now
  disconnect on exit, so an old flow cannot change flags or overwrite its old
  checkpoint. The two new regression cases fail before the fix; all six guard
  flow cases pass afterward. This does not explain/fix the historical native crash.
- Added read-only warning/position/input snapshots and a separate fixed escape
  policy. The observer exactly reproduces the old marksman seed19 report; all12
  old cautious reports are unchanged. The48-case pilot gives cautious22/24,
  17 downs versus escape24/24,0 downs under the same game rules. Keep both archer
  seed19 failures; bot policy gains are not gameplay improvements or human ratings.
- Thirty real flow/scene churn cycles leave no players, enemies or orphan nodes;
  warmed resource/node counts are stable. Shutdown resource/RID warnings and the
  old thread-notification crash remain unresolved. This is not a long-session or
  Windows/mobile qualification.
- Full regression: 915 tests, zero failed/broken, exit0. All eight post-fix
  archer reports exactly match their pilot reports, including the two retained
  cautious seed19 failures. Shutdown still reports 27 ObjectDB/21 resources
  plus RIDs; this is local validation, not a GitHub CI pass. No new Windows
  package, image, save schema, balance change or store/payment activation.
- Daily continuation is enabled from 2026-11-21 at approximately08:00 Hong Kong.
  It resumes the latest bounded work package, keeps evidence and permitted draft PRs, and
  stops instead of repeatedly reporting a complete external-validation block.
  It cannot self-certify9/10, automatically merge or activate stores/payments.

## Roadmap foundation — PR #15

The owner requested a robust plan to reach 9/10 on 2026-11-20. The documentation-only branch `codex/quality9-roadmap` starts from live default head `e98d416e60781bf479d4a6df413127758bceaf10`. [The R1 quality roadmap](QUALITY_9_ROADMAP_ZH.md) defines seven gated phases, a first-chapter experience, all 24 quality areas, player/device evidence, failure actions and the next five work packages. These are proposed targets, not completed features or improved scores. No game behavior, balance, assets or save schema changes in this planning work.

Published as [draft PR #15](https://github.com/QuantumPrediction/DoggyKnight/pull/15), not merged. Initial public commit `38a4b0d07b8bc5be820094b00a7a50e4bf7c72eb` and local `d5da0cb58af62ee43e5f7a7f3f68866d9c0acfa5` share tree `103a34bfc8f1663a224e348de355053a06603954`; the subsequent handoff only records publication. All local links in the five changed documents and all 731 tested source fingerprints were checked. No gameplay tests were rerun for this documentation-only change.

R1 prioritized R01 (archer 1-4 pressure attribution and a second fixed positioning policy) and R02 (native crash/resource lifetime diagnosis); current results are above. Validate combat changes before adding new spatial/objective prototypes. Windows is the first complete playtest target while retaining mobile controls; each platform needs its own hardware evidence. Keep current implementation branches and their publication status in view before starting another branch; the last merged game remains 0.9.1.

## Source and publication

- Repository: https://github.com/QuantumPrediction/DoggyKnight
- **Last merged game is 0.9.1 on default branch `claude/sleepy-hawking-8cvkvl`; current follow-up work is identified above.** The owner explicitly requested “please merge and analysis what's the ranking in every part” on 2026-11-20. [PR #14](https://github.com/QuantumPrediction/DoggyKnight/pull/14) is confirmed closed/merged at `ddd517bb9b91486488717bea6fdf21eb53c3bdf2`; its complete tree `7abbc78693b6c3287509a1053702653f1a0ca8df` equals the tested/documented PR head `b653742c6209fcf365bcdf8e6e7ee72e96503ce7`, including all ten PNGs. Preserve the newer stacked work when continuing; do not restart from default alone.
- The final head had zero check runs, zero commit statuses and no review/comment entries. Its 731 tested source fingerprints remain unchanged and the existing final log has 910 passes; no GitHub CI pass is claimed. No game test was rerun for this tree-identical merge. Known archer and native-crash concerns remain open despite the owner-approved integration.
- Screenshot publication block was resolved before this merge: the owner directly approved all ten original 0.9.1 PNGs for public upload. Screenshot commit `d54e8cd9ae81c0c4a689bd8465fca4034c632ce0` matched local `648f223`; hashes and public paths were verified. Earlier rejection/text-only notes are historical. See [publication mapping](validation/0.9.1/publication.json) and [screenshot index](validation/0.9.1/captures/README.md).
- Updated [quality review](GOLDEN_KNIGHT_QUALITY_REVIEW_ZH.md): overall provisional 6–6.5/10, a recognizable complete prototype/early test build. Stronger areas are identity, equipment/build systems and continuation; encounter variety, economy, balance, animation and target-device reliability still constrain the overall experience. Scores are design judgments, not player ratings or market ranks.
- On 2026-11-20 the owner explicitly requested “PLEASE MERGE” for the published 0.8.1/0.9.0 work. Its required dependency chain #9 → #10 → #11 → #12 → #13 was merged in that order. Each successor was retargeted to the default branch; merge commits preserve the implementation history.
- All five PRs are confirmed closed and merged. The final integration commit is `08e2ef4ef799a8e6df9876ba8f42d0439dc4fbd5`. Its complete Git tree `77ad0187f5c2459a27f7b659d5222b9cdea1ec32` is identical to PR #13 head `d7cafb5e4a58b813121e26a89d989b7499bc2e0e` (3,545 entries compared by path, mode, type and object SHA). The subsequent handoff commit changes only this file and `docs/status/LINE_INT.md`.

| Merged PR | Merge commit |
| --- | --- |
| [#9](https://github.com/QuantumPrediction/DoggyKnight/pull/9) | `bd7c814154e9a6f7292bcf01dfac8e000b8a1843` |
| [#10](https://github.com/QuantumPrediction/DoggyKnight/pull/10) | `3ac0a19553625e8c1cdc307ed1ccb61f670371cd` |
| [#11](https://github.com/QuantumPrediction/DoggyKnight/pull/11) | `b77f8b6a0a22c4be92c2e8d0a88659c516c4bd77` |
| [#12](https://github.com/QuantumPrediction/DoggyKnight/pull/12) | `5097b6dce854c3fccb991084ac84839bf241ac94` |
| [#13](https://github.com/QuantumPrediction/DoggyKnight/pull/13) | `08e2ef4ef799a8e6df9876ba8f42d0439dc4fbd5` |

- Historical snapshot mapping is preserved: public 0.8.1 `34e3ca95f058ad45707ef69510771ac08f16e127` and recovered local `84e10a4a692f004d502a506f1b1736dd79bcafbc` share tree `d860984cc31e68aefe9f2b22b19b1fe6a492263c`; local 0.9 implementation `563665e5f4f64fe4f0cd4c494014ab5ebd944cf4` and public `0872941e698b53a6ac60c857eb48443551eac3cb` share tree `bb0757c48e950446c9196d2fe644c5ca335f8d14`. Different commit IDs reflect the recovered/public parent chains.
- During the earlier merge-only operation, GitHub reported no statuses, PR workflow runs, reviews or review threads on the five original heads, and zero check runs on the final source head. Its existing 896-test log was inspected without rerunning an unchanged tree. The new 0.9.1 evidence below comes from fresh local runs, not GitHub CI.
- Earlier publication blocks and “not merged” notes in dated reports are historical. This merge approval covers this completed stack; it is not blanket approval for future merges or store/payment activation.

## Implemented behavior

0.9.1 adds a touch-transparent combat readout for actual class attack state, archer focus and learned roll protection/cooldown. Snapshots use the live player's clocks; pauses do not advance them and detached actors cannot overwrite the new HUD. Archer enemy tracking and locked aim use different shapes. Aiming origins cannot drift under crowd separation, and cancelled/duplicate releases cannot fire arrows. SignalWatcher and parameterized story-test callbacks now handle emitter lifetime correctly. Save v11 and balance numbers are unchanged. See [contract](requests/20261120-INT-combat-readability.md) and [validation](validation/0.9.1/README.md).

The recovered game has three classes, six chapters, 36 stages, four companions, 18 permanent items, common Lv5 / epic Lv9 caps, forging, boss pity and specified coin/gem purchases, illustrated armory comparisons, four-element engraving/resonance, stage checkpoints, Q/touch Bedivere guard and optional first-chapter guard lessons. Real payments remain disabled. 0.8.1 committed melee warnings use the actual impact geometry; crowd separation cannot move a committed soldier; captain summons respect the four-minion cap; cancelled/duplicate attacks and hit-triggered equipment control preserve recovery correctly.

0.9.0 replaces the existing first-chapter 1-1 mid-wave event with two routes per class: knight bulwark/vanguard, mage spellweaver/mistwalker, archer marksman/outrider. Each grants one existing starter trick and visible stat tradeoffs. Later upgrade offers include one legal related option when absent; evolutions retain priority and other choices remain. An unrouted run retains original offer/RNG behavior. No extra event pause was added.

First-chapter 1-2 trades recovery against snacks/current vigor, 1-3 trades a future basic-trick bonus against an immediate choice and damage risk, and 1-5 trades defense/mobility against reach/vulnerability. Remaining events, later chapters, endless and custom tables keep their existing behavior. Existing generated artwork is reused. Event cards now fit the larger descriptions and properly constrain portrait/icon sizes; upgrade UI displays the route and related choices.

Save **v11** adds a sanitized route in the chapter's safe-point data. v10 checkpoints default to no route and retain their existing build. Stage retry restores the previous route/skills, banked continuation preserves them, and new runs clear the route. Rebuilds do not compound modifiers. See [exact rules](BUILD_ROUTES_ZH.md) and [integration contract](requests/20261120-INT-build-routes.md).

## Current evidence and limits

- Final full regression: **910 tests, zero failed, zero broken files, exit 0**. Fourteen new tests cover real focus/roll/range/hitstop, pause/lifetime/layout, committed arrows and signal teardown. The freed-lambda/null-signal errors reproduced before correction are absent. Existing resource/RID warnings remain: 33 ObjectDB instances and 24 resources at full-suite exit.
- New matched 0.9.0/0.9.1 grids: **11/12 → 10/12 complete; 5 → 10 downs**. Same six routes, seeds7/19, normal damage, common1 earth, fixed60/speed1 and unchanged cautious/reactive route-aware bot. Marksman seed19 now reaches three downs at1-4; outrider seed19 still fails and outrider seed7 has two downs. This remains a material bot regression and a priority for follow-up, not improved balance.
- Read-only pressure follow-up reproduces both marksman seed19 reports exactly. Baseline clears with94 damage (71 melee/23 projectiles); candidate fails across three attempts with386 (324 ordinary melee/26 captain sweep/30 projectiles/6 crow). Candidate's first failure takes133. First three stages match. Investigate mixed attack pressure and archer positioning at1-4 before adjusting numerical balance.
- Historical native thread/Node notification signal11 remains unexplained. Both new grids and pressure follow-ups run without native crash, but successful repeats do not establish a fix. Original log and six earlier successful repeats remain in [0.9.0 evidence](validation/0.9.0/README.md).
- Five final staged OpenGL llvmpipe captures cover540×960,360×640 and390×844 simulated notch. Safe bounds/text fit pass; early capture errors/overlap are retained. Native Linux operator smoke confirms new-run archer selection, dialogue skip, movement, focus buildup/x1.35, automatic fire/recovery and keyboard/on-screen pause/resume. Not a human comprehension study, full clear, Windows/mobile/touch/controller test or audible music review; audio uses Dummy.
- New logs, paired reports, traces, screenshots and fingerprints: [validation/0.9.1](validation/0.9.1/README.md). Earlier evidence remains in its version directories. No seed replacement or numerical tuning to force passes.
- **No new Windows export or download package this turn.** The previously delivered Windows ZIP remains 0.8.1. Its matching-template pack checks passed previously; native Windows execution remains untested.

## Owner preference and next work

Keep replies brief. Do not proactively create/upload Windows ZIPs, standalone progress reports or recovery archives unless requested. Keep code, assets, documents, test records and screenshots in the authorized GitHub workflow. Publication and the existing #9–#14 merges are explicitly approved and complete; do not ask again for those completed actions. Future work can use draft PRs. This approval does not activate payments or stores.

Follow the [R1 roadmap](QUALITY_9_ROADMAP_ZH.md) for staged deliverables and acceptance criteria. Its phases are planned; the completed evidence remains listed above.

1. Continue R01 from the retained 48-case pilot and frozen escape policy. The old-policy failures are unchanged; do not rerun this pilot and call it new progress. Use traces to distinguish readable escape opportunities from overlapping attacks, then register one focused candidate and evaluate the roadmap development/confirmation grids. Preserve the paired failures and do not tune global HP around two seeds.
2. Observe unfamiliar players using both routes of each class and the new action/focus/roll indicators. Record comprehension and retry intent before a9/10 claim.
3. Reproduce/diagnose the native thread-notification crash and remaining resource warnings. The callback fixes above do not solve these; successful repeats alone are insufficient.
4. Validate target Windows/mobile hardware and controls/audio when available. Expand the proven first-chapter loop afterward. No popularity or 9/10 certification has been established.

Read `status/LINE_INT.md` for the latest integration checkpoint. Earlier dated notes and downloadable packages are historical and do not update automatically.

過往階段的完整專案狀態另存快照：[第 57 號 PR 基準所帶的專案歷程](PROJECT_STATE_before_illuminated_bestiary.md) · [上一輪 v31](status/20261204-storybook-fieldcraft.md)
