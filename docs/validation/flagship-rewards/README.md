# v1.1.0 修復驗收紀錄

2026-12-14 · `int/flagship-rewards-and-readability` · Godot 4.7.2.stable.official.ed1daf0bf

**供審核，暫緩合併與發布。** 基線為 Antigravity 的 [PR #70](https://github.com/QuantumPrediction/DoggyKnight/pull/70) 合併點 `5939f87`。這輪保留存檔 v13、應用版本 1.1.0 和原有五個關閉中的服務設定。線上試玩站仍是另一套 rc21，未更新。完整逐局數據、重測、PCK 雜湊與版面讀數見 [metrics.json](metrics.json)。

## 九項離線成就

| 成就 | 實際記錄條件 |
| --- | --- |
| `perfect_dodge_counter` | 極限閃避後的近戰反擊或遠程投射物使目標 HP 減少。揮空、普通攻擊和只發射未命中都不算。 |
| `shield_guard_hero` | 受保護時擋住投射物、截下橋上衝鋒或實際減傷。單純呼叫同伴不算。 |
| `synergy_spark` | 雙招組合的額外攻擊命中。 |
| `campfire_pats` | 營火旁首次有效摸頭。滿意度已滿時也能摸頭。 |
| `royal_wardrobe` | 成功寫入非預設時裝。僅擁有或預覽不算。 |
| `epic_forge` | 史詩武器或護甲升級且主存檔成功。 |
| `recruit_lancelot` | 通過第二章或已儲存提早招募。 |
| `recruit_tristan` | 通過第四章或已儲存提早招募。 |
| `full_roster` | 持有六位常規英雄和兩位圓桌英雄。限時體驗、未驗證的全英雄標記都不算。 |

沿用原有本機獎章和待同步清單，重複事件只通知一次。舊進度只回填可由章節和永久持有狀態證實的項目。沒有紀錄的過往戰鬥、鍛造等一次性動作需再次觸發。寫獎章失敗時不回報解鎖。提早招募如已扣寶石但英雄檔寫入失敗，會嘗試回寫退款。若退款也無法寫入，回傳 `refund_save_failed`。兩個檔案之間的斷電恢復仍有限制。

首次新增的 8 項測試在原程式上失敗。修復過程再加入預警幾何、隊長狀態、遠程命中、招募失敗與退款、特效重用測試。全套結果見下表。兩份乾淨 PCK 的相同操作均由摸頭 28 → 30 但沒有獎章、兩名英雄可出戰但未獲章，變成三枚獎章均能讀回。真實 Game Center 未啟用。

## 1-4 的實際傷害與出場節奏

每職業的種子順序均為 1、3、7、11、19、42。現用原版 `measure.chapter` 和 `playthrough_bot`，固定每秒 60 幀、謹慎策略、無裝備、關閉主動護陣。每局使用隔離存檔。18 局都首次通過第一章六關，已進入第二章才到 640 秒模擬上限。這個結束代碼為 1，不能解讀成全遊戲破關。基線本機的第一章 108 筆勝負、時間和傷害均與 [R18 歷史量度](https://github.com/QuantumPrediction/DoggyKnight/blob/f766c3d83e16e4cedb9225a2b3a1b338d4a53b2b/docs/validation/first-testers/metrics.json) 一致。

| 職業 | 基線首次受傷 | 候選首次受傷 | 中位數變化 | 最短用時 | 首次通過 |
| --- | --- | --- | --- | --- | --- |
| 弓手 | 46、9、28、38、20、77 | 38、51、36、43、28、53 | 33 → 40.5 | 70.53 秒 | 6/6 |
| 法師 | 27、36、0、40、18、64 | 17、26、8、18、45、26 | 31.5 → 22 | 63.42 秒 | 6/6 |
| 騎士 | 25、17、15、18、17、19 | 19、14、10、29、19、13 | 17.5 → 16.5 | 67.60 秒 | 6/6 |

以下為調整前各六局按來源合計的最終受傷。診斷副本以波數、召喚來源和攻擊者作標記，在扣除無敵、防禦等效果後記錄訊號，逐局總數與未插入標記的測試相符。正式版本不含診斷標記。每次受傷的分類合計見 `baseline_final_damage`。

| 職業 | 第 1 波揮擊 | 第 1 波箭 | 第 2 波揮擊 | 第 3 波排定揮擊 | 第 3 波召喚揮擊 | 第 3 波箭 | 隊長橫掃 | 隊長擲叉 | 合計 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 弓手 | 60 | 0 | 18 | 63 | 36 | 16 | 14 | 11 | 218 |
| 法師 | 30 | 0 | 0 | 90 | 27 | 24 | 14 | 0 | 185 |
| 騎士 | 9 | 15 | 24 | 8 | 18 | 8 | 27 | 2 | 111 |

- 第三波兩類近身揮擊合計佔遠程受傷 216/403。基線路線下，騎士已命中傷害的倍率為 0.2–0.3，遠程為 0.85–1.0。這次差異與測試選的成長路線相關，不能視為全職業固定減傷。查核位置在 `game/actors/enemies/scarecrow.gd` 第 238 行、`enemy_base.gd` 第 535–541 行、`boss_base.gd` 第 135 行、`game/combat/enemy_projectile.gd` 第 219 行、`game/actors/player/player.gd` 第 291–315 行、`game/combat/combat_math.gd` 第 13–16 行、`game/flow/level_session.gd` 第 277 行。
- 採用第一個出場方案。第三波後排三名稻草人由 12.5 秒延至 14.5 秒，兩名角落弓兵由 16 秒提前至 12 秒。保留敵人、招式、傷害、掉落和 AI。最高受傷下降，弓手中位數上升。1-1 至 1-3 共 54 筆無差異。後兩關的局面會隨出場次序改變，例如弓手 1-5 傷害中位數 8.5 → 15，1-6 仍是 0。
- 另用乾淨的 `7293c9a` 和候選版各重跑弓手 11、42，舊版為 38、77，候選版為 43、53，各一次通過，與主測一致。本機沒有重現外部舊紀錄的 4/6。固定引擎、時間步長、策略和獨立存檔後，仍未取得另一台機器首次分歧的幀，跨機原因及未公開種子表現未定。

## 提示與預警

原來的 `scarecrow_captain.gd` 第 154–166 行在等待與追擊時送出空字串，`hud.gd` 第 1071 行就把提示隱藏。追擊會在接近玩家或時間到後切換，舊版日文 390×844 三次分別為 659、659、636 幀。未能單獨證實跨機或語言間的時序差異來源。新版本按實際階段顯示等待及側閃提示，倒下時即清空。沒有調攻擊時間或按語言補秒。

| 檢查 | 量度結果 |
| --- | --- |
| 隊長 1-4 | 繁中、英文、日文，各 390×844、360×640，每組三次均為 899 幀，門檻 659 幀。 |
| 其他六場頭目 | 2-6 的六組均為 226 幀，其餘五場原先沒有該提示條，仍為 0。 |
| 版面 | 42 種組合的進場範圍及提示條量度中，裁切、狀態框與角色矩形重疊均為 0。 |
| 警示幾何 | 42 組加 12 次重測，共 38,700 幀、39,442 筆預警資料。中心、方向、尺寸及數量相對舊算法均無差異。 |
| 像素與觸控 | 尚未驗收。這台環境的 X 伺服器無法建立顯示連線，headless 僅支援 dummy。未製作替代截圖。 |

UI 不再讀取戰鬥節點。每個可見預警只交出所屬視窗的數值，沿用原本 16 筆上限與按鈕材質。U3 單項邊界測試在 `7293c9a` 的末段是 `reads AttackTelegraph`、`reads "combat_fx"`、`1 tests, 1 failed, 0 broken files`，現版顯示 `ok test_ui_never_walks_combat_warnings`。54 次無畫面量度中有 10 次在退出時報未釋放資源，保留在 `exit_warning` 欄，尚未定位。貼圖重用後，另以 360×640 英文 2-6 開啟詳細日誌重試四次，均沒有重現警告。這不能推論實機長時間使用的記憶體狀況。

## 揮劍貼圖與幀時間

`SwingTrail` 的壽命短於兩次揮劍的間隔。原版以短效節點持有特效圖，節點回收後弱引用變為空值。改在場地的特效層使用既有 `FlagshipArt.retain_for`，同一場地的下一劍就能重用貼圖。沒有加入全域常駐快取。修復前測試顯示 `The FX layer should hold the sheet between swings: expected a value, got null`，修復後強制移除第一次揮劍再產生第二次，確認共用同一資源。

下表為同機 1-1 騎士種子 7、謹慎策略、固定步長，每組交替五次的每局 p99 幀間隔中位數。數值越小越好。使用既有 `trace.gd` 觀察 CPU 端時間。此程序停用渲染，未量度 GPU 或實體螢幕幀率。第一次量度期間另有回歸工作，已保留數據並另行複測。

| 對照組 | 對照中位數 | 候選中位數 | 候選／對照 |
| --- | ---: | ---: | ---: |
| rc18 對重用修復前，並行負載 | 4.965 ms | 14.534 ms | 2.927 |
| rc18 對重用修復前，複測 | 5.001 ms | 13.641 ms | 2.728 |
| 原 v1.1.0 對修復版 | 13.946 ms | 5.653 ms | 0.405 |
| rc18 對修復版 | 5.869 ms | 6.167 ms | 1.051 |

相對 rc18 的比值為 1.051，符合 1.10 倍門檻。

## 驗證範圍

| 檢查 | 結果 |
| --- | --- |
| Godot 完整回歸 | 1,355/1,355，含 14 項本輪測試。0 失敗，0 損壞腳本。保留測試刻意觸發的備份回復錯誤。 |
| Web | 32/32，無跳過。 |
| 行動版預檢 | 7/7，含五項正式服務維持關閉，三語 1,319 個介面鍵和 411 個故事鍵。 |
| Android PCK | 80,188,580 B。 |
| iOS PCK | 80,188,628 B。 |
| 匯出後驗證 | 兩個資源包均在專案外各以乾淨個人資料通過 `PACK_OK`、`ART04_PCK_OK`、`OFFLINE_REWARDS_PCK_OK`。 |

並行負載下首跑為 1,354/1,355。`tests/line_c/test_screens_polish.gd` 第 117–127 行在發出按下訊號 80 毫秒後讀到縮放 1.0，預期介乎 0.975 與 0.995（不含上限）。原動畫長度 100 毫秒。沒有調整測試、按鈕時間或判定範圍。上表為停止並行回放後重跑的結果。單次失敗未能確定成因，需複核低幀率下的觸控回饋。

這些 PCK 在 Linux 讀回。沒有簽署或上傳手機安裝包。GitHub 預設的 Quality Gate 只執行部分 Godot 測試，其結果和這裡的完整回歸分開計算。

## 重現

從專案根目錄使用 Godot 4.7.2、Python 3（Pillow、NumPy、fonttools）及 Node.js。舊版目錄需先在對應版本下匯入。每次比對效能時避免並行負載。僅重算已提交數據時執行不帶參數的 `flagship_checks.py`。

```bash
godot --headless --path . --import
TEST_TIMEOUT=2400 bash tools/run_tests.sh
node --test tests/web/*.test.cjs
python3 tools/first_minute/flagship_checks.py
python3 tools/first_minute/flagship_checks.py --replay --jobs 3 --output /tmp/flagship-replay.json
python3 tools/first_minute/flagship_checks.py --paired-perf ../r18 --output /tmp/perf18.json
python3 tools/first_minute/flagship_checks.py --paired-perf ../v110 --output /tmp/perf110.json
```

在具備圖形顯示的電腦，以下指令才會取實際畫面。使用未存在的輸出目錄，另由人工核對 1-4 戰鬥中各角色及按鈕觸控。

```bash
python3 tools/first_minute/flagship_checks.py --render /tmp/golden-knight-review
```

在專案外讀回 PCK。每次執行都使用獨立資料夾以免污染個人存檔。

```bash
set -eu
src="$PWD"
out="$(mktemp -d)"
for preset in Android iOS; do
  godot --headless --path . --export-pack "$preset" "$out/$preset.pck"
  for probe in export/verify_packed_game.gd tools/first_minute/verify_flagship_pack.gd; do
    (cd "$out" && XDG_DATA_HOME="$(mktemp -d)" godot --headless --main-pack "$out/$preset.pck" --script "$src/$probe")
  done
done
python3 export/preflight_mobile.py --pck "$out/Android.pck" --pck "$out/iOS.pck"
```

## 補充驗收（2026-12-14 · `v1.1.1` · Antigravity 實機 OpenGL 42 組像素驗收與同源修補）

- **42 組實機 OpenGL 像素驗收**：於 Xvfb `:99` + Mesa OpenGL 4.5 實跑 `DISPLAY=:99 python3 tools/first_minute/flagship_checks.py --render`，**42 / 42 組全過**：`tactic_clip = 0`、`tactic_overlap = 0`、`max_px_overlap = 0`、`clipped_frames = 0`、`warning.covered = 0`、`1-4` 三語雙尺寸皆 `899` 幀（實拍 `ink = 5,135–5,156 px`）。代表實圖已存於 `pr71_1_4_ja_tactic_390x844.png` 與 `pr71_1_4_en_warning_390x844.png`。
- **同源效能修補**：補齊短命節點 `ui/hud/technique_brush.gd`（連雷／彗星／迴風）改由場地 `fx_layer` 透過 `FlagshipArt.retain_for()` 共用 `COMBAT_VFX_PATH`，新增回歸測試 `test_non_overlapping_technique_brushes_share_the_arena_sheet`。
- **偶發退出資源警告定位**：以 `--verbose` 實證 `8 ObjectDB instances / 4 resources` 係 `title.ogg` 與 `camp.ogg` 之 `AudioStreamOggVorbis`/`OggPacketSequence`/`AudioStreamPlaybackOggVorbis`/`OggPacketSequencePlayback` 於無頭 `AudioDriverDummy` 關機當幀尚未完成下一次混音循環回收所致，屬引擎關機競態而非實機遊戲內記憶體外洩。
- **最終全量複測（`v1.1.1`）**：Godot **`1,356 / 1,356 PASS`**（0 失敗、0 腳本錯誤）、Web **`32 / 32 PASS`**、Android PCK `80,188,148 B`（`76.47 MiB`）／iOS PCK `80,188,196 B`（`76.47 MiB`）均通過 `PACK_OK`、`ART04_PCK_OK`、`OFFLINE_REWARDS_PCK_OK` 與 `preflight_mobile.py` **7 / 7 PASS**（`1,730 / 1,730` 三語鍵、0 缺字、5 大正式服務旗標皆為 `false`）。
