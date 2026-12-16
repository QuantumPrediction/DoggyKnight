# v1.4.0 順暢動作圖：跑步與出招的中間畫格、騎士墨線加工

日期：2026-12-16。分支 `claude/keen-darwin-op0wyz`（接續 `8867853`，尚未開 PR）。

擁有人看過立體 Q 版公仔的試作後決定回到繪本角色，要求「角色更精緻、動作更流暢、高清、走路與戰鬥更高品質更多細節，並提供樣本照片」。

## 找到的原因

1. 側面跑步一圈只有 8 個姿勢，遊戲每秒畫 60 幀，所以同一個姿勢會停 3 幀左右再跳到下一個；之前用「把前後兩個姿勢疊在一起淡入淡出」來磨圓，換姿勢的那一兩幀頭和腳邊會有殘影（見 `01_run_before_after.jpg` 上排第 1、4 幀）。上下跑步一圈更只有 4 個姿勢。
2. 騎士的動作圖放大後偏軟，線條與盔甲、毛髮的層次不如站立圖；法師與弓箭手的動作圖本來就有線稿。

## 做了甚麼（只改「畫哪一張」；移動、碰撞、出招時間、數值、存檔、`EventBus` 都沒有動；舊圖一張都沒有刪）

- **中間畫格**（[`tools/art/build_motion_flow.py`](../../../tools/art/build_motion_flow.py)，離線工具）：在既有的相鄰兩個姿勢之間，用補幀模型 RIFE 算出真正的中間畫格。顏色與輪廓分開補，所以沒有去背色的殘邊。
  - 側面跑步：8 個姿勢 → 一圈 **24 張**（騎士、法師、弓箭手）。
  - 上下跑步：正面、背面各 4 拍 → 各 **8 張**。
  - 斜向跑步：3 個姿勢 → 5 張（六位角色）。
  - 出招：出手 → 揮過 → 收招 → 回到站立，中間各補 1 張；放開蓄力後出手的姿勢先停一下（打擊點看得清楚），再一路順到收招。
- **騎士墨線加工**（[`tools/art/ink_finish.py`](../../../tools/art/ink_finish.py)）：在既有的 7 張騎士高清動作圖上加強原本就有的輪廓線與盔甲、毛髮的明暗（見 `04_knight_detail.jpg`）。
- **遊戲端**：[`StoryArt.flow_*`](../../../ui/illustrated/art_catalog.gd) 取中間畫格；[`actor_skin.gd`](../../../ui/illustrated/actor_skin.gd) 跑步與出招改用它，不再疊兩張姿勢；[`worn_gear_sockets.gd`](../../../ui/illustrated/worn_gear_sockets.gd) 讓武器、護甲外觀的掛點跟著中間畫格走。「減少動態」開啟時沿用原本的姿勢。
- 新圖 15 組放在 `assets/illustrated/hd/sprites/motion/flow_*.webp`（WebP Q94）與 1 倍底圖 `assets/illustrated/motion/flow_*.webp`，記在 [`docs/HD_ART_MANIFEST.json`](../../HD_ART_MANIFEST.json)（57 → 72 筆）。

## 樣本照片

| 檔案 | 內容 |
| --- | --- |
| `01_run_before_after.jpg` | 騎士跑步，遊戲裡連續 8 幀（固定 60 幀、iPhone `1170×2532` 實拍後裁出角色）。上排是改動前的版本（`8867853`），下排是現在。 |
| `02_attack_before_after.jpg` | 騎士出招，放開蓄力後連續 8 幀，新舊並排。 |
| `03_run_mage_before_after.jpg`、`03_run_archer_before_after.jpg` | 法師、弓箭手跑步，新舊並排。 |
| `04_knight_detail.jpg` | 騎士動作圖墨線加工前後（同一張畫放大 1.5 倍）。 |
| `05_in_betweens.jpg` | 三個職業：兩個原姿勢之間補的 2 張中間畫格。 |
| `06_fullscreen.jpg` | 現在的整個遊戲畫面（三個職業）。 |
| `07_run_slowmo.gif` | 慢動作對比動畫（約 0.4 倍速）。這一張是用遊戲的畫格、照遊戲的節拍排出來的示意，不是錄影；左邊照舊程式的交融公式重現。 |

實拍工具：[`tools/capture_motion_flow.tscn`](../../../tools/capture_motion_flow.tscn)（軟體 OpenGL、`--fixed-fps 60`）。「之前」那一排是把同一支工具放到 `8867853` 的程式上跑出來的。

## 實測

- Godot 九組測試 **`1,490` 項 0 失敗**（mobile 274、core 69、line_a 320、line_b 250、line_c 232、line_d 203、integration 61、equipment 67、routes 14）。新增 [`test_v140_motion_flow.gd`](../../../tests/mobile/test_v140_motion_flow.gd) 7 項：圖與格子、原姿勢原樣保留、中間畫格是一張完整的圖而不是兩張疊影（量有顏色的面積）、相位對應、出招順序、掛點、遊戲裡實際畫的是哪一張、「減少動態」。
- Web `32 / 32`；手機預檢 `8 / 8`。
- 雙平台 PCK：Android `140,935,360 B`／iOS `140,935,424 B`（`134.41 MiB`，比上一批多 `11.3 MiB`）< `500 MiB`；隔離讀回新增 `MOTION_FLOW_PCK_OK`，其餘 `CHARACTER_HD_PCK_OK`、`BOSS_LIVING_PCK_OK`、`FRONTIER_HUNT_PCK_OK`、`PACK_OK` 照舊通過。
- 5 個 live SDK 旗標維持 `false`。
- 另外抽查：騎士穿最高階武器與護甲外觀時跑步（側面 12 幀、正面 6 幀），配件跟著中間畫格走，沒有看到跳動。

## 還不能宣稱

- **沒有新畫的圖**。中間畫格是由既有姿勢補幀算出來的，造型與原本的姿勢相同；墨線加工是加強原有的線條與明暗，不是重畫。
- 跑步時雙腿前後交錯的幾處（側面一圈 2 處、法師 3 處；上下跑步每一拍），補出來的腿不乾淨，改成上半身用中間畫格、腿沿用較近那張原姿勢的腿。騎士與法師「揮過 → 收招」沒有中間畫格。
- 尊爵三位角色（盾衛、風暴織者、黎明騎士）的側面與上下跑步仍是原本的兩格（斜向有補）；小怪、同伴、頭目這一輪沒有動。
- 只有雲端軟體 OpenGL 的實拍。真機上是否真的更順、幀率與記憶體（跑步貼圖由 `2048×768` 變 `3072×1536`）需要 F1 實機確認。

## 第二批（同日）：同伴、小怪、尊爵角色的順暢跑步

擁有人看過第一批後要求「把補幀做法推到尊爵角色、同伴和小怪」。這一批在[草稿 PR #82](https://github.com/QuantumPrediction/DoggyKnight/pull/82) 內。

### 做了甚麼（同樣只改「畫哪一張」；移動、碰撞、出招時間、數值、存檔、`EventBus` 沒有動；舊圖一張都沒有刪）

- 這些角色原本跑步只有 **2 個姿勢**輪流。新工具 [`tools/art/build_cast_flow.py`](../../../tools/art/build_cast_flow.py) 在兩個姿勢之間補 2 張中間畫格，遊戲裡來回播放（一、補、補、二、補、補），一圈由 2 張變 **6 個相位**：
  - 同伴 4 位：貝德維爾、蘭斯洛特、崔斯坦、高文（`flow_party_sheet`）。
  - 小怪 13 種：稻草人、烏鴉、空殼盔甲、石像鬼、魔法書、影狼、狐火、水母、寄居蟹、雪人、火蜥蜴、影子騎士、稻草人弓兵（`flow_foes_meadow`／`flow_foes_magic`／`flow_foes_elements`／`flow_extra_cast`）。
  - 尊爵角色 3 位：聖盾守衛、風暴術士、黎明騎士的側面、正面、背面跑步（`flow_run_<角色>`）。
  - 會斜向走位的 3 個角色（貝德維爾、稻草人、稻草人弓兵）的斜向兩步（`flow_walk_<角色>`，有高清版）。
- 原本每個姿勢的切割大小不一。產圖時先把姿勢放回對位好的同一張畫布，四格共用同一個位置，腳底不會跳（有測試量原姿勢前後的位置）。
- 遊戲端：[`StoryArt.flow_actor`／`flow_run`／`flow_walk`](../../../ui/illustrated/art_catalog.gd)；[`actor_skin.gd`](../../../ui/illustrated/actor_skin.gd) 在跑步動畫播放中改畫這些格。「減少動態」、停格的動畫（圖鑑、擺拍）與有活畫的頭目照原本的姿勢。
- 新圖 11 組：8 張在 `assets/illustrated/motion/`（來源圖本身是 1 倍，所以只有 1 倍），3 張走位圖另有高清版在 `assets/illustrated/hd/sprites/motion/`（高清清單 72 → 75 筆）。來源檔合計約 3.9 MB。

### 樣本照片

| 檔案 | 內容 |
| --- | --- |
| `08_minions_before_after.jpg` | 烏鴉、影狼、空殼盔甲、火蜥蜴跑步，遊戲裡連續 10 幀。上排只畫原本的兩個姿勢，下排是現在。 |
| `09_companions_before_after.jpg` | 四位同伴跟著主角跑，同樣的對比。 |
| `10_premium_before_after.jpg` | 尊爵三位角色的側面、正面、背面跑步。 |
| `11_cast_in_betweens.jpg` | 六個角色：兩個原姿勢之間補的 2 張中間畫格（直接取自圖檔）。 |
| `13_cast_run_slowmo.gif` | 影狼、蘭斯洛特、聖盾守衛的慢動作對比（把連續 12 幀放慢約 8 倍播放）。 |
| `12_camera_closeup_test.jpg` | **不是這一批的功能**：把鏡頭拉近 1.35／1.6 倍的試拍，給擁有人判斷角色是否「太小看不出精緻」。遊戲裡沒有這個鏡頭。 |

實拍工具：[`tools/capture_cast_flow.tscn`](../../../tools/capture_cast_flow.tscn)（軟體 OpenGL、`--fixed-fps 60`、`1170×2532`）。上排的對照組是同一支工具加 `FLOW_PLAIN=1`（開「減少動態」，只畫原本兩個姿勢；這個模式同時關掉了傾身等動作補間，所以身體姿態比真正的舊版略呆板）。工具另外把每一幀畫的是哪一格寫進 `cells.log`：27 段跑步全部畫在 `flow_*` 圖上。

### 實測（最終程式）

- Godot 九組測試 **`1,500` 項 0 失敗**（mobile 284、core 69、line_a 320、line_b 250、line_c 232、line_d 203、integration 61、equipment 67、routes 14）。新增 [`test_v140_cast_flow.gd`](../../../tests/mobile/test_v140_cast_flow.gd) 10 項：圖與格子、時鐘換算、原姿勢落在原位、中間畫格是完整的一張圖（量有顏色的面積）、小怪／同伴／尊爵角色跑步時真的畫到補間、減少動態沿用原姿勢、尊爵角色腳底線對齊。
  - 第一次整套回歸有 1 項失敗（`test_illustrated.gd`：停在某一格、沒有播放的動畫被換成補間格）；已改成只有「正在播放」的跑步動畫才用補間，之後在最終程式上整套重跑通過。
- Web `32 / 32`；手機預檢 `8 / 8`。
- 雙平台 PCK：Android `146,499,456 B`／iOS `146,499,520 B`（`139.71 MiB`，比第一批多 `5.3 MiB`）< `500 MiB`；隔離讀回新增 `CAST_FLOW_PCK_OK`，其餘 `MOTION_FLOW_PCK_OK`、`CHARACTER_HD_PCK_OK`、`BOSS_LIVING_PCK_OK`、`FRONTIER_HUNT_PCK_OK`、`PACK_OK` 照舊。
- 5 個 live SDK 旗標維持 `false`。

### 還不能宣稱

- **沒有新畫的圖**。中間畫格由既有的兩個跑步姿勢補幀而來；角色造型、細節與原本相同。
- 黎明騎士背面跑步、稻草人弓兵正面走位：兩個姿勢左右對調，補出來不乾淨，**沒有補**（沿用原本兩個姿勢）。稻草人弓兵側面跑步兩個姿勢一個拿弓一個握拳，上半身沿用原姿勢，只有腿是補的。
- 尊爵角色的出招（舉劍 → 刺出等）試過補幀，動作太大補不乾淨，**沒有做**；同伴與小怪的出招本來就只有一個姿勢，也沒有動。頭目沒有動（另有活畫）。
- 一圈跑步仍然只有兩個手繪姿勢，補間讓它變順，但不會變成手繪的 8 格跑步循環。
- 只有雲端軟體 OpenGL 的實拍；真機觀感、幀率（跑步中的小怪現在每一幀都對一次時鐘）需要 F1 實機確認。
