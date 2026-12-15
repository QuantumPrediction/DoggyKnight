# 圓桌練習場 | 雙英雄試玩驗收

2026-12-14 · [草稿 #75](https://github.com/QuantumPrediction/DoggyKnight/pull/75) · [驗收版 afdadfeb](https://github.com/QuantumPrediction/DoggyKnight/commit/afdadfeb63cda5ab293ef8e62990629f167f94d5) · [工作單第 3 項](../../requests/20261214-INT-commerce-and-combat-plan.md) · [測試數據](metrics.json)

**可供內部試玩。** 從「選擇出征職業」按「免費練習」。每組兩位英雄各 45 秒，可以交換先後。結束後先問哪個動作改變了結果，玩家可重玩其中一位或直接看紀錄。價格只在玩家主動選擇「查看參考價格」後出現。尚未收集真人反應，沒有銷售或轉換率數據。

| 聖盾守衛格擋 | 反擊命中 | 風暴術士連鎖 |
| --- | --- | --- |
| ![正面格擋](block.webp) | ![下一擊反擊](counter.webp) | ![命中主目標後跳雷三次](chain.webp) |

## 兩個可重現的操作

| 練習 | 操作與觀察 | 自動測試的對照 |
| --- | --- | --- |
| 金毛騎士與聖盾守衛 | 紅線接近時向中央稻草人踏前，鬆手停步。正面 0.65 秒內擋下攻擊，再於 2.5 秒內命中。 | 第 2.4 秒向上 0.1 秒再停步，受擊 20 降至 9，下一擊 17，隨後恢復 10。金毛騎士走相同路線受擊 20，過早舉盾也不能格擋。 |
| 月光賢者與風暴術士 | 月光賢者使用免費連雷符。風暴術士先移動蓄滿兩秒，再停步出擊。 | 定點賢者第三擊跳雷一次。術士向上、向下各走 1.1 秒再停，第一擊額外連到三個不同目標。撞牆後沒有實際位移就不會繼續蓄力。 |

[短局](../../../game/practice/hero_practice_round.gd)用固定四個不會退場的稻草人、相同預警節奏、零裝備和每秒 60 個模擬步。沿用角色數值、[正面格擋](../../../game/characters/shield_warden.gd)、[蓄力和選取跳雷目標](../../../game/characters/storm_weaver.gd)以及連雷符的週期和範圍。練習簡化移動與命中，傷害不會令角色死亡，也沒有戰利品或正式關卡結算。無法用這些結果推斷頭目難度、通關勝率、英雄強度或購買率。

[練習介面](../../../ui/practice/hero_practice.gd)使用暫存資料，重新選組或離開後不保留。價格取自[產品目錄](../../../data/commerce/catalog.tres)。英雄 US$3.99 永久解鎖，初征禮包 US$1.99 含 400 金幣、120 寶石及一件 Lv.1 尋路葉盤，沒有英雄。可選繼續免費或離開，已擁有的選項停用。按鈕只在當頁顯示意向，不會下單、發貨或傳送答案。正式每日試玩仍按原授權流程處理。

## 主持人操作

1. 先封存[首局測試 A](../commerce-plan/PLAYTEST_ZH.md)，再進行 B。主持人預先打開「圓桌練習場」，避免玩家先看到選角頁的解鎖狀態及角色說明。只介紹拖動和放手，不示範技能。
2. 複製[空白觀察表](observer.csv)到受控的離線位置。W 和 S 各預排八個場次，每組四場先玩候選、四場先玩對照。建議不同組使用不同新玩家，防止第一組的價格影響第二組。場次編號只供排程。不要將填妥的資料提交到公開倉庫。
3. 先記下玩家原話和第一次自選重玩對象，再看練習紀錄。記錄首次 45 秒內的候選技能次數，第三場已標「重玩」，不可併入。成功次數、講得出觸發條件、願意再玩分開統計。中途離開、未見價、見價後離開、選免費四種結果分開，空白不可當零。
4. 每組至少八個完成配對的有效樣本，另列中途退出及偏離流程的人數。先檢查聖盾。至少 6/8 自行說出觸發方法及 4/8 自選重玩候選，才建議繼續測商品。理解不足先改操作回饋，理解足夠但重玩少先改玩法。若重玩多、見價後才放棄，再比較組合或價格。每輪只改一個變項。

| 自選重玩 | 可略過的參考價格 |
| --- | --- |
| ![自選重玩](replay.webp) | ![價格意向調查](price.webp) |

## 重現與限制

- 從 `claude/sleepy-hawking-8cvkvl@cefffb93` 獨立開出 `int/hero-practice`。使用 Godot 4.7.2。在專案根目錄執行下列命令。自動截圖會推進模擬時間，不能用截圖間隔估算操作或戰鬥速度。
- [首輪畫面](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/49244503579)出現右側稻草人偏離陰影及調查頁缺字。[第二輪](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/49245591723)修正鏡像中心、反擊提示優先次序、重玩標示及字型覆蓋。放大後仍見格擋浮字壓住命中數字。[最終畫面](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/49246871675)把實際受傷量移到下方並減淡盾光。下圖使用相同語系、尺寸和腳本時間，保留原始構圖。
- [品質檢查](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/49246871696)與[截圖流程](../../../.github/workflows/hero-practice.yml)分開執行。Godot 完整測試 1,365/1,365，包含練習專項 9 項。Web 32/32，手機預檢 7/7。整套回歸曾在中途改動檔案時讀到舊類別及新斷言，亦曾遇到既有按鈕縮放測試失敗。以上數字來自固定版本的完整重跑。
- 另作相容性檢查。在本機把 #73 `e40440e4`、#74 `5936bee4` 與本功能的程式組合，沒有更動分支。首次正常計時 1,384/1,385，既有 `test_buttons_squash_when_pressed` 讀到縮放 1.0。獨立探針遇到 142 毫秒的長幀，80 毫秒計時器早於補間更新觸發，下一幀已達 0.98。固定 60 FPS 時按鈕通過，但加速執行令慢動作、音樂與點按共五項失敗，另有一項點按測試存取空陣列。固定時鐘只用於診斷與截圖，不作整合驗收。最終正常計時重跑另記於 [#75](https://github.com/QuantumPrediction/DoggyKnight/pull/75)。
- 六組各 19 張，共 114 張 PNG。桌面 OpenGL、Mesa llvmpipe、Xvfb，360×640 及 390×844 模擬瀏海，繁中、英、日。逐組驗證輸出尺寸、畫面差異、按鈕範圍與練習頁捲動，再檢視縮圖與重點原圖。虛擬顯示器不支援切換 V-Sync，沒有量度手機幀率。原始輸出依工作流程保留七天，以下精選為同尺寸 WebP。
- 尚待 iOS / Android 真機確認多指拖動、背景復原、可讀性和聲畫同步。一般選角頁的長時裝名稱仍沿用省略顯示。這次沒有合併、部署、招募或開啟 SDK。

| 修正前的鏡像偏移 | 修正後的落點 |
| --- | --- |
| ![右側目標和落點分離](before-chain.webp) | ![落點對正第三個目標](chain.webp) |

```bash
TEST_TIMEOUT=1600 bash tools/run_tests.sh
bash tools/run_tests.sh test_hero_practice
node --test tests/web/*.test.cjs
python3 export/preflight_mobile.py
out="$(mktemp -d)"
FIRST_LANG=zh_TW PRACTICE_SIZE=390x844 FIRST_OUT="$out" XDG_DATA_HOME="$(mktemp -d)" \
  LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a godot --path . --rendering-driver opengl3 \
  --resolution 390x844 --fixed-fps 60 --max-fps 0 --audio-driver Dummy \
  res://tools/hero_practice/capture.tscn
```

## ASGA 治理裁決

| 項目 | 本輪驗收 | 證據 |
| --- | --- | --- |
| 監證師 | PASS | [每日授權](../../../game/profile/daily_trials.gd)及[隔離測試](../../../tests/mobile/test_hero_practice.gd)涵蓋已預約額度、未擁有角色、前後台、重開、重複按鍵。 |
| 架構師 | PASS | 共用角色判定、免費技能常數及商品目錄。沒有新存檔欄位、購買服務或上傳入口。 |
| 代碼詩人 | PASS | 三語實際渲染、重玩場次標示、攻守數字分區，對照上方修正前後圖。 |
| 審計師 | PASS | 僅限獨立草稿及桌面測試。實機、受測玩家和平台交易仍待獨立驗收。 |
