# 第一章守橋戰與圓桌英雄動作

1.0.0-rc7 對比公開試玩版 rc6（940c17d）。角色圖片取自兩版遊戲引擎實際繪製的畫面。Godot 4.7.2、固定每秒 60 幀、相同站位與採樣時刻。使用桌面 OpenGL / Mesa llvmpipe，分別以 360×640 及 390×844 模擬瀏海重播。公開對照圖選用 360 寬畫面，英雄特寫是等比例局部放大。

|情境|rc6|rc7|
|---|---|---|
|盾犬已應召，站在守橋黑騎士的衝鋒路線上|穿過盾犬，金毛活力 100 → 88|止步盾前，金毛維持 100，黑騎士踉蹌，普攻命中時消耗這次反擊|
|柴犬蘭斯洛特、柯基崔斯坦普攻|從同伴圖集選姿勢|各自有四個新姿勢，隨蓄力、出招及收勢時鐘選圖|
|圓桌犬必殺|借用基礎職業畫面|柴犬銀槍對準施放方向，柯基在實際落點出現音浪；各有自己的技能徽章。兩種尺寸各施放一次，柴犬一次施放、柯基一次施放並觸發一次回復|
|月光賢者，20 碎片|顯示欠 10 碎片|顯示再首通 1 關即可；首通關數不足時提供已通關卡重玩次數|

[守橋戰](bridge-comparison.webp) · [兩犬出招](strikes-comparison.webp) · [必殺命中](ultimates-comparison.webp) · [招募目標](recruitment-comparison.webp)

## 重播

在可用 OpenGL 的已匯入專案，以全新的使用者資料夾執行。對照基線時，將本資料夾的 driver 及 probe 放在基線的相同路徑。CAPTURE_DIR 指向既有輸出目錄，SUBJECT 可選 bridge、lancelot_shiba、tristan_corgi、progress，SCREEN_WIDTH 可選 360 或 390。

```sh
XDG_DATA_HOME="$(mktemp -d)" CAPTURE_DIR=/tmp/frames SUBJECT=bridge SCREEN_WIDTH=360 godot --audio-driver Dummy --fixed-fps 60 --rendering-method gl_compatibility --script docs/validation/bridge-guard/driver.gd
XDG_DATA_HOME="$(mktemp -d)" godot --headless --fixed-fps 60 --script docs/validation/bridge-guard/verify_visit.gd -- knight bridge
python3 tools/first_shield_trials.py --root . --out /tmp/shield-runs --hero knight --borrow on off --response call --seed 7 19
```

守橋短訪以記憶體進度進入 1-6。從匯出的 Android 及 iOS 資源包另外讀回並啟動同一入口，跳過故事後驗到黑騎士及盾犬出場，會話內成功寫檔，在預先放入第三章存檔的 Android 測試中，進出前後的主線檔案 SHA-256 相同。碰撞比較採固定站位並主動下盾令，沒有代替無提示真人試玩。兩個種子各跑借盾與不借盾，新檔四場均通過 1-3 且零倒下；借盾的首次成功反擊在 29.73 及 31.22 秒。

Godot 全套 1,284 項回歸零失敗，Web 啟動與圖輯測試 23/23。Android 與 iOS 資源包分別為 79,785,228 與 79,785,292 bytes，各自重新載入並驗到 6 章 36 關及 24 個配樂聲部。手機預檢通過，三語覆蓋 1,207 個介面鍵及 411 個故事鍵。遊戲引擎於測試結束時仍報告資源未完全釋放。原生簽署安裝、實體觸控延遲、長局溫度及玩家辨識度仍待測。

## 壓力測試

使用專案的 combat_bench，在同一個 CPU 核心以 headless 模式交錯執行兩版，各 5 次、每次 1,200 幀。取每場第 95 百分位耗時的中位數，rc6 為 2.398 ms，rc7 為 2.664 ms；第 99 百分位分別為 3.864 及 3.417 ms。每次均產生 752 發、211 次命中。這個測試使用既有的高負載模擬場景；沒有量到手機 GPU、觸控到出招延遲或耗電。
