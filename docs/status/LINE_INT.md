# iPhone 離線版整合驗收 · 2026-12-26

## 2026-12-27 · 1.5.2 · 六流派與劍星反擊

[草稿 #97](https://github.com/QuantumPrediction/DoggyKnight/pull/97) 延續 `fix/ios-release-readiness-152` 的 960a479。[本輪驗證及實拍](../validation/knight-tempo/README.md)記錄兩階段的操作、配樂與測試範圍。下文 12 月 26 日的旅途事件及升級統計為舊版基準。

- 出征可預選流派，跨章延續。戰鬥時升級、進化及免費補給直接套用。需要付出代價的選項只在前一關結算時主動選取。
- 六流派各十二組固定獎勵通過。六章頭目各有反擊窗口，已檢查兩個直屏尺寸。新配樂覆蓋王城、營火、麥田、石橋、琉璃湖及終章頭目。完整關卡及回歸以本次提交的 CI 結果為準。
- 試玩範圍包括原公開站及限定站，維持原權限。保留舊版指定驗收入口。未合併、未簽署、未上架。待真人試玩校準難度與聽感，實機及商店前置條件沿用下方紀錄。

工作分支 `fix/ios-release-readiness-152`。主線 `aeb9657` 及兩份待審草稿 #91 和 #96 在本分支匯合為 [`16d6cdb`](https://github.com/QuantumPrediction/DoggyKnight/commit/16d6cdb2ce5fb4c6a4c8ad8af4b50d8868134f07)。保持主線、現有公開版本、上傳與五項線上服務的狀態不變。

## 驗收範圍

- 玩家可由三語首次開場進入戰鬥、結算、養成，再安全地中斷和返回。關卡只結算一次，存檔失敗不可扣資源，背景不應繼續戰鬥。
- #91 已處理離線角色、付款和語言，#96 已處理音訊及繪本。合併兩組頭像檢查，保留原畫來源、雜湊及成品顏色驗證。逐項重跑及讀回 iOS 包。
- 目前上傳與簽署的環境要求阻止無帳戶驗收。使用同一個乾淨的發行匯出程序，隔離簽署與無簽署檢查。核對最終 iPhone 目標、版本、私隱及離線狀態。Apple 帳戶、簽署、真機體感和後台聲明各自保留，任何一項不能用桌面測試代替。

## 1.5.2 發行檢查 · 8/12 · 暫緩送審

[草稿 #97](https://github.com/QuantumPrediction/DoggyKnight/pull/97) · 遊戲修正 [2d35209](https://github.com/QuantumPrediction/DoggyKnight/commit/2d352094c6fee4870a85a17726cf2952d1412a13) · [打包、戰役及回歸](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51963383716/job/160661525078) · [iPhone 建置](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51963383716/job/160661525373) · [上一輪首局建置](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51872799414)

以下 12 項按證據等權計算，用於決定可否送審。比例不代表工時、玩家滿意度或 Apple 通過率。有未完成的必要項目仍須暫緩送審。這次只評估離線 iPhone 版本。正式課金、廣告及其他線上服務不在範圍內。

| 項目 | 結果 | 證據或下一步 |
| --- | --- | --- |
| 1. 主線與素材 | 通過 | [自動進化版本的六章連跑](../validation/ios-offline-152/growth/campaign.jsonl)及[原分章紀錄](../validation/ios-offline-152/chapters.json)均為 36/36。39 張故事原畫、4 張第二部頭像通過檢查。[4 場邊境戰](../validation/ios-offline-152/frontier.json)逐場通過，直接載入關卡，不含從旅途選單解鎖的操作。 |
| 2. 中斷、恢復與結算 | 通過 | 儲存失敗不扣零食、恢復按鍵、無盡試煉的重複訊號和背景暫停回歸。手機尺寸和三語復活提示均可操作。 |
| 3. 離線功能及資料選擇 | 通過 | 正式 SDK 五項保持關閉。包內商店用遊玩所得資源。拒絕、同意和撤回分析均有測試，撤回清除本機事件並保留進度。 |
| 4. 文案與截圖檔案 | 通過 | 三語鍵與字型、15 個上架文字欄位，英文／日文／繁中關鍵字 95／99／94 位元組。[12 張戰鬥及自動升級圖](../../store/screenshots/generated/iphone)符合兩種 iPhone 檔案規格。均為桌面 Godot 模擬，須與簽署版對照。 |
| 5. 私隱政策 | 通過 | [三語政策](../../store/app_privacy_answers.md)可公開讀取，對照固定版本內容及遊戲內入口。仍需以發行地區的 iPhone 瀏覽器驗收。 |
| 6. 發行包與專案 | 通過 | 乾淨目錄匯出、隔離回讀、圖示、圖像比例、直向 iPhone、必要原因 API 和多餘權限檢查。 |
| 7. 自動回歸 | 通過 | [2d35209 完整回歸](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51963383716/job/160661525078)共 1,575 項，0 失敗及 0 壞檔。Python 29 項、Web 32 項及手機預檢通過。另見[連跑、無盡及重開紀錄](../validation/ios-offline-152/README.md)。 |
| 8. 原生建置 | 通過 | 2d35209 的 [iPhoneOS 驗收](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51963383716/job/160661525373)通過未簽署 Release 1.5.2 (1) 編譯及包內資料比對。Xcode 26.6、iPhoneOS 26.5。匯出與裝置包 PCK 的 SHA-256 均為 `3f5de761ace138b1b504821cca859318c5f1260ecba46c778bdcab3ff5aabdec`。[模擬器重開畫面](../validation/ios-offline-152/growth/iphone17.png)另列，真機仍待驗。 |
| 9. 簽署和分發 | 待驗 | 核對開發團隊、註冊識別碼、App 記錄與版本。按[建置說明](../../export/IOS.md)先驗簽署封存。核准後再上傳、處理和分發 TestFlight。 |
| 10. iPhone 與真人 | 待驗 | 相同建置號測小螢幕和動態島、首次開啟和升級、鎖屏及切換音訊、離線進度、長局崩潰和幀率、耗電及記憶體。另讓新玩家無提示完成首局，記錄卡點。 |
| 11. 支援與審核聯絡 | 待確認 | 取得核准公開的客服方法，產生[客服頁](../../store/README.md)、公開並確認收到測試查詢。私人審核聯絡只填在 App Store Connect。 |
| 12. 後台申報 | 待確認 | 核對正式 App 記錄、私隱及 SDK、分級、出口合規、美術音樂權利、地區、售價、協議、截圖與[審核員備註](../../store/app_review_notes_en.txt)。 |

TestFlight 和新玩家試玩是本專案的驗收步驟。Apple 對應資料見[送審準則](https://developer.apple.com/app-store/review/guidelines/)、[工具版本](https://developer.apple.com/news/upcoming-requirements/)、[商店欄位](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)與[截圖規格](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)。

### 2026-12-26 戰鬥自動進化

[實測及雙尺寸對照](../validation/ios-offline-152/README.md)涵蓋普通升級、四種進化、旅途事件、首關復起、重試、無盡試煉和片尾重開。移除手動選卡後，舊版進化圖示仍蓋住角色。現在演出收進等級盾牌，左右手操作仍可使用。原有手動選卡元件僅供獨立介面預覽。沒有改動玩家主動暫停和事件抉擇。

下一步按第 9 至 12 項完成簽署與分發確認、真機和真人試玩、客服及後台申報。用同一個已簽署版本檢查進化中持續拖曳、遇敵閃避、音效與觸感、切換背景及重開存檔。簽署前維持候選識別碼和客服待填，沒有改動試玩站或啟用線上服務。

### 2026-12-26 首次遊玩與退出檢查

- 無畫面通關略過互動拔劍。早期以圖層編號推測舊版故事背景遮擋按鈕，但[對照實驗](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51868398019/job/160359400987)還原舊層次時，提示仍然可見。因此撤回這項推論和對照組必須呈現空白的錯誤斷言。保留由故事頁管理提示的做法，關頁時同時移除提示，過期或重複訊號不能再次進關。
- 5385864 的日文 360 × 640 截圖清楚顯示畫面下方截斷了拔劍按鈕。雖然「略過」可進關，另一個按鈕仍然有問題。重現原因是換行字寬尚未確定時，面板最小高度被放大，重新排版後未再縮小。英文小螢幕亦見越界。712b331 重新量度面板，以剩餘高度排插畫。測試在選定任一操作前都會檢查整個面板和兩個按鈕。三語、兩個尺寸、有無模擬瀏海、拔劍前後合計 24 組版面。[首局操作與結果](../validation/ios-offline-152/README.md)
- 7109406 針對窄螢幕的選單改用英文 Shop 及日文「ショップ」，商店頁保留原全名。移動教學暫時收起一般戰鬥提示，出現危險或反擊機會時優先顯示警告。實機需檢查玩家會否錯過短暫收起的教學。在[首局圖例](../validation/ios-offline-152/first-play)比較修正前後。
- bff96aa 修正標題畫面為三個隱藏角色載入戰鬥圖的問題。新測試在修正前失敗，之後 6 項均通過。最後文字修改後亦以 d020120 重測。Linux 的匯出包各啟動三次，主選單經過 91 個畫面更新後的 Godot 記憶體讀數由 298.2 降至 170.0 MiB。另測實際進入第一波時角色仍有插畫，記憶體差距縮為 26.0 MiB。這些數字不含 iPhone 圖形記憶體，也未證明開場加速。[對照資料](../validation/ios-offline-152/title-memory.json)
- 第一次 Intel [建置 77de8ef](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51792345160/job/160116405423)雖通過，iPhone 17 模擬器首次及重開後第 12、24 秒的四張圖卻全是啟動插畫，SHA-256 均為 `160fefa2d838ae167ae9c8b0d381aeda6ea329878986d009ac2b35b4d59e35e6`。只證明程序存活。新檢查要求每次連續兩張截圖能識別左右捷徑及金色長按鈕，測過兩張標題、六張復活畫面、開場原圖及上述四個失敗樣本。[9fe89b7 的驗收](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51867719293/job/160357258344)首次符合新條件。已檢視畫面，能讀出「開始冒險」、旅途圖鑑及軍械工坊。自動判斷的 101 秒和 93 秒包括輪詢、截圖和結束程序的時間。這是雲端 Intel 模擬器，不能推算真機首幀或首次點按的延遲。
- [d020120 建置及畫面紀錄](../validation/ios-offline-152/iphone-build.json)已通過。iPhone 17 模擬器使用 iOS 26.5，安裝及重開各有兩張連續主選單。兩輪驗收分別記錄 117 秒與 78 秒，包含輪詢、截圖及結束程序，不是實機啟動時間。[重開原圖](../validation/ios-offline-152/iphone17-relaunch.png)可見 1.5.2 主選單。首局觸控另以桌面 Godot 模擬。
- [7109406 的 Mac 驗收](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/51870901525/job/160367622141)曾在兩次選單檢查後約八秒，接近 30 分鐘總時限時被取消。該次不計為成功。d020120 已在原時限內完整通過。後續僅把 Mac 工作總時限設為 40 分鐘，為建置和清理保留餘裕。遊戲啟動仍使用 120 秒的輪詢窗口，每次要求兩張有效畫面。
- [最新遊戲包](../validation/ios-offline-152/linux-final-pack.txt)在 Linux 直接匯出 226,962,652 位元組，隔離讀回 36 關、4 場邊境戰、英雄及離線商店。這是 PCK 大小，不能推算 App Store 下載量。
- [無畫面逐場紀錄](../validation/ios-offline-152/campaign-final.jsonl)與[重開核對](../validation/ios-offline-152/reopened-final.json)保留最新遊戲版本。[三份舊進度的 18 次重開](../validation/ios-offline-152/cross-reload.txt)都保留拔劍的實際決定。兩輪主線共用相同操作策略和種子，重複測試用於檢查結果一致性，不能推算真人勝率。
- 片尾修正後重跑的兩次完整通關的退出日誌均未見物件或資源警告。詳細模式仍列出 38 個內建類型名稱。新包的三種正常退出路徑各跑兩輪均通過。另在 5385864 用 `--quit-after 120` 強制引擎在標題畫面結束，繞過應用的音訊清理流程，觀察到 4 個物件和 2 個音訊資源未釋放。這個控制案例與正常退出分開記錄，真機中斷仍需實測。[退出細節](../validation/ios-offline-152/exit-final.txt)

### 修正與反例

- 故事和無盡復活改為先寫存檔，確認後才改變戰鬥狀態。模擬寫入失敗後可再按復活。儲存後分別重開三次，故事零食由 500 變 485、無盡由 507 變 487，後者已消耗一次復活機會。失敗提示說明未扣零食，隱藏相衝的進度提示。已排除模擬付款入口。調整三語字型覆蓋和商店關鍵字。
- 原實作只在離開遊戲時清空高清圖，兩個物件釋放測試均失敗。現改為保留最近兩張背景和兩張劇情圖。兩項修正後通過，畫面使用中仍持有舊圖，最後一個使用者釋放後可回收。另通過五項圖像測試。這些檢查不量度 iPhone GPU 或記憶體峰值。
- [分章記錄](../validation/ios-offline-152)使用 Godot 4.7.2、60 固定幀、6 倍速度、種子 7、每章最多倒下五次。第一章為無裝騎士，第二至六章為普通 5 級弓和外套的弓手，採取防禦和避讓。每章各有六勝，倒下次數分別是 0、0、2、0、0、4。以無裝騎士高速壓測，第二、三、五、六章曾達到倒下次數上限。已修正測試工具將此誤記為超時的問題。保留原本難度，交由新玩家驗證。
- 首次連續測試在 5-3 遇上主機時限。使用新資料夾和更新後的程式自選角開始，[無預設裝備的騎士](../validation/ios-offline-152/campaign.jsonl)完成六章共 36 關、六個章末戰和結尾，再經名單回到標題。3-4、5-2、5-6、6-4 各復活一次。共 40 次結果按鈕檢查，均在安全區內。另一個程序[重開同一存檔](../validation/ios-offline-152/reopened.json)後仍為六章通關，雜湊相同。這次自動化略過圖形版拔劍動畫，該流程另用匯出包的圖形測試驗證。
- 連續通關的程序在片尾退出時記錄兩個畫布物件殘留。360 × 640 的片尾流程重現兩個未加入場景的標題，分別為字型及引擎授權。換行前釋放量度用的標籤後，實際重開片尾、返回標題和結束程序保持 628 個內容項目，未留孤立節點或退出警告。在[新 iOS 包的三語和兩個尺寸](../validation/ios-offline-152/credits-release-check.txt)重複進出片尾，六次均有相同結果。新增測試在修正前重複三次留下三個標籤，修正後為零。片尾修正及拔劍修正後均從新帳戶重跑完整六章，見上方首次遊玩紀錄。
- [1f7baf1 Linux 發行包回讀](../validation/ios-offline-152/linux-unsigned-pack.txt)涵蓋 36 關、邊境、商店、英雄、結尾和遊戲素材。遊戲包 226,961,340 位元組。桌面和 Mac 的獨立匯出並非完全相同的位元組，不可交叉套用雜湊或推算 App Store 下載及安裝大小。兩輪測試分別檢查儲存退出、暫停關窗、指定退出碼。
- [三語復活錯誤畫面](../validation/ios-offline-152/revive)由 GitHub Actions 的 Godot OpenGL 在 360 × 640 和 390 × 844 擷取。逐張覆核錯誤提示與三個操作鍵。小螢幕的附加說明區可捲動，主要操作保持顯示。

- 首輪驗收發現繁中缺字，調整措辭後三語均通過。第二輪與匯出同時執行時被系統終止，未計入通過。較早的 1f7baf1 完成 1,563 項，0 失敗，0 損壞檔案。測試刻意令備份路徑不可寫，確認主要存檔仍完整，預期會記錄一次無法開啟備份。
- 乾淨工作區首次匯入時，Godot 會在按鈕圖片匯入前解析主題，留下 `button_normal.png` 路徑錯誤。發行工具另開臨時專案，在素材匯入後再跑第二次匯入，會拒絕仍有錯誤的版本。最終回讀、渲染和建置均通過。
- Mac 另一次驗收曾在輸出 PACK_OK 後被檢查器攔截，退出時仍有八個物件和四項資源。原先驗證程式未經遊戲退出流程便關閉場景樹，現在統一呼叫 AppLifecycle 停止音訊並等待混音器釋放。新增退出診斷測試，洩漏即使只記為警告也會阻止放行。以同一份資料包連跑三個新程序均通過。此變更只影響打包驗證，不影響玩家端程式。
- iOS 模擬器第一次無法解析臨時裝置 ID。改用通用目標後，ARM Mac 的連結器找不到程式入口。核查 4.7.2 正式範本，實機的 libgodot.a 為 arm64，模擬器 Info.plist 雖列出 arm64 與 x86_64，模擬器實際封存只有 x86_64 物件。驗收改用 Intel Mac，先用 lipo 檢查，再由同一份 iOS 專案建置兩種目標。第 8 項只計算 iPhoneOS 裝置編譯和驗讀，模擬器及真機分開記錄。

### 治理裁決

- 實證以可重現的失敗、修正後的自動結果及實機紀錄分開判斷。
- 架構將無憑證驗收、簽署、選擇上傳和送審分開。候選識別碼須經確認。
- 實作已在獨立草稿分支，保留舊 PR 和試玩站，未變更預設分支和商業服務。
- 審計暫緩送審。下一步由帳戶持有人確認 Apple 團隊、App 記錄和正式客服管道，再進行簽署及真機測試。

## 2026-12-24 · iPhone 離線測試版交接

`fix/priority-1-testflight` 從 `aeb9657` 分支，程式與打包提交為 `b74f566`、`6edff16`。未合併，未改動 `platform/` 或現有美術。工單 05 另在 [PR #90](https://github.com/QuantumPrediction/DoggyKnight/pull/90)。

### 已驗證

- Godot 4.7.2 全套 `TEST_TIMEOUT=1200 bash tools/run_tests.sh` 共 1544 項，失敗 0，損壞檔案 0。四位第二部首領的頭像按繪製流程驗證 RGB、48 × 48、不透明及色彩變化，其餘繼續嚴格驗證像素調色盤。Web 32/32，`python3 tests/tools/test_testflight.py` 6/6。
- `python3 export/preflight_mobile.py --pck <DoggyKnight.pck>` 全部通過，2,048 個三語鍵齊備。`--allow-live-sdk` 的參數傳遞另有測試，五個 SDK 旗標均保持關閉。12 項商品的三語文案通過長度檢查，未開啟付款或廣告。
- Linux 以測試用 Team ID 匯出 1.5.2 未簽署 Xcode 專案，iPhone 直向，最低 iOS 15，啟動畫面等比縮放，三語顯示名稱正確。ProMotion 設定只有一筆。資料包 189,497,716 位元組，在專案外以 `export/verify_packed_game.gd` 回讀，涵蓋 36 關、4 場邊境戰、離線商店與隱私入口。
- 以新資料夾測試 en_US、ja_JP、zh_TW 首次啟動。另用只持有金毛、四章通關、300 寶石的存檔重開遊戲，崔斯坦可進入第五章，寶石不變。提前解鎖測試確認 240 寶石只扣一次，寫入失敗可重試。
- [12 張遊戲截圖](../../store/screenshots/generated/iphone)涵蓋戰鬥與升級選擇、三種語言、1206 × 2622 和 1320 × 2868，使用 Godot OpenGL 與模擬安全區。

### 仍待驗證

GitHub 回覆 HTTP 403，無法確認四項 Actions 密鑰是否已設定。請依 [iOS 說明](../../export/IOS.md)核對 `com.quantumprediction.doggyknight` 與 App Store Connect 紀錄，先以兩個選項均關閉的新版工作流程進行簽署封存。合併後核對公開政策連結，確認 [GitHub Issues](https://github.com/QuantumPrediction/DoggyKnight/issues) 適合作為公開支援入口。經授權後再上傳內測，於實體 iPhone 檢查啟動圖、觸控、安全區、暫停與恢復、續玩、記憶體、發熱和穩定性。

## 2026-12-24 · `fix/audio-shutdown-and-crossfade` · 基準 [#95](https://github.com/QuantumPrediction/DoggyKnight/pull/95)（`1ac8a88`）

- **重現**　#95 在第 9 次獨立重跑接魚測試時，Godot 詳細日誌列出 18 個物件與 6 個音效資源（`bark`、`ink`、`star`、`whoosh`、`perfect`、`countdown`）。交叉淡出時關閉另重現 22 個物件及 11 個資源，全部是音訊。將新測試套用於原版，淡出終點和立即停播兩項均失敗。
- **修復**　`0f40696` 統一關閉視窗、標題確認、獨立試玩場景與測試結束的退出流程。先停止新播放，解除音訊串流，再檢查混音器是否已處理下一批音訊及播放物件是否釋放。等候迴圈有 500 毫秒的實時間上限，保留原退出碼。手機進入背景仍同步存檔並可繼續。
- **回歸**　`2f7720a` 以實際 Tween 核對 80 毫秒淡出的中點和終點，並用實際播放狀態與快取判定短曲和章節音樂的釋放。一般測試指令遇到關閉時殘留物件或資源會回報失敗。匯入後可用 `python3 tools/audio/check_shutdown.py --repeat 2` 或加上 `--pack <PCK 路徑>` 在隔離存檔環境複驗。
- **重複執行**　Godot 4.7.2，Linux。接魚 12 輪各 19/19，音樂 8 輪各 7/7（固定 5、10、30、60、120 FPS），每輪回標題時章節音軌殘留 0/24。專案與 iOS 預設 PCK 各跑兩輪，涵蓋模擬 Android 標題確認、暫停中關窗及指定退出碼 23，加上從網站成品還原的 Web PCK 一輪，共 15 次。全部通過，未見物件外洩、資源未釋放或混音逾時警告。
- **整體驗收**　`TEST_TIMEOUT=2400 bash tools/run_tests.sh` 單次跑完 186 個檔，1,538/1,538 通過，沒有損壞檔、腳本錯誤或關閉殘留警告。全套執行期間另補上主選單預設退出回呼，完成後針對 `test_flow.gd` 再驗 19/19，並重新建置兩種資源包。既有備份失敗測試刻意觸發的檔案開啟錯誤符合預期。行動預檢 8/8、Web 32/32、Python 9/9、繪本 39/39、四位舊王 4/4。另於獨立工作目錄檢查 61 個 OpenGL 畫面。iOS 預設資源包與 Web 整站建置通過。兩份資源包均在 Linux 通過 `PACK_OK`，並核對 Web 分片還原後的雜湊。
- **尚待驗證**　實體 iOS、Android 裝置與系統強制終止未測。未調整正式 SDK、存檔格式或音訊素材。保留獨立草稿，待擁有人審閱。下一步在 iPhone 連續切換戰鬥、標題、鎖屏與恢復，確認耳機中斷和回前景的實際聲音，再安排簽署建置。

### ASGA 治理裁決

- 監證師 PASS　詳細日誌確認殘留類型。原版可重現新測試檢出的兩個邊界錯誤。
- 架構師 PASS　視窗、標題、獨立試玩和測試共用關閉流程，保留同步存檔與退出碼。
- 代碼詩人 PASS　音樂淡出與即時停播使用明確的完成條件，未增加玩家操作。
- 審計師 PASS　測試與封裝結果如上，實體裝置另驗。

## 2026-12-24 · `fix/fish-catch-and-portrait-validation` · 基準 [#94](https://github.com/QuantumPrediction/DoggyKnight/pull/94)（`6b6aabf`）

- `1c74533` 修正頭像驗收。原版 `test_art_v23` 在鴉王、月狼王、水母女皇、蒼焰蜥王上重現調色盤失敗。四張繪本頭像改驗原畫來源、雜湊、尺寸與實際對白圖集。保留全彩原圖，81 張像素圖維持逐像素檢查。
- `0b6c715` 更新接魚動作、活動圖集、漁獲紀錄、暫停、結算和網頁預覽。維持原操作、落點判定、計分及獎勵。[24 組畫面](../validation/fish-catch/README.md)使用 Godot 4.7.2、X11、Mesa llvmpipe、OpenGL 3。兩版各取 20 張接魚畫面和 4 張對白畫面。iOS 預設資源包在 Linux 重播 24 張，與新版原始碼擷取的 21 張一致，另 3 張僅有接魚星光或翻頁動畫的時間差。
- `f40c768` 修正網頁打包時圖鑑遺失高畫質插畫子目錄而中止的問題。以打包索引生成 36 張關卡縮圖、21 張不同的角色縮圖，拒絕 5 組無效路徑。全站建置通過，營地頁的接魚圖與新版預覽檔逐位元組一致。
- Godot 匯入後用官方測試場景依目錄分成 9 組，覆蓋 186 個測試檔。初跑 1,536/1,537，音樂淡出釋放檢查失敗。重跑整組 `line_c` 232/232 和 `test_music_resource_lifetime` 6/6 通過，合計 1,537/1,537，無損壞檔或腳本錯誤。另以 `tools/run_tests.sh` 驗證接魚 19/19、頭像與插畫 7/7、第二部劇情 6/6、HD 5/5。單跑接魚原版、新版各兩次，兩版均有一次出現 Godot 結束時 6 個資源仍在使用的警告，另一次無警告。完整 `line_d` 與資源包檢查未重現。
- `build_arc2_portraits.py --check` 4/4、繪本 39/39、行動預檢 8/8、網頁 32/32、Python 測試 9/9。iOS 預設與 Web 的資源包都通過 `PASTIMES_OK`、`JOURNAL_OK`、`PACK_OK`。尚未在實體 iOS 或 Android 裝置執行。正式 SDK 保持關閉，未簽署或上傳 TestFlight。下一步由擁有人審閱草稿，實機確認單指拖曳、左右邊緣、暫停與返回營地。未合併。

### ASGA 治理裁決

- 監證師 PASS　原版重現四張頭像失敗，兩種視窗的前後畫面可逐格比對。
- 架構師 PASS　共用金魚徽章與原有判定規則，未更動存檔格式或平台旗標。
- 代碼詩人 PASS　八格金毛動作演出，漁獲與舊靴清楚分開。
- 審計師 PASS　測試重跑、OpenGL 畫面與打包檢查已核對。實機驗收待辦。

## 2026-12-24 · `fix/story-shared-feast-i18n` · 以 Wave 3 #93（`65d9eb8`）為基準

- 三語 27 個欄位通過字型檢查。493 個劇情鍵、1,547 個介面鍵、說話者與觸發順序不變。接魚程式僅改註解，舊圖示和既有截圖保留。
- Godot 4.7.2 在 360×640、390×844（模擬瀏海）、768×1024 以 OpenGL 播放，在 540×960 以無頭模式核對，共 96 次對白及 12 次提示檢查通過。HD 5/5、接魚 17/17、插畫 39/39、行動預檢 8/8、網頁 32/32 通過。
- 全套 Godot 測試 1533/1534 通過。`bash tools/run_tests.sh test_art_v23` 於原始基準亦重現 `test_portraits_and_pages_are_opaque_palette_art` 失敗。`azure_salamander`、`crow_king`、`jellyfish_queen`、`moon_wolf` 四張頭像超出舊調色盤。待獨立檢討繪本頭像與舊像素規格，保留原測試與素材。文字草稿待審，未合併。

## 2026-12-24 · `1.5.2` · Art Work Order 05 — ChatGPT 2K 繪本指揮框架交件（Draft PR 待審未合併）

- **分支與授權狀態**：先依擁有人授權合併 [PR #87](https://github.com/QuantumPrediction/DoggyKnight/pull/87)（`aeb9657`，36／36 全主線戰場 2K）；依擁有人風格審閱意見關閉並刪除風格偏淡彩的 PR #88；基於 `aeb9657` 建立純工程框架分支 `feat/v153-art-order-05-story-2k-framework`（零新增 AI 畫作、5 大 live SDK 旗標全數 `false`、v13 存檔與舊畫零更動）。
- **已完成**：建立 [`docs/collab/ART_ORDER_05_STORY_2K_CANON.md`](../collab/ART_ORDER_05_STORY_2K_CANON.md)（含三波可直接複製給 ChatGPT 的指揮 Prompt、厚塗繪本風格聖經與 38 張清冊）、[`docs/collab/art_order_05_spec.json`](../collab/art_order_05_spec.json)（全 39 格 SSOT）、[`tools/art/story_2k_pipeline.py`](../../tools/art/story_2k_pipeline.py)（`--extract-refs`/`--install`/`--audit`/`--stitch`＋色彩飽和度風格守門）、[`tools/capture_story_2k_audit.tscn`](../../tools/capture_story_2k_audit.tscn)（全波次 OpenGL 前後截圖工具）與 `test_v130_planb_hd_visuals.gd` 資料驅動 2K 繪本回歸測試。
- **實測**：`story_2k_pipeline.py --extract-refs`（`13+12+13=38` 參考圖）、`--audit`（PASS）、`capture_story_2k_audit.tscn --wave=all`（14 張代表頁實機 OpenGL 擷取成功）、`test_v130_planb_hd_visuals`（`5/5 PASS`）、`preflight_mobile.py`（`8/8 PASS`）。
- **下一步**：擁有人可直接將工單 Prompt 貼給 ChatGPT 啟動 Wave 1（第 1–2 章 13 張 2K 繪本），同時授權合併本框架 Draft PR #89；ChatGPT 交付各波 Draft PR 後由 Antigravity 執行實機 OpenGL 審計。

## 2026-12-23 · `1.5.2` · Plan B Batch 3 — 最終 12 張戰場交件（[PR #87](https://github.com/QuantumPrediction/DoggyKnight/pull/87) 已合併 @ `aeb9657`，全遊戲 36／36 = 100% 2K 戰場）

- **分支與授權狀態**：Quality Gate CI（`51360412800`）綠燈後已依擁有人授權合併至 `claude/sleepy-hawking-8cvkvl`（`aeb9657`），5 大 live SDK 旗標皆 `false`、v13 存檔與 `ART_ORDER_01`–`04` 零更動。
- **已完成**：全新手繪最後 **12 張 `1080×1920` WebP Q94 2K 戰場**（Ch.4 `sunken_palace` ＋ Ch.5 全 6 關 `snowfield`/`ice_cave`/`hot_springs`/`avalanche_pass`/`volcano`/`dragon_nest` ＋ Ch.6 其餘 5 關 `camlann_field`/`shadow_camp`/`occupied_town`/`avalon_gate`/`avalon_hill`，`+7.36 MiB`，`HD_ART_MANIFEST.json` 增至 `196` 筆／`52.64 MiB`），正式達成 **36／36（100%）主線戰場＋4／4 邊境戰場＋8／8 英雄全面 2K Retina**；版本同步 `1.5.2`；`test_v130_planb_hd_visuals.gd` 改為強制驗證全 6 章 × 6 關 `1080×1920` 與 `batch_3 == 12`。
- **實測**：`test_v130_planb_hd_visuals`（`4/4`）、`test_export_presets`（`11/11`）、Web（`32/32`）、`preflight_mobile.py`（`8/8 PASS`，估算 PCK `181.18 MiB < 500 MiB`）、Godot `core` + `mobile` 全綠；4 組 `540×960` 實機 OpenGL 前後對比存檔於 [`docs/validation/v152-planb-batch3/README.md`](../validation/v152-planb-batch3/README.md)。
- **下一步**：待擁有人審閱 36/36 對比並核可合併 PR #87；後續視覺批次可針對剩餘 37 格繪本插畫推進，外部則等待 Apple Developer 4 組 Secrets 觸發 TestFlight（F1）與真人盲測（F2）。

## 2026-12-23 · `1.5.1` · Track 3 — Plan B Batch 2B：全 8／8 英雄 2K ＋ 第 4 章 5／6 戰場 2K（[PR #86](https://github.com/QuantumPrediction/DoggyKnight/pull/86) 已合併 @ `727e784`）

- **分支與授權狀態**：Quality Gate CI（`51301352309`）綠燈後已依擁有人授權合併至 `claude/sleepy-hawking-8cvkvl`（`727e784`），5 大 live SDK 旗標皆 `false`、v13 存檔與 `ART_ORDER_01`–`04` 零更動。
- **已完成**：全新手繪 **7 位英雄 2K 立繪**（`1440×810`，達成全遊戲 **8／8 英雄 100% 2K**）＋ **第 4 章 5 張 2K 戰場**（`golden_beach`、`sea_cliffs`、`pirate_ship`、`coral_reef`、`sunken_city`，累計 **24／36 戰場 2K** 且第二部第 7–10 章 4／4 戰場全 2K，`+6.55 MiB`，`HD_ART_MANIFEST.json` 增至 `184` 筆）；修復 `class_select.gd` `16:9` 2K 頭像零黑邊裁切並將預覽區由 `34px` 升至 `44px`；重建 `StorySans.otf`／`StorySerif.otf`（`2,320` 碼位 0 Tofu）並更新 Card 2 商店截圖與 Sprint 11 2K 斷言；版本同步 `1.5.1`。
- **實測**：Quality Gate CI `51301352309` 全綠（`preflight_mobile.py` `8/8`、`core` + `test_export_presets` + `mobile` `317/317`、Web `32/32`）；4 組 `540×960` 實機 OpenGL 前後對比存檔於 [`docs/validation/v151-planb-batch2b/README.md`](../validation/v151-planb-batch2b/README.md)。

## 2026-12-23 · `1.5.0` · Track 2 — 第二部《無劍之王》（第 7–10 章完整劇情，已隨 [PR #86](https://github.com/QuantumPrediction/DoggyKnight/pull/86) 合併 @ `727e784`）

- **分支與授權狀態**：已隨 PR #86 併入 `claude/sleepy-hawking-8cvkvl`（`727e784`），5 大 live SDK 旗標皆 `false`、v13 存檔與第一部 `CHAPTER_COUNT = 6` 零更動。
- **已完成**：定案 [`docs/STORY_ARC2.md`](../STORY_ARC2.md) 並編譯 8 段 78 句三語對白（`data/story/arc2/*.tres`）；補入第一部 4 句跨章伏筆並重編 96 段原腳本；製作 4 張 `48×48` 舊王對話頭像、全角色語音音高與 6 英雄圖鑑來歷；接線 `KingdomTrials`、`FlowMain`（含重試略過開場對白、過關播和解對白）與 `JourneyPanel` 第 7–10 章；版本同步 `1.5.0`。
- **實測**：`test_v150_arc2_story`、`test_frontier_hunt_flow`、`test_story_data`、`test_story_ui`、`test_v140_frontier_hunts` 與 `preflight_mobile.py`（`8/8 PASS`）全數通過。

## 2026-12-23 · `1.4.2` · Track 1 — 全三語商店 18 圖與 16 秒 2K 預告片翻新（[PR #84](https://github.com/QuantumPrediction/DoggyKnight/pull/84) 已合併 @ `6625f0c`）

- **分支與授權狀態**：Quality Gate CI（`51280968262`）綠燈後已依擁有人授權合併至 `claude/sleepy-hawking-8cvkvl`（`6625f0c`），5 大 live SDK 旗標皆 `false`。
- **已完成**：以實機 OpenGL `1080×1920` 重拍 5 大不同 2K 場景（2K 草地連擊、8 英雄圖鑑、2K 迷霧湖畔把戲選牌、2K 王座廳 Living Boss 莫德雷德＋圓桌四夥伴、星夜營火），重製全 18 張三語商店宣傳圖（`store/screenshots/generated/{zh_TW,en,ja}/`）；將 16.0s App Preview 預告片升格為 `720×1280` 擷取＋`LANCZOS` 合成（`4.39 MiB`）；修復 `ui/hud/hud.gd` 1080p 底部「呼喚護陣」3px 留白與 `ultimate_label` 顯示時重排。
- **實測**：`tools/run_tests.sh line_c` **`232 / 232 PASS`**、`python3 export/preflight_mobile.py` **`8 / 8 PASS`**、三語卡片與預告片檢查表均已逐張目視驗收。

## 2026-12-23 · `1.4.1` · Plan B Batch 2A — 第 2、3 章全 12／12 戰場 2K 原畫（[PR #83](https://github.com/QuantumPrediction/DoggyKnight/pull/83) 已合併 @ `45fbbc3`）

- **分支與授權狀態**：CI 全綠後已依擁有人授權合併至 `claude/sleepy-hawking-8cvkvl`（`45fbbc3`），特性分支已刪除，5 大 live SDK 旗標維持 `false`。
- **已完成**：全新手繪第 2 章（6/6）＋第 3 章（6/6）共 **12 張 `1080×1920` WebP Q94 2K 戰場**（`+7.78 MiB`，累計 **19/36 戰場 2K**，`HD_ART_MANIFEST.json` 增至 `172` 筆）；修正 `class_select.gd` 6 英雄等比裁切、接線 `round_table_heroes.gd` `HdArt.hero_codex()` 供 Batch 2B 即插即用；版本同步至 `1.4.1`。
- **實測**：Godot 全 9 測試目錄 0 失敗、Web **`32 / 32`**、`preflight_mobile.py` **`8 / 8`**、雙平台實機 PCK **Android `171,110,856 B`／iOS `171,110,920 B`（`163.18 MiB`）< `500 MiB`** 通過全 17 項隔離探針（含 `PLANB_HD_PCK_OK: 25/25`）；4 組 `540×960` OpenGL 前後並排對比存檔於 [`docs/validation/v141-planb-batch2a/README.md`](../validation/v141-planb-batch2a/README.md)。

## 2026-12-16 · `1.4.0` · 角色的立體受光（[PR #82](https://github.com/QuantumPrediction/DoggyKnight/pull/82) 已合併 @ `9dcf81f`）

- **已完成**：77 張受光圖（`assets/illustrated/hd/form/`，`build_form_light.py`）；`StoryArt.lit()`／`HdArt.lit_sheet()`（`CanvasTexture`，戰鬥繪製路徑專用）；`scene_light.gdshaderinc` 的 `form_facing`／`form_lit`／`form_energy`，主角、小怪與同伴、頭目三個著色器引用；`FormLight`＋`data/levels/form_light.tres`（六章光色、總開關），`arena.gd` 進場與換關時套用；`project.godot` 三個全域參數；測試 9 項；資料包檢查 `FORM_LIGHT_PCK_OK`；合約與授權紀錄。
- **實測**：Godot **`1,528` 項 0 失敗**、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `158,260,388 B`／iOS `158,260,452 B`（`150.93 MiB`）< `500 MiB`**；5 個 live SDK 旗標 `false`。詳見 [`docs/validation/v140-form-light/README.md`](../validation/v140-form-light/README.md)。
- **進行中**：無。
- **被甚麼卡住**：動畫電影質感的角色需要重新生成或重畫（此工作階段沒有繪圖／影片工具；金鑰表單沒有填，不再彈出，可在環境設定裡加）；手機幀率、記憶體與觀感需要實機（F1）。
- **下一步**：有繪圖服務後先試一個角色的完整動作圖給擁有人看；受光圖可用同一個工具對新圖重算。
- **需要擁有人決定**：繪圖／影片服務與金鑰；是否拉近戰鬥鏡頭；故事方向；PR #82 合併時機；TestFlight。

## 2026-12-16 · `1.4.0` · 大招特寫、頭目與過關瞬間、角色光影（[草稿 PR #82](https://github.com/QuantumPrediction/DoggyKnight/pull/82)）

- **已完成**：大招特寫（`ult_cutin.gdshader`、8 張 2 倍特寫畫、短片位置 `assets/cinematics/ultimate_<職業>.ogv`）；`UltimateCinema.pulse()` 與頭目變身／倒下／過關三個掛點（`arena.gd`、`boss_base.gd` 一行）；共用光源（`project.godot` `[shader_globals]`、`scene_light.gdshaderinc`，主角／小怪／同伴／頭目著色器引用）；同伴受光材質；`build_ultimate_cutins.py`；測試 10 → 19 項；資料包檢查擴充；合約與授權紀錄補上；已訂閱 PR #82 的動態。
- **實測**：Godot **`1,519` 項 0 失敗**、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `149,959,368 B`／iOS `149,959,416 B`（`143.01 MiB`）< `500 MiB`**；5 個 live SDK 旗標 `false`。詳見 [`docs/validation/v140-ultimate-cinema/README.md`](../validation/v140-ultimate-cinema/README.md)。
- **進行中**：無。
- **被甚麼卡住**：動畫短片與重畫的角色需要新生成的素材（此工作階段沒有繪圖／影片工具；擁有人尚未指定外部服務或提供金鑰，所以沒有送出任何東西）；手機幀率與觀感需要實機（F1）。
- **下一步**：擁有人交來短片或指定服務後，放進預留位置並補授權紀錄；視真機結果調整強度。
- **需要擁有人決定**：短片／重畫由誰、用哪個服務生成；故事方向；PR #82 合併時機；TestFlight。

## 2026-12-16 · `1.4.0` · 大招的電影感演出（[草稿 PR #82](https://github.com/QuantumPrediction/DoggyKnight/pull/82)）

- **已完成**：`UltimateCinema` 節點（場地建立；鏡頭推近、能量光效、閃電、光屑、整個畫面的衝擊波／徑向模糊／色散／提亮／壓暗／速度線）；兩個程序化著色器 `ult_energy.gdshader`、`ult_post.gdshader`；數值資料 `data/player/ultimate_cinema.tres`；`player.gd` 兩行呼叫、`arena.gd` 一條鏡頭通道；實拍工具 `tools/capture_ultimate.tscn`；合約 `docs/requests/20261216-INT-ultimate-cinema.md`；資料包檢查新增 `ULTIMATE_CINEMA_PCK_OK`。
- **實測**：Godot **`1,510` 項 0 失敗**（新增 10 項）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `146,521,016 B`／iOS `146,521,080 B`（`139.73 MiB`）< `500 MiB`**；5 個 live SDK 旗標 `false`。詳見 [`docs/validation/v140-ultimate-cinema/README.md`](../validation/v140-ultimate-cinema/README.md)。
- **進行中**：無。
- **被甚麼卡住**：參考影片那種動畫電影水準的角色需要新生成的圖或影片（此工作階段沒有繪圖／影片工具；送圖到外部服務需要擁有人明確同意與金鑰）；手機幀率與觀感需要實機（F1）。
- **下一步**：若擁有人同意，做「大招特寫短片」的播放器與資產規格；把演出推到頭目大招。
- **需要擁有人決定**：是否走預錄短片的路、由誰生成；演出是否推到頭目；以及先前未決的故事方向、PR #82 合併時機、TestFlight。

## 2026-12-16 · `1.4.0` · 同伴、小怪、尊爵角色的順暢跑步＋故事續篇提案（[草稿 PR #82](https://github.com/QuantumPrediction/DoggyKnight/pull/82)）

- **已完成**：開草稿 PR #82；離線工具 `tools/art/build_cast_flow.py`（把大小不一的切割姿勢放回對位畫布再補幀）；11 組新圖（4 位同伴、13 種小怪、尊爵 3 位角色三個方向、3 個走位角色的斜向）；`StoryArt.flow_actor`／`flow_run`／`flow_walk` 與 `actor_skin.gd` 接入（只在跑步動畫播放中、沒開減少動態、不是活畫頭目時使用）；實拍工具 `tools/capture_cast_flow.tscn`；故事續篇提案 `docs/requests/20261216-INT-story-arc2-proposal.md`（未動 `docs/STORY.md`）。
- **實測**：Godot **`1,500` 項 0 失敗**（新增 10 項；第一次回歸 1 項失敗已修並整套重跑）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `146,499,456 B`／iOS `146,499,520 B`（`139.71 MiB`）< `500 MiB`**，隔離讀回新增 `CAST_FLOW_PCK_OK`；5 個 live SDK 旗標 `false`。
- **進行中**：無。
- **被甚麼卡住**：宣傳圖水準的新造型需要繪圖工具（此工作階段沒有；把圖送到外部繪圖服務需要擁有人明確同意與金鑰）；故事續篇的章節畫同樣需要；真機觀感與幀率需要實機（F1）。
- **下一步**：擁有人選定故事方向後，把定案寫進 `docs/STORY.md` 並另立存檔／章節數的整合合約；若要鏡頭拉近，另立合約處理敵人預警、走位與 HUD。
- **需要擁有人決定**：PR #82 合併時機；故事方向與每章關數、是否解除「不新增第七章」規則；角色觀感的路線（重畫／鏡頭拉近／兩者）；何時跑 TestFlight。

## 2026-12-16 · `1.4.0` · 順暢動作圖：跑步與出招的中間畫格（之後併入草稿 PR #82）

- **已完成**：撤回立體 Q 版公仔試作（`8867853`，擁有人決定回到繪本角色）；離線工具 `tools/art/build_motion_flow.py`（RIFE 補幀，顏色與輪廓分開補；雙腿交錯處沿用原姿勢的腿）與 `tools/art/ink_finish.py`（騎士墨線加工）；15 組順暢動作圖（側面跑步 24 張、上下各 8 張、斜向 5 張、出招 6 張）＋ 1 倍底圖；`StoryArt.flow_*`、`actor_skin.gd`、`worn_gear_sockets.gd`、`worn_gear.gd` 接入；「減少動態」沿用原姿勢；逐幀實拍工具 `tools/capture_motion_flow.tscn`；資料包檢查新增 `MOTION_FLOW_PCK_OK`；`finish_hd_sprites.py` 記錄來源與做法。5 個 live SDK 旗標維持 `false`。
- **實測**：Godot **`1,490` 項 0 失敗**（新增 7 項；`test_storybook_motion.gd`、`test_vertical_run.gd` 改在「減少動態」下核對原姿勢；`test_v140_character_motion.gd` 的交融測試改為核對不再交融與後備公式）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **`134.41 MiB` < `500 MiB`**，隔離讀回通過。詳見 [`docs/validation/v140-motion-flow/README.md`](../validation/v140-motion-flow/README.md)。
- **進行中**：無。
- **被甚麼卡住**：新造型、新動作需要繪圖工具（此工作階段沒有）；真機觀感、幀率、記憶體需要實機（F1）。
- **下一步**：真機看過後決定是否把補幀推到尊爵三位角色的側面／上下跑步、同伴與小怪；需要時調整 `StoryArt.FLOW_ATTACK_HOLD`／`FLOW_ATTACK_PACE`（出手停多久、收招多快）。
- **需要擁有人決定**：是否為這個分支開 PR；是否走重畫路線與做法；何時跑 TestFlight。

## 2026-12-15 · `1.4.0` · 邊境討伐：四個新頭目關卡（尚未開 PR）

- **已完成**：依擁有人指示合併 [PR #81](https://github.com/QuantumPrediction/DoggyKnight/pull/81)（`98e26dd`）；新增鴉王、月狼王、水母女皇、蒼焰蜥王四隻頭目（共同骨架 `FrontierBoss`，各三招＋第二階段）、四個依次解鎖的可選關卡（`KingdomTrials.FRONTIER_STAGES`）、旅途手記的選關卡片、13 個三語文字鍵、活畫資料（12 隻 × 4 個姿勢）、戰鬥實拍工具與機器人的 `--frontier=N` 選項。頭目圖由既有小怪插畫放大調色而來（不是新畫）。
- **實測**：Godot **`1,482` 項 0 失敗**（新增 17 項）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `129,082,548 B`／iOS `129,082,612 B`（`123.10 MiB`）< `500 MiB`**，隔離讀回新增 `FRONTIER_HUNT_PCK_OK`；機器人四關各兩個種子都一次打贏。詳見 [`docs/validation/v140-frontier-hunts/README.md`](../validation/v140-frontier-hunts/README.md)。
- **進行中**：無。
- **被甚麼卡住**：獨立設計的頭目造型與逐招專屬姿勢需要繪圖工具（此工作階段沒有）；難度與手感需要真人與實機（F1）。
- **下一步**：真人試玩後調整 `data/enemies/*.tres` 與四個頭目場景的數值；有新畫作時只需換掉 8 張圖檔與活畫部位資料。
- **需要擁有人決定**：是否為這一批開 PR；頭目是否重畫與做法；四關的定位（可選挑戰／通關後解鎖／接進劇情）；何時跑 TestFlight。

## 2026-12-15 · `1.4.0` · 頭目「活畫」：去掉剪貼感（草稿 PR #81）

- **已完成**：`bosses_avalon` 高清圖 16 格重新去背（原圖未動，清單已更新）；活畫著色器與 `BossPaint`（部位擺動、呼吸、迎光／背光邊、腳邊壓暗、發光點、邊緣淡出，資料在 `data/bosses/living_paint.json`）；`BossPresence`（柔邊陰影、氣場、前後兩層飄浮物）；對話頭像改用乾淨的高清格；頭目近照工具 `tools/capture_boss_gallery.tscn`；資料包檢查新增 `BOSS_LIVING_PCK_OK`。5 個 live SDK 旗標維持 `false`。
- **實測**：Godot **`1,465` 項 0 失敗**（新增 10 項 `test_v140_boss_living_paint.gd`）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `125,730,476 B`／iOS `125,730,540 B`（`119.91 MiB`）< `500 MiB`**，隔離讀回新增 `BOSS_LIVING_PCK_OK`；5 張軟體 OpenGL 前後對比（`1170×2532`）。 詳見 [`docs/validation/v140-boss-living-paint/README.md`](../validation/v140-boss-living-paint/README.md)。
- **進行中**：無。
- **被甚麼卡住**：新姿勢或新造型的頭目需要繪圖工具（此工作階段沒有）；擺動觀感與手機幀率需要實機（F1）。
- **下一步**：真機看過後調整 `data/bosses/living_paint.json` 的幅度與速度；需要時為雪地、熔岩、海邊戰場各配腳邊壓暗的顏色。
- **需要擁有人決定**：頭目重繪的做法（提供繪圖服務金鑰，或交給有繪圖工具的工作階段）；PR #81 何時合併；何時跑 TestFlight。

## 2026-12-15 · `1.4.0` · 戰鬥中角色的畫質與動作（草稿 PR #81）

- **已完成**：40 張戰鬥角色圖重建成 2 倍高清版（`assets/illustrated/hd/sprites/`，`11.00 MiB`，原圖未動，清單記於 `docs/HD_ART_MANIFEST.json`）；遊戲繪製時改用高清格；新增動作補間（前傾、起伏、急停跟隨、出招蓄放、受擊與勝利、敵人出招預備）與跑步姿勢交融；重建工具 `tools/art/`、近照工具 `tools/capture_character_closeup.tscn`；資料包檢查新增 `CHARACTER_HD_PCK_OK`。5 個 live SDK 旗標維持 `false`。
- **實測**：Godot **`1,455` 項 0 失敗**（新增 10 項 `test_v140_character_motion.gd`）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **`122.27 MiB` < `500 MiB`**，隔離讀回通過；4 張前後對比。詳見 [`docs/validation/v140-character-fidelity/README.md`](../validation/v140-character-fidelity/README.md)。
- **進行中**：無。
- **被甚麼卡住**：把角色重繪成宣傳圖的造型需要繪圖工具（此工作階段沒有）；動作觀感與低階機記憶體需要實機（F1）。
- **下一步**：真機看過後調整 `ActorMotion` 的幅度常數；有新畫作時沿用同一套對位與高清流程整合。
- **需要擁有人決定**：角色重繪的做法（提供繪圖服務金鑰，或交給有繪圖工具的工作階段）；何時跑 TestFlight。

## 2026-12-15 · `1.4.0` · Phase 2 手感打磨第一批（未開 PR）

- **已完成**：獨立複驗後合併 [PR #80](https://github.com/QuantumPrediction/DoggyKnight/pull/80)（`ac6a368`）；地面光暈、36 關天氣、頭目轉階段演出與配樂推升、六種腳步聲、三種節奏震動、戰敗畫面三項排版修正、手把走不到的三顆按鈕修正、手把／旁白稽核工具、版本號 `1.4.0`。5 個 live SDK 旗標維持 `false`。
- **實測**：Godot **`1,445` 項 0 失敗**（新增 16 項 `test_v140_phase2_game_feel.gd`）、Web **`32 / 32`**、手機預檢 **`8 / 8`**；雙平台 PCK **Android `109,582,176 B`／iOS `109,582,240 B`（`104.51 MiB`）< `500 MiB`**，隔離讀回通過 `PACK_OK`＋`PLANB_HD_PCK_OK`＋`PHASE2_FEEL_PCK_OK`；戰敗畫面排版三尺寸 × 三語 0 問題（修正前 `360×640` 有 35 個、iPad 有 15 個）；手把／旁白稽核 20 個畫面 0 問題；開場到可操作 `11.0` 秒（機器人節拍）；4 張軟體 OpenGL 實拍。 詳見 [`docs/validation/v140-phase2-feel/README.md`](../validation/v140-phase2-feel/README.md)。
- **進行中**：無。
- **被甚麼卡住**：Plan B Batch 2–4 需要繪圖工具（此工作階段沒有）；實機手感需要 TestFlight（F1）。
- **下一步**：真機確認本批手感後再微調強度與音量；有繪圖工具時接續 Batch 2（第 2–3 章戰場）。
- **需要擁有人決定**：是否為 `claude/keen-darwin-op0wyz` 開草稿 PR；Batch 2–4 畫作的製作方式；何時填 Apple Secrets 跑 TestFlight。

## 2026-12-15 · `1.3.0` · Plan B 全遊戲超高清升級 Batch 1／4（草稿 PR 待審，未合併）

- **分支與授權狀態**：分支 `feat/v130-planb-batch1-hd-visuals` 基於已合併 `v1.2.1`（`c75b0fb`）建構，**維持 Draft 未合併、5 大 live SDK 旗標維持 `false`**，保留全部 `ART_ORDER_01`–`04` 原畫不動。
- **核心交付**：全域 169＋13 張繪本資源開啟 `Mipmaps`＋`LINEAR_WITH_MIPMAPS`、新增 2D 體積光束著色器 [`arena_atmosphere.gdshader`](../../ui/illustrated/arena_atmosphere.gdshader)＋[`WorldSkin`](../../ui/illustrated/world_skin.gd) 動態必殺／頭目光脈衝、強化 [`hero_ink.gdshader`](../../ui/illustrated/hero_ink.gdshader) 輪廓光、啟用 iOS 原生 120Hz `allow_high_refresh_rate=true`；實裝 [`HdArt`](../../ui/illustrated/hd_art.gd) SSOT 與 13 張 Plan B 超高清 WebP（`docs/HD_ART_MANIFEST.json`，Git 總增量 `7.60 MiB`：主標題＋第 1 章全 6/6 戰場＋第 6 章王座大廳＋`ending_3` 繪本＋全 3/3 付費時裝＋騎士圖鑑）；順手修復 `i18n/strings.csv` 17 筆遭壓平之多行譯文。
- **實測證據**：Godot 全 8 測試目錄 0 失敗（含 4 項 `test_v130_planb_hd_visuals.gd`）、Web **`32 / 32 PASS`**、`preflight_mobile.py` **`8 / 8 PASS`**、雙平台實機 PCK **Android `104.47 MiB`／iOS `104.47 MiB` < `500 MiB`** 通過外部隔離 `PLANB_HD_PCK_OK`＋`PACK_OK`＋`JOURNAL_OK`、5 組 `540×960` OpenGL 前後對比圖存檔於 [`docs/validation/v130-planb-batch1/`](../validation/v130-planb-batch1/README.md)。
- **下一步與接棒**：完整接棒與 App Store 最佳遊戲總計畫見 [`docs/handoff/CLAUDE_FABLE_5_2_HIGH_MASTER_HANDOFF.md`](../handoff/CLAUDE_FABLE_5_2_HIGH_MASTER_HANDOFF.md)（含 Batch 2–4 精確檔案清單、Phase 2 v1.4.0 打磨與 F1–F5 上架流程，供 Claude Fable 5.2 High 無縫接手）。

## 2026-12-15 · `1.2.1` · 六章漸進難度曲線 × 付費轉換閉環（[PR #79](https://github.com/QuantumPrediction/DoggyKnight/pull/79) 已合併至 `claude/sleepy-hawking-8cvkvl` @ `c75b0fb`）

- **分支與授權狀態**：已依擁有人授權合併至 `claude/sleepy-hawking-8cvkvl`（`c75b0fb`，**5 大 live SDK 旗標全數維持 `false`**）。
- **核心交付**：Ch.2–Ch.6 漸進倍率（`HP 1.35→3.75×`、`DMG 1.25→2.18×`，Ch.1 鎖定 `1.00×`）、[`ConversionAdvisor`](../../game/commerce/conversion_advisor.gd) SSOT、戰敗首屏戰力條＋一鍵試玩聖盾／風暴 45 秒／商店／工坊、首頁 `ShopPiggyBadge`（`+%d`）與商店 `PiggyBankCard`，19 組三語鍵並重建字型（`1,934 / 1,934`、0 缺字）。
- **實測證據**：Godot 全 8 測試目錄 0 失敗（含 6 項 `test_v121_difficulty_and_conversion`）、Web **`32 / 32 PASS`**、`preflight_mobile.py` **`7 / 7 PASS`**、雙平台實機 PCK **Android／iOS `76.69 MiB`** 通過四探針隔離讀回、3 張 `390×844` OpenGL 實圖存檔於 [`docs/validation/v121-difficulty-conversion/`](../validation/v121-difficulty-conversion/README.md)。

## 2026-12-15 · `1.2.0` · Stage 2「靈魂與深度躍遷」＋ ChatGPT PR #72–#77 完整合流並合入主線（[PR #78](https://github.com/QuantumPrediction/DoggyKnight/pull/78) 已合併）

- **分支與授權狀態**：依擁有人明確授權將 `antigravity/v1.2-soul-and-depth`（完整合流已合併之 `#72–#77` @ `5c7e4f9` 與 Antigravity `v1.2.0` 三大支柱）合併至 `claude/sleepy-hawking-8cvkvl`（`0` 筆開放 PR；**5 大 live SDK 旗標仍全數維持 `false`**）。
- **核心交付**：完整保留 PR #73–#77（鍛造十抽保底、統一閃避反擊提示、雙英雄免費練習場、商品進度比價與月卡／通行證扣款確認、衣櫃同動作試穿與防重複扣款）＋`v1.2.0` 三大支柱（13 種實戰共鳴、4 元素實戰觸發＋4 格滿裝大騎士印、18 件聖遺物、每日固定種子試煉＋六大頭目連戰、8 品種狗狗語音、頭目 1.2s 電影運鏡、2.5D Ken Burns 繪本、戰場染色腳印、營地活體榮譽牆、iPad 全景置中繪本排版與 `CloudSaveBridge.merge_sidecars()`）。
- **全量實測證據**：Godot 完整回歸 **`1,419 / 1,419 PASS`**（0 失敗、0 損壞檔案）；Web **`32 / 32 PASS`**；`preflight_mobile.py` **`7 / 7 PASS`**（三語 **`1,915 / 1,915`** 鍵、重建字型 0 缺字、5 大 SDK 旗標全數 `false`）；雙平台實機 PCK **Android `80,390,624 B`（`76.6665 MiB`）／iOS `80,390,672 B`（`76.6665 MiB`）< `80 MiB`** 雙雙通過外部隔離 **`PACK_OK`＋`ART04_PCK_OK`＋`OFFLINE_REWARDS_PCK_OK`＋`V12_SOUL_PCK_OK`**；詳見 [`docs/validation/v12-soul-and-depth/README.md`](../validation/v12-soul-and-depth/README.md)。
- **下一步**：於 GitHub Repo Settings 填入 4 組 Apple Secrets，直接在主線 `claude/sleepy-hawking-8cvkvl` 觸發 `ios-testflight.yml`（預設 `1.2.0`）進入實體真機 QA（F1）與 G1 6–8 人盲測（F2）。

## 2026-12-15 · [INT] 整合首購前五項及外觀驗收

- 預設分支 `claude/sleepy-hawking-8cvkvl` 依序合入 [#73 鍛造](https://github.com/QuantumPrediction/DoggyKnight/pull/73) `e3a44bf3`、[#74 戰鬥](https://github.com/QuantumPrediction/DoggyKnight/pull/74) `8a47b5c6`、[#75 英雄練習](https://github.com/QuantumPrediction/DoggyKnight/pull/75) `17826cff`、[#76 商品價值](https://github.com/QuantumPrediction/DoggyKnight/pull/76) `854c89ba`。較早的草稿狀態均為歷史記錄。
- [#77](https://github.com/QuantumPrediction/DoggyKnight/pull/77) 從 `854c89ba` 切出 `int/wardrobe-preview`，驗收程式 [043ae2f2](https://github.com/QuantumPrediction/DoggyKnight/commit/043ae2f21f68ee7897914763c30ee1aca2e56d78)。玩家可先比較同角色動作，確認價格及通行證路線。主檔同步保存寶石、持有及各英雄穿戴，遇到異常權益保留原檔。詳見[試穿、戰鬥與回條](../validation/wardrobe/README.md)。
- [第 5 項](../requests/20261214-INT-commerce-and-combat-plan.md)的程式通過 Godot 1,407/1,407、Web 32/32、手機預檢 7/7。OpenGL 專項 70 張、全遊戲巡檢 61 張、首局回條 6 張。三語兩尺寸驗收，八條戰鬥軌跡相同。保留既有 v1.1.1，未更新網站、下載包、簽署或啟用收費。
- **下一步為第 6 項**。維持暫停招募。先核對獲准試玩包及 SHA-256，在 iPhone 和 Android 驗證 1-3 回條、換機還原及寫入中斷。再依[無提示首局流程](../validation/commerce-plan/PLAYTEST_ZH.md)驗 6–8 名新玩家，之後才用[外觀記錄表](../validation/wardrobe/observer.csv)觀察戰鬥辨識及 D7。F1、F2、F4、F5 尚未完成。沒有付費率或收入證據。

## 2026-12-14 · [INT] 鍛造保底與存檔隔離

- 從 `claude/sleepy-hawking-8cvkvl@cefffb9`（#72）切出 `int/forge-pity-isolation`。修復 `0c627d3` 使用 `equipment.forge` v1，扣款、倒數、亂數與獎勵同筆保存。v13 沿用原顯示餘數，無歷史補發。拒絕覆寫損壞或未知版本標記。
- [驗收及命令](../validation/commerce-plan/P0_ZH.md)涵蓋十個起點、備份、重啟、寫檔中斷、失效按鈕及模擬收據重送。63 條倒數異常和 7 條零史詩降至零，三輪各 66/66。固定種子普通抽 18,008/90,000，保底 10,000/10,000。
- Godot 4.7.2 全套 1,369/1,369，另跑 mobile 162/162、鍛造 15/15、無畫面商店 15/15、Web 32/32、手機預檢 7/7。WebGL 三語兩尺寸檢視 30 幀。桌面 X 顯示服務無法啟動，原生 OpenGL 待補。
- 維持 v1.1.1 草稿及 SDK 關閉。下步在隔離資料目錄跑 `tools/visual_audit_capture.tscn` 和 `docs/validation/commerce-plan/forge_ui.tscn`，實機核對復原及中斷，另案解決 1-4 危險與停步提示衝突。未合併或部署。

## 2026-12-14 · [INT] 戰鬥與首購規劃交接

### 最新進度 · 戰鬥提示與命中演出已驗收，等待整合

- [草稿 #74](https://github.com/QuantumPrediction/DoggyKnight/pull/74) 於 `int/combat-readability-motion`，由 `claude/sleepy-hawking-8cvkvl@cefffb93` 獨立開出。驗收版本 `c77b7265`。[鍛造 #73](https://github.com/QuantumPrediction/DoggyKnight/pull/73) 另行審閱，兩者未互相合入。
- 頭目閃避及當幀腳下紅區優先，保留反擊倒數。成就通知讓出頭目欄，數字分開顯示，倒下白光移到角色及預警下層。[截圖、慢鏡與量測](../validation/combat-readability/README.md)含正常及減閃兩組排演。42 組 OpenGL 三語雙尺寸檢查由 6,858/7,608 幀指令異常降至 0/7,554。1-4 提示維持 899 幀，三個職業首章 18 關重播與基準相符。
- Godot 1,363/1,363、Web 32/32、手機預檢 7/7。未更新試玩站、發行版本或收費設定。下一步由 Antigravity 覆核 #74，依[玩家驗證表](../validation/commerce-plan/PLAYTEST_ZH.md)在真機核對音效及無提示閃避，再做聖盾與風暴的隔離試玩。真人意願、留存和平台交易仍未驗證。

### 原規劃紀錄

- 來源 `claude/sleepy-hawking-8cvkvl@b328b67` → `int/commerce-and-combat-plan`。交付提交 `bbca2fcd` 包括[實作次序及驗收](../requests/20261214-INT-commerce-and-combat-plan.md)、[離線證據](../validation/commerce-plan/baseline.json)和[盲測及付費指標](../validation/commerce-plan/PLAYTEST_ZH.md)。僅規劃及測試，遊戲維持 v1.1.1。
- **P3 · [#76](https://github.com/QuantumPrediction/DoggyKnight/pull/76)**　`cefffb93` → `int/offer-value`，受測程式 `b804fc21`。[交接](../validation/offer-value/README.md)及[數據](../validation/offer-value/metrics.json)含新舊版 120 張 OpenGL 取樣結果、32 組權益、1,024 組基金及兩種寶石確認。Godot 分組 1,369/1,369（含專項 13）、Web 32/32、手機預檢 7/7。本地試合 #73–75 的交叉測試 53/53。首次整批退出 137、按鈕計時波動與分組退出資源提示已列明。草稿未合併或發布。P4 先驗兩條外觀取得途徑、重複權益和復原。真人回購未實測。
- Godot 4.7.2 完整測試 1,356/1,356 通過，另重跑原有鍛造 3/3。Web 32/32、手機預檢 7/7 通過。種子 7 的首章六關重播與基準相同。合成交易僅作離線收支檢查，未開啟五項 live SDK 或執行發行。
- [獨立測試](../validation/commerce-plan/README.md)三次均退出 1 且 `blocked=true`。對照 2/2 正常，第九抽後通關一次令倒數由 1 回到 10。交錯網格 63/63 倒數異常，7 條零史詩。先開 `int/forge-pity-isolation`，補上遷移與寫檔失敗回歸，要求 66 條路徑均通過。F1、F2、F4、F5 未執行。

## 2026-12-14 · [INT] 雙英雄隔離試玩交接

- [草稿 #75](https://github.com/QuantumPrediction/DoggyKnight/pull/75) 在 `int/hero-practice`，基於 `claude/sleepy-hawking-8cvkvl@cefffb93`，程式驗收版 `afdadfeb`。沒有併入 #73 或 #74。選角頁「免費練習」提供金毛騎士與聖盾守衛、月光賢者與風暴術士各 45 秒的配對比較。
- [畫面、重現及限制](../validation/hero-practice/README.md) · [驗收紀錄](../validation/hero-practice/metrics.json)。獨立草稿 Godot 1,365/1,365、Web 32/32、手機預檢 7/7。三語兩尺寸的桌面 OpenGL 共 114 張。跨草稿試跑曾有按鈕動畫計時失敗，整合狀態另見 PR。
- 下一步由 Antigravity 覆核版本及真機觸控，先封存首局 A，再依[觀察表](../validation/hero-practice/observer.csv)做 B。先測聖盾，見價前記錄理解和自選重玩。樣本仍為零，未招募、部署、啟動付款或上傳答案。

## 2026-12-14 · `1.1.1` · PR #71 實機 OpenGL 42 組驗收＋`TechniqueBrush` 同源修復並合入主線

- **分支與授權狀態**：依擁有人明確授權完成對 [PR #71](https://github.com/QuantumPrediction/DoggyKnight/pull/71)（`int/flagship-rewards-and-readability`）的 42 組 OpenGL 實拍驗收與 `TechniqueBrush` 場地特效層貼圖複用補強，升版 `1.1.1` 並合併至 `claude/sleepy-hawking-8cvkvl`（`0` 筆開放 PR；5 大 live SDK 旗標仍全數為 `false`）。
- **本輪實測證據**：`flagship_checks.py --render`（Xvfb `:99` + Mesa OpenGL 4.5）**42 / 42 組全過**（`tactic_clip=0`、`tactic_overlap=0`、`max_px=0`、`warning.covered=0`、`1-4` 三語雙尺寸皆 `899` 幀，實圖存於 `docs/validation/flagship-rewards/pr71_1_4_{ja_tactic,en_warning}_390x844.png`）；Godot 完整回歸 **`1,356 / 1,356 PASS`**（含 `test_non_overlapping_technique_brushes_share_the_arena_sheet`）；Web **`32 / 32 PASS`**；雙平台實機 PCK **Android `80,188,148 B`（`76.47 MiB`）／iOS `80,188,196 B`（`76.47 MiB`）< `80 MiB`** 均通過 **`PACK_OK`＋`ART04_PCK_OK`＋`OFFLINE_REWARDS_PCK_OK`**；`preflight_mobile.py` **7 / 7 PASS**（`1,730 / 1,730` 三語鍵、0 缺字）；`--verbose` 查明偶發退出 8 物件／4 資源為 `title.ogg`＋`camp.ogg` 無頭 `AudioDriverDummy` 關機混音競態。
- **下一步**：進入 Stage 1（填入 Apple Secrets 觸發 `ios-testflight.yml` 進行真機 iPhone 120Hz／觸控 QA、部署 `v1.1.1` 試玩包取代舊 `rc21` 並執行 G1 6–8 人盲測）與 Stage 2（`v1.2` 把戲／裝備深度擴張、狗狗語音與運鏡、iPad 全屏繪本排版）。

## 2026-12-13 · `1.1.0` · 單一主權工作室全面接管完成並合入主線（`claude/sleepy-hawking-8cvkvl`，統一 PR #63–#69 + Sprint 14–15 + `ART_ORDER_04` + 三語零重疊精修，[PR #70](https://github.com/QuantumPrediction/DoggyKnight/pull/70) 已依擁有人授權合併並關閉 `#63`–`#69`）

- **分支與授權狀態**：`antigravity/appstore-flagship-v2`（統一 `PR #63`–`#69` / `rc6`–`rc18` + Sprint 14–15 + `ART_ORDER_04` + 終極細節精修）已依擁有人明確授權合併至預設分支 `claude/sleepy-hawking-8cvkvl`，並關閉已整併之舊 PR `#63`–`#69`（`0` 筆未決堆疊 PR）；5 大 live SDK 旗標仍全數安全鎖閉為 `false`。
- **`v1.1.0` 終極 99%→100% 倉儲精修**：修復英文營地 `Continue Quest` 與 `1-5 Crow Woods` 重疊（`camp_waystation.gd`）、日文營地 `ごきげん` 貼近數值條（`camp.gd`）、App Preview 預告片結尾卡透明畫框合成黑條（`build_preview_video.py`），補齊 `flagship_field_buffs_360x640.png` 活體 OpenGL 證據（全 4 張 `ART_ORDER_04` 100% 實圖驗證），並修正 `.github/workflows/ios-testflight.yml`（同步 `export/ci/ios-testflight.yml`）在 Godot `--import` 前執行預檢及漏裝 `fonttools` 之隱患，更新 `LAUNCH_RUNBOOK.md` 與 `ci-quality-gate.yml` 為 7 閘門 `v1.1.0`。
- **最終全量實測驗證（`v1.1.0`）**：Godot **`1,341 / 1,341 PASS`**（`0 failed, 0 broken files, 0 script errors`）、Web **`32 / 32 PASS`**、實機匯出 PCK **Android `76.47 MiB`（`80,184,464 B`）／iOS `76.47 MiB`（`80,184,512 B`）< `80 MiB`** 雙平台通過專案外 **`PACK_OK`** 與 **`ART04_PCK_OK`**、全新 `v1.1.0` 實編 `doggyknight-debug.apk`（`129.46 MiB`）與 Gradle `doggyknight-release.aab`（`124.14 MiB`，單 ABI `arm64-v8a` 預估 `99.43 MiB < 200 MiB`）通過 `zipalign -c -P 16`、`check_16k.py`（`LOAD align 16384 -> OK`）與 `jarsigner -verify`（`android-16k-verification.json`，臨時金鑰與產物已銷毀）、`preflight_mobile.py` **7/7 PASS**、5 張 OpenGL 審計圖＋15 張商店卡＋16.0s 預告片（`2.89 MiB`）目視通過。既有 Godot 結束時殘留資源警告維持原狀。
- **下一步具體行動（`docs/IMPOSSIBLE.md` 僅剩外部硬體／帳號／真人關卡 F1/F2/F4/F5）**：倉儲可驗證完成度 **100%**／App Store 最佳遊戲整體 **~84%**。外部執行順序：填入 GitHub Apple Secrets 觸發 `iOS TestFlight` → 實機 iPhone 120Hz／CoreHaptics／MFi QA 與 `G1` 6–8 人盲測 → 依 `export/LAUNCH_RUNBOOK.md` 上架隱私頁、匯入 SKU／Game Center、於正式發佈分支開啟 5 大 SDK 跑 StoreKit 2 沙盒與軟發售留存並遞交 Apple 編輯自薦信。

## 2026-12-12 · 1.0.0-rc18 · 未發布

以 int/playtest-ready 的 2cbdbe1 為基線，分支 int/first-testers。依序審查草稿 #67（基於 int/chapter-one-counterplay）、#68（基於 int/first-minute-impact）及本輪（基於 int/playtest-ready）。合併由擁有人處理。若要重驗，將本分支 tools/first_minute 複製到基線，兩邊先匯入 Godot 4.7.2 資源，再於 X 顯示下用 measure.py 順序產生 baseline.json 及 metrics.json，放在同一目錄。未授權公開驗收檔案。

既有公開站仍為獨立的 rc21。rc17、rc18 均未上線。未移除任何線上內容，未壓縮圖鑑。第四章字幕保持原位，仍待擁有人追認。

## 2026-12-12 · 1.0.0-rc16 · [草稿 PR #67](https://github.com/QuantumPrediction/DoggyKnight/pull/67)

由 PR #66 的 7346a3a 開出 int/first-minute-impact，程式及驗收工具 953a32d。開場 4 頁，控制時間 11.0 秒。1-1 擊倒 76 隻，兩張升級卡相隔至少 27.97 秒。路線移到 1-2。首訪回條僅供離線複製，公開站未發布此版。Godot 1,325 項、Web 31 項通過。[驗收紀錄](../validation/first-minute/README.md)及[真人試玩套件](../validation/first-minute/PLAYTEST_KIT_ZH.md)。章末文字與預警視線仍待修，G1 真人 0 份。

[rc15 整合版記錄](../validation/recruitment/README.md)為 70/100，餘 30。rc16 沒有新的真人驗收項目可加分。rc13 的 62 點與 rc15 的 70 點之間欠缺 rc14 的獨立提交，這裡引用上次整合版記錄，並未獨立重算 70 點。

## 首章整合分支補記（2026-12-12）

- rc11 · 8477ad9 · [八位英雄必殺起手、出招與收勢](../validation/ultimate-signatures/README.md)，有減少動態版本，手機體感待驗。
- rc12 · cc21e1d · [森林提燈與海崖石盤的四種解法](../validation/field-objectives/README.md)，玩家能否自行發現仍待驗。
- rc13 · f99b029 · [第三至六章頭目的走位反制](../validation/boss-openings/README.md)，無提示真機操作待驗。
- rc14 · 此分支沒有獨立提交。[7346a3a 的說明](../validation/recruitment/README.md)及版本差異顯示從 rc13 直接升至 rc15，不能確認整合站 rc14 的內容已併入。
- rc15 · 7346a3a · [戰報碎片招募與取消、確認、讀檔](../validation/recruitment/README.md)，48 組平衡測試屬整合試玩版，本分支的真人留存未驗。

**2026-12-12 · 1.0.0-rc10 · 三職業極限閃避反擊。** 分支 `int/chapter-one-counterplay`，接續 PR #66 的 rc9（13a22e9）。金毛騎士停步迴旋斬、月賢者在落點和施法處同時引爆星印、森林遊俠命中後轉射側敵。九組固定站位驗收、完整回歸 1,299/1,299、Web 25/25、三個遊戲資源包的實際反擊全部通過。新騎士存檔完成六章並在另一程序讀回。公開試玩第 40 版，製作進度由 48 升至 53/100，待完成 47 點。下一項是雙平台 6–8 位首次玩家無提示試玩。[本輪實拍、數據及限制](../validation/dodge-counters/README.md)。

**1.0.0-rc9 · 首章首次試玩與手機戰鬥舒適度。** 接續 PR #66 的 rc8（e1d20f6），分支 `int/chapter-one-counterplay`。六種中斷後誤放修正，八位英雄共 32 組必殺／震動回歸，提供獨立的新玩家入口。完整製作進度 48/100，待實體雙平台與 6–8 位首次玩家驗收。[本輪驗證與前後實拍](../validation/mobile-comfort/README.md)。

**2026-12-11 · 1.0.0-rc8 · 綠騎士回鞭與盾犬戰報。** 接續 PR #66 的 rc7（95a86e1），分支 `int/chapter-one-counterplay`。第二章實際藤尖、傷害及回鞭落空硬直共用 Boss 時鐘；首章戰報使用玩家該關的護陣／反擊次數。兩款手機資源包通過讀回，首次玩家與實機仍待驗。 [本輪實拍與驗證](../validation/chapel-counterplay/README.md) · [正式版工作進度](LAUNCH_PROGRESS_ZH.md)。

**2026-12-11 · 1.0.0-rc7，第一章守橋戰。** 在 rc6（940c17d）上實作盾犬截停真身黑騎士、柴犬／柯基各四張動作原畫與專屬必殺印記、免費角色按碎片缺口顯示關數。1-6 網頁捷徑使用獨立存檔。配對重播中金毛剩餘活力由 88 變為 100。Android／iOS 資源包各 76.09 MiB。下一階段重點為首章實機與陌生玩家無提示測試。 [場景、測試與實拍](../validation/bridge-guard/README.md)。

**2026-12-10 · Web playtest 1.0.0-rc6.** Integrated the current default branch (05d783e), battle clarity and performance, adaptive mobile aiming and shield counters. The Web exporter now uses the configured launcher artwork. Godot read the exported 36 rooms, the Web transport suite passed 22/22 and the browser compiled the engine and verified the six-chapter payload. [Play](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Shield timing evidence](../validation/counter-window/README.md).

**2026-12-10 · Local follow-up on `int/mobile-aim-review`, parent `e9474ec`.** Borrowed-shield counters now show approach/stop guidance at actual normal attack range, and Dawn Knight’s empowered normal beam spends the guard charge on contact. 1,280 regressions passed. Both mobile packs read back successfully at 75.00 MiB. Two new-profile knight replays cleared 1-3, first counters at 29.73 and 31.22 seconds. Four matched OpenGL pairs isolate the HUD. Local commit only. Next evidence: observe whether new players release the stick at the indicated range on physical devices. [Validation and before/after images](../validation/counter-window/README.md).

**2026-12-10 · Local integration candidate `int/mobile-aim-review` from `art/battle-clarity@042d86a`.** Directed ranged ultimates, adaptive thumb timing and the 500 MiB internal budget were rebuilt after the previous unpushed workspace was lost. Earlier unpushed Boss/art changes are outside this reconstruction. Nine gestures, 216 input replays, five main sweeps 24/60 → 60/60, 1,276 passing regressions, two packed readbacks at 75.00 MiB. No physical-device playtest or signed build. The preceding public push was blocked by approval review and no publication is recorded for this candidate. Next: observe first-time Chapter 1 players and compare Boss casts on physical devices. [Product review, controls and screenshots](../validation/thumb-aim/REVIEW_ZH.md).

2026-12-07 (Hong Kong). Default branch **`claude/sleepy-hawking-8cvkvl`** ([PR #54 — MERGED `67e5dbf`](https://github.com/QuantumPrediction/DoggyKnight/pull/54)) unifies `codex/mobile-phase2` (#53), Antigravity Sprints 1–13 (`1c410c8`), and ChatGPT PRs #55–#62 (`ART_ORDER_01` + v30–v33 + `ART_ORDER_02` Complete + `ART_ORDER_03` Complete). All 32 superseded stacked PRs (`#24`–`#53`, `#55`, `#58`; `#23` auto-merged) were closed per owner authorization (**0 open PRs remaining**). [Protocol](../collab/DUAL_AI_PROTOCOL.md) · [ASGA Playbook](../collab/ASGA_PLAYBOOK.md) · [ART_ORDER_03 (Accepted)](../collab/ART_ORDER_03_STORY_AND_HEROES.md) · [ART_ORDER_02 (Completed)](../collab/ART_ORDER_02_HIT_GAME_LAUNCH.md) · [Launch Runbook](../../export/LAUNCH_RUNBOOK.md) · [Preflight Audit](../../export/preflight_mobile.py) · [OpenGL Audit](../validation/dual-ai-foundation/README.md).

- Integrated & Live Audited ChatGPT PRs (#55–#62 — ALL **PASS**): Art Order 01 (#55), v30–v33 (#56–#59), Art Order 02 Part 1 (#60) + Part 2 (#61, `1640558`), and Art Order 03 (#62, `00380d3`).
- Completed Antigravity Sprints 1–13:
  - S1–S12: Commercial foundation, trilingual 100% + zero-Tofu Noto CJK, 30-tier Knight's Pass, Wardrobe + `skins_art.json` portraits & combat auras, 6-hero & Boss Round Table Cut-In, Forge Odds & Privacy compliance UI, pure dog-kingdom lore closure, 12-SKU price sync + Royal Forge/Starter rebalance + 30-day `MonthlyBlessing`, `ControlsConfig` (Left-Handed HUD + Double-Tap Ultimate), Universal Active Quick-Dash + Perfect Dodge Counter (`DashControl`), All-4-Companion Round Table Rally, Weekly Mutated Endless Trials (`EndlessSeason`), `360×480` Victory Share Card PNG (`export_share_card_live`), PR #62 (`ART_ORDER_03`) live acceptance, and `-5.12 MiB` real mobile PCK diet (`79.92 MiB -> 74.80 MiB`).
  - **S13 — Wave 2 Finale: True Playable Multi-Breed Round Table Heroes, Interactive Excalibur Pull & Direct Title Pass Shortcut (`v1.0.0-rc5`):** Promoted `Sir Lancelot` (Shiba Inu Silver-Lance Knight: Ch.2 free / `180 Gems` early, `+12%` speed, `+28%` extended piercing silver lance) and `Sir Tristan` (Corgi Harp Bard Knight: Ch.4 free / `240 Gems` early, `+4%` speed, `-10%` attack CD, Sea-Breeze Ballad `+10` Vigor ultimate heal) into genuinely playable Story & Endless heroes persisted in `user://round_table_heroes.cfg` (`Characters.IDS.size() == 6` and save schema v13 100% untouched), rendering `party_sheet.png` Rows 1 & 2 in battle via `ActorSkin`, preventing duplicate AI companions, and updating HUD, solo `CutIn`, `360×480` Victory Share Card PNG, `HeroClassSelect` `RoundTableBar`, and `JourneyPanel` deploy/unlock buttons. Added interactive tactile `ExcaliburPullOverlay` after Chapter 1 `prologue` on live displays (auto-bypassed headless) and direct golden `PassShortcutButton` on Title `CommerceRow` opening `JourneyPanel` straight to the `"pass"` tab.
  - **Launch Ops Verification & Store Console Kit:** Built & verified real Godot 4.7.2 `doggyknight-debug.apk` (`127.81 MiB`) and Gradle `doggyknight-release.aab` (`122.50 MiB`, est. `arm64-v8a` download `97.79 MiB < 200 MiB`, API 24→36, `VIBRATE`-only, `zipalign -c -P 16` PASS, `check_16k.py` `LOAD align 16384 -> OK`, `jarsigner` verified; receipt in `docs/validation/dual-ai-foundation/android-16k-verification.json`, ephemeral keystore deleted). Installed preflight-gated `.github/workflows/ios-testflight.yml`, upgraded trilingual Commercial v1.0 privacy policies + static HTTPS `store/privacy/index.html`, removed stale `"尚待開放"` from `UI_SHOP_AD_FREE_DETAIL`, and generated SSOT `store/console/skus_google_play.csv` & `store/console/skus_app_store.json`.
- Verification: `/usr/bin/python3 export/preflight_mobile.py` **PREFLIGHT PASS (6/6 gates, `75.31 MiB` estimate, real exported Android AAB `74.8255 MiB` / iOS `74.8256 MiB < 80 MiB` PCKs, real Gradle AAB `122.50 MiB` 16 KB verified, `1,201` strings + `411` story = `1,612 / 1,612` trilingual keys, 0 missing glyphs across 3 bundled fonts, all 4 live SDK flags fail-closed)**, **64 live OpenGL frames visually audited**, `test_project_settings` + `test_export_presets` + `mobile` (`111/111`) PASS after final copy polish (full suite `1,271 / 1,271 PASS` verified at `1c410c8`). Known Godot exit resource warnings persist.
- Remaining / Next: External owner account steps only — host `store/privacy/index.html` with live support email, import `store/console/skus_google_play.csv` / `store/console/skus_app_store.json` + 18 promo images to Play Console / App Store Connect (13+ General Audience), configure Apple CI Secrets & upload keystore, then flip live SDK flags on a dedicated release branch per [`export/LAUNCH_RUNBOOK.md`](../../export/LAUNCH_RUNBOOK.md). All 4 live payment/ad/analytics/cloud flags remain safely `false`.

[本次交接前的完整整合紀錄](LINE_INT_before_illuminated_bestiary.md)
