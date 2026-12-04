# Integration checkpoint — Dual-AI Commercial Foundation & Sprint 1 (S1-1 ~ S1-4)

## 2026-12-04 · 手機五項回報

[PR #56](https://github.com/QuantumPrediction/DoggyKnight/pull/56) 在 `codex/portrait-playfeel` 修正落星與遠程命中、過關授旗、六人營地起身、斜向動作及骨頭計數。兩種直向尺寸各完成修改前後渲染，「112」在拾取高峰的下框餘量從 −5.48 提升至 +4.00 個遊戲邏輯像素。Godot 1,197／1,197，Web 21／21。公開試玩站已升至 v30。已從匯出資料包重播 113 張畫面，兩種尺寸皆能用模擬觸控返回營地、摸頭及回睡。公開檔案檢查通過。Antigravity 接手實體 iPhone 和 Android 的觸控、瀏海及幀率驗收。[短片與治理裁決](../validation/portrait-playfeel/README.md) · [v30 發布紀錄](../validation/portrait-playfeel/release.json)

2026-12-04 (Hong Kong). Branch `antigravity/dual-ai-commercial-foundation` ([Draft #54](https://github.com/QuantumPrediction/DoggyKnight/pull/54)) continues `codex/mobile-phase2` (`184099b` / draft #53) under the owner's explicit **方案一（雙 AI 主權工作室）** decision. [Protocol](../collab/DUAL_AI_PROTOCOL.md) · [ASGA Playbook](../collab/ASGA_PLAYBOOK.md) · [ART_ORDER_01_STORE_AND_UI](../collab/ART_ORDER_01_STORE_AND_UI.md) · [Before/After OpenGL Audit](../validation/dual-ai-foundation/README.md).

- Completed: Dual-AI studio protocol, `ASGA_PLAYBOOK.md`, and aligned `ART_ORDER_01_STORE_AND_UI.md`; **S1-1** (Golden Retriever shopkeeper revealed cleanly in `UiKit.place_backdrop` + `ShopPanel`, `star_empty` 24px green-tip bleed trimmed in `art_catalog.gd`, floating glow heart in `camp_goldie.gd`, floating Merlin grounded `y: -20 → -4` in `camp_config.tres`, heraldic HUD badge & illustrated revive snack); **S1-2** (1-4 HUD occlusion cleared in `CombatReadout` + `GuardCoach`, CJK `AUTOWRAP_ARBITRARY` in `UiKit` + `results.gd`, compacted `EquipmentScreen` header, `StarterInvitation` primary CTA, `60 像素` → `近距離`); **S1-3** (15 duplicate `.wav` music loops removed, ~20 MB saved); **S1-4** (`ForgeExchange` breaking 1,500-gem & dead hero-shard ceiling + visual Growth Fund milestone cards + `ART_ORDER_01_STORE_AND_UI.md` auto-wire hooks).
- Verification: Sprint 1 **349/349 PASS** across 17 suites + **PR #55 (`art/order-01-store-ui`, `d5a526b`) OpenGL Acceptance PASS** (`360×640` & `540×960`, all 8 WebP + 4 JSON integrated & audited, `BADGES_SHEET_SLOTS` & square focal shop card icons aligned, post-integration **81/81 PASS**: `mobile` 62/62, `test_class_select_score` 10/10, `test_story_and_class_input` 4/4, `test_illustrated` 5/5). Known Godot exit resource warnings remain unchanged; full 1,187 regression, real billing/ads, and physical-device testing remain open.
- Remaining / Next: Execute Sprint 2 (EN/JA/KO i18n, `arena_props_sheet.webp` battlefield obstacle integration, and native Godot 4 Android AAB / iOS Xcode billing & rewarded ads). No merge or real payment/ad activation performed.

---

# Integration checkpoint — mobile Phase 2

2026-12-04 (Hong Kong). `codex/mobile-phase2` continues Phase 1 `29abb217f0f80c9613ee17276719a7e2b7e0bb4d` / draft #52 under the owner's continuation instruction. [Contract](../requests/20261204-INT-mobile-phase2.md) · [24 implemented changes and review gates](../validation/mobile-phase2/README.md).

PurchaseService and the passive shop now use a persistent isolated mock, saved receipts and idempotent deliveries. Normal saves cannot accept mock purchases. Restore exists in Settings and Shop. The starter invitation needs first-clear eligibility and 60 completed gameplay seconds; fund awards use ten real rooms and survive repeated restore/relaunch. Schema is v13. No real payment or ad playback is active.

[Draft #53](https://github.com/QuantumPrediction/DoggyKnight/pull/53) contains implementation `b65c957c7fb64d63ddcaf1eee08c00eb50b70d55` (tree `fe47465c76beb4109036f8762a4993925bf427cb`). Public **v29** deployed from Site source `c2e0765b857c1519d40fb860b5fa87872050b7c3`. [Independent shop test](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?visit=shop).

Final full regression **1,187/1,187** (900-second allowance), focused mobile **56/56**, web **21/21**, 112 shop layout states and packed commerce/campaign checks passed. Exact checks and publication receipts are maintained in `docs/validation/mobile-phase2`. The final public v29 file/hash and Wasm compilation check passed. Known shutdown resource warnings remain. The public v28 asset check was recovered and passed. Headless UI checks do not replace rendering: this browser lacks WebGL 2 and local Xorg could not open display sockets. Original art was inspected; composed UI, actual phones, browser reload persistence and real billing remain open.

Stop before Phase 3, merge or native/store activation. Finish the Phase 2 review candidate, then obtain the phase review with those limits disclosed. Historical instructions below refer to their dated session and do not cancel this later continuation authorization.

---

# Integration checkpoint — mobile Phase 1

[Draft #52](https://github.com/QuantumPrediction/DoggyKnight/pull/52) contains implementation `a7d203529169dfbf77f95673537c69ff45fd4d60` (tree `92ff01c656dfb55dc9817ed3dd53ce46545ab75f`). Public **v28** deployed successfully from Site source `969b1f82759879483cec4e12b61d9d19a325d6b5`. [Normal game](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [Isolated roster visit](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?visit=roster) · [Release receipt](../validation/mobile-phase1/release.json). The final public-browser handoff could not complete because the execution/browser environment disconnected; the earlier local diagnostic is not a final public rendering check. Resume from the remote `codex/mobile-phase1` branch.

2026-12-03 (Hong Kong). Branch `codex/mobile-phase1`, base plan `bd57d8fd9417e0f75ddac1a524a51551675b52e9`; stacked over #51. The owner approved implementation. [Scope, 24 upgrades, progression and outstanding gate](../validation/mobile-phase1/README.md). Final checks and release IDs are maintained in that directory. The final game implementation passes 1,160/1,160 tests, focused mobile tests 29/29 and web tests 20/20. The final PCK verifies the six-character visit and original campaign. Publication provenance is recorded in the release receipt. Preserve the WebGL 2 visual verification limitation and existing shutdown warnings.

Do not advance to Phase 2, merge, activate payments or claim native/store readiness. Next: verify live rendered selector/combat, durable browser reload and actual phone controls, then obtain the Phase 1 review. Existing source/art/draft-PR publication authorization persists; do not request it again.

---

# 整合進度　訓練手記

## 2026-12-03 · 手機商業化 Phase 1 提案，尚未實作

擁有人新增六角色、選擇性廣告、IAP 及 Capacitor 四階段方向，並明確要求「先檢查並提出 Phase 1 確切改檔，再寫程式」。本輪已核對三職、六章、v11 存檔、角色／裝備耦合、續玩與平台空介面。[完整提案與 24 項待辦](../requests/20261203-INT-mobile-phase1-plan.md)。上輪 27 項不重算。

計畫分支 `codex/mobile-phase1-plan` 接續已核對遠端的 #51 head `2aaf7ec00f712174d542e7f655f4b4b1358cad4e`。本輪只改提案及兩份交接文件；沒有遊戲程式、SDK、存檔格式或網站變更，也沒有新增遊戲驗證／畫面。公開版本仍是 v27。下一步請擁有人確認 Phase 1 的六角色／舊檔保留三職／每日共享一次試玩設計，之後實作並交付本階段驗證，再確認是否進 Phase 2。

## 2026-12-03 · 營地手藝與軍械工坊

[草稿 #51](https://github.com/QuantumPrediction/DoggyKnight/pull/51) 的 `codex/knight-craft-pass` 接續 #50 的 `b37be37cac62076b5ec634d8ab0c4e794babe0c2`。完成 27 項正式改動：三款活動道具、數字計時／星級目標／暫停、鍵盤與模擬手把操作、結算人物排位，以及工坊貨架、焦點、確認與扣款收據。[逐項清單](../validation/knight-craft-pass/README.md)

完整回歸 **1,131/1,131**；網頁 **20/20**。新舊出貨檔 **30/30** 正式營地結果相同，另 **6/6** 出貨檔視窗輸入／安全區檢查。14 場景、六章 36 關重新載入。[證據](../validation/knight-craft-pass/checks.json)

沒有新版原生截圖：X11 顯示 socket 建立失敗；瀏覽器缺 WebGL 2，稍後連線逾時。已檢視新原稿，遊戲合成畫面仍待實機；網頁明示原有截圖屬前版。退出資源警告保留。下一步在可渲染環境重播六組活動，補拍畫面並試用實體手把的工坊流程。Windows 包未更新。公開網站 v27 已部署，出貨來源 `bced546be7b78c28fdfdb4ead5cf98af365bb4b7`，已驗證程式提交 `b39f9a95fdffacd41b6612998e2386231c30ef1a`。[發佈紀錄](../validation/knight-craft-pass/release.json)。

## Previous checkpoint

## 本輪　戰鬥暫停、圖鑑、試煉與歸途

2026-12-03 香港。[草稿 #50](https://github.com/QuantumPrediction/DoggyKnight/pull/50) 疊在 #49 的 `fe4fa1da1603e55fa3f637e5178fda3f21b927b1`。實作 `463d4a40acff79d135303ce49047f06e207a24f0`，tree `643156f8101ab108e214efe7d6317e59460ef991`。公開試玩 v25 來源 `f3e96a6c5cb034d98b6270f355bf28468f7fde6c`。28 項改動分布在暫停、敵招、出征、無盡、六章圖鑑和片尾。三項設定有六種手繪開關；可靜音學兩種敵招，按返回會回到暫停；難度列出本章星數、敵人和通關回報，取消選職後工坊保留原職業；結尾加入阿瓦隆歸途及可停讀的完整授權。[試玩三職無盡](https://doggy-knight-playtest.quantumprediction.chatgpt.site/trials/) · [28 項及對照實拍](../validation/knight-chronicle/README.md)

兩個原生直向尺寸實測。無盡戰場最佳紀錄與磁碟相符由 38/58 升至 58/58，58 個波次的物理幀、12 份倒下戰報及 12 份存檔指紋與 v24 相同。72 頁圖鑑的首波肖像由 110/132 補齊至 132/132。六個暫停按鈕在每個尺寸各 24 個時點保持原位。三職短訪均保留既有第六章法師存檔。完整回歸 1,114/1,114，網頁 20/20，出貨網頁導覽 10/10；退出資源警告保留。[完整日誌與版本](../validation/knight-chronicle/checks.json)

下一個獨立可量度的畫面是「叫醒騎士」三個背景頭像與結算分數卡。目標玩家 0 人，真機、實體手把、聆聽和獨立品質評核仍待驗。暫評 6–6.5/10。

## 上輪　從麥田清點戰利品到回營

2026-12-02 香港。[草稿 #49](https://github.com/QuantumPrediction/DoggyKnight/pull/49) 的 `codex/campaign-fieldbook` 接續草稿 #48 的 `01e4bce7909bcb1a639f472a93fd0e9a051856e8`。正式程式與資源提交 `809540c80eda43bc0a7b8e36d57841913a71b12b`，網站 v24 來源 `24553726f18a14aa52e59dcff9eeb14eef8a549f`。本輪 31 項包括勝利收據和實得掉落、技能等級和進化、事件活力、營地下一站、重試零食、選職焦點及序章逐頁。新增六枚 GPT Image 插畫與三職業共用的正式麥田試行。三次短訪前後既有法師存檔 779 bytes 逐位元組相同。[31 項清單與對照](../validation/campaign-fieldbook/README.md) · [選職試玩及五張原生實拍](https://doggy-knight-playtest.quantumprediction.chatgpt.site/fieldbook/)

Linux/X11 360×640 及 390×844 模擬瀏海。八次實際結算與基準的完整戰報、存檔全相同；24 次入營出發及六次活動返營正確；112 個事件效果與正式套用相同。十二組倒下與重試操作保持相同結果和錢包。完整回歸 1,107/1,107、網頁 19/19，另一次並行渲染下三個計時斷言失敗。長視窗需滑動一次才可看完戰報，原生退出仍有警告。[來源與兩輪日誌](../validation/campaign-fieldbook/checks.json)

下一個介面工作包是暫停選單三組開關的圖示區分；文字已有開、關，三組仍各自共用同一圖格。真人 0 位，手機、Windows、實體手把、聆聽及外部評審仍待實驗，暫評 6–6.5/10。


2026-12-01 香港。分支 `codex/illustrated-training-manual` 疊在[草稿 #47](https://github.com/QuantumPrediction/DoggyKnight/pull/47)。標題與正式營地共用五項能力插畫、等級刻度、差額和實際花費。結帳寫入中斷時保住原有零食，重試只升一次。

四個入口／尺寸組合各十份測試存檔。方向與 Tab 的 128 個觀察均能留在手記內，20 組正常交易與 v22 一致。保留首版文字重合、舊版誤開圖鑑、拒寫後帳本不同及成功提示蓋字的案例。下一輪優先首章過關卡的零食所得，八次入帳都正確但卡片沒有列出。目標玩家 0 人，實機與外部評審待補。[試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?visit=training) · [驗證紀錄](../validation/training-manual/README.md)

公開 v23 的全套測試 1,082/1,082、網頁 18/18。Linux 兩個尺寸逐幀覆核，最終 260/260 幀的餘額與磁碟一致，徽章外無變動；50e612c 候選仍有梅林星光越界，已保存。離場資源警告仍在。[發佈與原生畫面指紋](../validation/training-manual/checks.json)

## 上輪　營地小遊戲

2026-12-01 香港。[草稿 #47](https://github.com/QuantumPrediction/DoggyKnight/pull/47) 接續[草稿 #46](https://github.com/QuantumPrediction/DoggyKnight/pull/46) 的 `69fba46119b2f3cbed07c9a0611af6f1957f0ded`。王室卷軸、叫醒騎士和跳跳魚各有專屬插畫，成績卡顯示實際獎勵或滿值提示。返回鍵於卡片淡入期間固定，離開時焦點回到原營地遊戲。三個短訪入口使用正式遊戲，獨立進度留在記憶體。[三款試玩和原生實拍](https://doggy-knight-playtest.quantumprediction.chatgpt.site/camp/#pastimes)

Linux 原生兩種尺寸合計 30 組得分、評級與入帳全數吻合，6 張遊玩畫面逐檔一致。成功返回由 6/30 提升至 30/30，超框由 16/30 降至 0。連看 606 幀，魚局堆魚、碗與角色在兩個尺寸均清出卡片；節拍場背景三位騎士頭部位置仍被成績卡遮住。全套 1,079/1,079、網頁 17/17，退出仍有資源警告。最終 v22 網站來源為 `d42cadb04fc8adf07159a12f9017b44355548798`。操作 v21 接魚時發現回營按鈕誤寫王室卷軸，修正翻譯鍵匯出後，六章十二處營地的入場及回營名稱由 6/12 提升至 12/12。公開網站完成引擎編譯和六章檔案校驗；缺少 WebGL 2 時可用備援按鈕打開三張 360×640 實拍。[對照、失敗候選與指紋](../validation/camp-keepsakes/README.md)

按正式入口清點 14 個主要畫面及六章 36 關。下一輪優先永久訓練。營地可用鍵盤開窗，但五項升級和返回都不能取得焦點；從標題開訓練，按 Tab、Enter 可誤開後方的旅途圖鑑。既有價錢和加成可對帳。目標玩家 0 人；手機、手把、Windows、聆聽、長局與市場驗收待補，暫評 6–6.5/10。[跨畫面清點與四例訓練覆測](../validation/camp-keepsakes/surface-audit.md)

## 上輪　塔頂施法提示

2026-12-01 香港。`codex/morgana-spell-signs` 接續[草稿 #45](https://github.com/QuantumPrediction/DoggyKnight/pull/45) 的 `d40b71cc55f90d820859328180298cbfe047c2e1`。正式 3-6 摩根娜的「鏡像・一擊打散」「月光・避開扇面」跟隨實際決定的下一招，圖章和文字排在頭目名稱旁。逐階情況下兩者都較招式專屬地面圖形早 72 個物理幀。黑騎士仍有自己的轉階橫幅，摩根娜入場的共用提示仍可能短暫遮住角色。[觀看兩段正式實錄](https://doggy-knight-playtest.quantumprediction.chatgpt.site/chapters/?chapter=3&room=6#spells)

兩種尺寸、八組實戰配對共 2,910 幀，出貨資料的座標、招式、預警與傷害一致。保留最初中文字框超高、選牌介面誤留在戰場前的失敗樣本，已修正並重錄。全套遊戲 1,076/1,076、專項 4/4、網頁 16/16，離場資源警告仍在。下輪先改三種營地小遊戲無法用鍵盤或模擬手把離開結算，以及返回後失焦。目標玩家 0 人；實體手機、手把、Windows、聆聽、長局和市場待測，暫評 6–6.5/10。[對照、指紋及重跑方式](../validation/morgana-spells/README.md)

[草稿 #46](https://github.com/QuantumPrediction/DoggyKnight/pull/46) 的實作提交為 `338b8611424e20bf7994333195962a5a5eaed0bd`，tree `b306537c01bc7ac6426cfc684037d864d38079b1`。公開試玩 v20 的網站來源為 `1f018dc79303d61b5884188f2acb131a7bdfb2b3`。兩段 360×640 實錄均在正式網站播放，引擎編譯與六章資料校驗通過。此 Chromium 缺少 WebGL 2，替代按鈕已實際開到第一關圖鑑。

## 上輪　六章旅途圖鑑

2026-12-01 香港。從[草稿 #44](https://github.com/QuantumPrediction/DoggyKnight/pull/44) 的 `5bfc23adcd7de1d8e23b8bd124c62e4de2eca786` 接續。六章三十六關共用正式章名、關名和一般首波名冊。六枚原創章徽、六個可點地景縮圖及整幅直向插畫已接到玩家可開啟的圖鑑。瀏覽鎖定章保留出征及存檔狀態，按系統返回會先收起圖鑑。

完整 Godot 1,072/1,072、網頁 15/15。用四種存檔、兩個尺寸比對 288 次翻關、48 個出征選擇、8 次正式進場；控制的 8 次返回均誤開退出確認，出貨檔 8 次均正確。獨立入口另測空白與既有存檔。下輪先比較 3-6 摩根娜分身和旋轉月光的轉階提示。尚無目標玩家，手機、手把、Windows、聆聽、長局及市場待測，暫評 6–6.5/10。[實拍、配對紀錄與未解問題](../validation/chapter-journal/README.md)

公開試玩 v19 的網站來源為 `a01d41259eb2e19196a428c319afb99ffd9c9323`。正式網站逐頁操作六章 36 關，每頁圖片均完成解碼，公開引擎與資料校驗通過。這台 Chromium 回報缺 WebGL 2，實際按下替代按鈕即可翻到第一關。GitHub 自動審批拒絕公開不可檢視的壓縮原始紀錄，倉庫保留明文比對、失敗樣本及指紋。[從雙龍之巢翻圖鑑](https://doggy-knight-playtest.quantumprediction.chatgpt.site/chapters/?chapter=5&room=6)

## 上輪　營火同伴

2026-12-01 香港。從[草稿 #43](https://github.com/QuantumPrediction/DoggyKnight/pull/43) 的 `88bc2b8a75dc13d3be4d4138b2be17917cf31a62` 接續。六章十二個營地的「同伴」已接到場景內的人物。名冊有七位的原創肖像，崔斯坦彈琴，摩根娜施法；台詞及冷卻沿用場內人物。第四章的獨立短訪可直接玩，離開後可以開始一般冒險。[營地短訪](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?visit=camp) · [遊戲實拍](https://doggy-knight-playtest.quantumprediction.chatgpt.site/camp/)

首個準備發佈的 PCK 漏掉三位訪客共十一句台詞。改用具名翻譯鍵陣列後，最終匯出檔核對全部十一句，手動操作也能連續讀到崔斯坦兩句不同回應。兩個直向尺寸共 24 對營地，控制及出貨檔的 78 次人物與台詞、動作均相同。完整 Godot 1,070/1,070、營地 64/64、網頁 14/14。中間版一次 SIGSEGV 及離場警告已留存，全解析度 GPT Image 原稿的 GitHub 上傳被拒，原稿留在本地。[驗證、未通過的候選與原始堆疊](../validation/camp-company/README.md)

下一輪先處理章名。全解鎖後選第一至五章，標題副標仍寫第六章，圖鑑 36 頁中有 24 頁章名與主線不一致。另保留三種小遊戲結算的按鍵及滿狀態獎勵文字。目標玩家 0 人，實體手機、手把、Windows、聆聽、長局及市場證據仍缺，整體暫評 6–6.5/10。[逐頁核對](../validation/camp-company/chapter-audit.json)

[草稿 #44](https://github.com/QuantumPrediction/DoggyKnight/pull/44) 的受測提交為 `9281c09111da5f41acf398286ee82211656fe4cb`，tree `c1d1a43a1e730799a0015e6bf4218246119640f9`。公開試玩 v18 的網站來源為 `273e6a9ec7522b2422108721b5fce024ac8dfea1`。營地頁四張 360×640 圖片均已解碼，公開引擎編譯及六章資料校驗通過；此 Chromium 缺 WebGL 2，已實際點按「看營地實拍」回到相簿。

## 上輪　無盡試煉戰績

2026-12-01 香港。`codex/endless-trial-record` 以[草稿 #42](https://github.com/QuantumPrediction/DoggyKnight/pull/42) 的 `507518dbe882a26c7ca6af5123e5b2d363226c81` 為起點。試煉倒下時，金毛徽章旁顯示本輪已清波數、個人最佳及距離。先前最佳 41 波時，本局 43 波即顯示突破 2 波；復活再清一波顯示突破 3 波。[試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [戰績實拍](https://doggy-knight-playtest.quantumprediction.chatgpt.site/trials/) · [測試條件](../validation/endless-record/README.md)

下輪優先接通六章十二個營地的「同伴」入口，依在場角色提供已有互動。之後處理三種小遊戲結算無法用 Enter／模擬手把 A 離開的問題，需驗證觸控、鍵盤和真正手把。真人、實體手機、獨立複核及市場證據仍待補，暫評 6–6.5/10。[額外介面覆測](../validation/endless-record/surfaces.md)

九個狀態、兩個尺寸共 18 對原生畫面，兩個故事控制逐像素相同。完整 Godot 1,067/1,067、無盡流程 8/8、結算 22/22、網頁 13/13。保留兩次失敗候選及離場警告。[建置及實拍指紋](../validation/endless-record/checks.json)

[草稿 #43](https://github.com/QuantumPrediction/DoggyKnight/pull/43) 的公開實作為 `e2c8b5c418d9986e69e23d854f30f73ea00ae8fa`，完整 tree `969da9a6e7cee77686c9946c14305044e6b4982e`。試玩 v17 的網站來源為 `feff3fb4cd68c5fe52f7cc51ffd3c682ec5ae602`。公開戰績頁五張 360×640 圖片均已解碼，引擎編譯及六章檔案校驗通過。本次 Chromium 缺少 WebGL 2，遊戲畫面取自 Linux 原生實跑。

## 上輪　軍械工坊雙人試穿

從[草稿 #41](https://github.com/QuantumPrediction/DoggyKnight/pull/41) 的 `91095ce46c1471708d05c50d061ae2bf71da1765` 接續。工坊左邊穿身上裝備、右邊試穿買入／持有／下一鍛／滿鍛等級。數值及特效跟隨實際試穿版本。首輪 360×640 的三職已持有史詩狀態都有裁切，已改用短橫額及並排操作。兩個尺寸共 60 對原生畫面、78 個雙人展示均完整；指定等級數值錯置由 46 次降至 0 次。預覽滿鍛後買入只得 Lv.1。[網頁試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [三職實拍](https://doggy-knight-playtest.quantumprediction.chatgpt.site/armory/) · [紀錄及重跑](../validation/fitting-room/README.md)

[草稿 #42](https://github.com/QuantumPrediction/DoggyKnight/pull/42) 的實作提交 `3954870f8103a083d454ee0f02b5bfde9f3bb0c7`，完整 tree `df02cc2a29a9bb602085576b6de2c3cbbb98b03b`。公開試玩 v16 網站來源 `7c6fc590993fa2d3a137f34d21383b4c403cb23d`。公開 Chromium 實點三職新舊版本，六張照片均解碼；引擎編譯及六章檔案指紋通過。該環境缺少 WebGL 2。

全套遊戲 1,063/1,063、裝備專項 57/57、網頁 12/12。封包另核對六章 36 關與 24 層音樂。遊戲全套離場仍報資源及 RID 警告。[建置指紋](../validation/fitting-room/checks.json)

下輪先將無盡模式已有的本輪波數、最佳成績及破紀錄狀態接到倒下頁。之後依序處理營地同伴按鈕與選章地標。真人試玩、Windows／手機／手把及聆聽驗收仍待進行，暫評 6–6.5/10。[十四個正式場景及動態介面盤點](../validation/fitting-room/surfaces.md)

## 上輪　三職必殺技

2026-11-30 香港。以[草稿 #40](https://github.com/QuantumPrediction/DoggyKnight/pull/40) 的 `085e6ba4cce580be125ef2688136fce91559d957` 為對照，完成騎士金弧、法師落星、弓手五箭的正式演出。就緒按鈕各有職業紋章，完整招式名在戰場上方展開，連擊出現時仍留在原位。[網頁試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [三職原速實錄](https://doggy-knight-playtest.quantumprediction.chatgpt.site/ultimates/)

三職 276 幀戰鬥軌跡、經驗珠散落與收取均與對照吻合。舊版角色附近在出招一幀測得的箭線像素皆為 0，現為 74／62／52。原速影片共 21 個比對時點逐像素一致。全套 1,062/1,062，網頁 11/11。保留首版 71／64 幀經驗珠差異、弓手初次 X11 警告與全套退出時的資源訊息。[逐幀與失敗記錄](../validation/ultimate-art/README.md) · [畫面巡查](../validation/ultimate-art/surfaces.md)

[草稿 #41](https://github.com/QuantumPrediction/DoggyKnight/pull/41) 的公開實作為 `d1b3a7c32f737523e0299a5b3b4a93d5f3fa897a`，受測 tree `5826722361dd504a045b31c2cc0fc600fa976874`。公開 v15 的網站來源為 `3d847aa875c0c552028c8355259802ef5fb082af`。三段影片都在公開頁播至 2.05 秒結尾。引擎編譯和六章封包驗證均通過；本次雲端 Chromium 缺少 WebGL 2，戰鬥畫面由 Linux 原生遊戲核對。[發佈檢查](../validation/ultimate-art/checks.json)

下輪可比較工坊「身上」與「試穿」的武器輪廓；手機需另錄未經提示首次施放、第一個看漏的警示及幀時間。目標玩家 0，暫評 6–6.5/10。

## 上輪　首章兩種敵方起手聲

2026-11-30 香港。`codex/committed-attack-audio` 接續[草稿 #39](https://github.com/QuantumPrediction/DoggyKnight/pull/39) 的 `efc3d34896c022e86fe027367204874c75aa269e`。貼近角色的揮棒起手和箭線鎖定，各有一種原創短音。可在暫停選單點選動作重聽。首章 seed19 兩路共 15,989 個觀測幀與原版吻合，新錄得 201 次近戰、33 次弓兵聲音啟播。神射通過 1-4，後續到模擬時限。遊騎保留三次倒下。[網頁試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [聲音及動作](https://doggy-knight-playtest.quantumprediction.chatgpt.site/music/#combat) · [逐招、混音與畫面](../validation/attack-sounds/README.md)

[草稿 #40](https://github.com/QuantumPrediction/DoggyKnight/pull/40) 的受測提交為 `01bcce97ede95810df82a5e746a6cfb0686d2b9c`，tree `bc8dc736c6ddb3283c7630cb650fec586050e335`。公開試玩 v14 的網站來源為 `616ee9fdba9ab34b7cfc2676695dd6d1dfff677a`。遊戲 1,059/1,059、網頁 10/10。Chromium 在公開頁將兩個短音播至結尾，亦通過引擎編譯與六章資料核對。此瀏覽器缺少 WebGL 2；暫停選單以 Linux 原生畫面及指標操作驗證。[測試、首輪失敗及公開結果](../validation/attack-sounds/checks.json)

下輪在手機喇叭及耳機做首輪無提示觀察，記首次聽漏或混淆的音、反應和裝置。一秒七聲的遊騎 t11206–11265 留作之後重聽。配樂最密處的首 50 毫秒，木棒與弓聲都可能低於配樂。目標玩家與實際聆聽評審 0，暫評 6–6.5/10。

## 上輪　六章配樂與升級卡

2026-11-30 香港。`codex/chapter-scores-and-upgrade-cards` 接續 [#38](https://github.com/QuantumPrediction/DoggyKnight/pull/38) 的 `04da56b0eed2b94a520d2576162c96c0aa25af85`。六章各有一首探索曲、一首頭目曲，各配同長戰況聲部。十二首共約 13 分 55 秒，試聽頁可直接播放整首。舊音訊原樣對照，主奏與戰況層落後 56–92 毫秒的起播從 3/48 次降至 0/48 次，新配樂 12 次起播亦未錄得逾 2 毫秒偏移。24 條 Ogg 重建後逐檔相同，Web 封裝內音訊封包逐一吻合。[六章試聽](https://doggy-knight-playtest.quantumprediction.chatgpt.site/music/) · [曲目、驗證與原始失敗](../validation/chapter-score/README.md)

[草稿 #39](https://github.com/QuantumPrediction/DoggyKnight/pull/39) 已公開。受測程式提交 `c0b118b50b2b1522f4a091f250f43e38fe8a4613`，tree `9ab1e89db779d624656201c76d6045011a080011`。公開試玩 v13 的網站來源為 `b481dfba644359e1112c7e02706373463c0f7863`。遊戲回歸 1,048/1,048，網頁測試 9/9。Chromium 逐首點播，十二首都推進至少八秒，公開引擎及六章資料檢查亦通過。首次逾時及翻譯鍵修正前的失敗已留存。[網頁檔案與逐曲驗證](../validation/chapter-score/web-validation.json)

法師「握手」依實際命中數顯示 4、3、2 下及雙倍傷害。梅林額外一級及上限同樣反映在卡面。彗星印的兩項連攜各自一行，八項升級卡專測通過。[360×640 畫面](../validation/chapter-score/mage-upgrade-cards.png)

下一輪請在手機喇叭及耳機記錄高戰況配樂下，玩家第一次聽漏哪個敵方警示、所在章節及時間。目標玩家和聆聽評審仍 0，暫評 6–6.5/10。

## 上輪　首章實玩與復活護陣


2026-11-30 香港。分支 `codex/revive-combat-controls` 接續[草稿 #37](https://github.com/QuantumPrediction/DoggyKnight/pull/37) 的 `1b00f40f88bfe50b9eba548f03b9a885cf467563`。用空存檔選普通法師、連咒和借盾，在 Linux 360×640 以鍵盤和指標玩到第一章完。六關結算依次為 0:44、0:52、1:02、1:06、1:11、0:38，共 13/18 星。1-4 和 1-5 各倒下一次，各花 39 和 47 個遊戲零食復活。1-4 戰報實際列出風刃連雷 7 次、落星引雷 4 次、風刃落星 1 次。[逐關成績、原圖指紋與來源](../validation/chapter-one-hands-on/checks.json) · [交叉火線](../validation/chapter-one-hands-on/frames/mage-encirclement-crossfire.png) · [連攜戰報](../validation/chapter-one-hands-on/frames/04-encirclement-result.png)

**本輪修正。** 在這兩關，復活後護陣觸控鈕和戰術提示消失，1-4 用 Q 仍能發動。兩個控制項在收到失敗事件後一直沿用「已結束」狀態。現在由正式流程確認復活後才重新取得角色與盾犬狀態。兩項新增回歸在原版失敗，候選專項 8/8、全套 1,046/1,046。神射重測從既有 seed19 存檔出發，1-4 通過且沒有倒下；在 1-5 倒下後花 47 零食，用指標點原位置 (225, 548)，盾犬回應，並顯示「受保護 2.7s」。測試也覆蓋同一觸控矩形、無同伴的關卡，以及勝利後繼續隱藏。保留退出資源警告。[舊版兩項失敗](../validation/chapter-one-hands-on/baseline-guard.txt) · [候選專項](../validation/chapter-one-hands-on/candidate-guard.txt) · [法師復活](../validation/chapter-one-hands-on/frames/mage-ravens-revived.png) · [神射復活](../validation/chapter-one-hands-on/frames/archer-ravens-revived.png) · [點盾後](../validation/chapter-one-hands-on/frames/archer-ravens-click-guard.png)

**待改進的玩家體驗**

- 選牌。「握手」Lv2、Lv3 都寫「每第 4 下攻擊雙倍傷害」。正式規則按打中次數算，一至三級分別每 4、3、2 下觸發。彗星印已有兩個搭配時，最後一個「星」溢出卡邊。下一輪先讓每張牌寫清本次升級的差額，再用兩個搭配、三級把戲、同一畫幅驗收。[二級](../validation/chapter-one-hands-on/frames/handshake-rank-2.png) · [三級與溢字](../validation/chapter-one-hands-on/frames/handshake-rank-3-and-comet.png)
- 工坊。在營地花 100 金幣買林地皮甲並裝備。買前比較 Lv1 和 Lv5 的法師，人物變化集中在肩胸的 40×40 像素範圍，兩次下方都寫「活力 75 → 80」。外觀確實換級，購買比較沿用當前入手等級。下一輪可分清「買入 Lv1」和「鍛至 Lv5」，並把滿級輪廓帶進戰鬥。用相同姿勢、相同鏡頭及移動中盲辨驗收。[Lv1](../validation/chapter-one-hands-on/frames/jacket-rank-1.png) · [Lv5](../validation/chapter-one-hands-on/frames/jacket-rank-5.png)
- 演出與遭遇。法師「星落術」沿用劍形按鈕，切入橫幅把名稱斷成兩行。第一版可用落星或杖首圖示，完整排出術名，重複施放時觀察敵方預警可見性。1-4 的交叉箭線已會迫使人移動；首兩關的開放場地較相近，可以先試一個麥田缺口配合烏鴉進場，觀察玩家是否改走另一條路。[必殺橫幅](../validation/chapter-one-hands-on/frames/mage-starfall-banner.png) · [黑騎士預警](../validation/chapter-one-hands-on/frames/mage-boss-guard.png)
- 開場與重試。略過序章後，1-1 拔劍對話另有一次略過。可先讓玩家走近劍、停步打出第一發，再續看繪本。黑騎士倒下只剩空盔甲的揭曉值得保留。戰報顯示受傷星的上限，已有的 `damage_taken` 可用來解釋差幾點。原始遊玩日誌在兩次復活後通關均記 −1 秒；本輪用六張結算原圖核對，後續分析復活時長前應單獨處理日誌。[原始日誌](../validation/chapter-one-hands-on/mage-playlog.jsonl) · [結局揭曉](../validation/chapter-one-hands-on/frames/mage-boss-story.png)

公開 v11 的引擎及遊戲檔案檢查成功，本輪雲端 Chromium 缺 WebGL 2。上述操作為維護者代理實玩。神射重測和法師流程的職業與輸入不同。目標玩家 0，實體手機、聆聽、留存及獨立評審待驗，維持暫評 6–6.5/10。既有 6–8 人無提示方案仍可接續。

## 前輪　實戰連攜印記與過關戰報

[草稿 #37](https://github.com/QuantumPrediction/DoggyKnight/pull/37) 疊在 #36。公開實作 `7e097c6094aef82c36988ccdb8617d471f4153e9` 與本地受測提交 `06b5d50a65e624444671720dd657fb009469ee0c` 共用 tree `e1a83193f8d30d5ce236eca296d4690c5659afd7`。同一公開試玩網址已更新至 v11，公開頁面重新載入驗證通過。

2026-11-27 香港。分支 `codex/technique-field-guide` 接續草稿 #36 的 `bc73d06d965cadd49f552ec6f53c50cc1a271629`。追加攻擊實際扣血才顯示對應印記及計入本關戰報。首章 1-4 同一幀的戰報顯示風刃連雷 5 次、落星引雷 7 次、風刃落星 2 次。戰技卡在戰報上有了與升級時相同的插畫，星章恢復正方形。

戰技與結算 14/14，全套 1,044/1,044。兩路各通六章 36 關，法師 152 次連攜、弓手 48 次；兩個完成存檔與 #36 的雜湊一致。已保存普通一擊、三種追加效果及結算的五組真實 Linux 前後畫面，首次拉長的星章與執行失敗也已記錄。雲端 Chromium 可驗證網頁引擎與資料；該環境缺少 WebGL 2。下一步觀察無提示玩家在近身閃光中首次看懂哪一種連攜，以及是否據此選下一張牌。目標玩家仍 0，實體手機、聆聽、留存與外部評核待驗，暫評 6–6.5/10。[戰報、逐幀及限制](../validation/technique-confirmation/README.md)

## 上輪　選角、穿戴與攻擊連攜

[草稿 #36](https://github.com/QuantumPrediction/DoggyKnight/pull/36)。正式實作 `ef073bec982e5f064994ac6c0ee170ea9cbba0a7`、本地受測提交 `3b31f548ca8b811212cc22820e8da7f88ba7e041` 共用 tree `fa91807a082da3812be811ec70190633812a9715`。

2026-11-27 香港。以 #35 的 `b5887097e9e193e8198a814d739ff5a3a8fc2b68` 開出 `codex/illustrated-armory-combinations`。首章兩個額外敵波已標明為敵人；三職各有打法插畫。商店可預覽自身、試穿與最高級外觀，戰場根據真正穿戴的武器與護甲獨立作畫。Lv4 與 Lv8 另添本章佩章。擁有人已確認移除標題「製作名單」，六章終幕及片尾保留。

三種戰技三級可疊，三對有不同實際命中行為。全套 1,039/1,039、裝備 56/56、戰技 9/9、選角 10/10 通過。法師與弓箭手空存檔各通 36 關、零倒下，重啟完成存檔相符。已保存 108 張穿戴畫面的指紋、實際截圖和初版失敗；兩店首屏均能點三件商品。公開網頁試玩 v10 已上線。雲端瀏覽器通過引擎與遊戲資料檢查，缺少 WebGL 2；真正戰鬥取自 Linux 原生。下一項驗收是由目標玩家在手機小畫面辨認穿戴及主動選出第一組連攜，記錄首次看不清的時點。真人仍零、暫評 6–6.5/10。[畫面與重跑](../validation/illustrated-armory/README.md) · [公開試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/)

## 先前的六章冒險


[草稿 #35](https://github.com/QuantumPrediction/DoggyKnight/pull/35) · 網頁 v9 已公開上線。公開實作 `ed50d7dff44b9a414d3e88c0abe03e3d7f4919c8` 與本地受測提交共用 tree `f8a0c2b883a8eea7539913803c3933759e133498`。

2026-11-27（香港）。從 #34 的 `de04fd387e36f946f28f0f1f6bc6bc6e60710564` 分出 `codex/six-episode-campaign`。六章原有 36 關的開場、營地、頭目和收尾已連成完整旅程。玩家可在章末出發或休息，下次開啟接在已領獎的位置。6-6 之後可看湖畔圓桌繪本和名單。第四至六章補上船上、火山口和影營的在地抉擇。

法師 seed 7、弓手 seed 19 各從空存檔完成 36 關、12 營地、7 名頭目並重啟讀檔，兩路皆零倒下。#34 在相同直向條件分別卡在 4-6、2-6，新版 72 個前進操作及 12 個章末次要操作整塊均可點。首輪 1,014 項有四個舊預期／資料匯入不符，最終 1,014/1,014，0 broken。Web 資料及正式 PCK 已核對，Linux 原生另存 11 個 360×640 真實畫面。[直接試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [證據、失敗樣本與重跑](../validation/six-episode-campaign/README.md)

下一輪觀察真正玩家會否自然找到跨章和回來繼續的操作，並在支援 WebGL 2 的實際手機上記錄長局幀時間與首次看不清的時點。目標玩家仍 0 人，暫評 6–6.5/10。原生退出警告和歷史崩潰仍待獨立追蹤。

## 上輪　首關借盾試箭

[草稿 #34](https://github.com/QuantumPrediction/DoggyKnight/pull/34) 疊在 #33。公開實作 `217083ae126e9e401f69535a41e77910a801c4e0` 與本地驗證快照 `25bffa55e6338078e85908fd09acba40534ebf7f` 具有同一完整 tree `820d2df679c3d2029242f7f5d9da00ce571aa97e`。

以 #33 `53b07837d21c4cd7f0178992f73779092e49389c` 為控制。1-1 第一波後可在原有的路線卡勾選「借盾試箭」，第二波便有盾犬之影助戰。兩名稻草人護前排，一名既有弓手在後排，一換一、總數照舊，弓手的基礎經驗多 1。玩家可選任一職業路線、提早清敵或不使用盾。1-2 沒有盾影，1-3 照原故事會合。另加 GPT Image 的爪印小盾牌，點選、鍵盤焦點和瀏海版面均有對照。[美術來源](../validation/first-shield/art.json)

- 全新普通存檔的三職兩種子，原回應政策由 1-3 的 131.62–148.52 秒縮至 1-1 的 29.87–34.27 秒首次普通反擊命中，6/6。五場先擋箭，一場先實際減傷。不按盾的六場無反擊。前兩個出場次序在同一政策只錄得 2/6、3/6，均保留。[逐場紀錄、時鐘與成對畫面](../validation/first-shield/README.md)
- 第二條職業路線另測 seed 31，三職一般與援軍六場都在 1-1 命中反擊、完成 1-3。略過挑戰的 24 組、54 次歷史結算遊戲欄位相符，兩個三倒戰報保留。完整回歸 1,009/1,009，網頁測試 7/7。[另一條路線](../validation/first-shield/other-routes.tsv) · [回歸與發布指紋](../validation/first-shield/release-checks.json)
- 原生測量曾有兩次 SIGSEGV，中斷當次無完整戰報。原始位移、引擎 SHA-256、缺少 GNU build ID 及串行重跑另存，根因待查。最終弓手攔箭幀同時有必殺橫幅跨過場中央。下次無提示觀察先記玩家是否注意到借盾、如何描述第一次格擋、能否趁蓄力再命中。[原生堆疊](../validation/first-shield/engine/README.md) · [攔箭原圖](../validation/first-shield/frames/03-block-arrow.png)

網頁試玩第 8 版已在原網址更新。公開檔案檢查成功編譯引擎、核對六章資料。戰鬥實證來自 360×640 Linux 原生畫面；本輪雲端瀏覽器缺 WebGL 2。真人目標玩家 0，手機、Windows、手把、聆聽與留存未驗；暫評維持 6–6.5/10。[開啟試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/)

## 前輪　首戰輕推走位與停步出招

[草稿 #33](https://github.com/QuantumPrediction/DoggyKnight/pull/33) 疊在 #32 的 `5ac568a2f118deb07730f50fd68a0c2fd7a1f3a9`。公開實作 `2a30dba1952b3dbf798e05ab0f8df18adabdf223` 和本地 `f101cd5e38829b495ebdb5deb10a72057195dc3a` 共用 tree `2db511a28953e33e8e39d417d38793cb49ef8169`。浮動搖桿現在可用力幅調整步速，四秒內還未出手的首關提示安靜淡出。暫停會凍結教學。保留原有滿幅速度、已學翻滾的 18 個保護幀與護陣按鈕。輕推翻滾的移動距離較短。

同機舊版 1,001/1,001，定稿 1,004/1,004，網頁 7/7。三職同一手勢在射程邊緣停步再擊由 0/3 變成 3/3。每版各兩次、3,291 幀可重現，鎖定的 1,665 幀全欄一致。全速一般 31/43、援軍 7/19 的 24 組共 54 份逐次戰報玩法欄位符合 #32。保留兩個謹慎弓手三倒及離場警告。首次回歸的護陣測試仍要求九單位拖距全速而失敗，已改測實際半速，持續核對警示熱區、原拖動與按鈕位置。[逐次結果、逐幀指紋與操作取捨](../validation/touch-precision/README.md)

公開試玩第 7 版的網站來源為 `c3913b71e6db3174372d2ff9dd3e6caeeccaec5b`，全站檔案共 65,876,003 bytes。公開 HTTPS 已編譯引擎並核對六章資料。兩份壓縮逐幀檔的公開建立被自動審批拒絕，理由是無法檢查二進位內容。完整逐幀檔留在本地，草稿提供可閱讀的每次結果、指紋和重現方式。[公開試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/)

下一輪量新檔至首次自然護陣機會。11 個完成兩關的一般 bot 光戰鬥中位已用 104.85 秒，另 1 個三倒。實際操作 Linux 360×640 的弓手可以在完全未走位時先造成傷害。停步提示亦蓋到部分戰術面板，要記錄玩家第一個看不清的時點。目標玩家 0 人，手機效能、留存、銷售、獨立複核均未驗證，維持 6–6.5/10。[24 項品質與競品差距](../QUALITY_9_ROADMAP_ZH.md)

## 前輪　黃金騎士的轉身與收步

[草稿 #32](https://github.com/QuantumPrediction/DoggyKnight/pull/32) 疊在 #31。公開實作 `19f2f7ba6441cb273e88fba38311335393e5f517` 與本地受測提交 `dddfb1a329152253d948a227862d9f4665f1a8d6` 共用 tree `a4a564f494ee133366704d774aeee9110c12f420`。公開試玩第 6 版網站來源為 `36a0a0c6076273f045d76c1e9727a9772077c85d`，共 65,877,538 bytes。兩個全新 Chromium 設定均在首次取檔失敗後自動恢復到標題。七項網頁測試通過。公開 HTTPS 完成六章檔案核對與引擎編譯，該雲端瀏覽器缺 WebGL 2；具備軟體 WebGL 2 的 Linux Chromium 以本地同版進行戰鬥，連向公開站則遇憑證信任錯誤。[發布證據](../validation/natural-motion/release-checks.json)

《黃金騎士》（The Golden Knight）沿用原公開試玩網址。工作分支 `codex/golden-knight-movement` 接續 #31 的 `9b7ed6c449087ae8a89daea997fcecde707b085e`。Linux 以 #31 的舊存檔點「繼續冒險」，可帶原弓手與援軍選項回到 1-1，三項設定與進度指紋相同。[試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [雙語封面與續玩](../validation/natural-motion/identity/README.md)

- 三職業新繪十二幅正、背面落腳與站姿。反向時逆著行進方向繪畫的 18 幀降至 0。每職業頂牆 54 幀，跑姿切換 17→0 次。半速和全速走同一段距離，姿勢切換原為 15、7 次，現在均為 7 次。[動圖與逐幀對照](../validation/natural-motion/README.md)
- 1,656 筆物理幀逐位元組相同。131 幀攻擊畫格、54 幀翻滾的畫格與變形核對相同。已保留翻滾傾斜誤差、生成點在界外產生錯向、封面英文溢出及原生取景截頂的初稿。完整回歸由基準 995/995 至候選 1,001/1,001，兩版退出均列出 27 個物件、21 個資源及 RID 警告。歷史原生崩潰維持獨立追蹤。
- 首章 24 組、54 次戰鬥結算的遊戲欄位與原檔一致。一般模式謹慎弓手 seed43、援軍模式謹慎弓手 seed7 仍各三倒。各次執行的退出警告照錄。[一般模式](../validation/natural-motion/combat/normal-31-43.json) · [援軍模式](../validation/natural-motion/combat/reinforced-7-19.json)
- 下一輪先觀察初玩者在第一波的第一次停步和反向，再記下敵方起手或同伴格擋首次看不清的時點；手機量首次載入及首個多人同場波次幀時間。現行觸控輕推半徑一半與推滿均為全速，下輪優先觀察玩家能否微調後停步出手。實際目標玩家仍 0 人，手機、Windows、手把、聆聽、長局及留存待驗。暫評 6–6.5/10。[既有無提示入口](../validation/scene-lifetime/archer-trial.md)

## 前輪　首章動作、字樣與援軍

[草稿 #31](https://github.com/QuantumPrediction/DoggyKnight/pull/31) 的公開實作是 `47800ef8dea959dda41715269ec86e72a9372a60`。

2026-11-24 香港。分支 `codex/first-chapter-playfeel` 疊在 #30 的 `d2e9b2b3443cbe1ff1ca3d45f597fe3cdcd5ff98`。本地實作 `89bb901629acbe2ad8c66d13a5fd673652a62268`，受測 tree `ab2cd9ad601ef96a0aac7964820a3cb81ff13af6`。[直接試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [實拍與動圖](../validation/playfeel/README.md)

- 三職業共 48 幅 GPT Image 跑姿。原速度下側跑四格增至八格，向上、向下各有四個朝向正確的姿勢。480 筆側跑及攻擊事件、540 個縱向走位物理幀前後一致。
- 關卡與選角換上較重的題字，傷害使用原創數字、暴擊標記與必殺星芒。受擊血條顯示實扣。固定稻草人外框在 42 幀內被飄字覆蓋的幀數，由基準 32、初稿 37，降低至最終 1。
- 第一章選角按「迎戰援軍」，每關通關擊倒為 20、28 隻；一般為 16、24。兩種各跑 24 組，108 次結算資料全部與對照吻合。一般 23/24 完成、6 倒，援軍 22/24、9 倒；謹慎弓手 7、31 在援軍三倒，舊版弓手 43 的敗局也有保存。三個強制加兵候選均因新增敗局撤回。一般與援軍原曾共用統計欄位，使兩項回歸失敗，現已分開保存必出隊伍與可選隊伍。[完整失敗與比較](../validation/playfeel/pacing/README.md)
- 全套基準 980/980，首次整合 993/995，資料分欄後兩組專項 28/28、全套 995/995、網頁傳輸 3/3。兩版退出仍列出 33 個 ObjectDB 物件、24 個資源及 RID 警告。
- 已發布公開網站第 5 版，網站來源提交 `2978dd9a56af1815fc26c9120cf792eff4b8c8b1`，共 65,561,349 bytes。公開 HTTPS 核對六章檔案與引擎編譯通過，雲端瀏覽器缺少 WebGL 2。本地 Linux Chromium 第一次載入中斷，檔案核對後重開成功，實際進入法師 1-1、選升級與路線、暫停及讀回存檔。真人和手機幀時間仍待驗，目標玩家零人，暫評 6–6.5/10。接著以兩種出征選項各收首次試玩，記下第一次認不出動作或提示的時點。

## 前輪　公開網頁試玩

[草稿 PR #30　網頁試玩版](https://github.com/QuantumPrediction/DoggyKnight/pull/30)

`codex/browser-playtest` 接續草稿 #29 的 `5255b03d3fde6cad3aa5aa535141e47fd53099ef`，沿用三職業、六章 36 關與四位同伴。公開受測提交 `6e92a9a291ea251b609c4a621a0a6488cd83da0b` 與本地 `87fad8bf8f3c7959bfad8c079fef1da767f1d2f0` 共用 tree `7b612484923336e43db1566bcf1e9fbdec3531c0`。[直接試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [操作與重建](../../export/WEB.md)

瀏覽器能選弓箭手、進入 1-1 戰鬥，鍵盤走位、停步射擊、Esc 暫停。重新整理後，從「繼續冒險」回到弓箭手入關安全點。首段選牌實際發現「狙」「游」「梭」顯示為方框。兩款網頁字體逐一補齊翻譯表缺的七字，重玩同一關後兩條路線及說明可讀，方向鍵和 Enter 可以選游擊。[戰鬥畫面](../validation/browser-playtest/archer-combat.jpg) · [原路線卡](../validation/browser-playtest/archer-routes-before.jpg) · [修正後](../validation/browser-playtest/archer-routes.jpg)

公開站共 64,263,088 bytes。Godot 全套 980/980，另三項傳輸測試通過，含缺件及同長度損壞。引擎編譯和全部資料指紋在公開網址核對；戰鬥實操使用同版 Linux Chromium 軟體 WebGL 2。本機可連公開站的瀏覽器缺少 WebGL 2，另一個可繪圖的瀏覽器對該站顯示憑證錯誤。原有退出警告仍在。下一步記錄真手機的首次載入、觸控反應與首次疑惑。目標玩家仍 0 人，暫評 6–6.5/10。[公開檔案檢查](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?check=1) · [既有無提示試玩](../validation/scene-lifetime/archer-trial.md)

## 前輪　稻草人弓兵拉弓與放箭

[草稿 #29](https://github.com/QuantumPrediction/DoggyKnight/pull/29) 的公開受測提交是 `8ad38aa95469d922e62873330122e45b1061af9e`，與本地受測提交 `c304e2f38cf82392e9f48accf3fe1a82fe2ac0ec` 共用 tree `56a8c456fdfa294e07957f9b88fbfb0e107726b3`。同機基準 #28 完整回歸 975/975，兩版的退出警告數量相同。

2026-11-23（香港）。`codex/archer-draw-motion` 接續草稿 #28 的 `f082bb3de6c919dd5ce2f894f7350d7d2bc7b791`。敵方弓兵會半拉弓追蹤、鎖線時滿弓、放箭當幀空弦、接著收弓。GPT Image 共繪製三個角度各四個動作。第一稿的正、背面有側射錯覺，已重畫。專項也發現正斜角誤翻向，初測 3/4，修正後含暫停恢復的專項 4/4。[原生動圖、原稿與驗證](../validation/archer-draw-motion/README.md)

六場各 100 幀，前後戰鬥紀錄逐位元組吻合。四個方向各在第 75 幀命中一次，鎖線後側移的金毛避過一箭，暈眩中止零發射。Linux 360×640 共 33 對，四對控制全圖相同，另 29 對只變更弓兵範圍；19 幀地面預警的 30,756 個原可見外段樣本，以及 12 幀末端的 2,112 個樣本全數保留。向左滿弓仍遮住腳邊 85 個原可見像素。背向鏡頭時，箭筒遮住拉弦手，放手首幀的飛箭短暫蓋身。

完整回歸首次在 300 秒完成 830 項後逾時，沿用專案的 900 秒上限重跑，全套 979/979，0 broken。退出仍列出 33 個 ObjectDB 物件、24 個資源及 RID 警告。下一步在既有無提示試玩記錄首次看錯鎖線的時點、實際暴露人數及真手機幀時間。目標玩家 0 人，暫評 6–6.5/10。[試玩入口](../validation/scene-lifetime/archer-trial.md)

## 前輪　普通稻草人揮擊

草稿 #28 的受測提交為 `8861967f615ded8d46348742d0606dab138d882e`，完整 tree 為 `a02bb497f20822fba88e826a10b360c93b9ede56`。[草稿 PR #28](https://github.com/QuantumPrediction/DoggyKnight/pull/28)

2026-11-23（香港）。`codex/scarecrow-swing-art` 接續草稿 #27 的 `334fd00`。普通近戰兵用側、前、背三組動作顯示預警開始、轉熱、揮出和收叉。六個固定場景共 330 筆逐幀資料與舊版相同，四個方向各命中一次，中止個案零傷害，精英保留原圖。完整回歸 975/975，含新專項 3/3。

Linux X11 實拍 24 對 360×640 畫面，17 對差異只在稻草人繪製範圍，七對控制完全一致。11 個預警時點的 1,927 個舊版可見外弧像素樣本全數保留。正面抬叉時仍遮住原先可見的 116 個扇形內部像素，側面揮出時刀光遮住部分叉尖。下一步是真手機幀時間及無提示試玩記錄。目標玩家 0 人，暫評 6–6.5/10。[遊戲動圖、原圖與對照](../validation/scarecrow-swing-art/README.md)

## 前輪　戰場寶箱的辨識與開蓋

2026-11-23（香港）。[草稿 #27](https://github.com/QuantumPrediction/DoggyKnight/pull/27) 疊在 #26 的 `b413b36`。普通、精英、頭目各有一種箱形和三格開蓋。固定 60 Hz，三個獎勵仍在第 36／62／88 幀各觸發一次。414 筆逐幀資料在本地及 Ubuntu 均與舊版相同，全套 972/972。十二格的箱腳相差最多 1 像素。十對 360×640 原生畫面已永久保存，每對在箱體以外有 0 像素不同。

拾取首幀仍有主角與光圈遮住搭扣，頭目第 94 幀的彩紙遮住部分王冠。下一步用真手機記錄首次錯認等級的時點。目標玩家仍為 0，暫評 6–6.5/10。舊版一次乾淨匯入發生原生崩潰，已保留原始堆疊及執行檔指紋。[開蓋示範、原生畫面與驗證](../validation/field-chests/README.md)

## 前輪　貝德維爾護盾動作與原生畫面歸檔

2026-11-23（香港）。沿用 [草稿 #26](https://github.com/QuantumPrediction/DoggyKnight/pull/26) 的 `codex/storybook-combat-motion`，沒有建立平行工作包或合併。

| 項目 | 本輪結果 |
| --- | --- |
| 動作 | GPT Image 依現有貝德維爾形象製作舉盾、架盾、實際格擋及盾撞四格。只讀正式動畫時鐘與既有閃光，不加計時、碰撞、傷害或訊號 |
| 圖格 | 四輪廓不同，alpha ≥32/255 均未貼邊，腳底線誤差 2 像素；原稿、遊戲圖及完整提示均保存並有 SHA-256 |
| 測試 | 第一輪測試因錯用框架沒有的 assertion helper 成為 1 broken，已保留。修正後專項 10/10、全套 970/970；既有護陣、警示、觸控、存檔與長局均通過。三職業 480 筆物理事件仍為 `6eceb282…408d` |
| 截圖 | 五張最終圖及十張前後原圖在 artifact 到期前取回；兩個整包及逐張 SHA-256 全吻合，現永久放入 `validation/hero-motion` |
| 限制 | 本機沒有 X11／Wayland／Xvfb，未產生新的 360×640 原生候選圖或手機幀時間。退出仍有 27 ObjectDB、21 資源及 RID 警告。目標玩家 0 人，暫評 6–6.5/10 |

下一步在可用的原生顯示環境固定鏡頭取得四狀態及 360×640 混戰畫面；若新角色輪廓遮住更多敵方預警就撤回。真人無提示試玩、Windows／手機／手把、聆聽、留存及市場仍待驗收。[比較門檻](../requests/20261123-INT-companion-shield-motion.md) · [驗證紀錄](../validation/companion-shield-motion/README.md) · [已永久保存的原生畫面](../validation/hero-motion/native-final/)

## 前輪　三職業美術與動作

2026-11-23（香港）。[草稿 #26](https://github.com/QuantumPrediction/DoggyKnight/pull/26) 的 `codex/storybook-combat-motion` 接續 [#25](https://github.com/QuantumPrediction/DoggyKnight/pull/25)。公開受測來源 `7429b3634c19ff04dea5cbf9c461776d93dc73fb`；移除臨時驗證流程後的遊戲 tree 為 `b0007fe639d0007225c25f127d84542d1404a099`。

| 項目 | 本輪結果 |
| --- | --- |
| 角色 | 騎士、法師、弓箭手各有四個跑姿和四段普通攻擊，真正出手才換圖，另有各自的眨眼、歡呼及蜷睡 |
| 裝備與特效 | 三把起始武器、三件寶物、箭矢、經驗晶片及骨頭零食。友方劍光、法球、命中各四格 |
| 閱讀 | 真實 Linux 渲染驗出「緒」缺字令翻滾提示超出面板。改為「起步可翻滾」後，五個場景由 1/5 到 5/5 通過；按鈕與預警的位置照舊 |
| 回歸 | Ubuntu 全套 968/968，美術 8/8、警示 9/9，三職業 480 筆戰鬥紀錄逐位元組相同。原環境與歷史兩路三倒吻合。Ubuntu 舊新版均為神射三倒、遊騎兩倒後通章，兩份戰報及兩份存檔同機逐位元組吻合，跨機差異待查 |
| 交接 | 五張最終原生遊戲截圖可看至 2027-02-21（香港）。十張前後原始對照短期保存，指紋在專案。當工作環境可用，依既有授權手動補存原圖。禁止讓 CI 取得倉庫寫權的實際審批已遵守 |

下一輪優先處理同伴舉盾、格擋和反擊的辨識度，並觀察真手機 360×640 混戰與幀時間。目標玩家 0 人，Windows／手機／手把、聆聽、留存及市場仍待驗收，暫評 6–6.5/10。[動作示範](../validation/hero-motion/hero-demo.gif) · [實際遊戲截圖](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/45067182880/artifacts/14772175663) · [驗證紀錄](../validation/hero-motion/README.md)

## 前輪　首章鍵盤選牌與恢復戰鬥

2026-11-23（香港）。[草稿 #25](https://github.com/QuantumPrediction/DoggyKnight/pull/25) 分支 `codex/keyboard-choice-cards` 基於 [草稿 #24](https://github.com/QuantumPrediction/DoggyKnight/pull/24) 的 `8859306a2c29769b02c36101d2b6104f4e91358c`。公開實作 `9b9e02e37e795fd8e8839e303484e8f604643307` 與本地受測提交共用 tree `71cd5438cc9ba363a1d99cf50ad696689fe045a2`。

| 項目 | 本輪結果 |
| --- | --- |
| 卡關 | #24 的路線及升級卡不能取得焦點。方向鍵／Enter 選不到遊騎，正式戰鬥繼續暫停。另一個對照中底下按鈕被啟動兩次 |
| 操作 | 首張卡取得焦點，在本批以方向鍵或 Tab 循環，Enter／空白鍵確認。手把南側面鍵沿用卡片的確認處理。按住或自動重複會保留選擇機會，指標仍可直接點其他卡 |
| 驗證 | 同一測試檔在原版 7 項有 5 項失敗，本輪 7/7，全套 959/959。正式弓手流程取得遊騎、打滾、指定升級並恢復戰鬥，空白鍵沒有誤放必殺技。兩條種子 19 戰報及兩份存檔逐位元組吻合，仍各三次倒下 |
| 尚待驗收 | 本輪沒有原生畫面，觸控與手把使用引擎事件。目標玩家 0 人，暫評 6–6.5/10。退出資源警告、原生崩潰、實機、聆聽、長局與市場驗證仍在追蹤 |

接續時從新存檔用 Windows 鍵盤／手把走完標題、選角、路線、首次升級與恢復戰鬥，另在手機核對第一次點選。實機尚未到位時，可先讓正式 GUI 收到同一路徑的輸入，記錄第一個必須改用滑鼠的地方。原有 6–8 人無提示試玩可獨立進行。[修正前後、完整輸出與重跑](../validation/choice-card-input/README.md) · [兩條路線試玩入口](../validation/scene-lifetime/archer-trial.md)

## 前輪　首章兩條弓手路線的無提示試玩

2026-11-22（香港）。[草稿 #24](https://github.com/QuantumPrediction/DoggyKnight/pull/24) 分支 `codex/archer-guard-trial-pair` 接續 [草稿 #23](https://github.com/QuantumPrediction/DoggyKnight/pull/23) 的 `a6595b21a970c1f7b7586cb7d8e7e461863b7959`。公開實作 `9b67f1b365e98031bc96bc042e7875ae8b59f6f8` 與本地受測來源同 tree `7d088aebe14c1cd3bfe79296e4f5a563f14ebf20`。

| 項目 | 交接 |
| --- | --- |
| 已完成 | 保留原神射入口，新增遊騎 1-4 入口。兩份存檔直接來自各自的正式 1-3 過關流程，完整工程戰報均逐位元組吻合，各三次倒下照錄 |
| 操作與隔離 | 兩路都能續玩、閱讀開場、移動及按 Q 呼喚同伴。重開遊騎可取得乾淨的教學狀態。兩場同時啟動後，既有存檔、備份、暫存檔及遊玩紀錄的四個指紋均相同 |
| 回歸 | 完整 952/952。#22 與本分支各通過同一組三項試玩檢查，既有外框工具九項通過。原始退出警告隨測試輸出保留 |
| 下一步 | 6–8 位自願玩家各進行約五分鐘首輪，自由選擇走位或停步。分路記錄實際反擊機會、附近預警、下一動作及事後原話。退出、未接觸與無法判定都保留 |
| 尚待驗收 | 目標玩家 0 人。遊騎護陣按鈕與神射戰術面板的遮擋仍在，本輪沒有新原生畫面。原生崩潰、長局、Windows／手機／手把、聆聽、留存及市場尚待驗證，沿用 6–6.5/10 |

[啟動指令與主持人紀錄表](../validation/scene-lifetime/archer-trial.md) · [來源、重跑及驗證](../validation/archer-guard-trial/README.md)

## 前輪　事件卡、存檔及暫停操作

2026-11-22（香港）。接續 `codex/guard-hud-contour`／[草稿 PR #23](https://github.com/QuantumPrediction/DoggyKnight/pull/23)，未合併。正式修正 source commit `c79919cdb39636c6b3a619f31caf9f909b89634e`，tree `59bde2a97f460c125745ef96eddb3edb3de8e9a5`。

| 項目 | 本輪結果 |
| --- | --- |
| 選擇卡 | 修正小圖示越界、標題壓到說明、淺底淺字及數值換行；保留全部選項代價 |
| 存檔 | 非覆寫平台先備份再替換；失敗仍可恢復上一個完整檢查點，v11 不變 |
| 暫停 | 開啟及重開聚焦「繼續」，Enter 可直接恢復戰鬥 |
| 驗證 | 新增 10 個存檔、1 個暫停、3 個卡片案例；恢復後完整 950 項與比較器 9 項通過，原始警告保留 |
| 恢復 | 發布前環境重置，恢復的六個核心來源／測試／showcase 檔案與先前 Git 指紋相同；原生圖片遺失，沒有冒充已保存證據 |
| HUD | 0.60 透明底板候選在四個關鍵畫面中三個未過，已撤回；原有兩次三倒下回放結果不變 |
| 未完成 | 原生崩潰／資源退出警告、長局、真人、Windows／手機／手把／聲音；暫評仍為 6–6.5/10 |

[實作、原始回歸及限制](../validation/detail-recovery/README.md)。下一步以首章無提示試玩確認「防守到反擊」的讀招及取捨，再做一個具體玩法改動；不要只累積監測文件。沒有新安裝包或商店／付款啟用。

---

## 以下為先前診斷階段的歷史記錄

# 整合進度　1-4 固定介面底板與預警外框

2026-11-22（香港）。`codex/guard-hud-contour` 基於 #22 合併點 `d9188279e0b4720dd35b7b7532f42a9dbb6f4b8e`。已登記神射戰術面板、遊騎護陣按鈕的配對門檻，工具會分辨所選外框與前景裝飾並核對控件／逐幀／戰報。獨立覆核後封死缺欄位或 null manifest 的假通過，並核對 #22 十個 HUD／持久化錨點；9 個工具檢查、正式預警 8 項及完整 936 項通過。原有 70 個畫面指紋保留。本機 X11 未能開啟，新原畫及真人場次均為 0，正式遊戲未改。下一步在相符原生環境先錄原版成對畫面，保留兩條三次倒下及未解遮擋。[登記及重跑](../validation/hud-contour/README.md)

公開為[草稿 PR #23](https://github.com/QuantumPrediction/DoggyKnight/pull/23)，直接以 #22 合併後的預設分支為基底。公開實作 `cd5f12ec0dc72117106d28cb9ff52eef119db826`，完整 tree `8f8b003e59d0ab20dc55609181a92d5017d7d023`；其後只補交接文件，未合併。

---

# 整合進度　1-4 反擊成功卡避讓

2026-11-21（香港）。工作分支 `codex/guard-success-toast` 的證據以 [PR #21](https://github.com/QuantumPrediction/DoggyKnight/pull/21) 合併點 `8d21d1bc56f73741e9fa9b003715095395421877` 為基準；接續前核對實際預設分支及進行中的 PR。

| 項目 | 本輪內容 |
| --- | --- |
| 改動 | 附近有預警就暫緩非必要的反擊成功卡，保留原本即時完成與寫檔。警示與觸控位置不被成功卡改動，沒有隱形關閉鈕 |
| 實際畫面 | 兩條原路線戰報／逐物理幀完全相同。神射 35 張全同；遊騎由預警起手後的 33 張都只改到原成功卡覆蓋區，護陣及戰術面板沒搬動 |
| 回歸 | 專項 21＋8＋2 項、完整 936 項全過；既有物件、資源及算繪退出警告仍在 |
| 保留 | 不改敵人、傷害、攻擊範圍、閃避、AI、存檔格式；不宣稱解決護陣按鈕本身或角色造成的遮擋 |
| 續接 | 無提示觀察首章讀招與合作選擇；一次只改一個設計。真人、Windows／手機／手把、聲音、長局和原生崩潰驗收未完成，無新下載 |

[對照畫面與測試結果](../validation/guard-success-toast/README.md)

---

# 整合進度　1-4 同伴預警的實際畫面

2026-11-21（香港）。工作證據來自 `codex/scarecrow-render-cues`，基於 [PR #20](https://github.com/QuantumPrediction/DoggyKnight/pull/20) 合併提交 `d81716df4c7d81fd49d368c6d42262fddc6adf93`。接續前先核對實際預設分支及進行中的 PR。

| 項目 | 本輪結果 |
| --- | --- |
| 首幀 | 真正 Linux 渲染 360×640，各 35 張完成畫面。神射第 4961 幀、遊騎第 366 幀已有可見的扇形邊段，同各自正式起手幀。這不等於整個扇形清楚可讀 |
| 遮擋 | 神射戰術面板與約 17.2% 的扇形外框重合；遊騎的同伴護陣按鈕與約 40.3% 重合。反擊教學出現時把按鈕與戰術面板上推 64 畫面像素；角色與特效另有遮擋 |
| 對照 | 兩份完整戰報、逐物理幀記錄與封存對照的位元組完全相同；兩路原有三次倒下保留。只加入捕捉工具與驗證，不改正式遊戲或介面，無新下載包 |
| 回歸 | 專項 8 項、完整 931 項全過；仍有物件、資源及算繪退出警告 |
| 續接 | 另測附近有攻擊時暫緩非必要的反擊成功提示，對同畫面及無衝突情況，保留按鈕位置及警示。真人、Windows／手機／手把、聆聽、長局、原生崩潰仍未驗收 |

[原畫逐幀指紋、測量、限制與重跑方式](../validation/scarecrow-render-cues/README.md)

---

# 整合進度　同伴方向揮擊的進入路線

2026-11-21（香港）。工作分支 `codex/companion-swing-lanes` 的證據以已合併 #19 的 `7d63fffd4ca455837899679ca4b125b030f1f4b3` 為基準；續接前先核對實際預設分支及進行中的 PR。

| 項目 | 本輪結果 |
| --- | --- |
| 對照 | 兩份完整戰報及逐幀記錄與 #19 逐位元組相同，原有倒下上限保持 |
| 路線 | 兩例共 12 條同一扇形重播；鬆開 4/4、側走 7/8 無傷且不用翻滾。神射較遲的左側動作保留 5 傷害 |
| 取樣 | 對齊 23 個同伴方向的進入受擊；18 個在進入前已處於另一預警中。沒有真人或畫面延遲證據 |
| 變更 | 僅測試探針、驗證工具與文件；維持正式傷害、時間、關卡、UI 及存檔 |
| 續接 | 實際渲染檢查首幀與進入前後，確定遮擋才做單一邊界對比候選。原生崩潰與平台測試仍開放 |

[配對回放、原路徑和驗證資料](../validation/companion-swing-lanes/README.md)

---

# 整合進度　普通稻草人預警與可撤離窗口

2026-11-21（香港）。已核對 PR #15–18 均已合併，本輪分支 `codex/scarecrow-escape-window` 直接源自預設分支的 `b05224258e0bdc70cfde7d0cb874a6b36d7f4617`。

| 項目 | 本輪結果 |
| --- | --- |
| 對照 | 兩條弓手路線 × 謹慎／撤離，完整戰報四份逐位元組吻合，原有六次 1-4 倒下保留。舊半秒觀察與 bot 保持原樣 |
| 診斷 | 714 次普通稻草人出招、653 次結算、61 次取消。兩條謹慎路線合計 91 次揮擊受傷，48 次出招瞄準同伴，23 次出招時弓手仍在扇形外 |
| 操作 | 兩個開始時覆蓋並瞄準玩家的受擊都在第 31 幀結算。向外步行最遲成功於神射第 25 幀、遊騎第 17 幀，其後每幀均重現傷害。95 條介入路徑連失敗全部留存，維持原有預警時長與傷害 |
| 驗證 | 專項 8 項、完整 931 項全過。退出的物件／資源警告仍有留存。真人 0 人，整體暫評 6–6.5/10 |
| 公開 | [草稿 PR #19](https://github.com/QuantumPrediction/DoggyKnight/pull/19) 直接以已合併 #18 的預設分支為基底。公開提交 `562e6f622b135abd099dcbda3d1fdc4c48717f2b` 的完整 tree 為 `6800b3cf03042ac87da4be675714f8983b6a5a1b`；其後只補公開交接文件 |
| 續接 | 先對齊 23 次起初在外的受擊，量度最後進入扇形時的輸入與其他預警。真人無提示試玩可另行檢查是否看見同伴方向的揮擊。實機、聆聽與原生崩潰仍待驗證 |

[逐幀證據、所有輸入分支與重跑方式](../validation/scarecrow-window/README.md) · [現有試玩指引](../validation/scene-lifetime/archer-trial.md)

---

# 整合進度　戰鬥特效、配樂回收與弓手 1-4 試玩

2026-11-20（香港）。接續分支 `codex/scene-resource-lifetime` 源自 PR #17 的公開提交 `70dc412ab8e1ac330e7ecfa57cd1581ddba06f62`。

| 項目 | 本輪結果 |
| --- | --- |
| 配樂 | 淡出途中變更暫停音量可正常停曲；場景釋放舊旋律及節奏軌，六章測得返回標題後由 24/24 降至 0/24。重訪舊曲時同步載入較慢，需實機量測 |
| 戰鬥特效 | 兩個並存場地可各自重用與釋放特效。三次正式進出後，退出報告裡的特效資產路徑由 21 條降至 0 條 |
| 生命週期 | 改動前後各 100 次關卡進出，全部成功，離場後玩家、敵人與孤立節點每次均為 0。退出資源由 56 降至 35。四次修正後的獨立標題退出有兩次仍列出兩個音樂資源 |
| 玩法與試玩 | 首章六級神射弓手試玩使用獨立臨時存檔。Linux 原生 360×640 視窗驗證對白、操作、暫停、音樂設定與回標題；真人 0 人 |
| 回歸 | 七個資源案例修正前失敗、修正後通過，另有一個試玩存檔／輸入案例。完整回歸 930 項通過。八份弓手報告與 #17 完全相同，包括兩個仍在 1-4 倒下三次的案例 |
| 公開 | [草稿 PR #18](https://github.com/QuantumPrediction/DoggyKnight/pull/18) 疊在 #17。公開實作 `f6e29b71fca641af2bcc862b2f90655d54615b6d` 與本地受測 `a6f9df089f2d54533997160c77f73fc9edc0a8f7` 的完整 tree 同為 `2959b848d4f0826e98614a08f399c95bed40abc6`；此後只補接續文件 |
| 混戰歸因 | 四次旁觀追蹤重現完整對照。兩條謹慎路線的六次失敗共受擊 101 次，其中普通稻草人揮擊佔 91 次、629/721 點傷害 |
| 下一步 | 追蹤普通稻草人揮擊前最後可撤離的時機；記錄 6–8 位玩家在 1-4 的實際選擇。原生崩潰、剩餘退出警告、長局及目標裝置門檻仍待完成。整體暫評 6–6.5/10 |

[對照數字與原始紀錄](../validation/scene-lifetime/README.md) · [弓手試玩指引](../validation/scene-lifetime/archer-trial.md)

---

# 整合進度：R03a 預警優先與面板文字修正

2026-11-20（香港）。分支 `codex/combat-timing-r03` 接續公開 PR #16 head `3367a183599b2e1ecbb5efebec341cb7879f3965`，保留 #15 → #16 的完整疊加工作。

| 欄位 | 狀態 |
| --- | --- |
| 玩家可見改善 | 身處可見攻擊預警時，優先顯示瞄準追蹤／已鎖定／預警重疊，並有穩定三角提示；專注與翻滾仍顯示實際狀態，離開或取消後立即還原 |
| 分類 | 十處登場／召喚圈明確標示非攻擊，外觀不變；不靠顏色判斷；此提示不是所有傷害偵測或安全保證 |
| 實際畫面修正 | 首輪五張圖發現翻滾字列超出面板；改成先套字型再設定文字列大小，同一面板完整容納文字。修正前五張與最終五張均保留 |
| 回歸 | 六個預警案例先失敗後通過；第七個垂直排版案例先失敗後通過。最終完整回歸 922 項／0 失敗／0 損壞／退出 0，仍有 27 ObjectDB／21 資源與 RID 退出警告；首次 921 項通過但漏掉的視覺問題不隱藏 |
| 對照 | 最終八組弓手完整報告與 PR #16 基線逐位元組一致；兩組 cautious seed19 失敗保留。沒有把換政策的收益當作遊戲改善 |
| 畫面證據 | 五張最終正式 Godot 擺位展示，標準／小螢幕／模擬瀏海，文字寬高、面板內含、文字列分隔、焦點條避讓與預警數量均通過；不是真人或目標裝置試玩 |
| 公開 | [草稿 PR #17](https://github.com/QuantumPrediction/DoggyKnight/pull/17)，疊在 #16，未合併；公開實作 `9282f88a367b0268f4ad67f092109304360d56d5` 與受測本地 `4de053fa7efeda7c7fa6ddcb1cd80a48ea4cc77d` 的完整 tree 同為 `5e536bbe2096560500d07b83121e1b9cf319b049`，十張圖片雜湊均已核對；其後只補公開接續文件 |
| 未解問題 | 既有原生崩潰與退出資源／RID 問題；畫面退出仍有 43 ObjectDB／19 資源及紋理／字型 RID。R03／P1、機械改動大樣本比較、長局及真人／實機驗收未完成 |
| 下一步 | 以正式流程進出及 verbose 類型定位殘留資源持有者；準備真人無提示弓手 1-4 觀察場景。不能靠成功重跑宣布崩潰已修復 |
| 品質與範圍 | 整體暫評仍 6–6.5/10；戰鬥規則、兩個 bot、存檔不變，沒有新下載包或商店／付款啟用 |

[合約](../requests/20261120-INT-warning-priority.md) · [驗證與十張畫面](../validation/r03a/README.md) · [最新來源](../PROJECT_STATE.md)。

---

以下為此前的整合紀錄；接續以上方最新分支與公開狀態為準。

# 整合進度：R01／R02 壓力歸因與教學回呼修正

2026-11-20（香港）。擁有人要求持續反覆改進。分支 `codex/combat-fairness-r01`，接續計畫 PR #15 head `f73213fbded6f346b004794307f47e227a48fcb2`；保留完整計畫與 0.9.1 基礎。

| 欄位 | 狀態 |
| --- | --- |
| 已修正 | 已離開場景的舊 FlowMain 仍接收三個護陣教學訊號，能改動共用旗標及覆寫舊檢查點；現在離開時解除回呼，兩個修正前失敗案例修正後通過 |
| 回歸 | 915 項、0 失敗、0 損壞、退出 0；六個教學流程案例與三個新觀察／走位檢查通過。退出仍有 27 ObjectDB／21 資源及 RID 警告 |
| 壓力證據 | 48 組預先登記：六路線 × 四種子 × 兩政策；原政策 22/24 完成／17 倒下，新政策 24/24／0 倒下。相同遊戲規則下的政策差異，不能算遊戲改善或真人勝率 |
| 對照一致性 | 增強觀察器重現舊神射手 seed19 整份報告；12 組舊政策報告與 0.9.1 完全一致；修正後 8 組弓手報告與本輪基線完全一致，兩個 seed19 失敗保留 |
| 生命週期 | 30 次正式流程／場景循環均進入關卡；離開後無玩家、敵人或孤立節點，暖機後資源與節點數穩定。這不是兩小時長局；原生 thread-notification 崩潰及退出資源問題未解決 |
| 已公開 | [草稿 PR #16](https://github.com/QuantumPrediction/DoggyKnight/pull/16)，疊在計畫 PR #15，未合併。公開實作 `b959d6569c2394a99d7d9776336af148800e2c6e` 與本地受測 `129f11838514a34aa6cd1b972044063b4cbf2509` 的完整 tree 同為 `772179eaa1018da0fc9f9ea29e26ce25c24a11aa`；627 個來源／2 個回歸測試及最終測試紀錄指紋均不變，公開輪次未重跑無變更的遊戲測試 |
| 下一步 | 凍結本輪觀察器及第二政策，根據保留追蹤選一個主要戰鬥可讀性／壓力問題，登記候選再做成對比較；繼續隔離原生崩潰根因，不能把成功重跑當成修復 |
| 持續工作 | 已啟用每天約香港 08:00 的接續任務，自 2026-11-21 開始；每輪讀最新公開來源及紀錄、實作一個有界工作包、保留驗證與草稿，遇到全部依賴外測時明確記錄阻塞 |
| 仍待驗證 | 真人理解／重玩意願、自然經濟、實際 Windows／手機／手把、聆聽及長局；整體暫評仍 6–6.5/10，沒有 9/10 或人氣認證 |
| 範圍 | 唯一正式遊戲邏輯修改為三個退出回呼解除；不調 HP／傷害／生成／經濟、未改存檔格式，無新下載包、圖像或付款／商店啟用 |
| 授權及接續 | 擁有人在本對話回覆「Yes, accept all request for the game enhancement」，直接批准前述 R01／R02 全部程式、測試、文件及驗證紀錄公開與草稿 PR；原自動審批阻塞已解除，無需重複詢問。下一輪讀 PR #16 最新公開 head；這不等於合併或商店／付款啟用 |

[合約](../requests/20261120-INT-pressure-lifetime.md) · [驗證與限制](../validation/r01/README.md) · [最新來源](../PROJECT_STATE.md)。

---

以下是此前的計畫及合併紀錄。

# 整合進度：9/10 品質計畫 R1

2026-11-20（香港）。擁有人要求制定穩健的 9/10 遊戲計畫。分支 `codex/quality9-roadmap`，基於預設分支 `e98d416e60781bf479d4a6df413127758bceaf10`；本輪只改文件，遊戲仍為已合併的 0.9.1。

| 欄位 | 狀態 |
| --- | --- |
| 已完成 | [R1 計畫](../QUALITY_9_ROADMAP_ZH.md)：P0–P6 七階段、首章六關／六路線／同伴合作方向、24 項品質對照、真人試玩、經濟與平台驗收、失敗處理、風險及接續工作包 |
| 規劃原則 | 先修戰鬥／穩定性，再驗證首章，通過後擴六章；真人觀察從早期開始；量化門檻是內部目標，不是既有結果或市場評分保證 |
| 驗證 | 五份 Markdown 的本地連結全部有效，731 個已測來源指紋不變；純文件更新，沒有重跑遊戲測試，沒有新的遊戲測試結果 |
| 公開 | [草稿 PR #15](https://github.com/QuantumPrediction/DoggyKnight/pull/15)，未合併；首次公開提交 `38a4b0d`／本地 `d5da0cb` 完整 tree 同為 `103a34bfc8f1663a224e348de355053a06603954`，其後只補公開接續紀錄 |
| 進行中 | 本輪計畫已完成；R01–R05 程式實作及未來階段仍待執行 |
| 外部依賴 | 陌生測試者、實際 Windows／手機／手把與音訊環境；由擁有人或指定協調者安排，不由開發測試代演 |
| 下一步 | R01 弓手 1-4 歸因／第二走位政策；R02 原生崩潰與資源生命週期；之後以證據修一個主要戰鬥問題 |
| 範圍 | 無新遊戲版本、無新測試結果、無下載包／付款／商店啟用；規劃不調高目前 6–6.5/10 暫評 |
| 需要擁有人決定的事 | 本輪計畫公開在既有授權內，無需重複批准；實際外測安排及商業發布決策到需要時再確認 |

---

以下是已完成的合併及歷史實作紀錄。

# 整合進度：0.9.1 已合併，逐項品質評估更新

2026-11-20（香港）。擁有人直接要求合併及分析各部分品質。PR #14 已由草稿轉為可合併並完成合併；後續從預設分支 `claude/sleepy-hawking-8cvkvl` 最新遠端 head 接續。

| 欄位 | 狀態 |
| --- | --- |
| 合併 | [PR #14](https://github.com/QuantumPrediction/DoggyKnight/pull/14) closed／merged；提交 `ddd517bb9b91486488717bea6fdf21eb53c3bdf2` |
| 內容一致性 | 完整 tree `7abbc78693b6c3287509a1053702653f1a0ca8df` 與 PR head `b653742` 完全相同，含十張已批准截圖 |
| 檢查 | 731 個受測來源指紋不變；既有最終 910 項通過；本輪只合併與更新文件，未重跑無變更測試。GitHub 零 check runs／statuses，沒有 CI 通過可宣稱 |
| 品質暫評 | 整體約 6–6.5/10，具辨識度的完整原型／早期測試版；逐項評分與依據已更新至既有品質文件，非 Steam 排名或玩家評分 |
| 主要缺口 | 弓手 1-4 配對試玩退步、原生崩潰未定位、關卡目標較單一、動畫連續性、經濟節奏及目標裝置／真人驗證 |
| 下一步 | 先處理混合敵群壓力與穩定性，再完善首章目標／配搭／獎勵節奏，最後以陌生玩家與實機驗收；不能將合併視為已達 9/10 |
| 範圍 | 無遊戲程式變更、無新下載包、無商店／付款啟用；此處與品質評估的後續公開提交只改文件 |

[最新逐項評估](../GOLDEN_KNIGHT_QUALITY_REVIEW_ZH.md) · [來源入口](../PROJECT_STATE.md) · [驗證](../validation/0.9.1/README.md)。

---

以下是合併前的實作及公開紀錄；草稿／未合併字樣保留為歷史。

# 整合進度：0.9.1 戰鬥資訊與可靠性

2026-11-20（香港）。分支 `codex/combat-readability-stability`，基於已合併預設分支 `a8f547e8056c3dc4caa3a5ed0b5e2c7fdfbe1c78`。已公開為[草稿 PR #14](https://github.com/QuantumPrediction/DoggyKnight/pull/14)，未合併。

| 欄位 | 狀態 |
| --- | --- |
| 已完成 | 真實攻擊狀態、弓手專注倍率、已學翻滾保護／冷卻提示；敵弓兵追蹤／鎖定形狀區別、蓄力不被擠走、取消與重複射擊防護；測試失效回呼清理 |
| 合約／存檔 | 新 `player_tactics_changed(status: Dictionary)`；HUD 不推進時鐘、不攔截觸控；存檔仍 v11，傷害／時機／經濟數值未改 |
| 回歸 | 最終 910 項、0 失敗、0 損壞、退出 0；新增 14 項；已重現的 freed-lambda／null-signal 錯誤消除，但 33 ObjectDB／24 資源與 RID 退出警告仍在 |
| 配對試玩 | 同條件 0.9.0→0.9.1：11/12→10/12 完成，5→10 倒下；弓手 1-4 表現退步，保留所有失敗，不能聲稱改善平衡 |
| 歸因 | 神射手 seed19 追蹤重跑與原報告完全一致；舊版 94 傷害通關，新版三次共 386 傷害失敗，其中 324 普通近戰／26 隊長橫掃／30 飛行物／6 烏鴉；首三關一致 |
| 畫面／操作 | 五張正式引擎擺位圖通過小螢幕與模擬瀏海安全區／文字檢查；原生 Linux 實際選弓手、開戰、左右移動、專注累積與自動射擊、鍵盤及按鈕暫停／繼續可用；非 Windows／手機或真人品質認證 |
| 仍待處理 | 弓手混合攻擊壓力與走位差距；舊原生 thread-notification 崩潰仍未找根因；資源清理與實機／真人測試未完成 |
| 下載偏好 | 無新 Windows 包、獨立報告或復原 ZIP；先前 Windows 包仍為 0.8.1 |
| 下一步 | 保持草稿，先擴充弓手 1-4 種子／走位政策與壓力歸因，再決定平衡改動；不要把測試數量當成 9/10 |
| 授權 | 2026-11-20 擁有人在當前對話明確批准全部十張 0.9.1 驗證截圖（五張最終、五張修正前）公開至本 repo 並加入草稿 PR #14，確認任何人可查看；不包含合併或啟用商店／付款 |
| 公開來源 | 補圖提交 `d54e8cd9ae81c0c4a689bd8465fca4034c632ce0`／完整 tree `5e52a2337fbbae7ec5588eae0483b473ab307271` 與本地 `648f223` 完全一致，十張原圖皆已公開；其後只更新公開及接續紀錄。下一輪從 PR #14 最新遠端 head 接續 |
| 審批問題 | 已解決本輪截圖上傳：取得新的明確授權後，既有 GitHub 服務接受其餘圖片，十張 PNG 的原始雜湊全部核對一致。早前拒絕及只公開文字的紀錄保留為歷史；本輪沒有改遊戲程式，731 個已測來源指紋不變，沒有重跑無變更的 910 項回歸 |

證據：[0.9.1 validation](../validation/0.9.1/README.md)。[全部十張截圖](../validation/0.9.1/captures/README.md)。最新入口：[PROJECT_STATE.md](../PROJECT_STATE.md)。

---

以下為已完成的上一輪合併紀錄。

# 整合進度：0.9.0 已合併至預設分支

2026-11-20（香港）。目前來源：`claude/sleepy-hawking-8cvkvl`；最後整合提交 `08e2ef4ef799a8e6df9876ba8f42d0439dc4fbd5`。後續開發從此預設分支的最新遠端提交開始。

| 欄位 | 狀態 |
| --- | --- |
| 擁有人授權 | 本輪直接要求「PLEASE MERGE」；已完成這批PR及必要相依鏈的合併 |
| 已合併 | #9 Windows → #10美術 → #11職業／配樂 → #12完整0.8.1 → #13首章構築／遭遇；五份PR皆確認closed／merged，全部進入預設分支 |
| 合併驗證 | 無衝突；最終整合樹 `77ad0187f5c2459a27f7b659d5222b9cdea1ec32` 與原PR #13 head `d7cafb5` 全部3,545項路徑／模式／類型／物件雜湊一致；本次接續紀錄只改兩份文件 |
| 測試依據 | 已查閱既有896項／0失敗／0損壞紀錄；本輪只做合併與文件更新，未重跑遊戲測試。GitHub沒有CI狀態或PR工作流程可宣稱通過 |
| 仍待處理 | 原始12組試玩中的1次原生崩潰及1組三次倒下仍保留；六次崩潰重跑成功不是修復；清理警告、真人路線平衡及目標裝置驗證仍未完成 |
| 下載偏好 | 沒有建立新Windows包、獨立報告或復原ZIP；已交付Windows包仍為0.8.1 |
| 下一步 | 從已合併來源調查崩潰／清理問題及路線差距，配合真人首章理解與重玩觀察；不能稱已達9/10 |
| 需要擁有人決定的事 | 此批合併已完成，沒有待補授權；不代表批准未來所有PR或啟用付款／商店 |

各PR合併提交及來源映射見 [PROJECT_STATE.md](../PROJECT_STATE.md)。

---

以下為合併前的開發與發布紀錄；「草稿／未合併」等字樣保留為歷史，不代表目前狀態。

# 整合進度：0.9.0 首章路線與遭遇

2026-11-20（香港）。分支 `codex/first-chapter-build-routes`，基於完整本地0.8.1 `84e10a4`。

| 欄位 | 狀態 |
| --- | --- |
| 已完成 | 三職業各兩路線、一級起步技能與屬性取捨、合法相關升級提示、進化優先、三個首章遭遇、事件卡排版、重試與安全點還原 |
| 存檔 | v11；v10安全點預設無路線，保留既有配裝；新一輪清除路線，重算不疊加 |
| 測試 | 最終896項／0失敗／0損壞／退出0；新增11項；既有清理及資源警告未解決 |
| 自動試玩 | 原始12組：10完成、1組三次倒下、1次原生引擎崩潰；全部保留。崩潰案例單獨3次及並行3次皆完成，各1倒下／250傷害，仍未確定原因 |
| 畫面 | 九張正式Godot擺位展示，小螢幕／模擬瀏海安全區與文字高度皆通過；展示資料的已學技能標記已修正，原圖保留 |
| 公開 | 0.4–0.8.1完整接續已公開為[草稿PR #12](https://github.com/QuantumPrediction/DoggyKnight/pull/12)，public commit `34e3ca9`，來源樹與本地84e10a4完全一致；0.9已公開為[草稿PR #13](https://github.com/QuantumPrediction/DoggyKnight/pull/13)，本地實作563665e對應公開0872941，來源樹完全相同，均未合併 |
| 下載偏好 | 除非擁有人要求，不再主動製作／上傳Windows包、獨立報告或復原ZIP；現有Windows包仍為0.8.1 |
| 下一步 | 真人路線理解與重玩觀察、路線差距歸因、原生崩潰／清理診斷及目標裝置驗證；不能稱已達9/10 |

規則：[BUILD_ROUTES_ZH.md](../BUILD_ROUTES_ZH.md)。證據：[0.9.0](../validation/0.9.0/README.md)。最新入口：[PROJECT_STATE.md](../PROJECT_STATE.md)。

---

以下為歷史紀錄，過去公開阻擋已由當前直接授權及成功發布取代。

# 整合進度：0.8.1 近戰預警與援兵公平性

2026-11-20（香港）。分支 `codex/captain-fairness`；基於完整 0.8.0 `b0b711a`。公開依賴仍為 PR #11 `a7597b4`。

| 欄位 | 狀態 |
| --- | --- |
| 已完成 | 普通／精英稻草人與隊長使用實際落點預警及同一扇形判定、蓄力不被擠走、無隱藏背後命中圈、援兵四隻上限與預告一致、取消／重複呼叫防護、裝備暈眩保留收招狀態 |
| 數值／存檔 | 傷害、生命、速度、時機、經濟、護陣及 bot 政策不變；存檔維持 v10 |
| 歸因 | 舊 seed7 兩次1-4失敗291受擊：稻草人209、飛行物72、烏鴉10，沒有隊長橫掃；追蹤與原始完整報告相同 |
| 測試 | 最終885項／0失敗／0損壞／退出0；新增11項定向檢查通過；既有清理警告未解決 |
| 對照 | 最終16組無腳本錯誤；主12組10→11完成、7→5倒下；額外4組兩版皆完成、各2次倒下，個別有升有跌；seed7原政策仍失敗 |
| 渲染／下載 | 六張正式引擎擺位展示與三尺寸提示安全區；原生Linux實際啟動／選角／戰鬥／移動／暫停；新的Windows0.8.1匯出與內嵌檢查通過，未Windows實機驗證 |
| 下一步 | 真人首章觀察、混合遠近攻擊壓力、每職業兩路構築與三種遭遇、清理與實機驗證；未達9/10認證 |
| 公開 | 本輪普通git push遭自動審批拒絕：未接受先前對話授權作為當前直接公開批准；未改走其他寫入途徑，無新遠端分支／PR。實作4c43612，完整接續包與新版試玩包已備妥；公開步驟需本次直接批准 |

說明：[MELEE_FAIRNESS_ZH.md](../MELEE_FAIRNESS_ZH.md)。證據：[0.8.1](../validation/0.8.1/README.md)。

---

以下為歷史紀錄。

# 整合進度：0.8.0 護陣學習與可下載試玩

2026-11-20（香港）。分支 `codex/first-chapter-guard-training`；完整接續本地 `1f1fc1d`。主開發已按擁有人要求移回此處。

| 欄位 | 狀態 |
| --- | --- |
| 已完成 | 真實圈內／圈外回饋、同一戰鬥時鐘的蓄力倒數、可略過／重看的首章提示、實際反擊才完成、舊角色不再回應新關HUD、GPT Image圖示、暫停選單及文字安全區修正 |
| 存檔 | v10；保留舊裝備等級、刻印、貨幣、職業及關卡安全點；略過只影響本輪 |
| 驗證 | 最終完整874項／0失敗／0損壞／退出0；14項新定向檢查；10張展示安全區通過；正常渲染流程6關完成、0倒下、36張截圖 |
| 戰鬥 | 六組固定步長首章試玩5組完成；騎士seed7在1-4達3次倒下，其餘0倒下；全部無腳本錯誤。騎士結果與0.7相同，不稱已改善平衡 |
| 下載 | 已匯出新的0.8.0 Windows x64 EXE／ZIP，匹配官方4.7.2模板且內嵌內容檢查通過；未做Windows實機驗證 |
| 尚未完成 | 真人首章理解／重玩意願、兩條職業構築與三種遭遇、近戰1-4歸因、資源清理警告、真實裝置／手把／耳機驗證；尚不能評9/10 |
| 公開 | 本次實作與驗證已完成，普通分支推送待執行；以最終公開紀錄為準，不沿用舊輪拒絕作本輪結果 |

說明：[GUARD_LEARNING_ZH.md](../GUARD_LEARNING_ZH.md)。證據：[0.8.0](../validation/0.8.0/README.md)。接續入口：[PROJECT_STATE.md](../PROJECT_STATE.md)。

---

以下是歷史進度，不代表0.8.0目前狀態。

# 整合進度：0.7.0 同伴護陣與首章戰鬥提示

2026-11-20（香港）。分支 `codex/knight-combat-refinement`，完整接續 0.4–0.6 歷史。入口：[PROJECT_STATE.md](../PROJECT_STATE.md)。

| 欄位 | 狀態 |
| --- | --- |
| 已完成 | Q／觸控呼喚貝德維爾、實際接近及定點護陣、圈內減傷、一次反擊蓄力、非乘算元素連動、真實近戰射程起手、隊長出招／收招提示、原創盾牌圖示與操作說明 |
| 實作 | `36fd006bac6d2ccb7d3e28d7868958665d5ea63e`；其後只整理交接及公開結果 |
| 驗證 | 完整 860 項／0 失敗／0 損壞檔案／退出碼 0；圖示修整後定向 14 項通過；7 張 OpenGL 展示與小螢幕安全區檢查 |
| 戰鬥 | 新版32次正常傷害首章測試；法師／弓手8/8完成、0倒下。騎士改良走位6/6，但舊版同樣有效；無腦呼喚護陣反而多倒下，未宣稱已修復平衡 |
| 尚未解決 | 真人護陣教學／時機、每職業兩路線、首章遭遇差異、經濟節奏、清理警告、實機／手把／音樂驗證；不能評為9/10 |
| 公開 | 普通 git push 被本輪自動審批拒絕：審批只看到先前批准的保留上下文，未接受為本次可信直接公開授權。沒有改走其他上傳方法；未建立遠端分支／PR。完整接續包及 PR 文案已備妥；剩餘公開提交需本次對話直接確認 |

規則：[COMPANION_GUARD_ZH.md](../COMPANION_GUARD_ZH.md)。證據：[0.7.0](../validation/0.7.0/README.md)。

---

# 整合進度：0.6.0 四元素配裝

2026-11-19（香港）。分支 `codex/elemental-resonance`，接續完整 0.4.0／0.5.0 歷史。入口：[PROJECT_STATE.md](../PROJECT_STATE.md)。此段為最新狀態，以下保留歷史紀錄。

| 欄位 | 狀態 |
| --- | --- |
| 已完成 | 12 件武器／護甲地水火風刻印、同元素兩件共鳴、免費確認改配、共享護甲提示、實際數值／特效比較、戰鬥共鳴圖示、存檔 v9 及當關快照 |
| 實作 | `3bd1d335bd72040f4b8a8a5f63d3b58ef451e138`；後續只整理文件與證據 |
| 驗證 | 完整 846 項、0 失敗、0 損壞檔案、退出碼 0；定向裝備 43 項通過；14 張實際渲染安全區通過。舊版號測試已修正，前次失敗紀錄保留 |
| 實際操作 | 新檔 250→140 武器＋100 護甲→剩10；免費改水刻印、Lv.1 不變；存檔 v9，戰鬥 HUD 顯示水共鳴 |
| 戰鬥 | 12 次首章／seed7／開局可負擔 Lv.1 配裝：法師、弓手各4/4完成；騎士水／風完成，地／火在1-4達3倒下上限。10/12完成，無腳本錯誤；9次有退出資源警告 |
| 尚未解決 | 騎士接敵與1-4；多種子／真人元素平衡；同伴合作；裝置、手把、音樂與首輪留存驗證；既有清理警告 |
| 公開 | 沿用先前自動審批阻擋：未接受歷史／檢索批准作為本次直接公開授權。這輪未執行公開寫入、未建立遠端分支／PR，未繞路。完整接續包及 PR 文案已備妥；沒有新版 EXE |

規則：[ELEMENTAL_EQUIPMENT_ZH.md](../ELEMENTAL_EQUIPMENT_ZH.md)。證據：[0.6.0](../validation/0.6.0/README.md)。

---

# 整合進度：0.5.0 軍械工坊

2026-11-19（香港）。分支 `codex/armory-experience`，接續完整恢復的 0.4.0 裝備／品質提交。入口：[PROJECT_STATE.md](../PROJECT_STATE.md)。

| 欄位 | 狀態 |
| --- | --- |
| 已完成 | 工坊插畫、透明裝備圖卡、四欄捷徑、明確價格與鎖定、實際換裝／鍛造比較、固定確認操作、兩件武器逐級攻擊間隔收益 |
| 實作 | `c56e9534ebb0a753e05949297e5bac4c915418c0`；後續只整理文件及證據 |
| 驗證 | 定向 28 項通過；最終完整 831 項、0 失敗、0 損壞檔案、退出碼 0。330 組數值中停滯由 9 降至 0；12 張實際渲染及安全區檢查；清理警告仍在 |
| 實際操作 | 新檔購買、裝備、鍛造、返回完成；金幣 250→110→60，Lv.2，下一級不足 40 金幣停用 |
| 戰鬥 | Seed 7：騎士 common5 在 1-4 達三次倒下上限；弓手 epic9 六關完成。保留失敗，不能當真人平衡證明 |
| 尚未解決 | 近戰接敵／首章1-4；首輪獎勵節奏；同伴合作新玩法；真人、裝置、手把及音樂聆聽驗證；既有測試清理警告 |
| 下一步 | 專門檢查近戰公平性，再完成一種同伴合作和兩條可選構築；不直接增加全局難度 |
| 公開 | 推送遭自動審批拒絕；核對原文批准後仍被拒絕，原因是審批不接受保留／檢索的授權作為本次對話的批准。沒有新遠端分支或 PR，沒有改走其他上傳途徑。接續包已備妥；剩餘步驟需要當前對話直接批准公開這批程式、素材、文件、測試及截圖並建立草稿 PR。不包含合併、付款、商店上架或新版 EXE |

---

以下為歷史紀錄；以前的授權阻擋不是重新要求批准。

# 整合進度：品質評估與裝備成長稽核

更新：2026-11-19（香港）。接手入口：[PROJECT_STATE.md](../PROJECT_STATE.md)。分支 `codex/quality-balance-audit`，基於 PR #11，完整保留找回的 0.4.0 裝備／續玩版本。

| 欄位 | 狀態 |
| --- | --- |
| 已完成 | 逐項品質評分與 9/10 驗收路線；修正寶物中間等級效果停滯；效果文字精度及暫停標題對比；裝備數值／掉落稽核；三職業五配裝測試工具、完整失敗記錄與亂數控制 |
| 驗證 | 最終完整回歸 826 項、0 失敗、0 損壞檔案、退出碼 0；清理錯誤與資源警告仍存在。330 組狀態中的無變化升級由 81 降至 9；兩個案例各重跑一致 |
| 受控戰鬥 | 第一章 30 次：騎士 8/10 完成、倒下 10 次；法師 10/10、0 次；弓箭手 10/10、2 次。配裝由開發工具配置，兩種子及不同操控政策，不能當真人勝率 |
| 公開狀態 | 尚未公開：Git CLI 沒有登入憑證；connected GitHub 上傳又被自動審批拒絕。沒有建立新分支或 PR，未繞過拒絕重試。已準備完整增量接續包 |
| 尚未解決 | 9 個基礎狀態武器升級門檻；近戰接敵風險；商店資訊與字體排版；首輪養成；真人／實機與音樂聆聽驗證 |
| 下一步 | 先做有清晰配裝收益、同伴合作與三種遭遇的第一章，外測後再擴全遊戲；不根據兩個種子直接調高全局血量 |
| 需要擁有人決定的事 | 自動審批未接受先前批准，要求本次對話明確批准把這版程式、素材、文件、測試紀錄及截圖公開至 QuantumPrediction/DoggyKnight，並建立草稿 PR。無需批准付款、合併或上架 |

證據：[quality_20261119](../validation/quality_20261119/README.md)。完整報告：[品質評估](../GOLDEN_KNIGHT_QUALITY_REVIEW_ZH.md)。受測實作提交 `b9172ae351c4df4c12010d4219fc06ed8e54bf68`。

舊會話中的公開推送阻擋已保存在 git 歷史；擁有人其後批准了本批程式、素材、測試與截圖公開提交。這次沒有新 EXE、手機版本、真人平衡認證或新渲染截圖。下方為歷史工作，不代表重新執行。

---

# 整合進度：三職業、配樂與字體

更新：2026-11-19。分支 `codex/music-classes-type`，接續繪本美術 PR #10 的 `4dbd678`。本輪不匯出新版遊戲，依擁有人要求只提交程式、素材與驗證紀錄。

| 欄位 | 狀態 |
| --- | --- |
| 已完成 | 開始冒險／無盡試煉前選騎士、法師、弓箭手；三職業直接開放；真正飛行命中、法球爆炸、箭矢貫穿、站定專注及各自必殺；職業圖集和存檔 v7；15 首新主配樂＋12 首戰況伴奏；標題、內文、傷害數字、按鈕與小螢幕選角排版 |
| 完整回歸 | Godot 4.7.2：802 項測試，0 失敗、0 損壞檔案；新增 20 項職業、飛行碰撞、存檔、UI 與音樂測試。日誌仍有測試清理錯誤和資源未釋放警告，見下方限制 |
| 正式流程試玩 | 三職業第一章完成；法師、弓箭手第六章完成；共 30 次成功關卡完成，騎士另外失敗重試 3 次；固定種子 7、4 倍速、正常受傷 |
| 畫面 | 真實 OpenGL 產生 32 張驗證畫面，涵蓋新選角、三職業、必殺切入、360×640 小視窗與原有六章／頭目／營地／故事／技能／小遊戲；精選截圖及完整雜湊保存於 validation/0.3.0 |
| 音樂 | 27 個 OGG 解碼檢查完成；59.08–106.67 秒，12 組伴奏等長，無削波；最大樣本峰值 0.46122；未做人工聆聽評審 |
| GitHub | 已依擁有人直接批准公開提交全部程式、素材、測試紀錄及截圖，建立 [草稿 PR #11](https://github.com/QuantumPrediction/DoggyKnight/pull/11)。基礎為 PR #10；尚未合併。完整來源樹與本地版本一致，詳細交接見 `../CONTINUATION_20261119.md` |
| 打包 | 未匯出 EXE、ZIP、Android 或 iOS；先前 Windows 下載不會自動變成這個版本 |
| 進行中 | 真人職業手感、長時間配樂聆聽與多種技能組合平衡 |
| 被甚麼卡住 | 公開提交已完成；尚無 Windows／手機實機驗證及真人配樂聆聽 |
| 下一步 | 依真人數據評估遠攻優勢，設計職業專屬技能分支、增加攻擊過渡格及改善遠攻敵人預警；不憑單一機器人種子增加敵人血量 |
| 需要擁有人決定的事 | 本次公開提交與草稿 PR 已完成，沒有待補的提交授權；後續依試玩回饋決定職業手感與平衡方向 |

## 自動試玩結果

| 職業 | 章節 | 完成 | 倒下次數 | 必殺次數 | 最後活力 |
| --- | --- | --- | --- | --- | --- |
| 騎士 | 1 | 6 關 | 3 | 20 | 56 / 100 |
| 法師 | 1 | 6 關 | 0 | 14 | 67 / 75 |
| 弓箭手 | 1 | 6 關 | 0 | 20 | 85 / 85 |
| 法師 | 6 | 6 關 | 0 | 24 | 68 / 75 |
| 弓箭手 | 6 | 6 關 | 0 | 32 | 78 / 85 |

遠攻機器人會保持距離，近戰機器人會靠近敵人；技能池也不同。此表只證明這些路徑可以遊玩完成，不足以證明職業強度相等。沒有在本輪重跑職業於第二至五章的全通關或困難模式。

## 證據與限制

- 建立 PR 前再次完整回歸：802 項、0 失敗、0 損壞檔案，執行碼 0；日誌為 `../validation/0.3.0/publication_test_suite.log`。先前接續的 14 項職業／存檔定向測試亦保留在 `recovery_hero_class_tests.log`。遊戲實作維持同一版本，既有清理與退出警告仍存在。
- 完整命令：`GODOT=/path/to/Godot_v4.7.2-stable_linux.x86_64 TEST_TIMEOUT=900 tools/run_tests.sh`。
- `../validation/0.3.0/test_suite.log` 保留完整輸出。測試 runner 的 802 項斷言測試通過，但故事流程測試有 Lambda 捕捉已釋放物件、訊號監看器／測試 teardown 對已銷毀物件呼叫 is_connected 的清理錯誤；不能稱為無錯誤訊息的乾淨日誌。程式結束也仍有未釋放資源警告。
- `../validation/0.3.0/bot_*.log` 保留各關時間、技能、活力與退出警告。
- 已用同一 Godot 在修改前 `4dbd678` 的獨立 checkout 重跑 story_flow 11 項、test_events 7 項，同樣重現上述測試清理和退出警告；兩份對照日誌也已保存。
- 新功能的戰鬥／存檔 14 項定向測試及 UI／配樂 6 項在完整回歸中通過。
- 新美術是八姿勢圖集配合既有動畫骨架，不是完整逐幀手繪。新配樂是原創程序合成，沒有真人樂器錄音或耳機評審。Linux renderer 截圖不等同 Windows／手機實機試玩。

完整設計見 [MUSIC_CLASSES_TYPOGRAPHY.md](../MUSIC_CLASSES_TYPOGRAPHY.md)。上一輪美術交付歷史保存在 [ART_REDESIGN.md](../ART_REDESIGN.md) 和 Git 紀錄。

本次拒絕的具體動作為 GitHub create_blob（裝備程式碼）；理由是公開披露的目的地與內容未在可信當前用戶訊息中明確授權。拒絕之後沒有改用其他傳輸方式發布。
