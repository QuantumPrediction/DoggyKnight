# iPhone 1.5.2 離線版遊玩紀錄

[驗收範圍與尚待驗證的項目](../../status/LINE_INT.md) · [原生 Release 編譯](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51785876277/job/160095753570) · [建置與測試步驟](../../../export/IOS.md)

所有關卡紀錄均由遊戲自動操作產生，沒有收集真人遊玩資料。畫面由遊戲程式即時渲染。這些資料無法證明玩家留存、付費轉換或 iPhone 實機表現。

## 全新帳戶通關驗收

[由第一次出發至片尾的逐場紀錄](campaign.jsonl) · [另開遊戲的存檔核對](reopened.json)

金毛騎士沒有預設裝備，以正常難度連續完成 36 關和六個章末戰。全程使用 191 次必殺技，在 3-4、5-2、5-6 和 6-4 各復活一次。六章結算的繼續與休息按鈕沒有互相覆蓋。結尾兩句對白正常，從片尾名單回到標題。重新開啟同一存檔後仍為六章通關，文件雜湊相同。

本次紀錄由 e4efd3c 的遊戲程式產生。在通關後程序退出時發現因片尾長標題換行所遺留的物件。後續修復與重測見[整合紀錄](../../status/LINE_INT.md)。本紀錄只證明通關與存檔。

## 使用哪些紀錄

- [按測試檔案統計的回歸結果](regression.json)來自完整測試。GitHub 的快速檢查只執行其中一部分，兩邊數字有重疊。
- [分章彙總](chapters.json)對應 `chapter-1.json` 至 `chapter-6.json` 的 SHA-256。這六次分章測試在快取和錯誤提示調整前執行。第一章是無裝備騎士。第二至六章各自預設已通過前面的章，使用普通五級裝備弓手。
- [邊境戰](frontier.json)直接載入四關，分別擊敗鴉王、月狼王、水母女皇及蒼焰蜥王。測試裝備和角色與主線第二至六章的分章檢查相同。此操作本身不檢查選單解鎖。
- [復活儲存失敗](revive)記錄兩個手機視窗和三種語言下的操作畫面。產生方式見 [OpenGL 驗收](../../../.github/workflows/ci-quality-gate.yml)。畫面以模擬的儲存錯誤觸發。在獨立的流程測試驗證實際寫入失敗時零食不可扣除。
- [未簽署專案回讀](linux-unsigned-pack.txt)來自 Linux。各平台獨立匯出的 PCK 可能有不同雜湊。Mac 建置檢查比對同一次工作的匯出檔及編譯成品。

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

驗收需同時看到日誌最後一行的 `complete` 以及重新啟動後 `SAVED_CAMPAIGN` 的 `passed` 均為真。這是 Godot 桌面遊戲流程，略過了實際螢幕上的互動拔劍。另有拔劍、跳過及成就的元件測試。仍要在真實 iPhone 逐步驗收。

下列指令以第一場邊境戰為例。依次更換 `--frontier` 為 1 到 4，為每關使用獨立目錄。

```bash
case_dir="$(mktemp -d)"
XDG_DATA_HOME="$case_dir" "$GODOT" --headless --audio-driver Dummy --fixed-fps 60 \
  --resolution 360x640 --path . res://tests/integration/playthrough_bot.tscn -- \
  --frontier=1 --class=archer --gear=common5 --policy=cautious --guard=reactive \
  --build=route --speed=6 --max-downs=5 --seed=7 --report="$case_dir/attempts.json"
```
