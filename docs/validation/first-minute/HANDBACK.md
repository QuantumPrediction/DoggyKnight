玩家現在翻 4 頁、長按拔劍後就能走動。固定點按測試從 24.2 秒縮至 11 秒，首次擊倒由 29.25 秒提前至 13.27 秒。第一關由 16 隻增至 76 隻，首次升級可選連雷、彗星或迴風。兩次選卡最少相隔約 28 秒。

**整體沿用 rc15 整合版上次記錄的 70%，餘下 30%。** 這輪沒有新增真人驗收分數。章末提示仍會遮擋部分畫面，rc16 未發布，請先不要轉發公開試玩連結。

## R16 交回

- 分支 `int/first-minute-impact`， [草稿 PR #67](https://github.com/QuantumPrediction/DoggyKnight/pull/67)，base 為 `int/chapter-one-counterplay`。
- 基線 `7346a3a06c52837ac9c5a119cfdae3de9eeef7ec` → 最終受測程式 `953a32d56b9add2ba78f1ae0aae96560928ffc21`。此後只有證據和文件，交回前一筆為 `91dcc9a856071e18946c2e34420c731edbb58e48`。
- W0 合約、交接及量度用 56254a3、3ad5806、5db6da8、953a32d、91dcc9a。W1 開場用 7fd8742。W2 取景與編隊用 5ae617a、7f2efcb、dbc4359、f3a0089。W3 卡片用 1ead0dc、82092ed。W4 回條用 4ef3bd4、d1d5e4a、157b56d。W5 商店圖用 93da523。

## 指標表

390×844 在前，360×640 在後。三語字數按繁中、日、英排列。秒數取戰鬥時鐘，A2 由按下開始計算。

| 編號 | 基線 | 本輪 | 門檻 | 達標 |
|---|---|---|---|---|
| A1 開戰前頁數 | 12 | 4 | ≤4 | 是 |
| A2 可操控 | 24.2 秒 | 11.0 秒 | ≤20 秒 | 是 |
| A3 故事 | 411 鍵／語 | 411 鍵／語，8 頁後移 | 不減 | 是 |
| B1 主角高度 | 62 px，7.35%／9.69% | 82 px，9.72%／12.81% | 9–13%，六戰無遮擋 | 高度過，遮擋未過 |
| B2 擊倒 | 16 | 76 | ≥40 | 是 |
| B3 平均同屏 | 1.05–1.79 | 4.43–8.31 | ≥4 | 是 |
| B4 同屏峰值 | 4 | 10–19 | ≥8 | 是 |
| B5 空場 | 15.3–38.7% | 2.5–6.0% | ≤10% | 是 |
| B6 首殺／第十殺 | 5.08–5.73／30.70–31.58 秒 | 2.28–2.92／7.08–10.83 秒 | ≤3／15 秒 | 是 |
| B7 通關 | 40.7–49.7 秒 | 46.7–56.7 秒 | 45–75 秒 | 是 |
| B8 通關／倒地／最大受傷 | 12/12、0、16 | 12/12、0、0 | 12/12、0、≤16 | 是 |
| B9 等級／零食 | 3／22 | 3／22–26 | 3／18–26 | 是 |
| B10 整體／1-2 | 12/12，首試 11/12，通關擊倒 24 | 12/12，首試 12/12，擊倒 60 | ≥11/12，兩項不退步 | 是 |
| B11 1-2 密度／空場 | 1.47–3.86／14.1–28.6% | 5.40–9.45／4.1–6.4% | ≥3／≤15% | 是 |
| B12 p99／頭目中位數 | 2,070／1,678,492 µs | 3,188／1,719,144 µs | ≤2 倍／≤1.05 倍 | 是 |
| C1 開卡／最短間隔／首卡擊倒 | 3／0.03 秒／7 | 2／27.97 秒／29–34 | ≤2／≥15 秒／≥10 | 是 |
| C2 百分比或代價 | 有 | 無 | 無 | 是 |
| C3 說明最長 | 35／26／67 | 13／16／51 | ≤16／24／60 | 是 |
| C4 起步路線 | 1-1 | 1-2 第一波前 | 首關結算後，效果不變 | 是 |
| C5 三招差異 | 0／0／1.47% | 3.482／3.750／3.838% | 每招 ≥3% | 是 |
| D1 Godot | 1,320 通過 | 1,325 通過，0 失敗，0 腳本錯誤 | ≥1,325，退出碼 0 | 是 |
| D2 Web／預檢／審核 | 29／6／76.62 MB | 31／6／76.65 MB | 全過，≤78 MB | 是 |
| D3 舊存檔 | v13 產生 3 份 | v13 續玩 3/3 | 不升版，3/3 | 是 |
| D4 付款／廣告／上報 | 全關 | 全關 | 全關 | 是 |
| D5 三語介面 | 各 1,217 鍵 | 各 1,243 鍵 | 全覆蓋 | 是 |
| D6 文件 | 本輪新增 0 | 含合約及止損紀錄共 21 份，少於 4.60 MB | ≤30 份、≤6 MB | 是，按第 8 節另記遮擋 |

## 實際執行的指令和結果尾段

六項退出碼均為 0。下列為 rc16 的最後五行，發行審核只有四行。暫存路徑以相對路徑表示。

```text
$ TEST_TIMEOUT=1500 tools/run_tests.sh
ERROR: 28 resources still in use at exit (run with --verbose for details).
   at: clear (core/io/resource.cpp:822)
ERROR: 1 RID allocations of type 'P11GodotBody2D' were leaked at exit.
ERROR: 1 RID allocations of type 'PN13RendererDummy14TextureStorage12DummyTextureE' were leaked at exit.
全部測試通過。

$ node --test tests/web/*.test.cjs
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 203.837933

$ python3 export/preflight_mobile.py
Payload breakdown: {'ctex_mb': 38.67, 'audio_fonts_imported_mb': 25.72, 'raw_icon_splash_mb': 3.72, 'icu_and_meta_mb': 5.6, 'code_data_mb': 2.93, 'estimated_pck_mb': 76.65}
i18n stats: {'strings_total_keys': 1243, 'strings_en_translated': 1243, 'strings_ja_translated': 1243, 'story_total_keys': 411, 'story_en_translated': 411, 'story_ja_translated': 411}
AUDIT PASS: All pre-submission commercial gates satisfied.

PREFLIGHT PASS: Native Android AAB & iOS Xcode store package ready for signed export.

$ python3 export/release_audit.py
=== Golden Knight Commercial Release Audit ===
Payload breakdown: {'ctex_mb': 38.67, 'audio_fonts_imported_mb': 25.72, 'raw_icon_splash_mb': 3.72, 'icu_and_meta_mb': 5.6, 'code_data_mb': 2.93, 'estimated_pck_mb': 76.65}
i18n stats: {'strings_total_keys': 1243, 'strings_en_translated': 1243, 'strings_ja_translated': 1243, 'story_total_keys': 411, 'story_en_translated': 411, 'story_ja_translated': 411}
AUDIT PASS: All pre-submission commercial gates satisfied.

$ python3 tools/measure_opening_pace.py --output ../logs/rc16/pace.json --jobs 4
mage 7 cautious opening_complete
archer 7 escape opening_complete
archer 7 cautious opening_complete
archer 19 escape opening_complete
archer 19 cautious opening_complete

$ python3 tools/first_minute/measure.py --output docs/validation/first-minute/metrics.json --frames ../logs/mfinal --checks ../logs/rc16
commit 953a32d56b9add2ba78f1ae0aae96560928ffc21
A1 4 A2 11.0
B1 [82, 82] B12 3188 1719144
C5 [('arc_rune', 3.482), ('starfall', 3.75), ('gale_disc', 3.838)]
wrote docs/validation/first-minute/metrics.json
```

## 證據檔案

[驗收目錄](https://github.com/QuantumPrediction/DoggyKnight/tree/int/first-minute-impact/docs/validation/first-minute)位於 `docs/validation/first-minute/`。

- 數據與流程見 `baseline.json`、`metrics.json`、`checks.md`、`README.md`。
- 實拍見 `intro.webp`、`framing-variants.webp`、`battle-390x844.webp`、`battle-360x640.webp`、`boss.webp`、`cards-390x844.webp`、`cards-360x640.webp`、`techniques.webp`、`receipts.webp`、`store.webp`。
- 試玩見 `PLAYTEST_KIT_ZH.md`、`robot.txt`、`robot.json`、`robot-aggregate.md`。機器人打到 1-3，逐欄、改一字和重複匯入檢查均通過。商店來源見 `store/screenshots/action_sources.json`，重拍 15 張均與提交相同。

## 被修改的既有測試

- `tests/line_b/story_doc.gd` 供 `test_every_script_matches_story_md_line_by_line` 使用。原稿順序改按演出分成 2／2／13 行。逐行比對保留，新增 17 鍵各一次的檢查。
- `tests/line_b/test_chapter_data.gd` 的 `test_chapters_ramp_and_each_5_is_the_hardest_normal_level`、`test_star_goals_are_sensible` 原以完整血量逐隻估時。密集陣改按實際血量、攻擊次數、俯衝及波間距估時。逐關 90%、各章最難關及原星級比例上限不放寬。
- `tests/line_b/test_level_data.gd` 的 `test_level_contents` 由第二波純烏鴉改驗 6 烏鴉加 14 前排。`test_estimated_length_and_level_ups_are_on_target` 由每敵給經驗改依編隊間隔，另驗 19／20 經驗，仍要求升 1 至 2 級。
- `tests/line_b/test_flow.gd` 的 `test_results_have_exactly_the_contract_keys` 只把訊息的 21 經驗改為 19，兩項把戲、等級 3 和結算欄位斷言不變。
- `tests/line_b/test_spawn_patterns.gd` 的 `test_levels_have_identity_and_a_climax` 原要求末波額外等至少 1 秒。為減少空場，首兩關改驗額外 0 秒、波間 0.35／0.40 秒，其他關不變。
- `tests/integration/test_choice_card_input.gd` 的 `test_first_chapter_route_and_upgrade_resume_the_real_flow` 由 1-1 選路改驗 1-1 無卡、舊選單解除連接、1-2 開路線，鍵盤及暫停檢查保留。
- `tests/routes/test_route_flow.gd` 的 `test_production_first_event_chooses_route_and_retry_restores_boundary` 由首關選路、重試無撲擊，改驗 1-1 先結算、1-2 路線只加一次撲擊，重試完整保留先前升級。
- `tests/routes/test_shield_echo.gd` 的 `test_optional_shot_replaces_one_foe_and_keeps_all_other_rooms` 由 9／11 改驗 38／40 隻，另驗 1-2 只替換一名前排。`test_checked_trial_stays_in_one_session_and_retry_opens_without_it` 由首關改驗 1-2 開波前借盾，保留困難、無盡及重試限制。

## 偏離本單的地方

- 四個量尺原封不動。基線重跑是 12/12，工作單是 11/12。本機弓手 7 cautious 首試過關，19 cautious 在 1-2 倒一次再過。兩次獨立比較的遊戲欄位一致，跨機差異未查明。B11 包含失敗嘗試。
- 本機用 Xorg 虛擬顯示器和 Mesa OpenGL 實拍，沒有 xvfb-run。身高按第 1 秒同幀遮罩量，舊版 62 px，與工作單估計約 52 px 有差異。
- 第 8 節要求記錄未過項目，故另建 `docs/IMPOSSIBLE.md`。未調第四次取景。首訪公開站保留原版，這裡沒有匹配的 Godot 4.7.2 Web 匯出模板。未合併任何 PR。

## 未驗證

真人回條 0 份，G1 尚未判定。未驗證雙平台真機觸控、長時間熱機、聲音、瀏覽器剪貼簿、無障礙及正式商店服務。rc15 的 70 分來自整合版，rc14 缺少獨立提交，未能在這條分支逐點重算。

## 學習紀錄

- 取景 1.61／1.85 在短屏高 85／97 px，均超過 13%。採用 1.55，三案 B8 都過。六戰都有預警，但第 2、3、4、6 章提示與頭目重疊，部分下方按鈕也遮紅線，已列入止損紀錄。
- 54 隻版有兩案未完成，60 隻版最快 41.2 秒、最多 31 零食。76 隻版通過數值門檻，12 案零受傷，盲測須留意難度。
- 首輪回歸有 9 項失敗。修正編隊經驗、缺字、翻譯鍵及測試預期，再解除離場選單的事件連接。最終退出時仍有 43 個 ObjectDB 實例、28 項資源及 RID 警告。基線為 39 個實例、27 項資源。

### ASGA 治理裁決

- 監證師核對兩版各 12 案、同幀對照及六章實拍，保留未通過畫面。
- 架構師確認沿用 PlayLog 和 v13，未新增網絡請求，三個 SDK 開關維持關閉。
- 代碼詩人確認開場保留拔劍和 17 個故事鍵，三語卡面達標，頭目視線待修。
- 審計師判定**未通過整體驗收**。六條指令均成功，章末遮擋未解決，rc16 未發布，真機和真人驗收仍待完成。
