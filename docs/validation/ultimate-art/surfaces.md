# 《黃金騎士》畫面檢視

對照版本為 #40 的 `085e6ba4cce580be125ef2688136fce91559d957`。「畫面」指實際檢視的既存遊戲擷取；「程式」指此版的繪製路徑。本表沒有新增手機實測或玩家觀察。

| 玩家看見的地方 | 畫面或程式證據 | 可驗證的改進 |
| --- | --- | --- |
| 網頁載入、標題及選章 | 載入器已有封面、雙語題字和進度條。標題照可見劍石、山谷及遠城，開始鍵下方的次要操作採用相同矩形。選章實作是左右鍵、鎖及章名。[載入器程式](../../../export/web/shell.html) · [標題畫面](../../../docs/validation/natural-motion/identity/cover.webp) · [選章程式](../../../ui/screens/title.gd) | 保留封面的留白，優先用小幅章節地標區分選章，檢查已解鎖／鎖定章節與長章名。載入、重試及不同瀏覽器的字體仍待同機截圖。 |
| 選角、工坊 | 選角已有三職小圖、目前職業的大幅打法插畫；普通商店已有武器櫥窗與商品圖，史詩滿裝試穿可見人像。下半部的價格、材料與購買條件仍大量並排排字。[法師](../../../docs/validation/illustrated-armory/frames/class_mage.webp) · [瀏海弓手](../../../docs/validation/illustrated-armory/frames/class_archer_notched.webp) · [商店](../../../docs/validation/illustrated-armory/frames/shop_01_common.webp) · [滿級試穿](../../../docs/validation/illustrated-armory/frames/shop_06_epic_max.webp) | 下一個商店候選可讓「已穿」與「試穿」的武器輪廓在同一尺度相鄰比較。保留交易按鈕、價格及首屏三項可點商品，在瀏海尺寸驗證。 |
| 營地、營地小遊戲 | 歷史畫面可見篝火與人物後接整排按鈕，捲軸小遊戲有實體長卷，結算另疊星星與數字。現行程式另外依章選取六格營地背景。[營地舊圖](../../../docs/validation/0.8.0/flow_captures/04_camp_1.png) · [小遊戲舊圖](../../../docs/validation/0.8.0/flow_captures/06_minigame_results.png) · [營地程式](../../../game/camp/camp_scenery.gd) | 先擷取現版各章一次；若互動仍只靠文字，可在現有按鈕旁用與當前場景一致的小物件提示用途。舊圖不足以評斷六個營地或全部小遊戲。 |
| 劇情、戰場地景 | 第一、六章分別畫出王座與殘垣，章末湖畔另有插畫；三張沿用上方留白、中央畫框與下方紙卡。戰場本身依章、關選圖。選章以標題列進入。[第一章](../../../docs/validation/six-episode-campaign/frames/chapter-1.webp) · [第六章](../../../docs/validation/six-episode-campaign/frames/chapter-6.webp) · [歸家](../../../docs/validation/six-episode-campaign/frames/homecoming.webp) · [戰場繪圖](../../../ui/illustrated/world_skin.gd) | 可先在一組場景交接讓相同地標從故事畫過渡到戰場邊緣，比較進場辨識與敵方輪廓；尚未逐格檢視 36 個場地。 |
| 普通戰鬥、傷害及預警 | 交叉火線照能看到地面紅線、目標、頂部狀態與左下戰術框；稻草人起手保留可讀動作。飄字已有楔形數字、暴擊驚嘆號與必殺四芒星。兩例護陣／戰術欄幾何重合約 40.3%／17.2%，真人辨認率未知。[交叉火力](../../../docs/validation/chapter-one-hands-on/frames/mage-encirclement-crossfire.png) · [稻草人](../../../docs/validation/scarecrow-swing-art/arena-front-raise.png) · [飄字](../../../game/combat/damage_number.gd) · [重合量測](../../../docs/validation/scarecrow-render-cues/README.md) | 以真實箭線、外框和角色作對照，保留觸控熱區。高亮、光塵與長尾應先通過危險交會畫面的檢查。 |
| 升級、勝敗、暫停 | 升級牌有手繪圖示、名稱與效果，新卡／重複的小標記靠右。首章結算已有肖像、星級與目標，多組明細採同一紙面。倒下與暫停照則疊多個矩形操作。[升級牌](../../../docs/validation/illustrated-armory/frames/skill-card.webp) · [章末](../../../docs/validation/chapter-one-hands-on/frames/06-black-knight-result.png) · [倒下](../../../docs/validation/chapter-one-hands-on/frames/archer-ravens-down.png) · [暫停](../../../docs/validation/attack-sounds/pause.png) | 結算可先試一枚章末頭目紋章與一行本場亮點。保留未達目標、已命中連攜與全部可捲動數值，檢查長戰報與前往下一章的按鈕。 |
| **必殺就緒、切入** | 按鈕的正常／按下都取同一枚劍圖。舊 `cutin_goldie.png` 會被隱藏，畫面其實已依職業取第 5 格動作。法師「星落／術!」與弓手「疾風／箭陣!」均被分行，角色縮在橙黃條幅內。弓手實際攔箭的一幀也被橫幅穿過。[美術覆寫](../../../ui/illustrated/texture_surface.gd) · [切入](../../../ui/hud/cut_in.gd) · [法師實戰](../../../docs/validation/chapter-one-hands-on/frames/mage-starfall-banner.png) · [弓手攔箭](../../../docs/validation/first-shield/frames/03-block-arrow.png) | **本輪首選。** 由已就緒的職業紋章銜接同形切入，讓完整招式名一行讀完。安全區、底部按鈕和交戰區各自保留淨空；以弓手攔箭、法師遠端命中及騎士近身三種時點驗證。 |
| **必殺起手、命中** | 三職起手共用直立長方形光柱。騎士以自身為圓心，法師落點取實際選中的敵人，弓手使用真實扇形彈道；普通箭與必殺箭用同一圖。騎士明確傳遞必殺飄字樣式，法師與弓手的必殺命中原走預設普通樣式。[起手光柱](../../../game/combat/screen_tint.gd) · [攻擊與落點](../../../game/actors/player/player.gd) · [實箭](../../../game/combat/hero_projectile.gd) | 讓畫面預期與真實事件一致。騎士以劍弧收束，法師以落點發光，弓手沿實箭繪短尾。命中後可沿用四芒星數字，在未命中測例檢查是否出現假回饋。 |

後續優先比較弓手攔箭時能否看清攻擊方向，以及玩家能否從法師起手找到真正落點。上述舊畫面不能證明新版效果、實機幀時間、真人理解或外部評分；尚未逐狀態檢視無盡模式、美術巡覽、每件裝備、各小遊戲與所有頭目。

本輪已完成三職必殺演出。此表描述 #40 的出發點；現行畫面、已撤回的候選及警示像素對照見[實拍記錄](README.md)。
