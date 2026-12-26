# iPhone:建置、簽署、上傳 TestFlight(D10)

首次離線 TestFlight 建置請保留 iOS 預設的 `offline_ios`，五項 SDK 旗標維持關閉。Android 說明見 `export/README.md`。

本文說明建置途徑。逐次驗收結果和未完成事項以 [整合紀錄](../docs/status/LINE_INT.md) 為準。

**重點:iPhone 版只能在 Mac 上(或雲端 Mac)做出安裝檔。** Linux 雲端環境只能產生 Xcode 專案,不能產生 `.ipa`。
Apple 規定試玩版不可以放上 App Store,原型只用 **TestFlight** 給測試者。

---

## 1. 你需要準備的東西

| 東西 | 說明 | 費用 |
| --- | --- | --- |
| Mac(或租用的雲端 Mac) | Xcode 只能在 macOS 上執行 | — |
| **Xcode 26 或以上** | 2026-04-28 起上傳 App Store Connect 的建置必須用 Xcode 26 / iOS 26 SDK(`docs/STORE_RELEASE.md`)。Xcode 26 需要較新的 macOS,請在 Mac App Store 的 Xcode 頁面確認最低系統要求 | 免費 |
| Apple Developer Program | https://developer.apple.com/programs/ | 每年 US$99 |
| Team ID | 開發者網站 →「Account → Membership details」的 10 個字元代碼 | — |
| Godot 4.7.2(macOS 版)與匯出範本 | 與 Android 相同的版本 | 免費 |
| 一支 iPhone(測試用) | 安裝 TestFlight App | — |

---

## 2. 離線 iPhone 候選版

| 設定 | 發行條件 |
| --- | --- |
| 識別碼 | 候選 `com.quantumprediction.doggyknight`。以 Apple 已註冊 App ID 及後台記錄為準。原型識別碼不可用於送審。 |
| 版本 | 讀取 `project.godot` 的行銷版本。建置號需較相同版本已上傳的建置號大。 |
| 私隱 | 無廣告或真實購買，不開啟追蹤。保留引擎使用的必要原因 API 清單，簽署前比對實際連結的所有 SDK。 |
| 目標 | 直向 iPhone、iOS 15.0 起、Xcode 26 和 iOS 26 SDK 起。 |
| 金鑰 | Git 不保存 Team ID、API 金鑰或描述檔。只在一次性工作目錄寫入簽署用資料。 |

## 3. 無憑證驗收

在倉庫根目錄使用 Python 3.12、Pillow、fonttools、numpy、Godot 4.7.2 stable 及相同版本的 iOS 匯出範本。設定 `GODOT` 為引擎可執行檔的完整路徑。

```bash
"$GODOT" --headless --path . --import
python3 export/preflight_mobile.py
python3 -m unittest discover -s tests/tools
python3 -m unittest store.test_ios_listing
python3 export/ios_candidate.py "$(mktemp -d)/ios"
```

最後一步只複製發行所需原始碼及資產。臨時專案使用明確的測試團隊代號，原始 `export_presets.cfg` 不會被改寫。匯出後會核對實際 Xcode 專案、三語名稱、1024 圖示、直向設定、必要原因 API、打包後的離線商店與關卡。檢查器遇到未預期的權限會停止。若要試其他版本，先更新專案與工作流程的行銷版本。

在已安裝相同工具的 Mac 上可執行 `RUNNER_TEMP="$(mktemp -d)" bash export/ci/verify_iphone.sh`。此步會編譯未簽署的 iPhoneOS Release，檢查編譯後的 .app、各語言顯示名稱、版本、SDK 和 PCK 雜湊。拉取請求的 Quality Gate 使用同一程序，不讀 Apple 金鑰。

### 3.1 從匯出的離線遊戲包啟動首局

Linux 的圖形檢查需要 Xvfb 和 OpenGL。從根目錄執行以下命令，保留每次操作時的原始畫面。腳本會在遊戲包所在目錄開啟 Godot，每次建立空白存檔目錄，不會沿用開發者的進度。

```bash
set -eu
work="$(mktemp -d)"
export GODOT FIRST_PLAY_FRAMES="$work/frames"
"$GODOT" --headless --path . --export-pack iOS "$work/ios.pck"
python3 -m unittest export.ci.test_ios_menu
bash export/ci/first_play.sh "$work/ios.pck"
```

檢查三種輸入各自產生一次第一關開始訊號。長按和連點會留下拔劍成就，略過時不發成就。三種語言各試兩個畫面尺寸。哪怕只按了略過，也同時檢查拔劍按鈕、說明和面板的完整邊界。另有 24 組版面檢查驗證成功提示和模擬瀏海。

### 3.2 首次安裝與重開

Mac 工作會用同一次已驗讀的 Xcode 專案分別建置 iPhoneOS 和模擬器。先核對模擬器靜態庫的實際架構。使用新的模擬裝置安裝，再結束程序並重開。兩次均需要連續兩個畫面顯示上方成對的捷徑及下方寬金色按鈕，日誌會有兩個 `SIMULATOR_MENU_OK` 訊息。逾時會取樣主執行緒供排查。若修改按鈕樣式，需與實際畫面核對 `ci/check_ios_menu.py` 和正反例。

程式仍在執行、畫面可見及觸控可用須分開判斷。模擬器的畫面檢查不會觸按按鈕，也無法驗證真機啟動時間。

## 4. 簽署與 TestFlight

### 4.1 一次性準備

1. 安裝 Xcode 26(Mac App Store),開啟一次,讓它安裝 iOS 元件。
2. Xcode →「Settings → Accounts」→ 加入你的 Apple ID(開發者帳號)。
3. 安裝 Godot 4.7.2(macOS 版),「編輯器 → 管理匯出範本」下載 4.7.2 範本。
4. 開發者網站 →「Certificates, Identifiers & Profiles → Identifiers」→ 新增 App ID,
   Bundle ID 選「Explicit」，填入已註冊的識別碼。手動工作流程預設為 `com.quantumprediction.doggyknight`，請先確認與 App Store Connect 記錄一致。
5. App Store Connect(https://appstoreconnect.apple.com)→「我的 App → + → 新增 App」:
   平台 iOS、名稱「黃金騎士」(名稱不可與其他 App 重複)、主要語言「繁體中文」、選剛才的 Bundle ID、SKU 隨意(例如 `doggyknight`)。

### 4.2 建立並驗收簽署封存

1. 確認 Apple 開發帳戶、Team ID、正式識別碼、App 記錄和版本。由已核准的原始碼執行，避免操作預設分支上的舊流程。
2. 手動執行 iOS TestFlight，`upload_to_testflight` 維持關閉。核對團隊、版本和建置號。若工作流程執行序號小於已使用的建置號，先協調下一個可用編號。
3. Xcode 完成 Archive 後，自動檢查簽章、封存內 .app 與原始資料包。工作流程不保存私鑰或發佈封存檔。未勾上傳的執行不會出現在 TestFlight。
4. 只有擁有人決定上傳後才啟用上傳選項。重新執行會建立新封存並重驗。上傳成功仍要在 App Store Connect 檢查處理結果、私隱、出口合規和測試分發。提交 App Review 是另一個獨立操作。

若改為本機簽署，從環境讀取 `APPLE_TEAM_ID`，以 `python3 export/ios_candidate.py "$OUTPUT" --signed-project --bundle "$BUNDLE_ID" --build "$BUILD_NUMBER"` 產生乾淨專案。用 Xcode 開啟，核對團隊與自動簽署，選擇實體 iOS 目標並封存，使用相同的 `--bundle`、`--build` 和 `--check-app` 檢查封存內的應用程式。

### 4.3 TestFlight 邀請測試者

1. App Store Connect →「黃金騎士 → TestFlight」。
2. **內部測試**:你帳號團隊內的成員(最多 100 人),建置處理完就可以測,不用審核。
3. **外部測試**:任何人(用電郵或公開連結邀請),第一個建置要先通過 Beta App Review。需要填寫測試資訊與聯絡電郵。
4. 測試者在 iPhone 安裝「TestFlight」App,接受邀請後安裝遊戲。

### 4.4 不經 TestFlight,直接裝到自己的 iPhone

iPhone 用線接 Mac,在 Xcode 上方選你的 iPhone,按「Run」(▶)。第一次要在 iPhone 的「設定 → 隱私權與安全性」開啟「開發者模式」。

---

## 5. 沒有 Mac 怎麼辦

| 方法 | 說明 | 狀態 |
| --- | --- | --- |
| 借用朋友的 Mac | 照第 4 節做;需要的時間不多(安裝 Xcode 約 1 小時,之後每次建置 10 分鐘) | ⚠️ |
| 租用雲端 Mac | 按小時或按月租用遠端 Mac,用遠端桌面照第 4 節做 | ⚠️ |
| **GitHub Actions 的 macOS 機器** | 已設置 [iOS TestFlight](../.github/workflows/ios-testflight.yml)。在 GitHub 設定 `APPLE_TEAM_ID`、`ASC_KEY_ID`、`ASC_ISSUER_ID`、`ASC_KEY_P8_BASE64`，手動執行。預設只簽署封存，勾選 `upload_to_testflight` 才會上傳。離線匯出會檢查五項 SDK 旗標。 | ⚠️ 未驗證 |
| 延後 | DEV_PLAN 允許 iOS 延到 M4;先用 Android 試玩 | — |

用 GitHub Actions 時,你仍然要先完成第 4.1 節的第 4、5 步(在網頁上註冊 Bundle ID、建立 App),
並在 App Store Connect 產生 API 金鑰(「使用者與存取權限 → 整合 → App Store Connect API」,角色「App 管理」)。

---

## 6. 送審前的 iPhone 測試

以同一個簽署版本留下裝置型號、系統、版本、建置號、測試時間和結果。只附去識別化的證據。下列項目不能以桌面截圖或打包成功代替。

- 全新安裝、升級保留存檔、離線冷啟動、繁中／日文／英文切換和重啟。
- 每種操作用新進度，從開始冒險選金毛騎士。逐一長按、連點及略過拔劍。確認沒有黑畫面、沒有重複進入 1-1，只有真實拔劍才有本機成就。關閉後重開，確認可由第一關繼續。
- 小螢幕與動態島，手勢區、暫停、復起、重試、裝備、關卡結算和商店按鈕都可按。核對截圖與交付版本一致。
- 鎖屏、回到前景、控制中心、音訊中斷與耳機切換。暫停中不可扣款、扣資源、重複發獎或自動恢復戰鬥。
- 連續戰鬥及返回營地，記錄幀率、崩潰、記憶體、溫度及耗電。核對最低支援裝置與高更新率裝置。
- 不實際付款即可完成主線。不得看到模擬收據、售價問卷、無效還原按鈕或廣告承諾。驗證關閉分析後清除事件並保留進度。
- 未登入 Safari 可開啟政策與有效客服頁。核對 [商店資料](../store/app_privacy_answers.md)、內容使用權、年齡分級、聯絡方式、地區、定價及審核備註。

### 6.1 簽署版測試紀錄表

每台裝置和每個建置號分開記錄。填入測試日期、iPhone 型號、iOS 版本、App 版本、建置號、網絡狀態和安裝方式。保留無個人資料的畫面或追蹤紀錄。下表由測試者填寫，空白欄位均表示尚未驗收。

| 情境 | 需要觀察的結果 | 實測值、問題及證據 |
| --- | --- | --- |
| 首次安裝、結束後重開、離線重開 | 分別量度由點圖示至看見選單、再至按下「開始冒險」出現選角畫面。記下黑畫面或按鈕未回應的時間。 | 待測 |
| 由標題第一次出發 | 記錄標題、選角、拔劍、1-1 戰前及第一波的記憶體和最長停頓。特別核對新版本有沒有將等待移至第一次戰鬥。 | 待測 |
| 三語首局與新玩家 | 不提示玩法，記下找不到拔劍、走位、放手攻擊、閃避的情況。警告出現時檢查教學暫停後能否讀完。 | 待測 |
| 鎖屏、來電、切換耳機 | 在出招、結算及選擇復起時中斷。回來後核對音量、音樂、暫停、零食和獎勵。 | 待測 |
| 進度相容性 | 用舊簽署版建立進度，再覆蓋安裝。核對通關章節、角色、裝備、拔劍成就、餘額及分析同意狀態。 | 待測 |
| 反覆進出與長局 | 交替進入劇情、戰鬥、營地及片尾，再回主選單。記錄記憶體走勢、幀率、耗電、過熱及閃退。 | 待測 |
| 上架資料對照 | 確認三語名稱、遊玩截圖、按鈕及功能與簽署建置一致。從公開客服頁發出並接收測試查詢。 | 待測 |

問題重測請保留舊結果及修正後的建置號。模擬器的選單判定包含輪詢、擷取、畫面檢查及結束程序。不可填入首幀或按鈕延遲欄位。
