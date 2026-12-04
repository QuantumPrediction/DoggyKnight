# ART_ORDER_01 — Commercial Visual Upgrade Pack (For ChatGPT / Codex)

Issued by: Antigravity (Lead Architect & Visual Auditor) · Date: 2026-12-04
Target Branch Base: `antigravity/dual-ai-commercial-foundation` (or merged default branch once PR #53 + foundation land)
Reference Style Guides: `docs/ART_PROMPTS.json`, `assets/illustrated/class_codex/art.json`

---

## Producer One-Line Dispatch Prompt (Copy & Paste to ChatGPT / Codex)

> 請閱讀儲存庫中的 `docs/collab/DUAL_AI_PROTOCOL.md` 與 `docs/collab/ART_ORDER_01.md`，嚴格沿用 `docs/ART_PROMPTS.json` 的原版水粉繪本畫風與規格，使用 OpenAI `image_gen` 生成本工單的 4 組商業美術素材，放入指定路徑並更新 `docs/ART_MANIFEST.json`，開一個專注美術交件的 Draft PR（不要修改 `ui/`、`game/`、`core/` 程式碼）。

---

## Mandatory Shared Style Anchor (Keep 100% Consistent With Existing Game Art)

Every prompt MUST preserve the established Golden Knight visual DNA from `docs/ART_PROMPTS.json`:
- **Medium:** Premium hand-painted gouache storybook fantasy, finely drawn dark umber ink contours, authored brush textures.
- **Palette:** Warm honey gold, muted sage, midnight teal, aged brass, cream parchment.
- **Tone & Safety:** Charming anthropomorphic dogs in Arthurian medieval craft. **Zero blood, zero injuries, zero gore.** No 3D, no glossy plastic, no pixel art, no baked text, no UI chrome, no watermarks.
- **File Format:**
  - Opaque banners/scenes: **WebP quality 88, RGB** (Lanczos resampled to exact target dimensions).
  - Transparent atlases/sprites: **WebP lossless or quality 92 RGBA** (or PNG RGBA) with **genuine alpha = 0 transparent background** (no white matte, no checkerboard, no baked cell grid lines).

---

## Batch 1 — Lower 3 Premium Hero Action Banners (Matches Upper 3 `class_codex` Quality)

**Why (Commercial ROI):** Upper 3 heroes (`knight`, `mage`, `archer`) have rich `720×240` panoramic painted action banners (`assets/illustrated/class_codex/`), while the 3 paid/fund heroes (`shield_warden`, `storm_weaver`, `dawn_knight`, priced USD 3.99–11.99) only have square transparent cutouts, causing visual quality drop on the Character Select screen.

| Target File | Exact Size | Format | Character & Scene |
| :--- | :--- | :--- | :--- |
| `assets/illustrated/class_codex/shield_warden.webp` | `720 × 240` | RGB WebP (Q88) | **聖盾守衛 (Shield Warden)** — Sturdy golden-armored hound knight raising an ornate azure-and-brass kite shield in a sunlit castle courtyard, blocking incoming straw-scarecrow arrows with golden spark ripples, warm brass & royal blue dusk lighting. Hero positioned in left-center third so close-up crop `[80, 4, 240, 132]` frames face + shield cleanly. |
| `assets/illustrated/class_codex/storm_weaver.webp` | `720 × 240` | RGB WebP (Q88) | **風暴術士 (Storm Weaver)** — Sleek silver-and-amber canine storm mage in midnight-teal star cloak gliding across moonlit standing stones, channeling arcing cyan-gold lightning between outstretched brass staff and target scarecrows. Hero positioned in left-center third for close-up crop `[80, 4, 240, 132]`. |
| `assets/illustrated/class_codex/dawn_knight.webp` | `720 × 240` | RGB WebP (Q88) | **黎明騎士 (Dawn Knight)** — Radiant golden retriever paladin in gilded sun-crest armor and crimson-gold mantle sweeping a luminous dawn-light blade wave across an autumn Avalon ridge at sunrise. Hero positioned in left-center third for close-up crop `[80, 4, 240, 132]`. |

**Also update:** `assets/illustrated/class_codex/art.json` with `portrait_xywh_in_asset` and SHA-256 for all 3 new banners.
*Note:* Antigravity's `ui/screens/class_select.gd` is already wired to automatically pick up `assets/illustrated/class_codex/{shield_warden,storm_weaver,dawn_knight}.webp` the moment these files land!

---

## Batch 2 — High-Conversion Royal Shop Art Pack (`assets/illustrated/shop/`)

**Why (Commercial ROI):** `royal_outfitter.webp` (`1024×1536`) is a full vertical illustration that gets cropped behind the shop panel, and product rows need rich illustrated emblems to convert starter packs, gems, passes, and forge chests.

### 2A. Wide Merchant Header Banner
- **Target File:** `assets/illustrated/shop/shop_banner.webp`
- **Exact Size:** `720 × 240` (3:1 wide landscape), RGB WebP (Q88).
- **Composition:** Cozy medieval Arthurian royal outfitter's awning and lantern-lit oak counter seen from warm front-three-quarter angle. Friendly elderly dog shopkeeper (bespectacled corgi or spaniel in emerald apron) on the **right third** presenting a glowing brass chest and rolled scroll; hanging blue-and-gold royal pennants along top edge; **left 55% kept softly lit dark-teal/warm-amber negative space** so the golden title `"王室商店"` reads with high contrast. No text, no price tags.

### 2B. Shop Product & Pass Emblem Atlas
- **Target File:** `assets/illustrated/shop/shop_items_atlas.webp`
- **Exact Size:** `1024 × 512` (EXACTLY **4 columns × 2 rows**, 8 equal `256×256` cells, 15% transparent gutter per cell, true alpha = 0).
- **Cell Order (Left to Right):**
  - **Row 1, Col 0:** `starter_pack` — Ornate royal gift bundle: glowing leaf compass, small pouch of gold coins, and sparkling cyan gem ribboned in blue silk.
  - **Row 1, Col 1:** `remove_ads` — Golden royal wax seal with a smiling paw crest and sparkling laurel wreath (VIP / Royal Blessing token).
  - **Row 1, Col 2:** `growth_fund` — Illuminated Arthurian journey tome bound in cobalt velvet with brass clasp and overflowing cyan crystals.
  - **Row 1, Col 3:** `all_heroes` — Miniature round oak table emblem ringed by six tiny gleaming knightly crests (sword, staff, bow, shield, lightning, sunrise).
  - **Row 2, Col 0:** `gems_small` — Neat woven leather pouch spilling a handful of luminous faceted turquoise-cyan gems (`120`).
  - **Row 2, Col 1:** `gems_medium` — Brass-bound oak coffer brimming with sparkling cyan gems (`360`).
  - **Row 2, Col 2:** `gems_large` — Overflowing royal treasury chest radiant with cyan gems and gold trim (`800` / `1800`).
  - **Row 2, Col 3:** `forge_chest` — Enchanted Royal Forge Chest (aged brass & midnight teal, paw-shaped golden lock, glowing cyan-amber light rays peeking from lid — used for our new Royal Forge Chest gem sink!).

*Note:* Antigravity's `ui/shop/shop_panel.gd` automatically detects `shop_banner.webp` and `shop_items_atlas.webp` at runtime when present!

---

## Batch 3 — Crisp Storybook HUD & Camp Emblems (`assets/illustrated/ui/`)

**Why (Polish):** Replaces residual low-res pixel HUD icons (`icon_heart`, `level_badge`, `icon_snack`) and the blocky white camp petting heart bubble with cohesive high-res gouache craft.

- **Target File:** `assets/illustrated/ui/hud_emblems.webp`
- **Exact Size:** `1024 × 512` (EXACTLY **4 columns × 2 rows**, 8 equal `256×256` cells, 15% transparent gutter, true alpha = 0, bold silhouettes legible even downscaled to 20px).
- **Cell Order (Left to Right):**
  - **Row 1, Col 0:** `heart` — Glossy crimson-red enamel heart with delicate aged-brass rim.
  - **Row 1, Col 1:** `level_shield` — Blank ornate cobalt-and-brass heraldic shield badge (empty clean center for dynamic level number overlay).
  - **Row 1, Col 2:** `exp_crystal` — Faceted luminous turquoise experience gem.
  - **Row 1, Col 3:** `loyalty_paw` — Warm honey-gold paw print medallion with brass border.
  - **Row 2, Col 0:** `snack_bone` — Golden baked dog-bone biscuit tied with tiny sage ribbon.
  - **Row 2, Col 1:** `wave_banners` — Pair of crossed miniature royal blue & gold pennants.
  - **Row 2, Col 2:** `trophy_cup` — Small gleaming golden Arthurian goblet trophy.
  - **Row 2, Col 3:** `camp_heart_bubble` — Warm cream parchment speech puff with soft umber ink outline and a cute hand-painted rosy heart centered inside (replaces stark white rectangle above Goldie at camp).

---

## Batch 4 — Chapters 1–6 Interactive Battlefield Cover Props (`assets/illustrated/combat/`)

**Why (Core Loop & Retention):** Breaks up the currently empty rectangular arenas across all 36 rooms with readable tactical cover/destructible/interactive landmarks matching `chapter_1..6.png` overhead 3/4 perspective.

- **Target File:** `assets/illustrated/combat/arena_props_atlas.webp`
- **Exact Size:** `1024 × 512` (EXACTLY **4 columns × 2 rows**, 8 equal `256×256` cells, 15% transparent gutter, true alpha = 0, subtle grounded contact shadow only inside footprint, high 3/4 overhead camera matching `chapter_1..6.png`).
- **Cell Order (Left to Right):**
  - **Row 1, Col 0:** Ch.1 Meadow — Moss-draped carved Arthurian stone pillar (solid cover).
  - **Row 1, Col 1:** Ch.1 Farm — Bound golden wheat hay bale (destructible cover).
  - **Row 1, Col 2:** Ch.2 Castle — Iron-banded oak knight supply crate (destructible drop prop).
  - **Row 1, Col 3:** Ch.3 Lake — Luminous turquoise crystal cluster (arcane cover).
  - **Row 2, Col 0:** Ch.4 Coast — Weathered coral & barnacle tide boulder (solid cover).
  - **Row 2, Col 1:** Ch.5 Mountain — Steaming timber-rimmed hot spring stone basin (healing landmark).
  - **Row 2, Col 2:** Ch.2/6 Citadel — Lit aged-brass knight brazier with warm amber flame.
  - **Row 2, Col 3:** Ch.6 Avalon — Mossy Avalon apple-tree shrine stone with fallen golden leaves.

---

## Delivery & Verification Checklist (For ChatGPT / Codex PR)

1. Only commit files under `assets/illustrated/**`, `docs/ART_MANIFEST.json`, `docs/ART_PROMPTS.json`, and `assets/illustrated/class_codex/art.json`. Do NOT modify `ui/`, `game/`, `core/`, or `tests/`.
2. Verify exact image dimensions, RGBA true transparency (corner pixels `alpha == 0` for all atlases), and file size budget (each WebP <= 450 KB; total Batch 1–4 <= 2.5 MB).
3. Record exact SHA-256 hashes and dimensions in `docs/ART_MANIFEST.json`.
4. Open a Draft PR titled `[ART] ART_ORDER_01: Hero banners, Royal Shop pack, HUD emblems & arena props`. Antigravity will then pull, wire Batch 3–4, and run live Godot 4.7.2 + Xvfb rendered visual sign-off!
