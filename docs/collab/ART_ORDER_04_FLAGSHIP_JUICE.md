# ART_ORDER_04 — Flagship App Store Juice, Animation & Medal Polish (**COMPLETED — 2026-12-13**)

> **Status: COMPLETED & INTEGRATED (`v1.1.0-rc3`)** under owner-authorized **Single Sovereign Studio Takeover** (`antigravity/appstore-flagship-v2`, Draft PR #70). All 4 RGBA Lossy WebP (`q=0.90`) spritesheets generated matching the exact gouache storybook style canon (`companion_guard.png`, `promo_frame_portrait.webp`, `trick_icons.png`), registered in `docs/ART_MANIFEST.json`, wired live via `ui/illustrated/flagship_art.gd`, enforced by `export/preflight_mobile.py` Gate 7, and visually audited in live Godot 4.7.2 OpenGL.

---

## 1. Objective & Directory Ownership
All 4 deliverables are now complete, Lossy WebP `q=0.90` compressed, and verified cleanly under the `80 MiB` mobile PCK ceiling.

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
