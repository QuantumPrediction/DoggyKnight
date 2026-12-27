# iPhone 1.5.2 離線版遊玩紀錄

[驗收範圍與尚待驗證的項目](../../status/LINE_INT.md) · [本輪 iPhone 編譯](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51963383716/job/160661525373) · [建置與測試步驟](../../../export/IOS.md)

所有關卡紀錄均由遊戲自動操作產生，沒有收集真人遊玩資料。畫面由遊戲程式即時渲染。這些資料無法證明玩家留存、付費轉換或 iPhone 實機表現。

## 戰鬥成長與進化

[遊戲版本 2d35209](https://github.com/QuantumPrediction/DoggyKnight/commit/2d352094c6fee4870a85a17726cf2952d1412a13) · [自動驗收](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51963383716) · [操作規格](../../requests/20261226-INT-auto-tricks.md)

升級、戰鬥中取得的精英或頭目寶箱，以及已選定的事件獎勵，都會直接套用。符合條件時先進化，否則沿用首關教學、職業和流派的候選池。原地復起保留教學進度，重試從頭開始。玩家可繼續移動、攻擊及閃避，也可主動暫停。旅途事件和選擇流派仍由玩家決定。

### 畫面對照

| Godot 4.7.2 桌面 OpenGL | 原本的進化演出 | 現在的進化演出 | 正常升級 |
| --- | --- | --- | --- |
| 360 × 640 | [原圖](growth/before-360.png) | [原圖](growth/after-360.png) | [連雷符](growth/upgrade-360.jpg) |
| 390 × 844，模擬瀏海 | [原圖](growth/before-390.png) | [原圖](growth/after-390.png) | [連雷符](growth/upgrade-390.jpg) |

<img src="growth/before-360.png" width="270" alt="修正前，進化圖案在戰場中間"> <img src="growth/after-360.png" width="270" alt="修正後，獅王吼圖案收進左上角等級盾牌">

舊版 2374906 已移除手動選卡，但圖示仍蓋住戰場。[固定場景](../../../tools/qa/auto_evolution.gd)在戰鬥第 6 秒給予進化所需的三次 bark、一次 sit 和一級經驗。兩個尺寸由觸發至演出結束均從約 2.37 秒縮短至 1.60 秒。這是動畫長度，兩版均未出現選卡或暫停。新版只在左上顯示圖示和招式名，保留角色光效，移除重複聲效和震動。連升時，普通把戲提示等進化播完才出現。換關會清空待播提示。

[三語商店截圖](../../../store/screenshots/generated/iphone/)使用實際戰鬥與普通升級。第二張沿用檔名 `02_choice.jpg`。以上預先給予進化材料的對照圖只供檢查，未作商店截圖。

### 自動遊玩

新騎士從標題出發一次，[連過六章 36 關](growth/campaign.jsonl)，打倒 6 個章末頭目。在 3-4、5-2、5-6 和 6-5 倒地後均原地復起。40 次結算或復起檢查的操作按鈕全部在可點範圍。看完兩段尾聲及製作名單後回到標題。[另一個程序重讀](growth/reopen.json)仍有六章通關記錄，通關時、重讀前後的存檔 SHA-256 一致。

- 合共 118 次把戲發放。106 次發生在事件選單以外，當刻全部保持遊戲運行。其餘 12 次在玩家確認旅途事件時套用。36 次旅途事件均有選擇記錄。
- 兩次進化已計入 118 次。第一章取得獅王吼，第五章取得擊掌連打。整段流程中發出手動選卡訊號 0 次。檢查會在收到該訊號時判定失敗。
- 另開 6 份進度，分別用三個職業各兩條流派打通第一章。每份皆從 1-1 連到 1-6。騎士追擊途中倒地 3 次，其他五條路徑未倒地。這 6 次試玩沒有計入上面的全程數字。

| 第一章 | 流派一 | 流派二 |
| --- | --- | --- |
| 騎士 | [守陣 6/6](growth/knight-0.json) | [追擊 6/6](growth/knight-1.json) |
| 法師 | [連咒 6/6](growth/mage-0.json) | [踏霧 6/6](growth/mage-1.json) |
| 弓手 | [狙擊 6/6](growth/archer-0.json) | [游擊 6/6](growth/archer-1.json) |

[無盡試煉正常戰鬥](growth/endless.txt)通過 9 波，第 10 波倒下，等級 8。[另一次強制清敵](growth/endless-30.txt)附加參數 `--kill=30`，觸發 6 次頭目、2 次事件及 4 種進化。強制清敵只驗證流程，不計為生存成績。

[本機的獨立連跑](growth/retry.jsonl)使用相同戰鬥規則和種子，於這次調整進化圖示之前開始。角色在 5-2 多重試一次。該次共 120 次把戲發放，其中 108 次在事件以外正常運行，12 次在事件中，含兩次進化，未出現手動選卡。36 關全數通過，[重開存檔](growth/retry-reopen.json)一致。不同執行環境及版本下的戰況有差異，判定依據是各次的戰役、獎勵與讀檔行為，沒有固定倒地數、獎勵數或跨次雜湊。

### 重現和限制

在已匯入資源的專案根目錄，以 Godot 4.7.2 執行下列指令。第一個指令需要一個尚未建立的輸出目錄。分章測試使用隔離存檔，法師和弓手由測試工具預先解鎖。完整六章另用全新騎士存檔。測試機器人的通關率不能代表新玩家的難度或流暢度。

```bash
python3 tools/qa/check_battle_growth.py "$(mktemp -d)/battle-growth"
XDG_DATA_HOME="$(mktemp -d)" godot --headless --fixed-fps 60 --resolution 360x640 --path . res://tests/line_b/tools/endless_bot.tscn -- --seed=7 --speed=1
TEST_TIMEOUT=1200 bash tools/run_tests.sh
```

[舊版截圖工作](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51918188861/job/160518932776)已拍到 390 × 844 的升級，但程式關閉時仍有 12 個物件和 6 項資源被引用。截圖及自動遊玩工具原先直接退出，現改由 AppLifecycle 完成音訊收尾。舊版警告並非每次出現。新版檢查繼續把退出殘留視為錯誤，指定不存在的測試角色仍回傳退出碼 2。這只驗證已測到的關閉路徑，長局記憶體仍需在實機量度。

本機首輪全套測試在同時執行多項算繪和戰鬥時，無盡重開測試的第一波尚未完成便達 5 秒限時。原測試隔離重跑三次均通過。敵群間隔為 4.5 秒，測試現保留 5 秒遊戲時間限制，另用 15 秒實際時間偵測停滯。修改後再獨立跑三次，每次 5 項均通過。保留對舊波次、重複訊號、跳過波次、零食餘額和紀錄的逐項檢查，只在正常完成下一波才增加獎勵。沒有更改遊戲的出怪或發獎規則。

### 檢查結果

[2d35209 的 Linux 工作](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51963383716/job/160661525078)通過。完整 Godot 測試 1,575 項，0 失敗、0 壞檔。另跑的核心、手機與匯出測試屬同一套測試，不再相加。完整執行約 550 秒，後續保留所有檢查並為共用機器調度預留時間。首次匯入前出現翻譯檔尚未產生的訊息，匯入後三語、讀包和首局六組操作均通過。測試故意令備份寫入失敗時有相應的錯誤日誌，原存檔仍保留。截圖、六條流派與連續戰役的檢查均未見退出殘留。

本機核對三語進化畫面、12 張商店圖、旅途圖鑑的 9 個圖檔連結，並通過 Python 29 項及 Web 32 項。另跑舊的獨立介面圖庫，工具會單獨建立舊版選卡元件，這些展示畫面並非實際戰鬥路徑。手機尺寸截圖使用 Linux 軟體繪圖，測試不量度真機幀率，亦不代表觸感或聲音在實機已達標。

[未簽署 iPhone 建置](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51963383716/job/160661525373)以 Xcode 26.6 編譯，遊戲資源包 226,959,612 位元組，裝置包與匯出雜湊一致。iPhone 17 模擬器（iOS 26.5）首次安裝及重開均連續兩張辨識到主選單。另以同一辨識程式複核四張圖並目視檢查。[重開原圖](growth/iphone17.png)為第二張。檢查分別歷時 128 和 92 秒，包含輪詢、截圖辨識和終止程序，無法推算真機啟動時間。

以下各節保留先前版本的首局、讀檔和效能基準，請以各節列出的版本辨別。

## 首次遊玩與存檔

[d020120](https://github.com/QuantumPrediction/DoggyKnight/commit/d0201200205ba38e31cabb5d6b7ec3251a0dcb0f) 的首局檢查覆蓋下表六條路徑。[日文舊版](first-play/before-ja.png)和[修正版](first-play/after-ja.png)可直接對照畫面最底的拔劍按鈕。日文標題的驚嘆號一度單獨換行。新版縮短標題並精簡中日文操作提示。另見[英文主選單](first-play/en-title.png)、[日文主選單](first-play/ja-title.png)及[繁中第一波](first-play/first-wave.png)。另附[繁中拔劍](first-play/zh-sword.png)。六張均為 Godot OpenGL 原始截圖，測試視窗為 360 × 640。舊版來自 [5385864 的負向測試](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51868398019/job/160359400987)。新版本使用短商店名稱及觸控說明，危險提示顯示時讓出教學位置。

[712b331](https://github.com/QuantumPrediction/DoggyKnight/commit/712b3316049f50d8efd2589acf6cbb1618ea09d7) 修正拔劍提示的翻譯換行和安全區。舊版日文小螢幕能點「略過」，但拔劍按鈕被截斷。現在會在文字取得實際寬度後重算高度，先留出兩個動作和說明所需的位置，其餘空間分給插畫。測試不再只量度被按下的按鈕。

[首局測試](../../../tools/qa/ios_first_play.gd)透過視窗中的按鍵座標送出模擬觸控。每一列均從無存檔啟動，按「開始冒險」、確認騎士、略過對白，處理拔劍並進入第一關。每組只可觸發一次 1-1。未連接 Game Center。

| 操作 | 語言與桌面視窗 | 預期本機拔劍成就 |
| --- | --- | --- |
| 長按 | 繁中 360 × 640 及 390 × 844 | 取得 |
| 連點 | 英文 360 × 640 及 390 × 844 | 取得 |
| 略過 | 日文 360 × 640 及 390 × 844 | 不發出 |

圖形檢查在 390 × 844 模擬瀏海，360 × 640 則採用整個畫面。另以 [24 組自動排版檢查](../../../tests/mobile/test_excalibur_layout.gd)測量面板、標題、說明、拔劍及略過鍵的可見範圍，涵蓋同一尺寸開關瀏海，以及拔劍前與完成後。舊版測試失敗，新版通過。

5385864 另有三次獨立的跨程序驗證。先在測試副本移除無顯示模式略過拔劍的條件。長按、連點及略過均成功進入 1-1，存檔的 `prologue`、`excalibur_pull`、`l1_before` 均已處理。用該版 iOS PCK 重開副本並點按「繼續冒險」，三次均只出現 1-1 戰前對話，成就狀態正確。

以同樣三份測試進度各自複製到獨立資料夾，再由 [d020120](https://github.com/QuantumPrediction/DoggyKnight/commit/d0201200205ba38e31cabb5d6b7ec3251a0dcb0f) 的匯出包重開。每個存檔各以兩個視窗和三種語言參數啟動。共 [18 次](cross-reload.txt)按「繼續冒險」，均進入 1-1 一次，沒有重播開場。只有曾拔劍的兩份進度有本機成就。每份進度均從測試環境取得。[檢查程式](resume.gd)使用獨立副本，執行前要複製整個個人資料夾，包括本機成就。這一組不檢查顯示字樣，亦不代表真機升級成功。

[重跑首局和模擬器檢查](../../../export/IOS.md) · [圖形檢查與執行日誌](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51872799414/job/160373731089)

## iPhone 模擬器

[d020120 建置及畫面紀錄](iphone-build.json)已通過。iPhone 17 模擬器使用 iOS 26.5，安裝及重開各有兩張連續主選單。兩輪驗收分別記錄 117 秒與 78 秒，包含輪詢、截圖及結束程序，不是實機啟動時間。[重開原圖](iphone17-relaunch.png)可見 1.5.2 主選單。首局觸控另以桌面 Godot 模擬。

## 主選單與開戰記憶體

舊版本 [7109406](https://github.com/QuantumPrediction/DoggyKnight/commit/71094060f583ed7cf2831b042875851aebe1841e) 的標題插畫遮住三個舊角色。即使不顯示，場景的自動裝飾仍會加入三個角色繪圖節點並載入戰鬥貼圖。bff96aa 起只略過這三個隱藏角色的裝飾。戰鬥角色仍使用正常繪圖路徑。

| Linux 測試時點 | 7109406 | d020120 | 差額 |
| --- | ---: | ---: | ---: |
| 標題開啟後 91 次畫面更新，兩版各三個新程序 | 298.2 MiB | 170.0 MiB | −128.2 MiB |
| 進入 1-1 第一波，每版另跑一次 | 473.6 MiB | 447.5 MiB | −26.0 MiB |

[原始讀數及各包雜湊](title-memory.json)採用 Godot 的 `OS.get_static_memory_usage()`。以位元組相減後才進行四捨五入。桌面無顯示模式略過互動拔劍，另用上方 OpenGL 流程驗證。數據只可比較引擎在相同測試點的分配量。裝置的程序佔用、GPU、啟動時間和首次進戰延遲都要另外量度。第一波差異較小，反映部分貼圖進戰時仍需要載入。

先按[匯出步驟](../../../export/IOS.md)在每個版本產生各自的離線 PCK。將 `PACK` 指向該版本資料包絕對路徑，從最新證據目錄取同一份檢查程式。在專案根目錄執行以下命令，先交替測量原版和 bff96aa，再以 d020120 的發行包重跑。每輪使用空白的使用者目錄。

```bash
set -eu
probe="$PWD/docs/validation/ios-offline-152"
target="$(dirname "$PACK")"
for check in title_probe entry_probe; do
  (cd "$target" && XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --resolution 360x640 \
    --fixed-fps 60 --main-pack "$PACK" --script "$probe/$check.gd")
done
```

## 全新帳戶通關驗收

[修正後由出發至片尾的逐場紀錄](campaign-final.jsonl) · [另一程序重讀](reopened-final.json) · [退出與負向測試](exit-final.txt)

金毛騎士沒有預設裝備，以正常難度連續完成 36 關和六個章末戰。全程使用 191 次必殺技，在 3-4、5-2、5-6 和 6-4 各復活一次。六章結算的繼續與休息按鈕沒有互相覆蓋。結尾兩句對白正常，從片尾名單回到標題。重新開啟同一存檔後仍為六章通關，文件雜湊相同。

[較早的 e4efd3c 記錄](campaign.jsonl)和[重讀結果](reopened.json)保留作對照。當時片尾長標題換行會遺留標籤。後續修復與重測見[整合紀錄](../../status/LINE_INT.md)。各次新帳戶存檔的雜湊可不同，驗證的是每次結束與另一次程序讀取同一檔案前後是否相符。

## 使用哪些紀錄

- [本輪按測試檔案統計的回歸結果](regression-final.json)和[舊版紀錄](regression.json)來自完整測試。GitHub 的快速檢查只執行其中一部分，兩邊數字有重疊。
- [分章彙總](chapters.json)對應 `chapter-1.json` 至 `chapter-6.json` 的 SHA-256。這六次分章測試在快取和錯誤提示調整前執行。第一章是無裝備騎士。第二至六章各自預設已通過前面的章，使用普通五級裝備弓手。
- [邊境戰](frontier.json)直接載入四關，分別擊敗鴉王、月狼王、水母女皇及蒼焰蜥王。測試裝備和角色與主線第二至六章的分章檢查相同。此操作本身不檢查選單解鎖。
- [復活儲存失敗](revive)記錄兩個手機視窗和三種語言下的操作畫面。產生方式見 [OpenGL 驗收](../../../.github/workflows/ci-quality-gate.yml)。畫面以模擬的儲存錯誤觸發。在獨立的流程測試驗證實際寫入失敗時零食不可扣除。
- [新包讀回](linux-final-pack.txt)和[較早的未簽署專案回讀](linux-unsigned-pack.txt)來自 Linux。各平台獨立匯出的 PCK 可能有不同雜湊。Mac 建置檢查比對同一次工作的匯出檔及編譯成品。

## 重跑連續主線和跨程序存檔驗證

在儲存庫根目錄使用 Godot 4.7.2 stable。先將 `GODOT` 指向引擎完整路徑，在原環境匯入資源，再於新目錄開始。若使用非空白進度，連續主線工具會拒絕執行。執行時保留原始的關卡和遊戲數值。

```bash
set -eu
"$GODOT" --headless --path . --import
work="$(mktemp -d)"
export XDG_DATA_HOME="$work/profile"
"$GODOT" --headless --audio-driver Dummy --fixed-fps 60 --resolution 360x640 \
  --path . res://tests/integration/six_episode_campaign.tscn -- \
  --speed=1 --policy=escape --guard=reactive --build=route --route=0 \
  --class=knight --seed=7 --verify-epilogue --report="$work/campaign.jsonl"
"$GODOT" --headless --fixed-fps 60 --path . \
  --script res://tests/integration/check_six_episode_save.gd
```

驗收需同時看到日誌最後一行的 `complete` 以及重新啟動後 `SAVED_CAMPAIGN` 的 `passed` 均為真。這是 Godot 桌面遊戲流程，略過了實際螢幕上的互動拔劍。實際拔劍、跳過及成就另在上方的匯出包圖形流程測試。仍要在真實 iPhone 逐步驗收。

下列指令以第一場邊境戰為例。依次更換 `--frontier` 為 1 到 4，為每關使用獨立目錄。

```bash
case_dir="$(mktemp -d)"
XDG_DATA_HOME="$case_dir" "$GODOT" --headless --audio-driver Dummy --fixed-fps 60 \
  --resolution 360x640 --path . res://tests/integration/playthrough_bot.tscn -- \
  --frontier=1 --class=archer --gear=common5 --policy=cautious --guard=reactive \
  --build=route --speed=6 --max-downs=5 --seed=7 --report="$case_dir/attempts.json"
```
