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
