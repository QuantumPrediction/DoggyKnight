# ART_ORDER_04 — Flagship App Store Juice, Animation & Medal Polish

> **Producer One-Line Dispatch Prompt for ChatGPT / Codex:**
> `Please execute docs/collab/ART_ORDER_04_FLAGSHIP_JUICE.md on a fresh branch from antigravity/appstore-flagship-v2, staying strictly inside assets/illustrated/** and docs/ART_MANIFEST.json, and open a Draft PR.`

---

## 1. Objective & Directory Ownership
To push *The Golden Knight* from a strong indie release to **App Store Game of the Year / Apple Design Award** craft, Antigravity has upgraded the combat VFX shaders, audio cascades, colorblind telegraphs, Game Center (30 trophies), and App Store media pipeline. This art order closes the **remaining visual-cohesion gaps** exclusively inside ChatGPT's authoritative art directories:

- **Allowed Write Paths ONLY:** `assets/illustrated/**`, `docs/ART_MANIFEST.json`, `docs/ART_PROMPTS.json`
- **Forbidden Paths:** `core/`, `game/`, `ui/`, `platform/`, `export/`, `tests/`
- **Compression Mandate:** Every new `.webp` MUST ship with a Godot `.import` using Lossy WebP (`compress/mode=1`, `compress/lossy_quality=0.9`), keeping total mobile PCK cleanly under `80 MiB`.

---

## 2. Deliverables (4 Focused Art Packages)

### Deliverable A — Hand-Painted Storybook Field Buff Medallions (Replaces Remaining Pixel Circles)
- **Target Path:** `assets/illustrated/combat/field_buff_medallions.webp` (`512×128`, 4 icons × `128×128`, transparent RGBA)
- **Slots (Left → Right):**
  1. `0`: **Golden Sword Power Crest** (warm brushed gold blade over emerald enamel ring)
  2. `1`: **Royal Aegis Shield Crest** (silver-gold paw shield with soft turquoise halo)
  3. `2`: **Swift Wind Paw Crest** (emerald feathered boot/paw print)
  4. `3`: **Starlight Magnet / Loyalty Crest** (golden 4-point star & heart glow)
- **Style:** Match `assets/illustrated/combat/companion_guard.png` — warm medieval storybook gouache with crisp dark ink outlines so buffs blend seamlessly on all 6 arenas.

### Deliverable B — Gilded Storybook Combat HUD Frame (`NinePatch`)
- **Target Path:** `assets/illustrated/ui/hud_storybook_plate.webp` (`256×128`, RGBA, clean `24px` 9-slice border)
- **Visual Spec:** Deep royal forest-emerald translucent parchment interior (`#122b29`) framed by an antique hand-painted brushed-gold oak-leaf bevel matching `assets/illustrated/store/promo_frame_portrait.webp`.

### Deliverable C — High-Impact Painted Slash & Synergy VFX Sheet
- **Target Path:** `assets/illustrated/vfx/flagship_combat_vfx.webp` (`512×512`, `2×2` grid of `256×256`, transparent RGBA)
- **Quadrants:**
  1. `(0,0)` **Gilded Sword Crescent Slash** (dynamic painterly gold-white smear with amber ember trail)
  2. `(1,0)` **Royal Chain Lightning Arc** (painterly cerulean-gold crackling bolt & star burst)
  3. `(0,1)` **Starfall Comet Impact Nova** (warm violet-gold falling meteor explosion ring)
  4. `(1,1)` **Emerald Gale Crescent** (lush hand-painted swirling wind blade)

### Deliverable D — Game Center Trophy Medallion Crest Sheet
- **Target Path:** `assets/illustrated/ui/trophy_medallions.webp` (`512×256`, `4×2` grid of `128×128`, RGBA)
- **6 Category Enamel Badges + 2 Crown Frames:** Story Book, Boss Skull-Shield, Crossed Swords Combo, Paw Roster, Cozy Campfire, Endless Hourglass, Locked Pewter Ring, Unlocked Royal Gold Wreath.

---

## 3. Acceptance Checklist (Antigravity Sentry Gate)
1. Exact dimensions, clean alpha edges (0 stray pixels across grid cell boundaries), Lossy WebP `q=0.90`.
2. Zero style drift from existing gouache storybook palette.
3. Live OpenGL visual verification by Antigravity at `360×640` and `390×844` (notched) after wiring.
