# iPhone 離線版的 App Store Connect 資料

2026-12-25 核對，適用於 1.5.2 的離線候選版。以下是填寫依據。仍需以最終簽署檔、實機行為及當期表單確認，並由帳戶持有人送審。

## 公開網址與私人聯絡

| 欄位 | 應填資料與檢查 |
| --- | --- |
| Privacy Policy URL | 使用對應語言的 [繁體中文](https://github.com/QuantumPrediction/DoggyKnight/blob/b74f566090aec825ba6d5f93185fa10316fcfbe8/store/privacy_policy_zh-Hant.md)、[English](https://github.com/QuantumPrediction/DoggyKnight/blob/b74f566090aec825ba6d5f93185fa10316fcfbe8/store/privacy_policy_en.md)、[日本語](https://github.com/QuantumPrediction/DoggyKnight/blob/b74f566090aec825ba6d5f93185fa10316fcfbe8/store/privacy_policy_ja.md) 政策。三語均固定至與離線版相符的內容。修改資料處理時，必須同時更新公開版本、App 入口及後台網址。 |
| User Privacy Choices URL | 選填。本機分析開關設於遊戲設定，核對關閉後只清理分析紀錄。 |
| Support URL | 提供有真實聯絡資料、可回報問題及提出建議的完整網址，按適用地區核對地址、電話及電郵要求。[GitHub Issues](https://github.com/QuantumPrediction/DoggyKnight/issues) 只供公開討論，切勿貼個資。正式客服方式及公開頁面尚待確認。 |
| App Review Contact | 在後台私下填姓名、電郵及含國碼的電話。不得將私人審核聯絡人直接當成公開客服。 |

在預定發行地區使用未登入的 iPhone Safari 逐一開啟，核對遊戲內與後台連結。若改用自有網域，可依 [商店說明](README.md) 產生無外部依賴的三語靜態頁，先完成域名、聯絡方式、客服信件處理、網站日誌與資料保留方式核對，再公開及更新連結。

## 離線版本的申報依據

- 遊戲本身無須登入。存檔、偏好、戰績和戰績圖片保存在本機。使用者自行複製的內容和裝置備份另行管理。
- 選用分析預設關閉。啟用後最多保留 256 筆本機事件，撤銷時清除分析緩衝區。另有本機關卡紀錄，勿把兩者混為一談。
- 若最終簽署版及所有整合的第三方軟體均沒有把資料送出裝置並保留超過即時處理需要，才可按 Apple 定義回答「未收集資料」。另行檢查外部瀏覽器連結及所有發行平台的實際行為。
- 目前沒有追蹤、IDFA 存取、雲端存檔、Game Center、廣告或付費。核對封存檔的隱私報告、PrivacyInfo.xcprivacy、必要原因 API、追蹤網域及實際網絡活動。觸感回饋僅使用系統震動功能。
- 出口合規須以封存檔的 Info.plist 和實際加密用途為準。若加入 StoreKit、廣告、遙測、帳戶、雲端或新 SDK，重新查核蒐集、用途、保存、關聯、追蹤及同意條件。非個人化廣告不自動代表沒有追蹤。不要把本版政策沿用到已啟用線上服務的版本。

## 官方核對來源

[Apple 隱私標籤](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy/) · [政策網址](https://developer.apple.com/help/app-store-connect/reference/app-information/app-privacy/) · [支援網址、聯絡及版本欄位](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) · [審核準則 5.1.1](https://developer.apple.com/app-store/review/guidelines/)
