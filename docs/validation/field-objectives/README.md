# 妖精森林提燈與海崖潮汐石盤

1.0.0-rc12 接續 rc11（8477ad9）。兩項支線直接出現在主線 3-2 與 4-2。完成後會為這場戰鬥補充忠誠，通常為 25 點，實際增加量受養成加成和忠誠上限影響。每次挑戰最多發放一次，戰報顯示實際解法與增加量。玩家也可以只清除敵人過關。

| 關卡 | 第一種解法 | 第二種解法 |
|---|---|---|
| 3-2 妖精森林 | 貼著提燈前行。即使前方有敵人，貼身護送也能推進。 | 先到拱門接應，提燈會沿已清空的路前來。敵人佔住路線時須先把它引開或擊倒。 |
| 4-2 海邊懸崖 | 在第一盤站穩 0.65 秒，趁餘光未滅移到另一盤，再站穩一次。 | 自己站住一邊，引海怪停留在另一邊，讓兩盤同時亮起。 |

[試玩森林提燈](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?visit=lantern) · [試玩潮汐石盤](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?visit=tides) · [一般冒險](https://doggy-knight-playtest.quantumprediction.chatgpt.site/)

## 正式版驗收進度

| 範圍 | rc11 | rc12 | 尚餘 |
|---|---:|---:|---:|
| 戰役與關卡（12 點） | 8 | 10 | 2 |
| 整體（100 點） | 56 | **58** | **42** |

本輪計入原定的「護送及分路佔位各至少兩種解法」2 點。戰役餘下 2 點留給新玩家零消費通關觀察。其餘七項沿用 rc11 評分。餘下 42 點分布在 Boss 戰 8 點、英雄美術與動作 7 點、培養與重玩 6 點、穩定與續玩 6 點、在地化與正式服務 6 點、手機操控 5 點、戰役 2 點，以及介面與無障礙 2 點。

## 實拍與重播

Godot 4.7.2 的 OpenGL 直向畫面取自兩個版本的相同房間、英雄及移動腳本。在一般尺寸與模擬瀏海尺寸各跑四種解法，每種擷取開始、進行中及完成三個時點，共 48 幀。接應路線需要英雄的實際普攻清除攔路影狼。分路實拍使用遊戲的水母 AI 向英雄移動並佔盤。森林提燈的第一個候選會被騎士遮住，最後將提燈懸在角色側邊，小圈對準實際護送位置。

[360×640 前後對照](rooms-360.webp) · [390×844 前後對照](rooms-390.webp) · [逐次重播與封包紀錄](checks.json)

固定站位重播沿用正式關卡、角色和碰撞，暫停隨機波次並安排敵人起點。另以兩個短訪入口各走完整的出征與戰報流程，確認 3-2、4-2 和已存在的主線存檔。流程測試在支線完成後加速清除剩餘敵人。Android、iOS、Web 資源包各重播四種解法和兩次完整短訪，合計 12 次解法重播與 6 份戰報。六次短訪前後的主線存檔雜湊一致，網頁啟動測試通過 26/26。這些結果尚待實體 iPhone、Android 及首次玩家驗收。

Godot 完整回歸通過 1,306/1,306，沒有失敗或損壞的測試檔。測試程序結束時仍有 27 個 ObjectDB 實例及 21 項資源未釋放。

## 重跑

使用獨立的 XDG_DATA_HOME。以下 PROBES 是本目錄的絕對路徑，PROJECT 是已匯入的遊戲工作樹。以原生 OpenGL 產生實拍時設定 CAPTURE_DIR 及 SCREEN_WIDTH（360 或 390），對照版另設定 BASELINE=1。

    TEST_TIMEOUT=1500 bash tools/run_tests.sh
    node --test tests/web/*.test.cjs
    python3 export/preflight_mobile.py
    godot --path "$PROJECT" --audio-driver Dummy --fixed-fps 60 --rendering-method gl_compatibility --script "$PROBES/driver.gd"
    godot --headless --path "$PROJECT" --fixed-fps 60 --script "$PROBES/visit_driver.gd" -- mage lantern
    godot --headless --path "$PROJECT" --fixed-fps 60 --script "$PROBES/visit_driver.gd" -- mage tides

將 PROJECT 換成空目錄並傳入 --main-pack 與遊戲包的絕對路徑，即可從匯出包重跑。關卡結算檢查採用臨時玩家目錄，先放入已有的正常存檔，再逐位元組比對前後雜湊。
