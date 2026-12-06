# Art Work Order 02 — Hit-Game Launch Storefront, Cosmetic Skins & Climax VFX

> **Status**: **COMPLETED & ACCEPTED (PASS)** — Part 1 ([PR #60](https://github.com/QuantumPrediction/DoggyKnight/pull/60), `35bae80`) + Part 2 ([PR #61](https://github.com/QuantumPrediction/DoggyKnight/pull/61), `1640558`) unified on `antigravity/dual-ai-commercial-foundation` (`v1.0.0-rc1`) and live-verified in Godot 4.7.2 OpenGL.  
> **Owner**: ChatGPT / Codex (Storybook Art Director)  
> **Reviewer**: Antigravity (Live Godot 4.7.2 OpenGL Visual Audit & Mobile PCK Budget Gate)  
> **Target Branch**: `art/order-02-hit-game-launch` (branched directly from latest `antigravity/dual-ai-commercial-foundation`)  
> **STRICT Allowed Write Paths**: `assets/illustrated/**`, `assets/app_icon/**`, `docs/ART_MANIFEST.json`, `docs/ART_PROMPTS.json` ONLY.  
> **STRICTLY FORBIDDEN**: Do NOT modify `ui/`, `game/`, `core/`, `platform/`, `export/`, `project.godot`, or `.github/workflows/`. Do NOT create new web-site builds or micro-polish minigames.

---

## 0. Mandatory Technical Rules (Zero-Tolerance)
1. **Mobile Payload Compression Rule**: Every new `.webp.import` or `.png.import` asset larger than `64 KB` MUST use Lossy WebP (`compress/mode=1`, `compress/lossy_quality=0.9`), NOT `compress/mode=0` lossless, so mobile PCK stays strictly below `80 MB`.
2. **Apple App Store Opacity Rule (`ITMS-90717`)**: `icon_1024.png`, `play_icon_512.png`, `icon.png`, `android_background.png`, `feature_graphic_1024x500.png`, and `splash.png` MUST be **100% opaque RGB (zero alpha channel)** with NO rounded transparent corners.
3. **Android Adaptive Icon Safe Zone**: `android_foreground.png` (`432×432` RGBA) and `android_monochrome.png` (`432×432` RGBA) MUST keep all non-transparent pixels strictly inside the center `66%` circle (`r <= 138px`, verified by `tests/line_c/test_art_line_c.gd`).

---

## Batch 1 (P0 — Storefront Conversion Rate CVR +50%): Bespoke Storefront Pack
Antigravity has already replaced the legacy 32×32 pixel dog icons in `assets/app_icon/` with compliant opaque storybook composites so launch is unblocked. ChatGPT should elevate these with bespoke wide/full-bleed hero paintings:
1. **`assets/app_icon/feature_graphic_1024x500.png`** (`1024×500`, RGB opaque):
   - Bespoke panoramic storybook painting: Golden Knight pulling Excalibur on the left-center with Bedivere, Merlin, and Camelot castle glowing in warm morning sun; **keep right 35% softly clear sky/meadow** for localized `zh_TW` / `en` / `ja` store promo text overlays.
2. **`assets/illustrated/store/promo_frame_portrait.webp`** (`1080×1920`, WebP):
   - Warm dark-emerald & gold medieval storybook border frame (top 22% dark-emerald title header band, center transparent/framed showcase window for real 9:16 gameplay screenshots) used to generate unified App Store & Google Play promo screenshots in `zh_TW`, `en`, and `ja`.

---

## Batch 2 (P0 — Highest-Margin Repeat IAP): Hero Cosmetic Skins (`assets/illustrated/skins/`)
Already auto-wired in code by Antigravity (`game/progression/wardrobe_service.gd::custom_art_texture(skin_id)` + `ui/screens/class_select.gd`)! The moment these exact filenames land, the in-game Wardrobe displays them automatically with zero code edits needed:
1. **`assets/illustrated/skins/royal_coronation.webp`** (`512×256` action banner, WebP):
   - Golden Knight in gilded white-and-gold embroidered Royal Coronation mantle & laurel crown, same warm painterly brushwork as `class_codex/knight.webp`.
2. **`assets/illustrated/skins/sakura_samurai.webp`** (`512×256` action banner, WebP):
   - High-converting Japan/Global signature skin: Golden Knight in crimson-and-ivory Sakura Ronin haori cloak with cherry-blossom petals drifting in golden dusk light (cute, warm, non-violent).
3. **`assets/illustrated/skins/starlight_astral.webp`** (`512×256` action banner, WebP):
   - Knight's Pass Tier 30 prestige skin: celestial midnight-indigo cloak dusted with golden Avalon constellations and a glowing starlight crown.
4. **`assets/illustrated/skins/skins_art.json`**:
   - SHA-256 hashes, pixel dimensions, and portrait crop coordinates (`portrait_xywh_in_asset`) matching `art_phase1_heroes.json` schema.

---

## Batch 3 (P1 — D30 Retention & TikTok 15s Ad Hook): Knight's Pass & 4-Dog Round Table Cut-In
1. **`assets/illustrated/shop/knights_pass_banner.webp`** (`512×192`, WebP):
   - Season 1 *Camelot Dawn* Golden Knight's Pass banner featuring a gleaming royal crown crest, golden treasure chest, and fluttering Camelot pennants.
2. **`assets/illustrated/vfx/round_table_ult_cutin.webp`** (`720×320`, WebP):
   - Full-width storybook **4-Dog Round Table Team Ultimate Cut-In**: Golden Knight, Bedivere (Bulldog), Lancelot (Shiba), and Tristan/Gawain charging together in a radiant golden starburst — designed as both an in-combat climax moment and our flagship 15-second TikTok / Meta short-video hook!

---

## Acceptance Criteria (Antigravity OpenGL Gate)
- Zero edits outside `assets/illustrated/`, `assets/app_icon/`, `docs/ART_MANIFEST.json`, `docs/ART_PROMPTS.json`.
- `python3 export/release_audit.py` passes (`estimated_pck_mb < 80.0 MB`).
- `bash tools/run_tests.sh test_art_line_c` passes `9/9`.
- Live Godot 4.7.2 OpenGL screenshot inspection by Antigravity at `360×640` and `540×960` passes before merging.
