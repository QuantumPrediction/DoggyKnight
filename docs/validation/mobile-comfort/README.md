# 手機首局、雙擊必殺與減弱閃光

1.0.0-rc9 接續 rc8（e1d20f6）。[首章首次試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?visit=first)沿用主遊戲的標題、拔劍及教學，使用 Godot Web 引擎的空持久化掛載清單。每次重新載入即開始新局。[普通冒險](https://doggy-knight-playtest.quantumprediction.chatgpt.site/)使用原有的持久化設定。[觀察者用表](FIRST_SESSION_ZH.md)。

## 哪些動作容易被當成第二次輕觸？

下表使用相同的 Godot InputEventScreenTouch 和 InputEventScreenDrag 事件。先輕觸一次，插入指定事件，然後再輕觸一次。數字是引擎實際發出的必殺請求數。角色忠誠度滿時，這個訊號會啟動必殺。

| 兩次輕觸之間發生的事 | rc8 | rc9 |
|---|---:|---:|
| 連續兩次正常輕觸 | 1 | 1 |
| 暫停 | 1 | 0 |
| App 失去焦點 | 1 | 0 |
| 關閉後再啟用搖桿 | 1 | 0 |
| 系統取消一次觸控 | 1 | 0 |
| 放手位置已移開，但系統未送出中間的拖曳事件 | 1 | 0 |
| 先拖遠再拉回 | 1 | 0 |

持續按住超過 280 ms 也會中斷雙擊。另以正常 viewport 分派觸控，從場內移到一個會接收輸入的按鈕才放手，確認搖桿回到零。這些是合成輸入，實體裝置的觸控採樣及玩家意圖另計。

## 戰鬥畫面與玩家設定

從標題「設定」或戰鬥「暫停」可在標準與減弱閃光之間切換，選擇隨裝置保存。減弱模式移除 Boss 倒下及拔劍的全場亮光，必殺暗幕最高不透明度為 10%（標準蓄力為 50%），並保留瞄準線、危險預警與角色圖案。受擊保護期間英雄持續可見。手機震動開關可以獨立調整。

[Boss 倒下對照](boss-comparison.webp) · [遊俠瞄準對照](aim-comparison.webp) · [戰鬥暫停對照](pause-comparison.webp)。兩版均使用同一個固定站位的引擎場景，測試設定檔寫入同一個偏好，舊版無此設定。OpenGL 以 360×640 及 390×844（模擬瀏海）實際繪圖。並排圖採用 360×640 原幀。亦檢視三種語言的設定頁面。

測試逐一讓六位常規英雄及蘭斯洛特與崔斯坦在相同站位對同一個目標施放必殺。每位英雄各試「標準／減弱」×「震動開／關」的四種組合。32 次均成功命中。每位英雄四次的出手幀、方向、傷害與必殺次數相同，震動請求亦依開關生效。此處量度軟體訊號，握持手感與實體馬達強度仍待盲測。

| 驗證項目 | 結果 |
|---|---|
| 完整 Godot 正常時鐘回歸 | 1,292 項通過，0 失敗 |
| Web 啟動及資料傳輸測試 | 25 項通過，包含新入口從標題開局及使用記憶體檔案系統設定 |
| Android / iOS 遊戲資源包 | 79,793,228 / 79,793,292 bytes；兩包讀回 36 關及 24 個音樂聲部 |
| 手機預檢 | 通過；付費服務仍關閉，未簽署正式商店包 |
| 實機及真人 | 本輪未招募玩家；實機雙手操作、30 分鐘熱機及留存尚待驗收 |

引擎在部分場景退出時仍有資源釋放警告。沿用原來里程碑，只有全角色閃光／震動矩陣增加兩點。[正式版進度明細](../../status/LAUNCH_PROGRESS_ZH.md)。

## 重現

    bash tools/run_tests.sh mobile/test_comfort_controls
    node --test tests/web/*.test.cjs
    python3 export/preflight_mobile.py
    XDG_DATA_HOME="$(mktemp -d)" godot --headless --script docs/validation/mobile-comfort/driver.gd -- --gestures

對照圖須使用獨立測試存檔、Godot 4.7.2 OpenGL、60 Hz、已匯入完整美術與翻譯的 rc8 和 rc9 專案。舊版另複製同目錄三份驗證腳本。設定 SCREEN_WIDTH 為 360 或 390，CAPTURE_DIR 為已建立的輸出目錄，再以 --fixed-fps 60 --rendering-method gl_compatibility 執行同一 driver 腳本，省略 --gestures。
