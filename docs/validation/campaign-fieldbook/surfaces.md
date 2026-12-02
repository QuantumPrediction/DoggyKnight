# 從標題到通關的介面覆核

以公開試玩 v23 為控制。從正式主場景進選職與序章，以 Linux/X11、OpenGL Compatibility 和繁中操作 360×640、390×844 兩個視窗，較長視窗另模擬瀏海。每個尺寸均用獨立的未通關和已解鎖無盡存檔。鍵鼠事件經遊戲視窗，手指與手把由引擎模擬。[逐案結果、畫面及來源指紋](initial-controls/checks.json)

| 玩家經過的地方 | 已核對的細節 | 尚待回答 |
| --- | --- | --- |
| 標題、選職與兩種出征 | 本輪實點三職。三張近戰／施法／弓術畫均更新，活力／射程分別為騎士 100／28、法師 75／88、弓手 85／116。舊版騎士第六次 Tab 即移入幕後標題，Enter 能開啟圖鑑。這輪修正焦點及取消後的返回入口。 | 以實體手把從冷啟動玩至第一次升級，記首次需要改用滑鼠之處。 |
| 序章繪本及略過 | 本輪實測「石中劍」序章。舊版鍵盤及模擬 A 無法逐頁讀；修正後可先顯完本句，再按才翻頁，Tab 可選略過。 | 新玩家自行讀或略過時，先記停住的句子與動作，再決定是否需要文字提示。 |
| 旅途圖鑑、六章 36 關與片尾 | 本輪重新載入六章各六關、片尾和其他正式登記場景。既有圖鑑逐地點比對含當地首波與雙龍終點。六章結局、製作名單及跨章存檔已有實錄。[六章圖鑑](../chapter-journal/README.md) · [終章實錄](../six-episode-campaign/README.md) | 真人自新檔的完成時間、首次離開點及重玩動機待觀察。 |
| 移動、HUD、同伴危險警示及必殺 | 本輪載入正式戰場與 HUD。既有三職逐幀比對跑姿、武器落點和敵箭。遊騎案例的 40.3% 為操作鈕矩形與預警外框幾何重合。[運動](../natural-motion/README.md) · [必殺](../ultimate-art/README.md) · [預警](../guard-success-toast/README.md) | 實機保留第一個看不清的時點及玩家下一動作。玩家漏看率尚無資料。 |
| 途中抉擇、升級與連攜 | 兩個正式選卡場景均可載入。本輪另以實際選卡、卡面及結果驗證；連攜原已有命中事件紀錄。[連攜實戰](../technique-confirmation/README.md) | 玩家看完兩張實際出現的卡，能否說出收益和代價。 |
| 暫停、聲音、震動與頭目 | 本輪令三個正式設定按鈕各關再開。開關文字均切換，各自的圖卻始終同一格。在摩根娜 65%／32% 血量的測例，分別選中鏡像及光束。此前有正式出招幀和入場橫幅遮擋紀錄。[頭目實錄](../morgana-spells/README.md) · [威脅試聽](../attack-sounds/README.md) | **下一個可獨立驗證的修改**是讓三個開關圖示可區分開關狀態，覆測立即切換、關閉重開和讀檔。小揚聲器中的辨識另需聆聽。 |
| 工坊、鍛造與戰利品 | 此輪源碼覆核角色試穿及入帳。工坊原有雙角色同尺度、比較前後攻速、購買只得 Lv.1、本身穿著與滿鍛外觀。[工坊實測](../fitting-room/README.md) | 新玩家首次從自然收入買到有意義改善的時間，以及玩家能否在實戰認出變化。 |
| 過關、倒下及無盡 | 控制版首章結算漏列零食，短視窗把金幣及下一站藏於首屏之下。本輪由結算、恢復及首章路線分別驗證。無盡舊紀錄另有既存對照。[舊版首章帳本](../training-manual/surfaces.md) · [無盡紀錄](../endless-record/README.md) | 自然倒下後玩家是否懂得下一次可怎樣應對，以及會否自願再試。 |
| 營地、同伴、永久訓練及小遊戲 | 本輪載入三款遊戲、訓練及營地場景；另有本輪的到站及出發操作。訓練原有餘額及交易回復，三款小遊戲原有各自的結算紀念品。[訓練](../training-manual/README.md) · [小遊戲](../camp-keepsakes/README.md) | 喚醒騎士的結算卡後仍可見三個背景頭像，待觀察是否妨礙閱讀。 |

## 兩個開場問題

1. 從騎士開始，舊版兩個尺寸的 12 次反向 Tab 各有六次到達背景。候選兩個尺寸各 24 次正向、12 次反向均留在選職。方向右與 Enter 選法師，模擬手把向右及 A 選弓手。按 Esc 取消一般出征、按 B 取消無盡均返回原入口。[舊版誤開圖鑑](initial-controls/before-journal.webp) · [修正後選職畫面](initial-controls/after-picker.webp)
2. 首句讀完後，控制版的 Enter、Space、模擬 A 都停在第一句；滑鼠與模擬觸控可逐句前進。候選在按住和重複訊號期間停在原句，放開後進第二句。第二句逐字中按 Space 會顯完當句，再按才進第三句；A 讀第四句，滑鼠和模擬觸控各前進一句。Tab 加 Enter 能結束序章。另有四項測試覆蓋入場與離場防誤觸、暫停時鬆開及不可略過片段。[序章實拍](initial-controls/story.webp) · [可重跑的操作探針](tools/surface-input.gd)

新舊兩包各自顯示首句時，兩個視窗的實拍 PNG 都與同尺寸控制組逐位元組相同。正式登記資料也逐位元組相同，共 14 個場景、六章 36 關及三個營地活動，清單 SHA-256 為 `af0a33427e5c94c74dc9951a843cd8aa89682f581b4d4109800ba9f7e181ed95`。[清點程式](../training-manual/tools/registered.gd)

在有 X11 的 Godot 4.7.2 終端機執行以下指令。每次用不同的新目錄，將同一探針分別套入兩份 PCK。兩個尺寸及模擬瀏海會由探針設定。

```sh
mkdir -p "$OBS/empty" "$OBS/profile" "$OBS/out"
XDG_DATA_HOME="$OBS/profile" godot --display-driver x11 --rendering-method gl_compatibility \
  --rendering-driver opengl3 --disable-render-loop --audio-driver Dummy --fixed-fps 60 \
  --path "$OBS/empty" --main-pack "$PACK" \
  --script "$PROJECT/docs/validation/campaign-fieldbook/tools/surface-input.gd" -- "$OBS/out"
```

兩尺寸的通過只涵蓋這些流程。這輪未逐關手玩 36 關，目標玩家、實體手機、手把及 Windows 的驗收仍待進行。

