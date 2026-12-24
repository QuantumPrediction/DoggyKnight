# v1.5.3 Plan B Batch 4A — Ch.1–Ch.2 Storybook 2K Overhaul (13/38 2K Panels)

## Milestone Summary
- **Branch**: `feat/v153-planb-batch4a-story-ch1-ch2` (base `claude/sleepy-hawking-8cvkvl` @ `aeb9657`)
- **Deliverable**: Upgraded **12** hand-painted Studio Ghibli watercolor & ink storybook panels (`1344×1008` `4:3`, WebP Q94 `method=6`, `mipmaps/generate=true`), completing **Chapter 1 `8/8` (100% 2K — including the opening Excalibur Pull backdrop `prologue_2`)** and **Chapter 2 `5/6`** (`13/38` total storybook panels now 2K Retina!):
  - **Ch.1 Complete (`8/8`)**: `prologue_1`, `prologue_2` (Excalibur Pull interactive screen), `prologue_3`, `prologue_4`, `ending_1`, `ending_2`, (`ending_3` from Batch 1), `teaser_1`
  - **Ch.2 Narrative (`5/6`)**: `c2_prologue_1`, `c2_prologue_2`, `c2_ending_1`, `c2_ending_2`, `c2_ending_3`
- **Manifest**: `docs/HD_ART_MANIFEST.json` updated to `208` assets (`version = "1.5.3"`).
- **Regression Upgrade**: `tests/mobile/test_v130_planb_hd_visuals.gd` now asserts all 13 Ch.1–Ch.2 story panels resolve at exact `1344×1008` + `batch_4a == 12`.

## Live OpenGL BEFORE / AFTER Comparisons (540×960)
Captured via `tools/capture_planb_batch4a.tscn` (`--rendering-driver opengl3`):
1. `compare_01_excalibur_pull.png` — Interactive Excalibur Pull Overlay (`prologue_2`)
2. `compare_02_ch1_prologue4.png` — Ch.1 Opening Cutscene (`prologue_4`, Goldie chasing the stick)
3. `compare_03_ch1_teaser1.png` — Ch.1 Round Table Teaser (`teaser_1`)
4. `compare_04_ch2_ending2.png` — Ch.2 Climax Round Table Reunited (`c2_ending_2`)
