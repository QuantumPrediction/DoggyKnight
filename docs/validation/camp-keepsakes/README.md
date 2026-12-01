# 營地小遊戲的成績與返回操作

以[草稿 #46](https://github.com/QuantumPrediction/DoggyKnight/pull/46) 的 `69fba46119b2f3cbed07c9a0611af6f1957f0ded`（tree `859c3df6a66928009b2f373ab3027af9d43f7af6`）與公開 v20 遊戲檔為對照。

## 修改前訂下的驗收

三種活動各用正式營地按鈕進場。新結果須能讓人分辨玩了哪個活動、成績與實得獎勵，並找到一個可用的「返回營地」。固定種子、玩法時長與輸入，對照兩種直向尺寸、普通／滿值資源及高低成績。原先提前觸控不許略過的 1.4 秒保留，持續按住、按鍵重複、放開前一個動作、或連按不得造成額外結算或重開。用鍵盤 Enter、空白、模擬手把 A、滑鼠和觸控分別返回，檢查營地選單焦點、單次及可重玩配置和資源餘額。

若得分、等級、活動時長、既有獎勵／發放次數改變，任何新輸入提早離開，標記滿值與實際不符，或可見內容／觸控按鈕超出安全區、妨礙操作，候選須先修訂。原生渲染和實體裝置分開記錄。

首次原生圖看到新版卡片遮住跳跳魚結算時舉起的碗。補訂演後構圖門檻：兩種尺寸的碗中心、狗狗身體包圍框均須清出卡片；捲軸的狗狗與梅林包圍框不得比舊版重疊更多，對話尾部要留白。按鈕在整段結算要固定，保留兩個尺寸的相同玩法畫面及逐案獎勵對照。

## 同一場遊戲的前後畫面

| 活動 | v20 | 本版 |
| --- | --- | --- |
| 王室卷軸，227 公分、兩星 | ![舊卷軸結算](frames/scroll-before.webp) | ![蠟封卷軸、實得獎勵與返回鍵](frames/scroll.webp) |
| 叫醒騎士，100 分、三星 | ![舊節拍結算](frames/wake-before.webp) | ![藍羽頭盔與鈴鐺](frames/wake.webp) |
| 跳跳魚，100 分、三星 | ![舊接魚結算](frames/fish-before.webp) | ![金魚徽記與金毛舉起的碗](frames/fish.webp) |

全部由相同實際輸入在固定時點截取 Linux X11 遊戲畫面。各活動另有專用的 GPT Image 小插畫。公開入口會進入該章的正式營地小遊戲，可繼續探訪營地，短訪進度留在記憶體。三個入口分別驗證完成、獎勵、返回及營地存檔。用空白玩家資料及帶主檔、備份和未提交暫存檔的玩家資料各驗一次。[直接試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/camp/#pastimes) · [插畫來源與指紋](art.json)

## 實際比較

固定種子 461，比較 360×640 與 390×844 模擬瀏海。三款各有五種返回輸入，涵蓋得分高低、資源已滿及尚可領取的局面。30 組正式成果相同，兩版每組各跑 900 個遊玩 tick。六組活動進行中截圖逐檔一致。觸控或滑鼠負責遊戲中拖曳、點按。手把使用模擬輸入。[原生逐案差異](paired-release.json) · [原始碼對照](paired-source.json)

| 觀察 | v20 | 本版 |
| --- | ---: | ---: |
| 用該組指定的新輸入返回 | 6/30 | 30/30 |
| 返回後焦點回到同一個營地遊戲按鈕 | 0/30 | 30/30 |
| 有文字或按鈕超出成績卡 | 16/30 | 0/30 |
| 向滿值玩家顯示「+0」 | 12/30 | 0/30 |

三組跨畫面長按均須放開並重新輸入，滿 1.4 秒才可離開。四種評級實際字墨與星星的保守放大邊界有 6–11 個實體像素空隙。每局從結算首幀連看 101 幀，兩尺寸共 606 幀、32 項檢查通過。卡片在原位淡入，按鈕從第一幀起固定。魚局在這些幀中完整露出角色與堆魚；魚尾最接近時與卡片陰影相接。卷軸對話的尾端離卡 59 個邏輯像素。叫醒騎士的三個背景頭部位置仍落在成績卡內。這些角色數字量度外框或位置，玩家辨識另待觀察。[長按](held-input.json) · [字墨](grade-pixels.json) · [逐幀與熱區](first-frames.json) · [背景遮擋](foreground.json)

保留三次失敗。第一版因中文實際字高，在 30 組出現活動名稱與評級相交、12 組出現獎勵與返回相交。其後置中版本遮住魚碗。調整上下位置後，滑入的首幀仍使返回鍵位移；正式版改為原位淡入。收據保留各版本的來源指紋。[文字排版](candidates/first-layout.json) · [置中構圖](candidates/centered-occlusion.json) · [滑入首幀](candidates/first-frame-motion.json)

## 重跑與範圍

在 Godot 4.7.2 的 Linux X11 環境中，從本目錄執行下列命令。兩份 PCK 的 SHA-256 見封存紀錄，所有輸出使用新的資料夾。

```bash
bash tools/run.sh "$V20_CHECKOUT" "$OUTPUT/before" control native "$V20_PCK"
bash tools/run.sh "$CURRENT_CHECKOUT" "$OUTPUT/after" candidate native "$CURRENT_PCK"
python tools/compare.py "$OUTPUT/before" "$OUTPUT/after" "$OUTPUT/pairs.json"
bash tools/motion.sh "$CURRENT_CHECKOUT" "$OUTPUT/motion" candidate "$CURRENT_PCK"
python tools/check_motion.py "$OUTPUT/motion" "$OUTPUT/motion-checks.json"
```

全套 1,079/1,079，網頁 17/17。離場時仍有資源警告。現有瀏覽器缺少 WebGL 2；原生實拍、網站備援、檔案校驗與實體裝置遊玩分開記錄。14 個正式主要畫面及六章 36 關的清點發現，永久訓練開著時可誤操作後方圖鑑。下一輪從鍵盤和手把的訓練購買、返回及焦點開始。目標玩家 0 人，Windows、手機、實體手把、聆聽、長局與市場驗收待補。[封存指紋](checks.json) · [全遊戲清點與訓練覆測](surface-audit.md)
