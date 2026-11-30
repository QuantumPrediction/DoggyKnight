# 六章旅途圖鑑

控制為草稿 #44 的 `5bfc23adcd7de1d8e23b8bd124c62e4de2eca786`，tree `bca8ec22ea700a093858a3d62e843bfd3418eee2`。用現有出征資料做一本可翻的地點手記，每頁顯示真實章名、關名、該地的全幅插畫及標準首波敵人。題頭和選章用同一幅章徽。圖鑑可讀到鎖定章，但不能因此啟動該章。

## 驗收條件

逐一比對六章三十六關的正式章名、關名與第一波普通配置；特別保留 1-1 的稻草人、4-1 的螃蟹、4-6 的章魚王（kraken）、5-6 同時登場的雙龍與 6-5 的四種敵人。景畫必須保持原長寬比，翻關後景畫及選中縮圖必須對應該關。章徽六格須各異。任何一頁錯配、文字或按鈕越出安全區、出征章被圖鑑改寫、Android 返回打開退出確認框、可在鎖定章開始或改寫冒險存檔，均需修正後再發佈。

以 360×640 與 390×844（模擬瀏海）的正式場景核對。新檔、舊第一章通關旗標、部分通關和全通關都要包含；出征選擇、獨立遊記、上一個營火短訪及一般網頁啟動各自驗證。另以同一個匯出 PCK 重查資料及輸入。手機、手把硬件、聆聽及玩家辨識須另行驗收。

## 玩家實際會見到的差異

舊圖鑑在同一章的六個地點重用同一批角色，1-1 還未遇上黑騎士，畫面已經把他放進場。第四至六章有明確的景畫和章末故事，圖鑑卻使用另一套標題。第三至六章共 24/36 頁連章名本身也不符；36/36 頁都欠正式關名。

選章與圖鑑現在讀取主線的章名及地點。景畫全幅等比例顯示，六枚 GPT Image 章徽配合六幅可點的關卡縮圖。每頁從該關普通配置抽取首波，列出所有不重複的敵人，最多展示最先兩款角色圖；5-6 同列紅龍與白龍，6-5 列四種。特殊增援未納入「一般首波」。章節可自由翻閱，出征仍依存檔解鎖。[原畫設計與執行素材](art.json)

| 原生 Linux 實拍 | #44 控制 | 候選匯出檔 |
| --- | --- | --- |
| 1-4 稻草人包圍網 | [原畫面](frames/before-360-gallery-1-4.webp) | [新版](frames/after-360-gallery-1-4.webp) |
| 6-6 阿瓦隆之丘 | [原畫面](frames/before-360-gallery-6-6.webp) | [新版](frames/after-360-gallery-6-6.webp) |
| 鎖定章節的標題 | [原畫面](frames/before-360-title-locked.webp) | [新版](frames/after-360-title-locked.webp) |
| 3-6 塔頂，模擬瀏海 | [原畫面](frames/before-390-gallery-3-6.webp) | [新版](frames/after-390-gallery-3-6.webp) |
| 4-3 海盜船，模擬瀏海 | [原畫面](frames/before-390-gallery-4-3.webp) | [新版](frames/after-390-gallery-4-3.webp) |

## 驗證與已知限制

每版八次獨立啟動，共訪問 288 頁、核對 48 個選章狀態，最後八次均進入正確戰場並建立檢查點。控制的 36 個狀態有兩個同時可見的章名，其中 30 個副標與所選章衝突。舊版接到 8 次模擬 Android 返回都開了退出確認框。新版第一次返回只收頁，第二次才開確認。八個存檔的瀏覽前後位元組均相同。兩個尺寸都用合成方向鍵、A、B 成功翻頁、收頁並還原焦點。另直接操作出貨 PCK，從石中劍之丘翻到綠色禮拜堂，看到綠騎士，按 Esc 離開。[最終逐項比對](observations/packed-exact.json) · [三組渲染的指紋及核對索引](checks.json)

完整 Godot 1,072/1,072，圖鑑專項 2/2（逐頁逐項斷言），網頁 15/15。匯出時再次比對 36 頁的章名、關名、所有首波敵人、繪圖取樣區域。獨立入口在空白及既有存檔均保留實際離開後的檔案。網頁圖頁直接使用匯出遊戲核實的資料，各關全景逐張保留比例。初次預覽點完 36 頁，有一頁的兩個敵人圖在第一個即時讀數尚在載入，稍候兩張均成功解碼。首輪探針曾共用玩家設定資料夾，5 次啟動後出現 6 個探針錯誤；改成每次啟動獨立資料夾，錯誤樣本與數量已記入核對索引。[原生對照圖指紋](frames.json) · [出貨檔配對明細](observations/packed-exact.json)

實際手機、實體手把、Windows、聆聽、目標玩家及市場驗收仍缺。保留引擎離場警告和上輪未定位的原生崩潰。這輪沒有變更敵人、難度、存檔結構或曲目。

GitHub 自動審批拒絕將不能直接審閱的壓縮紀錄公開。原始觀察留在工作環境。倉庫收錄明文配對結果、每輪總數、失敗樣本、SHA-256 和重跑方法。

## 接續

在舊版正式 3-6 摩根娜頭目場，650/1000 血量和 320/1000 血量分別引出分身與旋轉月光，兩次血條及「摩根娜認真起來了！」完全相同。下一輪可只改這兩個轉階提示，用同血量、鏡頭、技能與傷害記錄比對。另查到三個暫停開關能切換文字，震動、音效和音樂各自的開關圖仍取同一格。[實際狀態取樣](other-surfaces.json)

## 重跑

用 Godot 4.7.2 匯入兩份獨立工作樹。將以下的路徑改為已匯入的 #44 與候選工作樹，並使用尚未存在的輸出資料夾。原生畫面需要 X11 和 GL Compatibility。每次啟動使用獨立 XDG 設定。

```sh
bash docs/validation/chapter-journal/tools/run.sh ../control ../before control native
bash docs/validation/chapter-journal/tools/run.sh . ../after candidate native
python3 docs/validation/chapter-journal/tools/compare.py ../before ../after ../comparison.json
bash docs/validation/chapter-journal/tools/run.sh . ../shipped candidate native /absolute/path/to/index.pck
TEST_TIMEOUT=1050 bash tools/run_tests.sh
node --test tests/web/*.test.cjs
```
