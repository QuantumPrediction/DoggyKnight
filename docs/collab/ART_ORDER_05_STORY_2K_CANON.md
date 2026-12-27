# Art Work Order 05 — 2K Storybook Panels Canon Overhaul (38 Remaining Panels → 39/39 Complete!)

> **Status**: **ACTIVE — Assigned to ChatGPT (Storybook Art Director)**  
> **Reviewer**: Antigravity (ASGA Live OpenGL Visual Audit & Mobile Release Gate)  
> **Base Branch**: `claude/sleepy-hawking-8cvkvl` (or `feat/v153-art-order-05-story-2k-framework` before framework PR merge)  
> **Target PR Branch**: `art/order-05-story-2k-wave1` (then `wave2`, `wave3` — OR single branch `art/order-05-story-2k-canon` if done together)  
> **Machine-Readable SSOT**: [`docs/collab/art_order_05_spec.json`](art_order_05_spec.json)  
> **Automated Installer / Auditor**: [`tools/art/story_2k_pipeline.py`](../../tools/art/story_2k_pipeline.py)  
> **Live OpenGL Harness**: [`tools/capture_story_2k_audit.tscn`](../../tools/capture_story_2k_audit.tscn)

---

## 0. Copy-Paste Dispatch Prompts for Owner → ChatGPT

### Option A — Full Wave-by-Wave Dispatch (Recommended: Wave 1 First, Then Wave 2 & Wave 3)

> **Send this verbatim to ChatGPT (Wave 1 — Ch.1 & Ch.2, 13 Panels):**
> ```text
> 請以《黃金騎士（Golden Knight / DoggyKnight）》繪本美術總監身分，執行倉庫內的《Art Work Order 05》（docs/collab/ART_ORDER_05_STORY_2K_CANON.md 與 docs/collab/art_order_05_spec.json）之 **Wave 1（第 1–2 章共 13 張 2K 繪本插畫）**。
>
> 1. 先拉取最新分支（若 PR #89 尚未合併請由 feat/v153-art-order-05-story-2k-framework 開出 art/order-05-story-2k-wave1；若已合併則由 claude/sleepy-hawking-8cvkvl 開出），切勿直接修改預設分支。
> 2. 執行 `python3 tools/art/story_2k_pipeline.py --extract-refs /tmp/ao05_refs --wave wave1`，取得每格對應的既有原畫（`<id>_ref.png`）與官方風格基準圖（`_STYLE_ANCHOR_ending_3.png`）。
> 3. **風格絕對紅線**：每張圖必須 100% 延續你原先在 `story_1..6.png`、`round_table_homecoming.webp` 與 `ending_3.webp` 建立的「**溫潤金色油畫感／厚塗水粉童話繪本（Luminous Golden Painterly Gouache）**」風格與近中景張力構圖（角色佔畫面 60–75%、飽滿寶藍與鎏金光澤、柔潤體積光束、**嚴禁淡彩素描墨線漫畫風、嚴禁遠景小人、嚴禁邊框／文字／對話框／Zzz、嚴禁出現人類五指手掌或人臉**），忠實承襲 `<id>_ref.png` 的角色與 ART_ORDER_03 劇情連續性，升級為原生 4:3 `1344×1008` 超高清原畫！
> 4. 依序執行：
>    - 拍攝舊版實機畫面：`xvfb-run -a -s "-screen 0 1200x2000x24 -ac +extension GLX +render" godot --path . --rendering-driver opengl3 --audio-driver Dummy res://tools/capture_story_2k_audit.tscn -- --wave=wave1 --out=/tmp/ao05_before`
>    - 安裝 13 張 2K 成品：`python3 tools/art/story_2k_pipeline.py --install /tmp/ao05_gen_w1 --wave wave1`
>    - 匯入與拍攝新版實機畫面：`godot --headless --path . --import` 後重跑上方擷取指令輸出至 `/tmp/ao05_after`
>    - 合成前後對比圖：`python3 tools/art/story_2k_pipeline.py --stitch --before /tmp/ao05_before --after /tmp/ao05_after --out docs/validation/art-order-05/wave1`
>    - 執行完整驗收：`python3 tools/art/story_2k_pipeline.py --audit --require-wave wave1 && python3 export/preflight_mobile.py && bash tools/run_tests.sh test_v130_planb_hd_visuals`
> 5. 嚴格遵守授權寫入路徑（僅改 `assets/illustrated/hd/story/**`、`docs/HD_ART_MANIFEST.json`、`docs/validation/art-order-05/**`），絕對不要更動 `platform/` 任何 SDK 旗標或舊版 `story_1..6.png`，完成後推送並建立 Draft PR（勿自行合併），附上對比圖回報即可。
> ```

> **Wave 2 Follow-up Prompt (Ch.3 & Ch.4, 12 Panels):** Replace `--wave wave1` with `--wave wave2`, branch `art/order-05-story-2k-wave2`, output `docs/validation/art-order-05/wave2`.
>
> **Wave 3 Follow-up Prompt (Ch.5, Ch.6 & Epilogue, 13 Panels → 39/39 Complete!):** Replace `--wave wave1` with `--wave wave3`, branch `art/order-05-story-2k-wave3`, output `docs/validation/art-order-05/wave3`.

---

## 1. Why This Work Order Exists (Forensic Style Audit)

- All **36/36 campaign arenas (`1080×1920`)** and **8/8 playable heroes (`1440×810`)** are already merged at 2K Retina (`v1.5.2`).
- Only the **38 remaining storybook cutscene illustrations** (`37` legacy `443×443` cells on `assets/illustrated/story_1..6.png` + `1` grand epilogue `640×480` `assets/story/round_table_homecoming.webp`) remain below 2K.
- An earlier attempt (closed PR #88) rendered them in pale ink-and-watercolor with zoomed-out framing; the owner rejected that draft because it diverged from **ChatGPT's signature luminous golden painterly storybook canon** already beloved in `story_1..6.png`, `round_table_homecoming.webp`, and `assets/illustrated/hd/story/ending_3.webp` (`1344×1008`).
- **Mission**: ChatGPT faithfully upgrades **its own 38 compositions** to native `4:3` **`1344×1008` 2K painterly masterpieces** using the exact legacy cell (`<id>_ref.png`) + `_STYLE_ANCHOR_ending_3.png` as visual locks!

---

## 2. Style Canon Bible (Non-Negotiable Visual DNA)

| Dimension | REQUIRED Canon (`story_1..6.png` & `ending_3.webp`) | STRICTLY FORBIDDEN (Auto-VETO) |
| :--- | :--- | :--- |
| **Painting Medium** | Rich, warm **painterly fairytale gouache & classical oil-glazed storybook illustration** with luminous layered brushstrokes and sculpted lighting. | Thin sketchy pen-and-ink comic line art, pale washed-out watercolor washes, flat anime cel-shading, plastic 3D CGI. |
| **Color & Lighting** | Deep royal sapphire blues, gleaming burnished gold armor & trim, honeyed volumetric sunrise/sunset god rays or dramatic silver-indigo moonlight, rich tonal depth & saturation (`story_2k_pipeline.py --audit` checks saturation harmony vs legacy cell!). | Desaturated pastel/beige tint, flat even lighting, low contrast. |
| **Framing & Composition** | Expressive **mid-close cinematic framing** where characters fill **60–75%** of the `4:3` canvas, with foreground botanical/architectural depth framing the scene. | Zoomed-out wide-angle rooms with tiny distant characters. |
| **Anatomy Iron Law** | **100% Pure Dog / Animal Fairy-Tale Kingdom**: every knight, citizen, wizard, and **Samoyed Lady of the Lake** has **fluffy canine paws**. | **ZERO human 5-fingered hands**, zero human faces, zero blood/gore. |
| **Clean Canvas** | Edge-to-edge full-bleed `4:3` painting (`1344×1008` opaque RGB). | No borders, no picture frames, no text, no speech bubbles, no `Zzz` letters, no UI elements. |

---

## 3. Character Visual Continuity Lock

| Character | Breed & Canonical Appearance (Must Match Across All 39 Panels) |
| :--- | :--- |
| **Goldie (`prologue_4` ONLY)** | Unarmored young creamy Golden Retriever pup wearing **ONLY a simple navy-blue star bandana** (NO plate armor, NO royal cape yet). |
| **Goldie (Armored / King)** | Creamy Golden Retriever knight in **gleaming silver-and-gold lion-crested plate armor** & **royal sapphire-blue cape with golden filigree** (adds gleaming golden crown from `c3_ending_2` onward). |
| **Bedivere** | Stout loyal **English Bulldog knight** in blue-and-gold plate armor with large royal blue shield bearing golden lion / fleur-de-lis. |
| **Merlin** | Elderly white-bearded **Shih Tzu wizard** wearing **midnight-blue pointed starry hat & starry robes**, round spectacles, holding wooden staff topped with a glowing golden star/crystal. |
| **Lancelot** | Proud **Shiba Inu lancer knight** in polished silver armor with **royal blue feather-plumed visor helmet** and silver lance. |
| **Green Knight** | Cheerful giant **leafy topiary canine guardian** with mossy leaf-armor & twig antlers (never human face!). |
| **Lady of the Lake** | Ethereal snow-white **Samoyed spirit** with delicate golden-pearl tiara, flowing aquamarine water-silk gown, and **fluffy white Samoyed paws (STRICTLY ZERO human hands!)**. |
| **Morgana** | Graceful reddish-amber **Fox sorceress** in gold-embroidered deep royal purple cloak & amethyst crescent staff (mysterious profile in `ending_2`; warm/smiling from `c3_ending_2` onward). |
| **Tristan** | Cheerful **Pembroke Corgi bard knight** in sky-blue gold-trimmed cloak, satchel, and gleaming golden harp (appears from **Ch.4** onward ONLY). |
| **Gawain** | Massive warm-hearted **St. Bernard mountain knight** in **orange-gold plaid cloak**, wooden rescue barrel at collar, and giant warhammer (appears from **Ch.5** onward ONLY). |
| **Mordred** | Sleek proud **black-and-tan Doberman dark knight** in gold-etched charcoal-black armor, dark cloak, and purple-glowing scabbard (silhouette in `c4_ending_3`; redeemed & smiling in `c6_ending_3`/`c6_ending_4`/`round_table_homecoming`). |

---

## 4. Complete 38-Panel Production Schedule (Plus 1 Shipped Anchor = 39 Total)

> Exact prompts, dialogue script hooks, and `ART_ORDER_03` anti-spoiler locks are stored in [`docs/collab/art_order_05_spec.json`](art_order_05_spec.json) and auto-exported to `prompts_wave*.md` when running `--extract-refs`.

### Wave 1 — Chapters 1 & 2 (`13` Panels; completes Ch.1 `8/8` + Ch.2 `6/6`)

| `#` | `panel_id` | Legacy Ref Cell | Key Continuity / Anti-Spoiler Rule |
| :-: | :--- | :--- | :--- |
| 1 | `prologue_1` | `story_1.png` `(0,0)` | Empty royal lion throne + golden crown on crimson pillow; NO dogs. |
| 2 | `prologue_2` | `story_1.png` `(1,0)` | **Also powers interactive `ExcaliburPullOverlay`!** Keep sword centered-right in glowing sunrise. |
| 3 | `prologue_3` | `story_1.png` `(2,0)` | **3 unnamed arrogant knights only** (Greyhound, Poodle, Husky) failing to pull sword. NO main cast! |
| 4 | `prologue_4` | `story_1.png` `(3,0)` | **Unarmored young Goldie pup in blue star bandana ONLY** leaping after flying stick. |
| 5 | `ending_1` | `story_1.png` `(0,1)` | Hollow empty black armor slumped on bridge; violet magic smoke rising; ZERO injury. |
| 6 | `ending_2` | `story_1.png` `(1,1)` | Fox Morgana in purple cloak on moonlit Camelot battlements under huge full moon. |
| — | `ending_3` | `story_1.png` `(2,1)` | **ALREADY SHIPPED (`assets/illustrated/hd/story/ending_3.webp`) — DO NOT OVERWRITE! Style Anchor.** |
| 7 | `teaser_1` | `story_1.png` `(3,1)` | Sunlit circular hall, empty inlaid oak Round Table & sapphire chairs with Excalibur on top. |
| 8 | `c2_prologue_1` | `story_2.png` `(0,0)` | Purple fairy thorn vines over Camelot street; town dogs peacefully asleep. NO `Zzz`. |
| 9 | `c2_prologue_2` | `story_2.png` `(1,0)` | **Generic Camelot guard dogs ONLY** asleep on Round Table. NO Goldie/Lancelot/Morgana/Ch.3–5 cast! |
| 10 | `c2_ending_1` | `story_2.png` `(2,0)` | Leafy Green Knight hound shaking paws with Goldie + Bedivere + Lancelot + Merlin ONLY. |
| 11 | `c2_ending_2` | `story_2.png` `(3,0)` | Round Table awoken cheering: Goldie, Bedivere, Lancelot, Merlin, Green Knight + guards ONLY. |
| 12 | `c2_ending_3` | `story_2.png` `(0,1)` | Midnight violet fog curling through window toward sleeping Merlin (hat & books on nightstand). |
| 13 | `teaser_2` | `story_2.png` `(1,1)` | Lavender dusk Misty Lake reflecting island gothic spire wrapped in purple magic ribbons. |

### Wave 2 — Chapters 3 & 4 (`12` Panels; completes Ch.3 `6/6` + Ch.4 `6/6`)

| `#` | `panel_id` | Legacy Ref Cell | Key Continuity / Anti-Spoiler Rule |
| :-: | :--- | :--- | :--- |
| 14 | `c3_prologue_1` | `story_3.png` `(0,0)` | Sunrise over serene Misty Lake, water lilies, distant island tower. |
| 15 | `c3_prologue_2` | `story_3.png` `(1,0)` | **CRITICAL**: Samoyed Lady of the Lake rising from lake with **fluffy white dog paws (ZERO human hands!)**. |
| 16 | `c3_ending_1` | `story_3.png` `(2,0)` | Sunset tower top: downcast Fox Morgana beside fallen staff; kneeling Goldie offering a leafy twig. |
| 17 | `c3_ending_2` | `story_3.png` `(3,0)` | Coronation: crowned Goldie + Bedivere + Lancelot + Merlin + Lady of the Lake + redeemed Morgana ONLY. |
| 18 | `c3_ending_3` | `story_3.png` `(0,1)` | Sunset fetch meadow: crowned Goldie chasing stick tossed by Morgana + Ch.1–3 cast ONLY. |
| 19 | `teaser_3` | `story_3.png` `(1,1)` | Split waterline: orange sunset ocean above, glowing emerald sunken city of Lyonesse below. |
| 20 | `c4_prologue_1` | `story_4.png` `(0,0)` | Goldie, Bedivere and the town dogs sniff the air outside the empty granary with their paws empty. |
| 21 | `c4_prologue_2` | `story_4.png` `(1,0)` | Sunset shoreline: Corgi bard Tristan stepping from lantern-lit rowboat holding golden harp. |
| 22 | `c4_ending_1` | `story_4.png` `(2,0)` | Underwater marble palace: dark wolf-trident curse shattering; Goldie offering bone to smiling crowned Kraken. |
| 23 | `c4_ending_2` | `story_4.png` `(3,0)` | The Ch.1–4 friends and a village baker share fish, bread and apples laid directly on the seaside table (**NO Gawain yet!**). |
| 24 | `c4_ending_3` | `story_4.png` `(0,1)` | Moonlit cliff: sleek Doberman knight Mordred in dark cloak gazing across bay at Camelot. |
| 25 | `teaser_4` | `story_4.png` `(1,1)` | Monumental half-snow / half-lava peak with glowing White & Red Dragon eyes in clouds. |

### Wave 3 — Chapters 5, 6 & Grand Epilogue (`13` Panels → `39/39 = 100% Complete!`)

| `#` | `panel_id` | Legacy Ref Cell | Key Continuity / Anti-Spoiler Rule |
| :-: | :--- | :--- | :--- |
| 26 | `c5_prologue_1` | `story_5.png` `(0,0)` | **Bedivere guards Camelot and waves from the gate** as **ONLY Goldie & Lancelot** set off for the mountain (**NO Gawain!**). |
| 27 | `c5_prologue_2` | `story_5.png` `(1,0)` | Autumn trail toward split snow/fire mountain: **ONLY Goldie & Lancelot** walking (**NO Gawain!**). |
| 28 | `c5_ending_1` | `story_5.png` `(2,0)` | Tired friendly Red & White Dragons resting with intertwined tails puffing tiny clouds. |
| 29 | `c5_ending_2` | `story_5.png` `(3,0)` | Goldie measuring both dragons' tails with a wooden stick as Red & White Dragons laugh with Gawain & friends. |
| 30 | `c5_ending_3` | `story_5.png` `(0,1)` | Crimson sunset Camelot battlements raising tall tattered **Black Wolf banner** with Shadow Knights. |
| 31 | `teaser_5` | `story_5.png` `(1,1)` | Autumn plains with advancing Shadow Knight army & Black Wolf banners beneath red maple leaves. |
| 32 | `c6_prologue_1` | `story_6.png` `(0,0)` | Occupied Camelot gates draped in Black Wolf banners with Shadow Knight sentinels. |
| 33 | `c6_prologue_2` | `story_6.png` `(1,0)` | Sunset hill campfire around outdoor round table: Goldie, Bedivere, Lancelot, Tristan, Gawain, Morgana. |
| 34 | `c6_ending_1` | `story_6.png` `(2,0)` | Avalon Hill: cracked purple scabbard, shadow knights turning to autumn leaves, Goldie offering paw to kneeling Mordred. |
| 35 | `c6_ending_2` | `story_6.png` `(3,0)` | **CRITICAL**: Avalon lakeside — Goldie returning Excalibur to Samoyed Lady of the Lake (**fluffy white paws, ZERO human hands!**). |
| 36 | `c6_ending_3` | `story_6.png` `(0,1)` | Grand Camelot Round Table reunion with ALL heroes (incl. Morgana & smiling Mordred) + Red & White Dragons at windows! |
| 37 | `c6_ending_4` | `story_6.png` `(1,1)` | Grand sunset meadow finale: crowned King Goldie leaping after stick while entire cast cheers! |
| 38 | `round_table_homecoming` | `assets/story/round_table_homecoming.webp` | Direct `640×480` → `1344×1008` 2K upgrade of lakeside sunset picnic (Goldie chasing stick + Mordred, Morgana, Lady of the Lake under oak tree). |

---

## 5. Turnkey Execution & Automated Verification Commands

Run every wave cleanly with zero manual `.import` or manifest editing:

```bash
# Step 1: Extract legacy reference cells + _STYLE_ANCHOR_ending_3.png + prompt sheet
python3 tools/art/story_2k_pipeline.py --extract-refs /tmp/ao05_refs --wave wave1

# Step 2: Capture BEFORE live OpenGL 540x960 screenshots
xvfb-run -a -s "-screen 0 1200x2000x24 -ac +extension GLX +render" \
  godot --path . --rendering-driver opengl3 --audio-driver Dummy \
  res://tools/capture_story_2k_audit.tscn -- --wave=wave1 --out=/tmp/ao05_before

# Step 3: Place generated raw images (<panel_id>.png/.jpg/.webp, >= 1024x768) in /tmp/ao05_gen_w1
#         and install to assets/illustrated/hd/story/ + auto-write .import & HD_ART_MANIFEST.json
python3 tools/art/story_2k_pipeline.py --install /tmp/ao05_gen_w1 --wave wave1

# Step 4: Reimport in Godot & capture AFTER live OpenGL 540x960 screenshots + stitch comparisons
godot --headless --path . --import
xvfb-run -a -s "-screen 0 1200x2000x24 -ac +extension GLX +render" \
  godot --path . --rendering-driver opengl3 --audio-driver Dummy \
  res://tools/capture_story_2k_audit.tscn -- --wave=wave1 --out=/tmp/ao05_after
python3 tools/art/story_2k_pipeline.py --stitch \
  --before /tmp/ao05_before --after /tmp/ao05_after --out docs/validation/art-order-05/wave1

# Step 5: Mandatory Automated Gates (ALL MUST PASS)
python3 tools/art/story_2k_pipeline.py --audit --require-wave wave1
python3 export/preflight_mobile.py
bash tools/run_tests.sh test_v130_planb_hd_visuals
```

---

## 6. Strict Write Boundaries & Antigravity Sentry Acceptance Gate

- **Allowed Write Paths**: `assets/illustrated/hd/story/**`, `docs/HD_ART_MANIFEST.json`, `docs/validation/art-order-05/**`.
- **Strictly Forbidden**:
  - Do NOT overwrite `assets/illustrated/hd/story/ending_3.webp` or legacy `assets/illustrated/story_1..6.png`.
  - Do NOT touch `platform/**` (all 5 live SDK flags MUST remain `false`), `core/`, `game/`, `ui/`, `i18n/`, or `.github/workflows/`.
  - Do NOT merge into `claude/sleepy-hawking-8cvkvl` — always open a **Draft PR** for Antigravity live OpenGL Sentry audit & owner visual sign-off!
- **Estimated Payload Impact**: All 38 panels at `1344×1008` WebP Q94 add only **`~20–24 MiB`** total, keeping estimated mobile PCK near **`~205–210 MiB` << `500 MiB`** budget.
