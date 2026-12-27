# 《黃金騎士》商店素材與送審準備

## iPhone 離線候選版 1.5.2

[英文審核操作備註](app_review_notes_en.txt)可供 App Review 使用。簽署後核對實際按鈕和路徑。聯絡人姓名、電話及電郵只填入 App Store Connect 的私人欄位。

目前準備的是 iPhone 離線遊戲。12 項商品、排行榜與廣告均屬後續規劃，請勿匯入本版銷售資料。三語文案與宣傳素材仍須對照簽署版確認。

- 執行 `python3 store/ios_listing.py`，核對三語顯示名稱、30 字副標、170 字宣傳文字、4,000 字說明及 100 **UTF-8 位元組**關鍵字。加上 `--out "$HOME/golden-knight-ios-152"`，會在儲存庫外的新目錄輸出 15 個可貼入後台的純文字欄位。請選擇未存在的資料夾。
- 如已取得可供公開的客服電郵，以環境變數 `STORE_SUPPORT_EMAIL` 提供，執行上項輸出指令時加上 `--support`，可另產生 `web/index.html` 及 `web/support.html`。這只建立檔案，未代為公開或驗證收件。只應發布已核准的 `web/` 內容，請勿上傳原始範本、私密聯絡或後台資料。依[後台資料表](app_privacy_answers.md)核對發行地區、客服方式與網址。
- 截圖採用 `screenshots/generated/iphone/{1206x2622,1320x2868}/{zh_TW,en,ja}/` 的 `01_combat.jpg` 和 `02_choice.jpg`，共 12 張。第二張保留舊檔名，畫面顯示戰鬥中自動升級。這些是以 Godot 桌面 OpenGL 及模擬安全區截取的操作畫面，尚未由 iPhone 真機驗證。兩種尺寸分別對應中型與大型動態島顯示器。若支援 iPad，另備 13 吋版。宣傳卡和預告片不可代替這組截圖。
- 重新取圖需已匯入專案的 Godot 4.7.2，於儲存庫根目錄執行 `xvfb-run -a -s "-screen 0 1440x3000x24" python3 store/screenshots/render_action.py --iphone`。發行前逐語核對觸控提示、裁切、功能與簽署版一致。
- 執行 `python3 -m unittest store.test_ios_listing` 及 `python3 export/preflight_mobile.py`。兩者都不能取代簽署、實機、公開網址及 App Store Connect 驗收。

[欄位限制](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) · [截圖規格](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) · [畫面內容要求](https://developer.apple.com/help/app-review/guideline-reference/2-3-3-screenshots/)

## 素材清單

| 檔案 | 內容 |
| --- | --- |
| `listing_zh-Hant.md` | 商店頁面文字(繁體中文):名稱、簡短說明、完整說明、App Store 副標題與關鍵字 |
| `listing_en.md` | iPhone 離線版英文說明、名稱與關鍵字 |
| `listing_ja.md` | 日本市場日文商店頁 ASO 文案（ゴールデンナイト、片手絵本RPG） |
| `privacy_policy_zh-Hant.md` | iPhone 離線版繁中隱私政策 |
| `privacy_policy_en.md` | iPhone 離線版英文隱私政策 |
| `privacy_policy_ja.md` | iPhone 離線版日文隱私政策 |
| `privacy/index.html` | 零相依三語響應式 HTTPS 靜態隱私權網頁（支援 `#zh-Hant` / `#en` / `#ja`，可直接部署 GitHub Pages / Cloudflare Pages，含 `.gdignore` 不進 PCK） |
| `generate_sku_pack.py` | 從 `catalog.tres` + `NativeStoreBridge.SKU_MAP` + `strings.csv` 單一來源產出雙平台 12 SKU 匯入包 |
| `console/skus_google_play.csv` | Google Play Console 12 SKU 批次匯入 CSV（含三語標題說明與 USD Micros；目錄含 `.gdignore` 避開 Godot 翻譯掃描） |
| `console/skus_app_store.json` | App Store Connect 12 SKU 結構化規格表（含 Consumable / Non-Consumable 與審核備註） |
| `generate_game_center_pack.py` | 從 `GameCenterService` + `strings.csv` 產出雙平台 30 成就與 2 無盡排行榜設定檔 |
| `console/game_center_manifest.json` | App Store Connect Game Center & Google Play Games 30 成就（970 分）＋ 2 榜單三語規格檔 |
| `APP_STORE_EDITORIAL_PITCH.md` | Apple Editorial / Apple Design Award 官方編輯自薦簡報（上架前 6–8 週遞交） |
| `preview/build_preview_video.py` | 從桌面 OpenGL 序列幀與原創交響配樂合成 App Store `1080×1920` 30fps 預告片（含 `.gdignore` 不進 PCK） |
| `preview/app_preview_1080x1920.mp4` | 直向宣傳片草稿，需另核對 App Preview 尺寸、內容及編碼（H.264 High + AAC 48kHz，含拔劍、連雷割草、冰火雙龍頭目與營火摸頭） |
| `data_safety_answers.md` | Google Play「資料安全」表單建議答案（含商用 1.0 13+ 非兒童專區紅線） |
| `app_privacy_answers.md` | Apple「App 隱私」標籤建議答案（含後台聯絡、公開政策與支援網址的核對方式） |
| `content_rating_answers.md` | Google Play(IARC)與 Apple 年齡分級建議答案（含鍛造寶箱機率揭露） |
| `screenshots/capture.gd` | 自動截圖腳本,輸出商店要求的原始遊戲畫面 |
| `screenshots/generate_store_pack.py` | 商用三語（`zh_TW`/`en`/`ja`）`1080×1920` 五大主題宣傳卡（割草共鳴、八犬英雄、肉鴿流派、雙龍頭目、星夜營火）與 `1024×500` 橫幅產生器（零缺字檢查） |
| `screenshots/generated/{zh_TW,en,ja}/` | **18 張**宣傳草圖，並非 App Store 所需 iPhone 尺寸（每語系 5 張 `1080×1920` 宣傳卡＋1 張 `1024×500` 拔劍橫幅，含 `.gdignore`，不進手機 PCK） |

## 舊版測試取圖工具

以下資料只用來重現舊構圖。其中部分場景是預先編排的對話，請勿當成本版商店截圖。

腳本把遊戲畫面以手機實際的邏輯解析度算繪,再用「最近鄰」整數倍放大到商店要求的像素,像素不會模糊。

| 輸出資料夾 | 尺寸 | 用在哪裡 | 計算 |
| --- | --- | --- | --- |
| `googleplay_phone_1080x1920` | 1080×1920 | Google Play 手機截圖(9:16) | 180×320 × 6 |
| `appstore_6.9in_1290x2796` | 1290×2796 | App Store 6.9 吋 iPhone | 184×399 × 7,四周補 1 至 2 像素 |
| `appstore_6.9in_1320x2868` | 1320×2868 | App Store 6.9 吋 iPhone(較新機型) | 188×409 × 7,四周補 2 至 3 像素 |

目前會截取:`01_camp.png`(第二次營地:鬥牛犬在火旁、正在摸金毛的頭、流星)、
`02_scroll_minigame.png`(小遊戲「完美!」停住的一刻,卷軸上是《王室守則》)、`03_scroll_results.png`(三顆星的評價畫面,梅林問「讀完了嗎?」)、
`04_dialogue.png`(對白:石中劍之丘,梅林自我介紹)、`05_storybook.png`(繪本頁:開場第三頁)、
`06_camp_merlin.png`(第一次營地:梅林在圓桌後面說話)。
04、05 用 C 線的對白框播放用程式建立的對白(文字、頭像、插畫都是遊戲裡的素材);C 線的正式頭像與插畫合併後重新截取即可。
整合完成後,可以加上整個遊戲的場景(例如標題與戰鬥);建議的截圖順序與說明文字見 `listing_zh-Hant.md`。
2026-11-16(v2.3)在雲端重新執行過一次 ✅(Godot 4.7.2,三種尺寸各六張)。

指令(在專案根目錄;輸出資料夾請放在 repo 以外):

```bash
# 雲端 / Linux 伺服器(沒有螢幕,用 Xvfb)——已驗證 ✅
xvfb-run -a godot --path . --rendering-driver opengl3 --audio-driver Dummy \
  --script res://store/screenshots/capture.gd -- --out=$HOME/doggyknight_store_screenshots

# 自己的電腦(Windows / macOS / Linux 桌面)——未驗證 ⚠️
godot --path . --script res://store/screenshots/capture.gd -- --out=/某個資料夾

# 另外截取其他場景(例如整合後的主場景),等 120 格再截
... --script res://store/screenshots/capture.gd -- --out=... --scene=res://game/flow/main.tscn --frames=120
```

注意:

- 不可以用 `--headless`(沒有算繪就截不到圖,腳本會直接結束並說明)。
- 商店截圖不可以出現「測試版」「Demo」「Beta」等字樣(Apple 不接受),也不要出現 D 線測試選單。
- Google Play 另外需要 512×512 圖示與 1024×500 宣傳圖,由 C 線(C13)製作。
