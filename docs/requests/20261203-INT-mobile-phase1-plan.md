# Golden Knight 手機商業化：Phase 1 實作提案

2026-12-03（香港）。狀態：**提案，尚未實作；等待擁有人按本輪指示確認 Phase 1。**

## 本輪範圍與已核對基線

擁有人要求延續已接受的品質升級，這次至少 20 項，並新增四階段手機商業化方向；最後明確要求先檢查程式、提出 Phase 1 的確切改檔，再寫程式。因此這個提交只有計畫及交接文件，沒有遊戲、存檔、SDK、商店、廣告或部署改動。既有公開提交授權仍然有效；下一個確認點來自本輪要求的階段審閱。

- 檢查來源：`codex/knight-craft-pass`，HEAD `2aaf7ec00f712174d542e7f655f4b4b1358cad4e`，tree `350d2beb5f9368118cd837d6e8d919306f8caede`；開始時工作樹乾淨。草稿 PR #51 的遠端 head 相同，base 為 `codex/knights-travel-desk` / `b37be37cac62076b5ec634d8ab0c4e794babe0c2`。
- 計畫分支：`codex/mobile-phase1-plan`，接續上述 head；既有 PR #51 保留原來範圍。
- 最新公開試玩仍為 v27。上輪 27 項已完成改動不計入本輪待辦數量。
- 本輪讀取核心資料、存檔與復原、角色／裝備、戰鬥分支、章節開始／續玩、平台介面、語言設定、匯出結構，以及上輪全介面巡查紀錄。**本輪沒有重新實機遊玩、截圖或跑遊戲回歸測試。**

| 實際現況 | 對新架構的影響 |
| --- | --- |
| Godot / GDScript；WebAssembly + PCK 網頁輸出 | 保留引擎；Phase 4 用 JavaScriptBridge 連接 TypeScript 服務與 Capacitor，不能直接在 GDScript import npm。 |
| `HeroClasses.IDS` 只有 knight、mage、archer | 要新增六個角色身份；原有三個職業仍作戰鬥及裝備相容類型。 |
| SaveStore v11，欄位白名單、tmp/bak 復原 | 新欄位必須同步修改 defaults、sanitize、讀取、寫入、遷移；只加 GameState 變數不會保存。 |
| 裝備收藏、貨幣、預設配裝按三職管理 | 要分開角色身份與職業，避免新增角色覆蓋另一角色配裝。 |
| `equipment.shards` 已代表鍛造星鐵 | 新設 `hero_shards`；不可挪用現有星鐵或改變舊持有量。 |
| 故事模式每章為獨立一局；六章、每章六關 | 試玩預設一整章；成長基金不能直接承諾不存在的第七至十章。 |
| IAP / Ads / Analytics 都是停用空介面 | 現在沒有 RevenueCat、AdMob 或真實付款；Phase 1 不把空介面回傳當作購買或看完廣告。 |
| Ads 空介面還有插頁／橫幅方法 | Phase 3 移除這些入口，只保留四個主動獎勵位置。 |
| 翻譯目前只有 zh_TW，部分文字寫在程式中 | Phase 1 新文字先用鍵值；Phase 4 完整抽取並提供 en、zh-HK、zh-TW、ja。 |
| 已有直向、觸控、背景事件與部分安全區處理 | 延續既有能力；真正 Capacitor WebView、重啟及背景復原須另驗，不能以桌面測試代替。 |

## 確認的架構及四個階段

免費下載、六角色、完全自選的獎勵廣告、永久免廣告領取、角色與全角色包、首次勝利禮包、成長基金、被動展示的貨幣包，均按擁有人方向。Ad-Free 的四項領獎仍遵守原有次數限制。商品金額是定價設計；正式畫面使用商店傳回的當地價格。

| 階段 | 實作與驗收邊界 |
| --- | --- |
| Phase 1 | v12 存檔、來源分明的擁有權、六角色、遊玩取得的解鎖、單局試玩狀態機、角色介面與三個新玩法。試玩授權在隔離測試環境驗證。完成證據及可試玩版本後，確認再進 Phase 2。 |
| Phase 2 | PurchaseService 的指定五個方法及 Web Mock、商店、勝利後 Starter Pack、成長基金、兩處 Restore Purchases。模擬交易只能寫模擬檔；沒有真實收費。確認後進 Phase 3。 |
| Phase 3 | AdService 的 init / showRewardedAd、Web Mock、四個位置、Ad-Free 即領、暫停／聲音及中斷復原。取消、無廣告、逾時、重複回呼均須測試。確認後進 Phase 4。 |
| Phase 4 | Capacitor 本地打包；RevenueCat、AdMob UMP／ATT；原生設定、安全區、生命週期、全語言抽取；六種分析事件接線。商店沙盒與實機驗證後，另交付上架檢查結果；不自動開賣或送審。 |

服務邊界：Godot 遊戲呼叫服務介面，Web 由隔離 Mock 回應，原生殼由 JavaScriptBridge 接 TypeScript 的 PurchaseService / AdService，再呼叫 Capacitor 外掛。SaveService 管理唯一一份遊戲檔案；JavaScript 不另養一份錢包。橋接訊息以 request_id 對應結果與錯誤，遊戲不直接依賴 SDK 資料形狀。

## Phase 1：角色與存檔決策

### 六個角色

下列新角色名稱與機制為本次提案，維持金毛／亞瑟王插畫世界。4–6 必須有可操作、可測試的戰鬥差異與相應美術；只有資料列或換色不算完成。

| # | 穩定 ID／暫名 | 職業相容 | 取得方式 | 玩法 |
| --- | --- | --- | --- | --- |
| 1 | `golden_knight` 金毛騎士 | knight | 新玩家立即免費 | 保留現有近戰、扇形揮劍與必殺。 |
| 2 | `moon_sage` 月光賢者 | mage | 金幣或角色碎片；之後可 IAP | 保留現有魔法投射與範圍攻擊。 |
| 3 | `forest_ranger` 森林遊俠 | archer | 金幣或角色碎片；之後可 IAP | 保留現有瞄準蓄力與貫穿箭。 |
| 4 | `shield_warden` 聖盾守衛 | knight | $3.99；每日試玩候選 | 有方向的短時格擋、承受攻擊後反擊；用既有移動／停步操作觸發，避免加一排小按鈕。 |
| 5 | `storm_weaver` 風暴術士 | mage | $3.99；每日試玩候選 | 移動積蓄電荷，停步釋放連鎖雷；以走位與放電節奏區分法師。 |
| 6 | `dawn_knight` 黎明騎士 | knight | 成長基金或 $11.99 全角色包 | 近戰命中充能，必殺進入短時光刃遠攻，再回近戰；以時機與距離切換形成差異。 |

角色 2–3 的金幣／碎片成本及新角色戰鬥數值放資料檔。先用實際每局收入與可重現戰鬥驗證設定初值；本文件不把未測數字宣稱為平衡完成。付費角色設計成不同玩法，不以必然更高傷害或免費角色無法通關作賣點。

### 單一存檔與擁有權

- SaveStore 升 v12；現有 coins、gems、星鐵、裝備、章節、設定與檢查點完整保留。既有 1–11 版玩家保留三職的使用資格，來源記 `legacy`，不假冒付費擁有權；新商業版檔案只開 #1。
- `character_id` 指身份，`hero_class` 指三種戰鬥／裝備相容類型。遷移舊職業到對應身份，配裝改為六角色各自保存；舊技能路線按職業繼續相容。
- `entitlements.ad_free`、`growth_fund_owned`、`unlocked_characters` 按來源推導；永久角色集合為 starter / earned / legacy / 已驗證 store / bundle / fund 的聯集。退款只撤銷對應 store 來源，不抹掉遊玩取得的角色。
- 對外固定提供 `entitlements.ad_free`、`entitlements.unlocked_characters`、`entitlements.growth_fund_owned`、`entitlements.starter_pack_claimed`；內部以 `ownership_grants`、`reward_grants`、`hero_shards`、`daily_trial`、`active_run`、`growth_fund_milestones` 保存可核對的來源，不只保存四個容易互相矛盾的旗標。#6 在確認基金或全角色包擁有權後即解鎖；基金的寶石／裝備仍按里程碑發放。
- `starter_pack_claimed` 是發獎紀錄，並保存唯一 grant_id；不是信任本機布林值即可確認付款。成長基金保存 stable milestone IDs 與已發獎 ID，不能靠打開畫面重發獎。
- 購買成功、查詢失敗、尚未驗證、明確撤銷為不同狀態；網路失敗或空 Mock 不等於撤銷全部擁有權。Phase 1 只定義與測試這些輸入，Phase 2/4 才接供應商。
- 解鎖使用同一個持久化交易：驗證數額與角色 → 產生候選檔 → 扣金幣或角色碎片並加 earned grant → 保存成功才更新畫面。失敗不扣款；重複按鈕與重複操作 ID 不重扣。
- 永久錢包／擁有權與當局戰鬥快照分離；重試舊關卡不能回滾永久購買、返還解鎖費或再次消耗試玩。保留既有 run_equipment 快照語意。
- SaveService 是遊戲進度的唯一寫入入口，底層繼續使用 SaveStore 的 tmp/bak；VisitSaveStore 及 Mock 有獨立命名空間。不得用正式存檔來測免費付費角色。
- Godot 檔案寫入成功與 Web 持久儲存完成是不同驗收項目；Web 重載、手機背景／強關及容量失敗都要測，不能把同步函數回傳當作所有平台已耐久寫入的證據。

### 每日一局試玩

- 建議規則：#4／#5 **共用每日一次額度**，按 UTC 日界線重置，畫面換算本地剩餘時間。#6 依原規格不加入每日試玩。
- 故事試玩一局 = 一整章六關與中途營地；無盡模式 = 同一場直到結算或主動放棄。既有關卡檢查點重試／合法復活仍屬同一 run_id，不可藉此另選新章或新角色。
- 選角預覽不扣額度。授權獎勵成功後先記 `reserved`，保留當日名額；真正出征才轉 `active` 並綁 run_id。取消選角不丟失已授權名額，也不能再看廣告換第二名角色。
- 存 active run_id、角色、模式、章、試玩來源及已用獎勵位置。背景、崩潰、跨午夜及合法續玩不重扣、不提早剝奪當局角色；結束或明確放棄才變 `finished`。
- 門檻放在實際開始與繼續入口，包含標題、深連結、無盡及續玩；不只把 UI 按鈕塗灰。當局試玩權永遠不寫入永久 unlocked_characters。
- Ad-Free 省略廣告但仍共用一次額度。Phase 1 用注入的測試授權驗證；Phase 3 才把真實四個獎勵入口／Mock AdService 接起來。
- 本機時間加已觀察最高日期可阻止簡單回撥重領，但本機檔案／時間無法保證防竄改或重裝防重領。本階段保持離線遊戲可用，不為每日試玩新增強制登入；若商業風險要求強保證，再接可信服務時間與帳戶紀錄。

## Phase 1 確切檔案改動

以下是**待批准後實作的清單**，不是本提交已改的遊戲檔案。所有「改」的路徑已在本分支核對存在。

| 動作 | 檔案（相對專案根目錄） | 目的 |
| --- | --- | --- |
| 新 | `core/data/character_data.gd`、`core/characters.gd` | 六角色資料型別、穩定 ID、職業／機制／美術／解鎖設定查詢。 |
| 新 | `data/player/characters/golden_knight.tres`、`moon_sage.tres`、`forest_ranger.tres`、`shield_warden.tres`、`storm_weaver.tres`、`dawn_knight.tres`（後五個同目錄） | 六份實際角色定義，不重定義舊三職 ID。 |
| 新 | `game/profile/profile_state.gd`、`game/profile/profile_migrations.gd` | v12 商業化資料及 1–11 版遷移。 |
| 新 | `game/profile/entitlement_resolver.gd`、`game/profile/grant_ledger.gd` | 來源聯集、明確撤銷、交易及獎勵防重複。 |
| 新 | `game/profile/hero_unlocks.gd`、`game/profile/daily_trials.gd`、`game/profile/run_access.gd` | 遊玩解鎖、日期配額、單局許可與出征／續玩檢查。 |
| 新 | `platform/save_service.gd`、`platform/commerce_contracts.gd` | 統一保存交易、供應商結果／獎勵授權型別；不安裝 SDK。 |
| 改 | `game/flow/save_store.gd`、`game/flow/visit_save_store.gd` | v12 defaults/sanitize、遷移及隔離模擬存檔。 |
| 改 | `core/game_state.gd`、`core/hero_classes.gd`、`core/event_bus.gd` | 分離身份與職業、加入來源可查的解鎖／試玩事件。 |
| 改 | `game/flow/flow_main.gd`、`game/flow/adventure_checkpoint.gd`、`game/progression/run_progression.gd` | 保存 profile 與 run_id，出征、續玩、重試、無盡及結算接入許可。 |
| 改 | `game/equipment/equipment_inventory.gd`、`game/equipment/equipment_preview.gd`、`game/equipment/equipment_combat.gd` | 六身份獨立配裝，裝備限制仍按職業；永久錢包不被關卡重試覆寫。 |
| 新 | `game/characters/character_behavior.gd`、`game/characters/shield_warden.gd`、`game/characters/storm_weaver.gd`、`game/characters/dawn_knight.gd` | 三個新角色的實際機制及共用生命週期。 |
| 改 | `game/actors/player/player.gd`、`game/combat/hero_projectile.gd`、`game/combat/ultimate_imprint.gd`、`game/combat/screen_tint.gd` | 掛接角色機制，保留既有三職攻擊與碰撞；新招式有獨立回饋。 |
| 新 | `ui/characters/character_card.gd`、`ui/characters/character_access_panel.gd` | 角色卡、擁有／缺額／永久解鎖／試玩／當局進度。 |
| 改 | `ui/screens/class_select.gd`、`ui/screens/title.gd`、`ui/equipment/equipment_screen.gd`、`ui/hud/hud.gd` | 六角直向選單、確認出征、各角色配裝與當局身份／試玩提示。 |
| 改 | `ui/illustrated/art_catalog.gd`、`ui/illustrated/actor_skin.gd`、`ui/illustrated/ultimate_art.gd`、`ui/illustrated/worn_gear_preview.gd` | 外觀、動作、必殺及試衣統一使用角色 ID，保留三職相容映射。 |
| 新 | `assets/illustrated/characters/shield_warden_portrait.png`、`shield_warden_motion.png`、`shield_warden_ultimate.png`；`storm_weaver_*`、`dawn_knight_*` 各相同三張（共九張，同目錄） | 批准後用圖像生成製作新角色肖像、動作圖與招式圖，並驗證透明邊、朝向、尺寸及遊戲內合成；不以純色佔位驗收。 |
| 改 | `i18n/strings.csv` | Phase 1 所有新文案使用 localization keys，避免再增加硬編碼文字；全語系完成在 Phase 4。 |
| 新 | `tests/mobile/test_profile_migration.gd`、`test_entitlements.gd`、`test_hero_unlocks.gd`、`test_daily_trials.gd`、`test_run_access.gd`、`test_character_behaviors.gd`、`test_character_select.gd`（後六個同目錄） | 實際遷移、故障、授權、配額、戰鬥與 UI 行為測試。現有 runner 自動發現。 |
| 改 | `tests/line_b/test_save.gd`、`tests/line_b/test_save_recovery.gd`、`tests/line_b/test_hero_class_flow.gd`、`tests/line_a/test_hero_classes.gd`、`tests/line_c/test_class_select_score.gd`、`tests/equipment/test_inventory.gd`、`tests/equipment/test_checkpoint.gd`、`tests/equipment/test_worn_gear.gd` | 更新契約並保留舊存檔／三職／裝備回歸斷言，不能刪測試讓新架構假通過。 |
| 改 | `platform/README.md`、`docs/DEV_PLAN.md`、`docs/PROJECT_STATE.md`、`docs/status/LINE_INT.md` | 記錄本輪已取代的舊原型範圍、階段界線、實際驗證與下一步。 |
| 新 | `docs/validation/mobile-phase1/README.md`、`docs/validation/mobile-phase1/checks.json` | 實作後記錄結果與未通過事項；本次不建立假驗證報告。 |

Godot 需要的新 `.uid` 與素材 import 設定隨對應檔案提交。Phase 1 不建立 Capacitor 平台目錄、安裝付費／廣告 SDK、開放真實 IAP，也不把 Phase 2 的 Shop UI 預先混入角色頁。

## 本次任務 24 項可驗收的玩家體驗升級（全部尚待實作）

| # | 階段 | 升級與可見結果 |
| --- | --- | --- |
| 1 | 1 | 六角色插畫選單，角色卡有清晰主次，不把六個小按鈕擠在同一行。 |
| 2 | 1 | 每角顯示實際攻擊節奏、戰術與必殺；數值及說明來自正式資料。 |
| 3 | 1 | 未擁有角色仍可檢視外觀、玩法與取得方式，不只顯示灰色鎖頭。 |
| 4 | 1 | #2／#3 顯示金幣或角色碎片進度與確切缺額。 |
| 5 | 1 | 遊玩解鎖確認頁顯示花費及餘額，成功才播放取得演出；失敗保留原錢包。 |
| 6 | 1 | 每日試玩卡顯示名額、角色與重置時間，清楚區分當局試玩／永久擁有。 |
| 7 | 1 | 試玩中斷後可續回原局，跨午夜及回營不突然收回角色。 |
| 8 | 1 | 聖盾守衛的格擋／反擊玩法及對應插畫演出。 |
| 9 | 1 | 風暴術士的移動蓄電／連鎖雷玩法及對應插畫演出。 |
| 10 | 1 | 黎明騎士的近戰充能／光刃轉換玩法及對應插畫演出。 |
| 11 | 1 | 六角色各有配裝記憶，換人不把上一名的武器與預設覆蓋。 |
| 12 | 1 | 選角支援短直向螢幕、安全區、足夠觸控範圍、返回及鍵盤／手把焦點。 |
| 13 | 2 | 商店採既有插畫世界的陳列與產品分組，整合現有工坊入口。 |
| 14 | 2 | 商品顯示當地價格、包含內容與已擁有狀態，不使用虛構倒數或原價。 |
| 15 | 2 | 首個小頭目或 Stage 1 勝利後才出現可略過的 Starter Pack；不打斷第一分鐘。 |
| 16 | 2 | 成長基金顯示十個明確可達的里程碑、已領獎及下一獎，補領不重發。 |
| 17 | 2 | 設定與商店都有可見 Restore Purchases，並區分恢復成功、沒有紀錄及失敗。 |
| 18 | 2 | 角色／貨幣／基金購買完成頁顯示實際取得內容與保存結果，取消不彈成功。 |
| 19 | 3 | 倒下頁提供一次可選獎勵復活；不看廣告仍可結算／退出。 |
| 20 | 3 | 結算頁提供一次 2× 獎勵，先列出可翻倍範圍與實際額外數量。 |
| 21 | 3 | 升級選項提供可選重抽，保留當前選項直到授權成功；失敗不吞選擇。 |
| 22 | 3 | 每日試玩接上主動獎勵；Ad-Free 的四個位置皆一按領取，播廣告時遊戲與音樂安全暫停。 |
| 23 | 4 | 本地原生殼離線啟動、直向／缺口／底部手勢區、觸控及背景回復在 iOS／Android 實機驗證。 |
| 24 | 4 | 完整英語、香港／台灣繁中與日語字典，檢查字形、長文字、價格及時間格式。 |

這 24 項包含玩法、視覺、操作及商業化體驗，並非宣稱 24 項都只是美術升級。文件、測試與 SDK 安裝不另湊作玩家體驗項目。既有地圖、敵人、營地、聲音與戰鬥的全遊戲回歸仍保留；密集戰鬥圖層、手機效能、實體操作與聆聽不能只靠本次源碼盤點評為完成。

## Phase 1 完成條件

1. 新存檔只有角色 #1；既有 v1–v11 fixture、三職、幣額、配裝與章節遷移正確。壞檔、未知 ID、非法數字及寫入失敗不產生免費授權或遺失有效備份。
2. 遊玩解鎖只扣一次；額度不足／連按／磁碟失敗／重載均可驗證；星鐵與角色碎片互不混用。
3. 來源聯集、退款、離線／查詢失敗及授權來源變更有測試；消費品不因 Restore 或開畫面重發。
4. 試玩涵蓋選角取消、授權後返回、當日額度、跨日、時間回撥、中斷續玩、關卡重試、復活、無盡、放棄、重複回呼；所有出征入口實際執行同一檢查。
5. 新三角色在正式關卡可玩；攻擊／必殺／受擊／配裝不破壞原三職。免費角色也能完成同樣關卡；任何平衡評語附測試條件。
6. 角色介面在 360×640、390×844 及缺口模擬下無控制項溢出；有真實渲染畫面與輸入證據。若環境仍不能渲染，明示未驗證，不把 headless 確認當作視覺驗收。
7. 遊戲全套及網頁回歸、正式 PCK 資料／場景／保存重載通過；新結果另記，不沿用上輪 1,131/1,131 宣稱新功能已測。
8. 提供 Phase 1 的實作差異、可試玩版本、驗證及限制，取得本階段確認後才進 Phase 2。

## 後續階段已識別的決策與限制

- **成長基金 10 個里程碑：**建議對應現有 36 關中十個明確 Stage clear IDs，基金頁列實際關卡名稱；不是虛構第七至十章。如果擁有人要求真正十章，必須先補內容才開賣。Phase 1 先留穩定 milestone ID 結構，Phase 2 確認映射。
- **2× 範圍及重抽上限：**Phase 3 先提議只翻倍當次過關金幣、不複製 IAP 寶石或稀有裝備；重抽次數另明列，Ad-Free 不增加上限。這是待決設計，並非已改寫使用者的「Gold / Loot」要求。
- **離線：**遊戲本體、遊玩取得內容及已確認永久權益可離線使用。新的付款、恢復購買與真實廣告要有可用服務；RevenueCat 的 Offline Entitlements 不能當作一次性購買全離線成功保證。
- **重裝與跨裝置：**恢復非消耗品不等於恢復本機金幣／遊玩進度。RevenueCat 收據驗證也不替遊戲維護可消耗錢包。Phase 1 留 grant/transaction ID；Phase 4 正式賣消耗品、基金分期獎勵前，須完成可耐重裝的持久發獎帳本或明確的帳戶／備份方案，避免恢復時重新發幣。此問題不阻擋 Phase 1 本機原型。
- **廣告同意：**使用 UMP 的 canRequestAds 狀態；ATT 不作遊戲或獎勵的強制前提，不重複彈 UMP 內已處理的 ATT。只用 Rewarded 完成事件給一次獎，關閉視窗不代表賺到獎。
- **分析：**沿既有 consent 介面，事件為 session_start、stage_start、stage_complete、ad_reward_claimed、iap_view、iap_purchase_success；Mock 有測試標記並排除正式收入。先決定供應商與資料需求，再接 SDK。
- **原生效能：**Capacitor 包的是 Godot Web build，仍依賴 WebGL 2；本地打包不是已證明達到原生效能或通過商店審核。Phase 4 以 iOS／Android 實機啟動、發熱、記憶體、幀率、背景恢復及離線重開驗收。

## 官方技術依據（2026-12-03 查閱）

- [Godot JavaScriptBridge](https://docs.godotengine.org/en/stable/classes/class_javascriptbridge.html)：Web 匯出與 JS 互通。
- [Godot Web 匯出](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)：WebAssembly／WebGL 2 要求。
- [Capacitor 安裝與同步](https://capacitorjs.com/docs/getting-started)：webDir、本地網頁資產與 native sync。
- [RevenueCat Capacitor](https://www.revenuecat.com/docs/getting-started/installation/capacitor)：指定套件與原生設定。
- [RevenueCat CustomerInfo](https://www.revenuecat.com/docs/customers/customer-info)：權益與一次性購買的 Offline Entitlements 限制。
- [AdMob 外掛 rewarded](https://github.com/capacitor-community/admob/blob/main/docs/rewarded.md)、[consent](https://github.com/capacitor-community/admob/blob/main/docs/consent.md)：完成事件、取消及同意狀態。
- [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)：IAP、可恢復購買、付費貨幣、追蹤同意等要求。正式提交前重新核對適用版本與地區。
