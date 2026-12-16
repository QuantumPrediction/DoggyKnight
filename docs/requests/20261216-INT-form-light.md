# 整合合約：角色的立體受光（2026-12-16 · INT）

**來由**：擁有人說明要求——角色造型是我們自己的，要達到的是參考影片（寶可夢動畫）那種**構建角色外觀的水準與質感**，不是抄它的造型。這個工作階段沒有繪圖工具，重畫做不到；這份合約做的是不需要新圖就能做的那一部分：讓光順著角色身體的形狀打上去。

| 項目 | 內容 |
| --- | --- |
| 新資產 | 77 張「受光圖」`assets/illustrated/hd/form/<代號>.webp`：由既有的角色畫推算（輪廓往內的距離＋筆觸明暗），R、G = 表面朝向，B = 厚度；版面與原圖相同。工具 [`tools/art/build_form_light.py`](../../tools/art/build_form_light.py)（只用 NumPy、SciPy、Pillow）。**畫本身一筆都沒有動。** 清單批次 `planb_batch_6_v140_form_light` |
| 繪製 | `StoryArt.lit(tex)`：與 `fine(tex)` 同一格，另外把受光圖包進 `CanvasTexture`（著色器用 `NORMAL_TEXTURE` 讀）。只有戰鬥繪製路徑（`actor_skin.gd`、`worn_gear.gd`、`boss_paint.gd`）改用它；`fine()` 與格子的合約不變 |
| 著色器 | `scene_light.gdshaderinc` 新增 `form_facing`、`form_lit`、`form_energy`；`hero_ink`、`hit_flash`、`boss_living` 三個著色器引用。沒有受光圖的東西沿用原本的描邊式畫法 |
| 光的資料 | [`data/levels/form_light.tres`](../../data/levels/form_light.tres)（`FormLightTuning`）：主光方向、暗面與亮面的份量、每一章的輪廓光與暗面色調、總開關。`FormLight.apply(chapter)` 由 `arena.gd` 在進場與換關時呼叫 |
| 專案設定 | `project.godot` `[shader_globals]` 新增 `dk_form_key`、`dk_form_shadow`、`dk_form_rim` |

**不變的事（有測試守住）**：傷害、出招時間、忠誠度、亂數序列、存檔 v13、`EventBus`；格子的位置與大小；2 倍高清圖本身；舊圖沒有刪除或覆蓋。總開關（資料檔 `enabled`）關掉後，畫出來的與加入這個功能之前相同。

**沒有做**：沒有新畫或重畫任何角色；沒有把任何圖或資料送到外部服務；沒有動鏡頭與角色在畫面上的大小。
