# v1.4.1 Plan B Batch 2A — Chapters 2 & 3 Complete 12/12 Ultra-HD 2K Arenas

- **Version**: `1.4.1` (`feat/v141-planb-batch2-ch2-ch3-heroes`, base `claude/sleepy-hawking-8cvkvl` @ `9dcf81f`)
- **Capture Resolution**: `540×960` (`3×` logical scale, live OpenGL 4.5 Compatibility on Xvfb `:99` with full `v1.4.0` Living Bosses, Biome Weather, Volumetric Sunbeams & Form Light active)
- **Harness**: [`tools/capture_planb_batch2.tscn`](../../../tools/capture_planb_batch2.tscn) + [`tools/capture_planb_batch2.gd`](../../../tools/capture_planb_batch2.gd)
- **Payload Ceiling**: `500 MiB` (`export/release_audit.py`), Android `assetPackInstallTime` (Install-Time PAD)

## Delivered Scope (Plan B Batch 2A)

1. **12 Newly Painted Ultra-HD 2K Battle Arenas (`1080×1920`, WebP Q94 `method=6`, `mipmaps/generate=true`, Git delta `+7.78 MiB`)**:
   - **Chapter 2 — Camelot Kingdom (6 / 6 COMPLETE)**:
     - `assets/illustrated/hd/arenas/castle_town.webp` (`702.2 KB`, `7.9×` px vs `321×814`)
     - `assets/illustrated/hd/arenas/castle_courtyard.webp` (`689.1 KB`, `7.9×` px)
     - `assets/illustrated/hd/arenas/royal_library.webp` (`624.4 KB`, `7.9×` px)
     - `assets/illustrated/hd/arenas/castle_wall.webp` (`650.5 KB`, `7.9×` px)
     - `assets/illustrated/hd/arenas/magic_garden.webp` (`706.2 KB`, `7.9×` px)
     - `assets/illustrated/hd/arenas/green_chapel.webp` (`732.5 KB`, `7.9×` px)
   - **Chapter 3 — Enchanted Realm & Morgana's Tower (6 / 6 COMPLETE)**:
     - `assets/illustrated/hd/arenas/misty_lake.webp` (`660.8 KB`, `7.9×` px)
     - `assets/illustrated/hd/arenas/fairy_forest.webp` (`652.3 KB`, `7.9×` px)
     - `assets/illustrated/hd/arenas/stone_circle.webp` (`648.3 KB`, `7.9×` px)
     - `assets/illustrated/hd/arenas/crystal_cave.webp` (`678.9 KB`, `7.9×` px)
     - `assets/illustrated/hd/arenas/morgana_tower.webp` (`644.3 KB`, `7.9×` px)
     - `assets/illustrated/hd/arenas/tower_top.webp` (`578.5 KB`, `7.9×` px)
   - **Campaign Arena Progress**: **19 / 36 battle arenas (Chapters 1, 2, 3 complete + Ch.6 Throne Hall)** now render at native `1080×1920` 2K Retina.
2. **Hero Codex HD Pipeline Preparation (Ready for Batch 2B)**:
   - Fixed `HeroClassSelect._scaled_portrait_crop()` in [`ui/screens/class_select.gd`](../../../ui/screens/class_select.gd) so all 6 `SELECTION_IDS` (`knight`, `mage`, `archer`, `shield_warden`, `storm_weaver`, `dawn_knight`) scale cleanly from `720×240` (`LEGACY_CORE_HERO_SIZE`).
   - Wired `HdArt.hero_codex()` + proportional portrait crop scaling into [`core/round_table_heroes.gd`](../../../core/round_table_heroes.gd) (preserving isolated manifest tests and legacy fallback).
   - Updated [`docs/HD_ART_MANIFEST.json`](../../HD_ART_MANIFEST.json) (`172` verified entries), [`export/verify_packed_game.gd`](../../../export/verify_packed_game.gd) (`25 / 25` Plan B painted assets verified inside PCKs), and [`tests/mobile/test_v130_planb_hd_visuals.gd`](../../../tests/mobile/test_v130_planb_hd_visuals.gd).

## Live OpenGL BEFORE vs AFTER Comparison Proofs

| Proof Image | Scene | Before (`v1.4.0`) | After (`v1.4.1` Plan B Batch 2A) |
| :--- | :--- | :--- | :--- |
| [`compare_01_ch2_castle_town.png`](compare_01_ch2_castle_town.png) | Ch.2-1 Castle Town Battle | `321×814` atlas slice | `1080×1920` 2K (`7.9×` px) + Mipmaps + 2D Sunbeams |
| [`compare_02_ch2_green_chapel.png`](compare_02_ch2_green_chapel.png) | Ch.2-6 Green Chapel Boss | `321×814` atlas slice | `1080×1920` 2K (`7.9×` px) + Living Green Knight & Stained-Glass Glow |
| [`compare_03_ch3_misty_lake.png`](compare_03_ch3_misty_lake.png) | Ch.3-1 Misty Lake Battle | `321×814` atlas slice | `1080×1920` 2K (`7.9×` px) + Moonlit Mist & Water Reflections |
| [`compare_04_ch3_tower_top.png`](compare_04_ch3_tower_top.png) | Ch.3-6 Tower Top Morgana Boss | `321×814` atlas slice | `1080×1920` 2K (`7.9×` px) + Eclipse Corona & Living Morgana |

## Next Batch (Batch 2B)
- Once the image-generation rolling 5h window resets, drop in the **7 remaining 2K Hero Codex Splashes** (`archer`, `mage`, `dawn_knight`, `shield_warden`, `storm_weaver`, `lancelot_shiba`, `tristan_corgi` — all runtime wiring already complete!) followed by Ch.4–6 arenas and storybook panels.
