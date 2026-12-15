# v1.3.0 Plan B Batch 1 — Ultra-HD Storybook Overhaul Validation

- **Version**: `1.3.0` (`feat/v130-planb-batch1-hd-visuals`, base `c75b0fb`)
- **Capture Resolution**: `540×960` (`3×` logical scale, live OpenGL 4.5 Compatibility on Xvfb `:99`)
- **Harness**: [`tools/capture_planb_compare.tscn`](../../../tools/capture_planb_compare.tscn) + [`tools/capture_planb_compare.gd`](../../../tools/capture_planb_compare.gd)
- **Payload Ceiling**: `500 MiB` (`export/release_audit.py`), Android `assetPackInstallTime` (Install-Time PAD)

## Delivered Scope (Batch 1 of 4)

1. **Global Rendering & Display Engine Upgrade**:
   - Enabled `mipmaps/generate=true` across all 169 existing `assets/illustrated/**/*.import` files + 13 new Plan B HD WebP Q95 imports.
   - Switched illustrated runtime renderers (`WorldSkin`, `TextureSurface`, `ActorSkin`, `ChapterJournal`, `DialogueBox`, `OutfitFitting`, `HeroClassSelect`) to `CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`.
   - Added mobile-safe 2D volumetric lighting & biome atmosphere shader ([`ui/illustrated/arena_atmosphere.gdshader`](../../../ui/illustrated/arena_atmosphere.gdshader)) with per-chapter sunbeams/moonbeams/sunset shafts, combat-clear readability masking, live Ultimate/Boss glow pulses, and layered chapter particles.
   - Enhanced [`ui/illustrated/hero_ink.gdshader`](../../../ui/illustrated/hero_ink.gdshader) warm golden top-left rim lighting and supersampled ink contour.
   - Enabled `display/window/ios/allow_high_refresh_rate=true` in [`project.godot`](../../../project.godot) so iOS ProMotion 120Hz toggle works on real devices while maintaining `max_fps=60` battery-safe default.
2. **SSOT Plan B Ultra-HD Tier (`ui/illustrated/hd_art.gd` + `docs/HD_ART_MANIFEST.json`)**:
   - Preserves 100% of prior `ART_ORDER_01`–`04` assets untouched while dynamically resolving 13 new Ultra-HD WebP Q94 assets (`7.60 MiB` total in Git):
     - Title Key Art: `title_art.webp` (`1080×1920`, `1.3×`)
     - All 6/6 Chapter 1 Arenas (`sword_stone`, `wheat_field`, `meadow`, `farm_fence`, `crow_forest`, `bridge`) + Chapter 6 Boss Arena (`throne_hall`): `1080×1920` (**`7.9×` pixel jump** over old `321×814` atlas slices)
     - Chapter 1 Climax Storybook Panel (`ending_3`): `1344×1008` (**`6.9×` pixel jump** over old `443×443` cell)
     - All 3/3 Premium Wardrobe Skins (`royal_coronation`, `sakura_samurai`, `starlight_astral`): `1536×768` (**`9.0×` pixel jump** over old `512×256` with proportional portrait crop scaling & unclipped crown framing)
     - Core Hero Splash (`knight`): `1440×810` (**`6.8×` pixel jump** over old `720×240`)

## Live OpenGL BEFORE vs AFTER Comparison Proofs

| Proof Image | Scene | Before (`v1.2.1`) | After (`v1.3.0` Plan B Batch 1) |
| :--- | :--- | :--- | :--- |
| [`compare_01_title.png`](compare_01_title.png) | Title Key Art | `1024×1536`, no mipmaps | `1080×1920` 9:16 2K + Mipmaps |
| [`compare_02_arena_ch1.png`](compare_02_arena_ch1.png) | Ch.1-1 Sacred Glade Battle | `321×814` atlas slice (blurred) | `1080×1920` 2K (`7.9×` px) + 2D Sunbeams + exact `Layout.ARENA_RECT` wall alignment |
| [`compare_03_arena_ch6_boss.png`](compare_03_arena_ch6_boss.png) | Ch.6-4 Throne Hall vs Mordred | `321×814` atlas slice (muddy) | `1080×1920` 2K (`7.9×` px) + Dusk Glow + crisp flagstones & crimson embers |
| [`compare_04_story_ch1.png`](compare_04_story_ch1.png) | Ch.1 Ending Storybook (`ending_3`) | `443×443` atlas cell | `1344×1008` (`6.9×` px) hardcover storybook spread + Mipmaps |
| [`compare_05_outfit_coronation.png`](compare_05_outfit_coronation.png) | Wardrobe Coronation Fitting | `512×256`, cropped laurel crown | `1536×768` (`9.0×` px) + unclipped golden laurel crown + Mipmaps |
