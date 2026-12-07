# 重跑工坊試穿比對

使用 Godot 4.7.2、Python 3、Pillow 與 Bash。兩個專案工作樹都要完成 Godot 匯入，包含 i18n 的 zh_TW 翻譯及圖集。每條命令使用新的輸出目錄。腳本從真正標題畫面的工坊按鈕進入，以滑鼠座標操作實際控制項；已擁有裝備的案例先在獨立的 user:// 存檔植入公開的固定帳本。

在本目錄下執行，以下環境變數分別指向控制版工作樹、候選工作樹及輸出父目錄。

~~~bash
bash run.sh "$CONTROL" "$OUTPUT/control" native
bash run.sh "$CANDIDATE" "$OUTPUT/candidate" native
python3 compare.py "$OUTPUT/control" "$OUTPUT/candidate" "$OUTPUT/result.json"
bash run.sh "$CANDIDATE" "$OUTPUT/edge" headless edge
ATELIER_CAPTURE_JSON="$OUTPUT/candidate/checkpoints.json" ATELIER_BONUS_OUTPUT="$OUTPUT/bonus-audit.json" \
  godot --headless --path "$CANDIDATE" --script "$PWD/bonuses.gd"
~~~

原生模式需要可用的 X11 顯示及 GL Compatibility。使用 headless 作第三個參數可檢查訊號、畫面座標、欄位和存檔；此模式沒有截圖或像素判定。兩種直向視窗分別為 360×640 及 390×844，後者套用 Godot 的模擬瀏海。從專案標題到交易流程都使用獨立 XDG 資料目錄。原生的 60 個配對場景，涵蓋三職業、新／已擁有裝備、普通／史詩及兩種尺寸。

每個輸出目錄的 checkpoints.json 記錄狀態、物理像素矩形、滑鼠落點、顯示數值與等級、所用角色圖集和畫格、金幣、裝備、存檔及截圖 SHA-256。邊界測試另涵蓋由滿鍛預覽購買、貨幣足夠但章節未開放、鍛造欠材料，以及兩個寶物欄位切換。倉庫內的 native/*.json.gz 可用 gzip -dc 還原。未到場的真人、實機手機與效能仍待驗收。
