# 永久訓練驗證

Godot 4.7.2、Python 3。檢查原生 PNG 時需 Pillow。執行器只會寫入新的測試用資料目錄。每個入口／尺寸會重建十次完整 FlowMain，使用不同的本地存檔。營地從標題按「繼續」讀入章一第二房後待進營地的進度。

從本目錄執行，將路徑換成實際來源與前後兩份 PCK。

```bash
bash tools/run.sh /path/to/DoggyKnight /tmp/training-original /path/to/original.pck
bash tools/run.sh /path/to/DoggyKnight /tmp/training-final /path/to/final.pck
python tools/compare.py /tmp/training-original /tmp/training-final --output /tmp/training-comparison.json
```

在已有 X11 顯示的終端，用新的輸出目錄重跑，在每條 run.sh 命令末尾加 `native`。同一套操作會保存 44 張原生遊戲畫面。期望標題 360 成功例為 `title-360-strength-25-before.png`、`title-360-strength-15-after.png`，出自同一局同一次購買，購買後等候 65 幀。把 PCK 參數改成 `-` 可使用已匯入的源碼專案。只檢查一個組合時，在命令前加 `TRAINING_ENTRIES=title TRAINING_WIDTHS=360`，比較時加 `--allow-partial`。

購買走正式訓練頁的遊戲內零食交易。探針從畫面讀取每項價格、效果及位置。觸控使用 Input.parse_input_event 從實體視窗座標送入，鍵盤、手把和滑鼠用視窗事件，手把及手機設備仍待實測。缺錢及滿級的角色可逐列閱讀。每組數字包含不同入口及尺寸的重複斷言。

`training-evidence.json` 保留兩個入口及尺寸的失敗、來源及收據。最初排版在空錢條件留下十二個字欄間距不足樣本。第一個候選的訓練源檔可從最終版本在獨立暫存 checkout 使用 `git apply --unidiff-zero docs/validation/training-manual/rejected-first-candidate.patch` 取回，檔案 SHA-256 應為 `8f15e9645b284a80a7abdeb5432226d54069e5216c51b024bd842ee95d8b4daf`。這份 patch 供核對被撤回的源檔，並非正式版本的程式變更。

## 購買後 65 幀

逐幀工具須與 `training.gd` 放在同一目錄。請在 X11 下用撤回候選及定稿的兩份 PCK，分別執行以下命令。

```bash
bash tools/run-transaction-frames.sh /path/to/DoggyKnight /tmp/fx-rejected /path/to/rejected.pck native
bash tools/run-transaction-frames.sh /path/to/DoggyKnight /tmp/fx-shipping /path/to/shipping.pck native
python tools/check-transaction-frames.py /tmp/fx-rejected /tmp/fx-shipping --output /tmp/fx-comparison.json
```

每個入口、尺寸各在同一局將力量升至 1 級。從滑鼠放開後的第一個更新開始記錄 65 幀，以本局第 150 幀當作靜止參考，再與第 165 幀核對。在實體像素上，唯一容許的變動範圍是力量列本地座標 (4, 1) 起的 29 × 29 徽章。全頁其他位置每幀必須完全相同，徽章內必須有動畫。每幀同時讀取零食、存檔、升級與零食事件、下次價格及短缺提示。

`fx-evidence.json` 保存三份 PCK 的每幀變化數、第一個異常區域、逐幀指紋序列的摘要及參考圖 SHA-256。第一個撤回版每組有 22 幀把零食從 25 倒數到 16，當時存檔已是 15。第二個撤回版即時顯示 15，營地梅林的閃光仍有 43 幀透出。最終四組共 260 幀徽章外零差異。此驗證為固定 60 Hz 的 Linux 合成輸入，尚未量度實機幀時間。
