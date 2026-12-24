# Apple「App 隱私」標籤:建議答案

位置:App Store Connect →「你的 App → App 隱私」。
狀態:草稿,依 iPhone 離線版 v1.5.2。送審前由上架工作階段按當時的問卷核對。

## 主要問題

| 問題(大意) | 建議答案 | 說明 |
| --- | --- | --- |
| 你或你的第三方合作夥伴是否會從此 App 收集資料? | **否,我們不會從此 App 收集資料** | 商店頁面會顯示「未收集資料」(Data Not Collected) |
| 隱私權政策網址 | 合併後核對[公開政策](https://github.com/QuantumPrediction/DoggyKnight/blob/HEAD/store/privacy_policy_zh-Hant.md)，支援連結為 [GitHub Issues](https://github.com/QuantumPrediction/DoggyKnight/issues) | 必填 |
| 使用者隱私選擇網址 | 留空 | 選填 |

Apple 的定義:「收集」是指資料**傳送出裝置**,而且保存的時間超過即時處理所需。
本遊戲的存檔與遊玩記錄只存在 iPhone 上,所以可以選「不收集」。

## 追蹤與 App 追蹤透明度(ATT)

- 本遊戲不追蹤使用者、不讀取 IDFA,所以**不需要**「允許追蹤」的系統視窗,也不需要 `NSUserTrackingUsageDescription`。
- iOS 匯出設定中 `privacy/tracking_enabled = false`,`privacy/tracking_domains` 為空。

## 隱私清單(privacy manifest,PrivacyInfo.xcprivacy)

- Godot 4.7.2 的 iOS 匯出會自動產生(D 線已在 Linux 匯出 Xcode 專案並核對,✅):
  `NSPrivacyTracking = false`;沒有任何「收集的資料類型」;
  只列出引擎用到的「必要原因 API」:檔案時間(DDA9.1、C617.1)、開機時間(35F9.1)、磁碟空間(E174.1、85F4.1)。
- 這與上面的答案一致。之後加入任何第三方 SDK,SDK 自己的隱私清單也要一起放進 App,並重填本問卷。

## 震動(觸感回饋)

- 遊戲在 iPhone 上用系統的觸感回饋(`Input.vibrate_handheld`),**不需要任何權限**,也不讀取或傳送任何資料,不影響上面的答案。
- Android 版為此要求 `VIBRATE` 權限(見 `data_safety_answers.md`);Apple 沒有對應的權限或問卷項目。

## 出口合規(加密)

- Godot 產生的 `Info.plist` 已有 `ITSAppUsesNonExemptEncryption = false`(✅ 已核對),
  上傳 TestFlight 時不會再詢問加密問題。本遊戲不使用網路,也沒有自訂加密。

## 甚麼時候要重填

與 Google Play 相同:加入廣告、分析、當機回報、雲端存檔、帳號、內購或任何網路功能時(見 `platform/README.md`)。

## 商用 v1.0 上架更新清單（開啟 StoreKit 2 與激勵廣告後）

- **年齡分級與專區**：**不勾選**「Made for Kids（兒童專區）」，目標受眾為 13+，實際分級以當期問卷為準。
- **StoreKit 2 內購**：申報「購買項目（Purchases）— 與使用者無關聯，用於 App 功能與權益恢復」。
- **自願激勵廣告與 ATT**：若接入 AdMob / AppLovin MAX 並請求個人化廣告，須補上 `NSUserTrackingUsageDescription`、合併廣告 SDK 的 `PrivacyInfo.xcprivacy`，並在 App 隱私標籤揭露第三方廣告資料類型；若僅投放非個人化廣告（NPA），則維持 `NSPrivacyTracking = false`。
- **隱私權政策網址**：填入公開託管之 `store/privacy_policy_en.md` 網址。

