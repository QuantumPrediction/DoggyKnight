# iPhone 1.5.2 離線版遊玩紀錄

[驗收範圍與尚待驗證的項目](../../status/LINE_INT.md) · [原生 Release 編譯](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51872799414/job/160373730762) · [建置與測試步驟](../../../export/IOS.md)

所有關卡紀錄均由遊戲自動操作產生，沒有收集真人遊玩資料。畫面由遊戲程式即時渲染。這些資料無法證明玩家留存、付費轉換或 iPhone 實機表現。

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
