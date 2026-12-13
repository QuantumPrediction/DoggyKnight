# Integration checkpoint — Flagship App Store Candidate (`v1.1.0-rc1` on `antigravity/appstore-flagship-v2`)

## 2026-12-13 · `1.1.0-rc1` · `antigravity/appstore-flagship-v2`（統一 PR #63–#69 + Sprint 14 旗艦打磨，Draft PR 待檢閱）

- **分支與基線**：基於 `refs/remotes/pr/69`（`int/first-testers` @ `f766c3d`，完整承接 `rc6`–`rc18` 54 筆提交與預設分支 `05d783e`），未合併、未啟用任何 live SDK，且 `assets/illustrated/**` 零改動。移除未引用之 30,931 行 `docs/validation/first-testers/{baseline,metrics}.json`。
- **實作摘要**：120Hz ProMotion（`DisplayProfile` + `AppLifecycle` 冷啟動/前景套用）、語意化 CoreHaptics（`Haptics`）、fail-closed 30 成就 + 2 榜單 `GameCenterService` + 頂部 `AchievementToast` + `JourneyPanel`「榮譽」分頁、五聲音階經驗連響／連擊和聲／雙招共鳴爆裂／鎏金斬影／彈性暴擊跳字、Okabe-Ito 色覺友善網格預警（保持 4 參數覆寫相容 `VineWarning`）、精簡 HUD 與雙欄無障礙設定、12 道聖光拔劍、小螢幕 `HeroClassSelect` 無裁切排版、15 張零 PC 熱鍵多場景三語 `1080×1920` 宣傳卡、16.0 秒 `1080×1920` 30fps App Preview MP4（`2.72 MiB`）、`game_center_manifest.json`、`APP_STORE_EDITORIAL_PITCH.md` 與 `ART_ORDER_04_FLAGSHIP_JUICE.md`。
- **實測驗證**：Godot 完整回歸 **`1,336 / 1,336 PASS`**（`0 failed, 0 broken files, 0 script errors`）、Web **`32 / 32 PASS`**、實機匯出 PCK **Android `76.22 MiB`（`79,921,360 B`）／iOS `76.22 MiB`（`79,921,424 B`）< `80 MiB`**、`preflight_mobile.py` **6/6 PASS**（`1,728 / 1,728` 三語鍵、`2,226` Noto CJK 字形 0 缺字、5 大 live SDK 旗標皆為 `false`）、OpenGL 實拍與預告片聯絡表目視驗收通過。既有 Godot 結束時殘留資源警告維持原狀。
- **下一步具體行動**：擁有人審查並合併草稿 PR（並關閉已整併的 #63–#69）→ 填入 Apple Secrets 觸發 `iOS TestFlight` → 真機 iPhone 實測 + `G1` 真人盲測 → 派發 `ART_ORDER_04_FLAGSHIP_JUICE.md` 給 ChatGPT → 軟發售驗證留存與遞交 Apple 編輯自薦信。

## 2026-12-12 · 1.0.0-rc18 · 未發布

以 int/playtest-ready 的 2cbdbe1 為基線，分支 int/first-testers。依序審查草稿 #67（基於 int/chapter-one-counterplay）、#68（基於 int/first-minute-impact）及本輪（基於 int/playtest-ready）。合併由擁有人處理。若要重驗，將本分支 tools/first_minute 複製到基線，兩邊先匯入 Godot 4.7.2 資源，再於 X 顯示下用 measure.py 順序產生 baseline.json 及 metrics.json，放在同一目錄。未授權公開驗收檔案。

既有公開站仍為獨立的 rc21。rc17、rc18 均未上線。未移除任何線上內容，未壓縮圖鑑。第四章字幕保持原位，仍待擁有人追認。

## 2026-12-12 · 1.0.0-rc16 · [草稿 PR #67](https://github.com/QuantumPrediction/DoggyKnight/pull/67)

由 PR #66 的 7346a3a 開出 int/first-minute-impact，程式及驗收工具 953a32d。開場 4 頁，控制時間 11.0 秒。1-1 擊倒 76 隻，兩張升級卡相隔至少 27.97 秒。路線移到 1-2。首訪回條僅供離線複製，公開站未發布此版。Godot 1,325 項、Web 31 項通過。[驗收紀錄](../validation/first-minute/README.md)及[真人試玩套件](../validation/first-minute/PLAYTEST_KIT_ZH.md)。章末文字與預警視線仍待修，G1 真人 0 份。

[rc15 整合版記錄](../validation/recruitment/README.md)為 70/100，餘 30。rc16 沒有新的真人驗收項目可加分。rc13 的 62 點與 rc15 的 70 點之間欠缺 rc14 的獨立提交，這裡引用上次整合版記錄，並未獨立重算 70 點。

## 首章整合分支補記（2026-12-12）

- rc11 · 8477ad9 · [八位英雄必殺起手、出招與收勢](../validation/ultimate-signatures/README.md)，有減少動態版本，手機體感待驗。
- rc12 · cc21e1d · [森林提燈與海崖石盤的四種解法](../validation/field-objectives/README.md)，玩家能否自行發現仍待驗。
- rc13 · f99b029 · [第三至六章頭目的走位反制](../validation/boss-openings/README.md)，無提示真機操作待驗。
- rc14 · 此分支沒有獨立提交。[7346a3a 的說明](../validation/recruitment/README.md)及版本差異顯示從 rc13 直接升至 rc15，不能確認整合站 rc14 的內容已併入。
- rc15 · 7346a3a · [戰報碎片招募與取消、確認、讀檔](../validation/recruitment/README.md)，48 組平衡測試屬整合試玩版，本分支的真人留存未驗。

**2026-12-12 · 1.0.0-rc10 · 三職業極限閃避反擊。** 分支 `int/chapter-one-counterplay`，接續 PR #66 的 rc9（13a22e9）。金毛騎士停步迴旋斬、月賢者在落點和施法處同時引爆星印、森林遊俠命中後轉射側敵。九組固定站位驗收、完整回歸 1,299/1,299、Web 25/25、三個遊戲資源包的實際反擊全部通過。新騎士存檔完成六章並在另一程序讀回。公開試玩第 40 版，製作進度由 48 升至 53/100，待完成 47 點。下一項是雙平台 6–8 位首次玩家無提示試玩。[本輪實拍、數據及限制](../validation/dodge-counters/README.md)。

**1.0.0-rc9 · 首章首次試玩與手機戰鬥舒適度。** 接續 PR #66 的 rc8（e1d20f6），分支 `int/chapter-one-counterplay`。六種中斷後誤放修正，八位英雄共 32 組必殺／震動回歸，提供獨立的新玩家入口。完整製作進度 48/100，待實體雙平台與 6–8 位首次玩家驗收。[本輪驗證與前後實拍](../validation/mobile-comfort/README.md)。

**2026-12-11 · 1.0.0-rc8 · 綠騎士回鞭與盾犬戰報。** 接續 PR #66 的 rc7（95a86e1），分支 `int/chapter-one-counterplay`。第二章實際藤尖、傷害及回鞭落空硬直共用 Boss 時鐘；首章戰報使用玩家該關的護陣／反擊次數。兩款手機資源包通過讀回，首次玩家與實機仍待驗。 [本輪實拍與驗證](../validation/chapel-counterplay/README.md) · [正式版工作進度](LAUNCH_PROGRESS_ZH.md)。

**2026-12-11 · 1.0.0-rc7，第一章守橋戰。** 在 rc6（940c17d）上實作盾犬截停真身黑騎士、柴犬／柯基各四張動作原畫與專屬必殺印記、免費角色按碎片缺口顯示關數。1-6 網頁捷徑使用獨立存檔。配對重播中金毛剩餘活力由 88 變為 100。Android／iOS 資源包各 76.09 MiB。下一階段重點為首章實機與陌生玩家無提示測試。 [場景、測試與實拍](../validation/bridge-guard/README.md)。

**2026-12-10 · Web playtest 1.0.0-rc6.** Integrated the current default branch (05d783e), battle clarity and performance, adaptive mobile aiming and shield counters. The Web exporter now uses the configured launcher artwork. Godot read the exported 36 rooms, the Web transport suite passed 22/22 and the browser compiled the engine and verified the six-chapter payload. [Play](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Shield timing evidence](../validation/counter-window/README.md).

**2026-12-10 · Local follow-up on `int/mobile-aim-review`, parent `e9474ec`.** Borrowed-shield counters now show approach/stop guidance at actual normal attack range, and Dawn Knight’s empowered normal beam spends the guard charge on contact. 1,280 regressions passed. Both mobile packs read back successfully at 75.00 MiB. Two new-profile knight replays cleared 1-3, first counters at 29.73 and 31.22 seconds. Four matched OpenGL pairs isolate the HUD. Local commit only. Next evidence: observe whether new players release the stick at the indicated range on physical devices. [Validation and before/after images](../validation/counter-window/README.md).

**2026-12-10 · Local integration candidate `int/mobile-aim-review` from `art/battle-clarity@042d86a`.** Directed ranged ultimates, adaptive thumb timing and the 500 MiB internal budget were rebuilt after the previous unpushed workspace was lost. Earlier unpushed Boss/art changes are outside this reconstruction. Nine gestures, 216 input replays, five main sweeps 24/60 → 60/60, 1,276 passing regressions, two packed readbacks at 75.00 MiB. No physical-device playtest or signed build. The preceding public push was blocked by approval review and no publication is recorded for this candidate. Next: observe first-time Chapter 1 players and compare Boss casts on physical devices. [Product review, controls and screenshots](../validation/thumb-aim/REVIEW_ZH.md).

2026-12-07 (Hong Kong). Default branch **`claude/sleepy-hawking-8cvkvl`** ([PR #54 — MERGED `67e5dbf`](https://github.com/QuantumPrediction/DoggyKnight/pull/54)) unifies `codex/mobile-phase2` (#53), Antigravity Sprints 1–13 (`1c410c8`), and ChatGPT PRs #55–#62 (`ART_ORDER_01` + v30–v33 + `ART_ORDER_02` Complete + `ART_ORDER_03` Complete). All 32 superseded stacked PRs (`#24`–`#53`, `#55`, `#58`; `#23` auto-merged) were closed per owner authorization (**0 open PRs remaining**). [Protocol](../collab/DUAL_AI_PROTOCOL.md) · [ASGA Playbook](../collab/ASGA_PLAYBOOK.md) · [ART_ORDER_03 (Accepted)](../collab/ART_ORDER_03_STORY_AND_HEROES.md) · [ART_ORDER_02 (Completed)](../collab/ART_ORDER_02_HIT_GAME_LAUNCH.md) · [Launch Runbook](../../export/LAUNCH_RUNBOOK.md) · [Preflight Audit](../../export/preflight_mobile.py) · [OpenGL Audit](../validation/dual-ai-foundation/README.md).

- Integrated & Live Audited ChatGPT PRs (#55–#62 — ALL **PASS**): Art Order 01 (#55), v30–v33 (#56–#59), Art Order 02 Part 1 (#60) + Part 2 (#61, `1640558`), and Art Order 03 (#62, `00380d3`).
- Completed Antigravity Sprints 1–13:
  - S1–S12: Commercial foundation, trilingual 100% + zero-Tofu Noto CJK, 30-tier Knight's Pass, Wardrobe + `skins_art.json` portraits & combat auras, 6-hero & Boss Round Table Cut-In, Forge Odds & Privacy compliance UI, pure dog-kingdom lore closure, 12-SKU price sync + Royal Forge/Starter rebalance + 30-day `MonthlyBlessing`, `ControlsConfig` (Left-Handed HUD + Double-Tap Ultimate), Universal Active Quick-Dash + Perfect Dodge Counter (`DashControl`), All-4-Companion Round Table Rally, Weekly Mutated Endless Trials (`EndlessSeason`), `360×480` Victory Share Card PNG (`export_share_card_live`), PR #62 (`ART_ORDER_03`) live acceptance, and `-5.12 MiB` real mobile PCK diet (`79.92 MiB -> 74.80 MiB`).
  - **S13 — Wave 2 Finale: True Playable Multi-Breed Round Table Heroes, Interactive Excalibur Pull & Direct Title Pass Shortcut (`v1.0.0-rc5`):** Promoted `Sir Lancelot` (Shiba Inu Silver-Lance Knight: Ch.2 free / `180 Gems` early, `+12%` speed, `+28%` extended piercing silver lance) and `Sir Tristan` (Corgi Harp Bard Knight: Ch.4 free / `240 Gems` early, `+4%` speed, `-10%` attack CD, Sea-Breeze Ballad `+10` Vigor ultimate heal) into genuinely playable Story & Endless heroes persisted in `user://round_table_heroes.cfg` (`Characters.IDS.size() == 6` and save schema v13 100% untouched), rendering `party_sheet.png` Rows 1 & 2 in battle via `ActorSkin`, preventing duplicate AI companions, and updating HUD, solo `CutIn`, `360×480` Victory Share Card PNG, `HeroClassSelect` `RoundTableBar`, and `JourneyPanel` deploy/unlock buttons. Added interactive tactile `ExcaliburPullOverlay` after Chapter 1 `prologue` on live displays (auto-bypassed headless) and direct golden `PassShortcutButton` on Title `CommerceRow` opening `JourneyPanel` straight to the `"pass"` tab.
  - **Launch Ops Verification & Store Console Kit:** Built & verified real Godot 4.7.2 `doggyknight-debug.apk` (`127.81 MiB`) and Gradle `doggyknight-release.aab` (`122.50 MiB`, est. `arm64-v8a` download `97.79 MiB < 200 MiB`, API 24→36, `VIBRATE`-only, `zipalign -c -P 16` PASS, `check_16k.py` `LOAD align 16384 -> OK`, `jarsigner` verified; receipt in `docs/validation/dual-ai-foundation/android-16k-verification.json`, ephemeral keystore deleted). Installed preflight-gated `.github/workflows/ios-testflight.yml`, upgraded trilingual Commercial v1.0 privacy policies + static HTTPS `store/privacy/index.html`, removed stale `"尚待開放"` from `UI_SHOP_AD_FREE_DETAIL`, and generated SSOT `store/console/skus_google_play.csv` & `store/console/skus_app_store.json`.
- Verification: `/usr/bin/python3 export/preflight_mobile.py` **PREFLIGHT PASS (6/6 gates, `75.31 MiB` estimate, real exported Android AAB `74.8255 MiB` / iOS `74.8256 MiB < 80 MiB` PCKs, real Gradle AAB `122.50 MiB` 16 KB verified, `1,201` strings + `411` story = `1,612 / 1,612` trilingual keys, 0 missing glyphs across 3 bundled fonts, all 4 live SDK flags fail-closed)**, **64 live OpenGL frames visually audited**, `test_project_settings` + `test_export_presets` + `mobile` (`111/111`) PASS after final copy polish (full suite `1,271 / 1,271 PASS` verified at `1c410c8`). Known Godot exit resource warnings persist.
- Remaining / Next: External owner account steps only — host `store/privacy/index.html` with live support email, import `store/console/skus_google_play.csv` / `store/console/skus_app_store.json` + 18 promo images to Play Console / App Store Connect (13+ General Audience), configure Apple CI Secrets & upload keystore, then flip live SDK flags on a dedicated release branch per [`export/LAUNCH_RUNBOOK.md`](../../export/LAUNCH_RUNBOOK.md). All 4 live payment/ad/analytics/cloud flags remain safely `false`.

[本次交接前的完整整合紀錄](LINE_INT_before_illuminated_bestiary.md)
