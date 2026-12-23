# v1.5.2 Plan B Batch 3 — Final 12 Campaign Arenas (36/36 = 100% 2K Retina!)

## Milestone Summary
- **Branch**: `feat/v152-planb-batch3-final-12-arenas` (base `claude/sleepy-hawking-8cvkvl` @ `727e784`)
- **Deliverable**: Installed the final **12** hand-painted Studio Ghibli watercolor & gouache 2K arenas (`1080×1920`, WebP Q94 `method=6`, `mipmaps/generate=true`), bringing **ALL 6 Chapters × 6 Stages = 36/36 (100%)** campaign battle arenas (plus 4/4 Arc 2 Frontier arenas) to native 2K Retina resolution!
  - **Ch.4 Finale (1/1 remaining → 6/6)**: `sunken_palace` (Kraken Boss Chamber)
  - **Ch.5 Frost & Fire (6/6 → 6/6)**: `snowfield`, `ice_cave`, `hot_springs`, `avalanche_pass`, `volcano`, `dragon_nest` (Twin Dragons Boss Sanctuary)
  - **Ch.6 Camelot & Avalon (5/5 remaining → 6/6)**: `camlann_field`, `shadow_camp`, `occupied_town`, `avalon_gate`, `avalon_hill` (Final Mordred Boss Hilltop)
- **Footprint**: `+7.36 MiB` (`docs/HD_ART_MANIFEST.json` = `196` assets / `52.64 MiB`).
- **Regression Upgrade**: `tests/mobile/test_v130_planb_hd_visuals.gd` now loops `for ch in range(1, 7): for lvl in 6:` asserting **36/36** arenas resolve at exact `1080×1920` plus `batch_3.size() == 12`.

## Live OpenGL BEFORE / AFTER Comparisons (540×960)
Captured via `tools/capture_planb_batch3.tscn` (`--rendering-driver opengl3`):
1. `compare_01_ch4_sunken_palace.png` — Ch.4-6 Sunken Palace (Kraken + Golden Knight + Tristan)
2. `compare_02_ch5_dragon_nest.png` — Ch.5-6 Dragon Nest (Red & White Twin Dragons + Storm Weaver + Lancelot)
3. `compare_03_ch6_avalon_gate.png` — Ch.6-5 Avalon Gate (Shadow Knights + Dawn Knight + Bulldog)
4. `compare_04_ch6_avalon_hill.png` — Ch.6-6 Avalon Hill Finale (Mordred + Golden Knight + 3 Round Table Companions)
