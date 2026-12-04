# ART_ORDER_01_STORE_AND_UI — Commercial Store, Hero Banners & Arena Props (For ChatGPT / Codex)

Issued by: Antigravity (Lead Architect & Visual Auditor) · Date: 2026-12-04
Target Branch for ChatGPT Delivery: `art/order-01-store-ui` (ONLY write under `assets/illustrated/**`, `docs/ART_MANIFEST.json`, `docs/ART_PROMPTS.json`)
Reference Style Anchor: `docs/ART_PROMPTS.json`, `assets/illustrated/class_codex/art.json`

> [!IMPORTANT]
> **DO NOT REDRAW** `assets/illustrated/shop/royal_outfitter.webp` or `assets/illustrated/ui_icons.png`!
> Both existing paintings are already flagship gouache quality; their prior visual issues (5.7× stretched shop backdrop, empty-star green bleed, 8-bit HUD icon placeholders) are fixed directly on the Antigravity engineering track (`S1-1`).

---

## Mandatory Shared Visual DNA (100% Consistent With Existing Game Art)

- **Style:** Premium hand-painted gouache storybook fantasy with finely drawn dark umber ink contours, warm honey gold, muted sage, midnight teal, aged brass, and cream parchment.
- **Safety & Tone:** Charming anthropomorphic dogs in Arthurian medieval craft. **Zero blood, zero injuries, zero gore.** No 3D, no glossy plastic, no pixel art, no baked text, no UI chrome, no watermarks.
- **Export Quality:**
  - Opaque horizontal banners: **WebP quality 88, RGB** (Lanczos resampled to exact pixel size).
  - Transparent sprite/icon sheets: **WebP lossless/Q92 RGBA** with **true alpha = 0 transparent gutters** (no white matte, no checkerboard, no baked cell grid lines).

---

## Batch 1 — Phase 1 Hero Action Banners (`assets/illustrated/class_codex/`)

Matches upper 3 heroes (`knight.webp`, `mage.webp`, `archer.webp`, `720×240` RGB) so the 3 paid/fund heroes (`shield_warden`, `storm_weaver`, `dawn_knight`, USD 3.99–11.99) have equal flagship visual appeal on the 6-hero selector.

| Target File | Exact Size | Format | Composition & Close-Up Portrait Crop |
| :--- | :--- | :--- | :--- |
| `assets/illustrated/class_codex/shield_warden.webp` | `720 × 240` | RGB WebP (Q88) | **聖盾守衛 (Shield Warden)** — Sturdy golden-armored hound knight raising an ornate azure-and-brass kite shield in a sunlit castle courtyard, deflecting straw-scarecrow arrows with golden spark rings. Position hero head/shield in left-center third for portrait crop. |
| `assets/illustrated/class_codex/storm_weaver.webp` | `720 × 240` | RGB WebP (Q88) | **風暴術士 (Storm Weaver)** — Sleek canine storm mage in midnight-teal star cloak gliding across moonlit standing stones, channeling arcing cyan-gold chain lightning from brass staff into target scarecrows. Position hero head/staff in left-center third for portrait crop. |
| `assets/illustrated/class_codex/dawn_knight.webp` | `720 × 240` | RGB WebP (Q88) | **黎明騎士 (Dawn Knight)** — Radiant golden retriever paladin in gilded sun-crest armor and crimson-gold mantle sweeping a luminous dawn-light blade wave across an autumn Avalon ridge at sunrise. Position hero head/blade in left-center third for portrait crop. |
| `assets/illustrated/class_codex/art_phase1_heroes.json` | JSON | UTF-8 | Metadata file recording `portrait_xywh_in_asset` `[x, y, w, h]` and `sha256` for all 3 new banners (matching `assets/illustrated/class_codex/art.json` schema). |

*Auto-wire ready:* `ui/screens/class_select.gd` automatically detects `class_codex/{shield_warden,storm_weaver,dawn_knight}.webp` and `art_phase1_heroes.json` crop coordinates at runtime.

---

## Batch 2 — High-Conversion Royal Shop Art Pack (`assets/illustrated/shop/`)

| Target File | Exact Size | Format & Layout | Visual Specification |
| :--- | :--- | :--- | :--- |
| `assets/illustrated/shop/pack_starter_bundle.webp` | `720 × 320` | RGB WebP (Q88) | Hero gift-bundle banner for **初征禮包 (Starter Pack)** & post-victory invitation: warm velvet & oak counter displaying the ornate Leaf Compass relic, a leather pouch overflowing with gleaming gold coins, and sparkling cyan gems tied with royal blue ribbon. No text, no price tags. |
| `assets/illustrated/shop/growth_fund_banner.webp` | `720 × 240` | RGB WebP (Q88) | Panoramic banner for **旅程成長基金 (Growth Fund)**: Dawn Knight standing heroically on the left beside an illuminated cobalt-and-brass Arthurian travel chronicle leading across glowing milestone beacons toward Avalon castle, with cyan crystal clusters. Leave right side softly lit for progress overlay. No text. |
| `assets/illustrated/shop/gems_tiers_sheet.webp` | `1024 × 1024` | RGBA WebP (2×2 grid, 4 equal `512×512` cells, 15% transparent gutter) | **4 Gem Tiers** (reading order): (0,0) `gems_120` small woven leather pouch with a handful of cyan gems; (1,0) `gems_360` brass-clasped oak coffer brimming with cyan gems; (0,1) `gems_800` ornate royal chest overflowing with glowing cyan crystals and gold trim; (1,1) `gems_1800` grand dragon-hoard royal treasury overflowing with radiant cyan crystals & golden filigree. |
| `assets/illustrated/shop/commerce_badges_sheet.webp` | `1024 × 1024` | RGBA WebP (2×2 grid, 4 equal `512×512` cells, 15% transparent gutter) | **4 Commercial Pass & Vault Emblems** (reading order): (0,0) `remove_ads` royal golden wax-seal medallion with paw crest & laurel wreath; (1,0) `all_heroes` miniature round oak table ringed by six gleaming knightly crests; (0,1) `monthly_pass` 30-day royal crown scroll emblem with warm honey-gold ribbon; (1,1) `forge_chest` enchanted aged-brass & midnight-teal Royal Forge Chest with glowing golden paw lock and amber-cyan light rays. |

*Auto-wire ready:* `ui/shop/shop_panel.gd` and `ui/shop/starter_invitation.gd` automatically load all 4 Batch 2 files the moment they land.

---

## Batch 3 — Chapters 1–6 Interactive Battlefield Cover Props (`assets/illustrated/`)

Breaks up the empty rectangular combat arenas across all 36 rooms with readable tactical cover/destructible/interactive landmarks matching `chapter_1..6.png` high 3/4 overhead camera.

- **Target File:** `assets/illustrated/arena_props_sheet.webp`
- **Exact Size & Format:** `1024 × 512`, RGBA WebP (**EXACTLY 4 columns × 2 rows**, 8 equal `256×256` cells, 15% transparent gutter, true alpha = 0, subtle contact shadow only inside footprint, high 3/4 top-down perspective matching `chapter_1..6.png`).
- **Cell Order (Left to Right):**
  - **Row 0, Col 0:** Ch.1 Meadow — Moss-draped carved Arthurian runestone pillar (solid cover).
  - **Row 0, Col 1:** Ch.1 Farm — Bound golden wheat hay bale (destructible cover).
  - **Row 0, Col 2:** Ch.2 Castle — Iron-banded oak knight supply crate (destructible drop prop).
  - **Row 0, Col 3:** Ch.3 Lake — Luminous turquoise crystal cluster (arcane cover).
  - **Row 1, Col 0:** Ch.4 Coast — Weathered coral & barnacle tide boulder (solid cover).
  - **Row 1, Col 1:** Ch.5 Mountain — Steaming timber-rimmed hot spring stone basin (healing landmark).
  - **Row 1, Col 2:** Ch.2/6 Citadel — Lit aged-brass knight brazier with warm amber flame.
  - **Row 1, Col 3:** Ch.6 Avalon — Mossy Avalon apple-tree shrine stone with fallen golden leaves.

---

## Delivery & Verification Checklist (For ChatGPT / Codex PR)

1. Branch `art/order-01-store-ui` off `antigravity/dual-ai-commercial-foundation` (or unified default branch).
2. Touch ONLY `assets/illustrated/**`, `docs/ART_MANIFEST.json`, and `docs/ART_PROMPTS.json`. **Do NOT edit `ui/`, `game/`, `core/`, or `tests/`.**
3. Verify exact pixel sizes, `alpha == 0` corner transparency on all RGBA sheets, and SHA-256 hashes in `docs/ART_MANIFEST.json`.
4. Open a Draft PR; Antigravity will run live Godot 4.7.2 + OpenGL visual audit (`tools/visual_audit_capture.tscn`) and sign off.
