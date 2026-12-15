# 《黃金騎士 The Golden Knight》— Master Sovereign Handoff & App Store GOTY Completion Blueprint for Claude Fable 5.2 High

> **Date**: 2026-12-15  
> **Outgoing Sovereign Studio Lead**: Antigravity  
> **Incoming Sovereign Studio Lead**: **Claude Fable 5.2 High**  
> **Repository**: `QuantumPrediction/DoggyKnight` (`/home/antigravity/QuantumPrediction/DoggyKnight`)  
> **Current Live Branch**: `feat/v130-planb-batch1-hd-visuals` (Draft **PR #80**, base `claude/sleepy-hawking-8cvkvl` @ `c75b0fb`, CI green)  
> **Current App Version**: `1.3.0` (Plan B Batch 1 of 4 complete)  
> **Ultimate North Star**: **Achieve "Best Game in the App Store" (Apple Design Award / App Store Game of the Year caliber)** — hand-painted Arthurian storybook artistry, zero-jank 120Hz combat feel, deep roguelite synergies, fair & high-converting ethical monetization, flawless native iOS/iPadOS/Android polish, and verified human playtest & live store launch readiness.

---

## 0. Non-Negotiable Sovereign Guardrails (READ FIRST)

Before touching a single file, obey every rule in `AGENTS.md`, `CLAUDE.md`, `docs/PROJECT_STATE.md`, and `docs/IMPOSSIBLE.md`:

1. **Always check live git state first**: Verify `git status`, `git branch`, `gh pr list`, and `docs/PROJECT_STATE.md` before starting. Do **NOT** reset to `main` or bypass active Draft PR #80 (`feat/v130-planb-batch1-hd-visuals` stacked on `claude/sleepy-hawking-8cvkvl`).
2. **Never merge PRs or flip the 5 live SDK flags without explicit owner authorization**:
   - `platform/native_store_bridge.gd` → `LIVE_BILLING_ENABLED = false`
   - `platform/ads.gd` → `ENABLED = false`
   - `platform/analytics.gd` → `ENABLED = false`
   - `platform/cloud_save_bridge.gd` → `LIVE_CLOUD_ENABLED = false`
   - `platform/game_center_service.gd` → `LIVE_GAME_CENTER_ENABLED = false`
   - Only flip these on a dedicated signed release branch (`release/v1.4.0-store`) when the owner explicitly orders live store/payment activation.
3. **Preserve 100% of prior `ART_ORDER_01`–`04` assets & v13 save compatibility**:
   - **Never overwrite or delete** legacy assets checked by `export/preflight_mobile.py` (`ART_ORDER_02`, `ART_ORDER_03`, `ART_ORDER_04`, `docs/ART_MANIFEST.json`, `story_1..6.png`, `skins/*.webp`, `class_codex/*.webp`).
   - All Plan B Ultra-HD upgrades live cleanly in **`assets/illustrated/hd/`**, indexed by **`docs/HD_ART_MANIFEST.json`**, and resolved at runtime via **`ui/illustrated/hd_art.gd` (`HdArt` SSOT)** with seamless fallback.
4. **Payload & GitHub Storage Budget (`500 MiB` hard ceiling, NOT 1 GB)**:
   - `export/release_audit.py` enforces **`PAYLOAD_BUDGET_BYTES = 500 * MIB`**.
   - Current `.git` history is already **`~680 MB`** (GitHub soft limit is `1 GB`). **Never commit raw uncompressed 3–10 MB PNGs into Git.** Encode all new Plan B HD art as **WebP Q94 (`method=6`)** (each `1080×1920` arena is only `~660 KB`, keeping total Git growth for all 100+ HD paintings under `~60–80 MiB`!).
   - Android already has `android/build/assetPackInstallTime/build.gradle` (Install-Time Play Asset Delivery) configured for builds exceeding the 200 MB base AAB limit.
5. **Communication & Proof Discipline**:
   - Reply concisely in **Traditional Chinese (繁體中文)** unless the owner writes exclusively in English.
   - Never fabricate playtest scores, App Store review outcomes, or screenshots. Distinguish **verified code/OpenGL captures** vs. **external hardware/human gates (`docs/IMPOSSIBLE.md`)**.
   - Do **not** proactively create Windows `.zip` downloads or standalone reports unless requested.
   - Update `docs/PROJECT_STATE.md` and `docs/status/LINE_INT.md` before finishing every work session.

---

## 1. Verified Baseline Snapshot (What Is Already 100% Done)

Do **not** waste effort redoing completed work. As of `feat/v130-planb-batch1-hd-visuals` (Draft **PR #80**):

### Engineering, Gameplay & Commercial Foundation (`v1.1.0` → `v1.2.1`, merged @ `c75b0fb`)
- **6 Complete Chapters (`36` stages, `6` chapter bosses)** + Endless Trial + **Daily Seeded Trial** + **6-Boss Rush Gauntlet** (`game/progression/kingdom_trials.gd`).
- **8 Playable Heroes**: 3 base (`knight`, `mage`, `archer`), 3 premium (`shield_warden`, `storm_weaver`, `dawn_knight`), 2 multi-breed Round Table heroes (`lancelot_shiba`, `tristan_corgi`) + 45s dual-hero Free Practice Yard (`ui/practice/hero_practice.gd`).
- **Deep Roguelite Buildcraft**: 16 tricks + evolutions, **13 live combat synergies**, **4 Elemental Resonance combat procs**, 4-slot Grand Seal, **18 Royal Codex Relics** (`game/progression/royal_synergies.gd`), Armory forge with isolated 10-pull pity.
- **Gradual Difficulty × Ethical Monetization Loop (`v1.2.1`)**:
  - Ch.1 locked at `1.00× / 1.00×`; Ch.2–6 ramped (`HP [1.0, 1.35, 1.8, 2.35, 3.0, 3.75]`, `DMG [1.0, 1.25, 1.45, 1.68, 1.92, 2.18]`).
  - `game/commerce/conversion_advisor.gd` SSOT powers above-the-fold `PowerDiagnosisBox` + `TacticalCoachCard` in `ui/screens/failure.gd`, 1-tap Practice/Shop/Armory routing in `flow_main.gd`, Title `ShopPiggyBadge`, and Shop `PiggyBankCard`.
  - Wardrobe live try-on (`OutfitFitting`) + atomic debit/equip (`WardrobeLedger`).
- **Living Storybook Audio & Polish**: 8-breed `CanineVoice` + 5 formant WAVs, pentatonic pickup & combo audio, 1.2s Boss Entrance Cinema, 2.5D Ken Burns storybook + dust motes, biome-tinted `PawTrail`, Camp Living Trophy Hall, MFi/Backbone gamepad support, colorblind/compact HUD/reduce-motion, iPad centered storybook layout (`core/display_profile.gd`), `CloudSaveBridge.merge_sidecars()`, **30 Game Center Achievements + 2 Leaderboards**, 12 SKUs synced with App Store & Google Play console files, 100% trilingual (`zh_TW` / `en` / `ja`, `1,934 / 1,934` keys, zero missing CJK glyphs).
- **CI & Mobile Packaging**: Godot `4.7.2-stable`, `export/preflight_mobile.py` (**8 / 8 gates PASS**), `tools/run_tests.sh` (**all 8 test directories 0 failed**), Web **`32 / 32 PASS`**, Android 16 KB page alignment verified (`zipalign -P 16`), iOS TestFlight workflow (`.github/workflows/ios-testflight.yml`).

### Plan B Ultra-HD Visual Overhaul — Batch 1 of 4 (`v1.3.0`, Draft PR #80, CI GREEN)
- **Global Rendering Engine Upgrade (LIVE across all 6 chapters)**:
  - `mipmaps/generate=true` enabled on all `169 + 13` illustrated `.import` files.
  - `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` enabled in `world_skin.gd`, `texture_surface.gd`, `actor_skin.gd`, `art_gallery.gd`, `dialogue_box.gd`, `outfit_fitting.gd`, `class_select.gd`.
  - Mobile-safe 2D volumetric lighting & biome atmosphere shader (`ui/illustrated/arena_atmosphere.gdshader`) wired into `ui/illustrated/world_skin.gd` (6 chapter sunbeams/moonbeams/dusk shafts, central telegraph readability protection, Ultimate & Boss glow pulses, 18 layered particles).
  - Enhanced `ui/illustrated/hero_ink.gdshader` warm golden rim highlight & ink contour.
  - Enabled `display/window/ios/allow_high_refresh_rate=true` in `project.godot` (keeping `max_fps=60` battery-safe default so the in-game 120Hz ProMotion toggle works natively on iPhone Pro / iPad Pro).
- **13 Installed Plan B Ultra-HD Assets (`docs/HD_ART_MANIFEST.json`, `7.60 MiB` in Git, PCK `104.47 MiB / 500 MiB`)**:
  - Title Key Art: `hd/title_art.webp` (`1080×1920`)
  - Ch.1 Arenas (**6/6 COMPLETE**): `sword_stone`, `wheat_field`, `meadow`, `farm_fence`, `crow_forest`, `bridge` (`1080×1920`, `7.9×` px)
  - Ch.6 Boss Arena (**1/6**): `throne_hall` (`1080×1920`, `7.9×` px)
  - Story Panel (**1/38**): `ending_3` (`1344×1008`, `6.9×` px)
  - Premium Skins (**3/3 COMPLETE**): `royal_coronation`, `sakura_samurai`, `starlight_astral` (`1536×768`, `9.0×` px, unclipped crown framing)
  - Hero Codex (**1/8**): `knight` (`1440×810`, `6.8×` px)
- **Live OpenGL Before/After Proofs**: 5 side-by-side `540×960` comparison images archived in `docs/validation/v130-planb-batch1/compare_*.png`.

---

## 2. Master Roadmap to "Best Game in the App Store"

To elevate *The Golden Knight* from a strong `v1.3.0` foundation to a true **App Store Game of the Year / Apple Design Award finalist**, execute these **5 Phases** in strict order:

---

### PHASE 1 — Complete Plan B Ultra-HD Visual Overhaul (Batches 2, 3, 4 → `v1.3.1`–`v1.3.3`)

**Visual Art Direction Standard (MUST match Batch 1 100%)**:
- Style: *Museum-grade hand-painted watercolor, gouache, and delicate warm ink storybook illustration* (Studio Ghibli meets Vanillaware & classic Arthurian illuminated picture book).
- Always pass the existing reference asset (`assets/illustrated/chapter_N.png`, `story_N.png`, `class_codex/*.webp`, etc.) so character breeds, armor motifs, arena floor shapes, and story continuity match 1-to-1.
- Encode every new HD asset as **WebP Q94 (`method=6`)** with `.import` set to `compress/mode=1`, `compress/lossy_quality=0.95`, `mipmaps/generate=true`.
- Keep total PCK under **`500 MiB`** (estimated final PCK after Batch 4: **`~280–360 MiB`**, well inside budget).

#### Batch 2 (`v1.3.1`): Chapters 2 & 3 Worlds + Remaining 7 Heroes + Ch.1–3 Story + Camp 2K
1. **First**: Wait for owner approval to merge **PR #80** onto `claude/sleepy-hawking-8cvkvl`, then branch `feat/v131-planb-batch2-ch2-ch3-heroes` from updated `claude/sleepy-hawking-8cvkvl` (or stack on `feat/v130-planb-batch1-hd-visuals` if not yet merged).
2. **12 Ultra-HD Battle Arenas (`1080×1920`, WebP Q94 → `assets/illustrated/hd/arenas/<id>.webp`)**:
   - **Chapter 2** (ref `chapter_2.png`): `castle_town`, `castle_courtyard`, `royal_library`, `castle_wall`, `magic_garden`, `green_chapel`
   - **Chapter 3** (ref `chapter_3.png`): `misty_lake`, `fairy_forest`, `stone_circle`, `crystal_cave`, `morgana_tower`, `tower_top`
3. **7 Remaining Hero Codex Splashes (`1440×810` for core / `1536×768` for 2:1 heroes → `assets/illustrated/hd/heroes/<id>.webp`)**:
   - `archer`, `mage` (ref `class_codex/archer.webp`, `mage.webp` — keep left-middle hero placement for `HeroClassSelect._scaled_portrait_crop()`)
   - `dawn_knight`, `shield_warden`, `storm_weaver` (ref `class_codex/*.webp`, `art_phase1_heroes.json`)
   - `lancelot_shiba`, `tristan_corgi` (ref `class_codex/*.webp`, `art_round_table_heroes.json`; wire `HdArt.hero_codex()` + `HdArt.scale_region()` into `core/round_table_heroes.gd`!)
4. **19 Storybook Cutscene Illustrations (`1344×1008` → `assets/illustrated/hd/story/<id>.webp`)**:
   - Ch.1 remaining (7, ref `story_1.png`): `prologue_1`, `prologue_2`, `prologue_3`, `prologue_4`, `ending_1`, `ending_2`, `teaser_1`
   - Ch.2 (6, ref `story_2.png`): `c2_prologue_1`, `c2_prologue_2`, `c2_ending_1`, `c2_ending_2`, `c2_ending_3`, `teaser_2`
   - Ch.3 (6, ref `story_3.png`): `c3_prologue_1`, `c3_prologue_2`, `c3_ending_1`, `c3_ending_2`, `c3_ending_3`, `teaser_3`
   - *Continuity rule*: Preserve every `ART_ORDER_03` continuity fix (Samoyed white fur paws, 3 dogs climbing snow slope, etc. — inspect `story_1..6.png` carefully before painting!).
5. **Camp & Workshop 2K Backdrops**:
   - Upgrade camp backdrop (`camp_sheet.png` cells & `camp/fireside_portraits.webp`) via `HdArt.camp()` so Camp feels as lush as the 2K Title & Arenas.
6. **Batch 2 Gate**: Update `docs/HD_ART_MANIFEST.json`, `export/verify_packed_game.gd`, `tests/mobile/test_v130_planb_hd_visuals.gd`, capture OpenGL before/after comparisons (`Ch.2 Green Chapel`, `Ch.3 Morgana Tower`, `Hero Select Archer/Lancelot`, `Camp`), run full regression + preflight + dual-platform PCK audit.

#### Batch 3 (`v1.3.2`): Chapters 4, 5 & 6 Worlds + Remaining 18 Story Panels
1. **17 Remaining Ultra-HD Battle Arenas (`1080×1920` → `assets/illustrated/hd/arenas/<id>.webp`)**:
   - **Chapter 4** (6, ref `chapter_4.png`): `golden_beach`, `sea_cliffs`, `pirate_ship`, `coral_reef`, `sunken_city`, `sunken_palace`
   - **Chapter 5** (6, ref `chapter_5.png`): `snowfield`, `ice_cave`, `hot_springs`, `avalanche_pass`, `volcano`, `dragon_nest`
   - **Chapter 6** (5 remaining, ref `chapter_6.png`): `camlann_field`, `shadow_camp`, `occupied_town`, `avalon_gate`, `avalon_hill` (`throne_hall` already done!)
   - *Result*: **36 / 36 battle arenas at full 2K Retina (`1080×1920`)!**
2. **18 Remaining Storybook Cutscene Illustrations (`1344×1008` → `assets/illustrated/hd/story/<id>.webp`)**:
   - Ch.4 (6, ref `story_4.png`): `c4_prologue_1`, `c4_prologue_2`, `c4_ending_1`, `c4_ending_2`, `c4_ending_3`, `teaser_4`
   - Ch.5 (6, ref `story_5.png`): `c5_prologue_1`, `c5_prologue_2`, `c5_ending_1`, `c5_ending_2`, `c5_ending_3`, `teaser_5`
   - Ch.6 (6, ref `story_6.png`): `c6_prologue_1`, `c6_prologue_2`, `c6_ending_1`, `c6_ending_2`, `c6_ending_3`, `c6_ending_4`
   - *Result*: **38 / 38 storybook cutscene panels at full HD hardcover quality!**
3. **Batch 3 Gate**: Same manifest + OpenGL before/after comparisons (`Ch.4 Sunken Palace`, `Ch.5 Dragon Nest`, `Ch.6 Avalon Hill`, `Ch.6 Finale Story`) + full test/preflight/PCK verification.

#### Batch 4 (`v1.3.3`): 2× Combat Actor & Boss Sprite Upgrade + VFX + Storefront 2K Refresh
1. **2× Ultra-Crisp Combat Actors & Bosses (the single biggest remaining in-battle visual leap)**:
   - Upgrade core combat sheets via `HdArt.actor_sheet()` (keeping proportional `CAST_CUTS` registration in `StoryArt.cell()` so hitboxes, foot baselines, and `WornGear` sockets remain pixel-identical!):
     - `hero_sheet` (`1774×887` → `3548×1774` WebP Q94 lossless-edge RGBA)
     - `party_sheet` (`1254×1254` → `2508×2508`)
     - `bosses_royal` & `bosses_avalon` (`~1254×1254` → `2508×2508`)
     - `foes_meadow`, `foes_magic`, `foes_elements` (`~1254×1254` → `2508×2508`)
     - Key `motion/` hero stride & strike atlases (`motion/knight`, `mage`, `archer`, `stride_*`, `round_table_strikes`) upgraded 2× with clean alpha edges.
   - *Technical caution*: When doubling a sheet in `CAST_CUTS`, scale `[x, y, w, h, shift]` by `sheet.get_size() / legacy_size` inside `StoryArt.cell()` so **zero existing tests (`test_all_93_drawings_register_both_sockets_on_the_original_silhouette`, `test_all_painted_feet_and_weapons_fit_the_registered_gutters`) ever break!**
2. **2× Combat VFX & Ultimate Cut-In**:
   - Upgrade `vfx/flagship_combat_vfx`, `vfx/round_table_ult_cutin`, `combat/class_light` via `HdArt` for ultra-crisp 2K sword arcs, holy nova explosions, and 4-dog Round Table Ultimate cut-ins.
3. **Refresh All 18 Trilingual Storefront Screenshots & 16s App Preview MP4**:
   - Re-capture all `store/screenshots/generated/{zh_TW,en,ja}/01..05.png` (`1080×1920`) and `feature_graphic_1024x500.png` + re-render `store/preview/app_preview_1080x1920.mp4` using the new **Plan B 2K live OpenGL footage**! This dramatically multiplies App Store conversion rate (CTR & Tap-to-Install).

---

### PHASE 2 — "Apple Design Award" Craft & Game-Feel Polish (`v1.4.0`)

Great art alone gets downloads; **unforgettable tactile game feel, sound, and zero-friction polish** wins *App Store Game of the Year*:

1. **Dynamic Combat Lighting & Hit-Feel Choreography**:
   - Add soft additive **2D Ground Light Pools** under weapon slashes, fireballs, lightning bolts, and Excalibur Ultimates (pooled `Sprite2D` with radial gradient `CanvasItemMaterial` `blend_mode = ADD` — zero extra full-screen passes, silky 120 FPS on iPhone!).
   - Subtle **biome weather layers** in `WorldSkin` (drifting cherry/meadow petals in Ch.1, floating dust motes in Ch.2 Royal Library, drifting emerald mist wisps in Ch.3, sparkling sea caustics/bubbles in Ch.4, angled snowfall in Ch.5, rising volcanic/twilight embers in Ch.6 — all respecting `ControlsConfig.reduce_motion()`).
   - **Boss Phase 2 Theatrical Transition**: Sync `WorldSkin._on_boss_phase_changed()` with subtle 3-frame hit-stop, warm/violet vignette pulse, and musical intensity layer swell.
2. **Spatial & Adaptive Audio Immersion**:
   - Biome-specific subtle footstep foley (grass / stone / snow / wooden bridge) mixed softly under music so running feels physically grounded.
   - Smooth crossfade into Boss Phase 2 intense percussion stem (`ui/audio/music_player.gd`) when `EventBus.boss_phase_changed` fires.
   - Distinct crisp CoreHaptics patterns for iOS (Light tap for coins/paws, Medium thump for sword hit, Crisp double-pulse for Perfect Dodge / Shield Guard Counter, Dramatic crescendo for Excalibur Ultimate).
3. **First-3-Minute Onboarding & Retention Mastery**:
   - Audit Title → Prologue → Stage 1-1 → First Level-Up → Boss 1-6 flow with a fresh save: player must swing Excalibur within **12 seconds** of pressing "Start Adventure", never hit an unskippable text wall, and feel an unforgettable "wow" dopamine spike on the first Companion Guard Counter and First Ultimate.
   - Verify `ConversionAdvisor` across Ch.2–Ch.6 defeat screens on both `390×844` (iPhone 15/16 Pro) and `1024×1366` (iPad Pro) in all 3 languages (`zh_TW`, `en`, `ja`) — zero clipped strings, zero overflow.
4. **Apple Ecosystem Flagship Checklist**:
   - Verify **iPad Pro / Air** full-canvas storybook margins (`core/display_profile.gd`), **MFi / Backbone / DualSense** full menu-to-combat controller navigation, **VoiceOver / Accessibility labels**, **Colorblind palette**, **iCloud sync (`CloudSaveBridge`)**, and **Game Center 30 Achievements + 2 Leaderboards**.

---

### PHASE 3 — External Hardware QA, Blind Playtest & Live Store Launch (`F1`–`F5`, see `docs/IMPOSSIBLE.md`)

These gates require the owner's real Apple/Google accounts and human testers. Guide the owner through them cleanly once Phase 1–2 code is merged:

1. **F1 — Apple Developer Enrollment & TestFlight Real-Device QA**:
   - Owner completes **US\$99 Apple Developer Program** enrollment, creates App Store Connect API Key (`.p8`), and enters the 4 GitHub Repo Secrets:
     - `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64`
   - Trigger `.github/workflows/ios-testflight.yml` (manual `workflow_dispatch`) → install on real **iPhone (120Hz ProMotion)** and **iPad** → verify 120Hz frame pacing, CoreHaptics, notch/Dynamic Island safe area, MFi controller, and thermal stability over a 30-minute run.
2. **F2 — G1 Unassisted Human Blind Playtest (`6–8` First-Time Players)**:
   - Run the existing protocol in `docs/validation/commerce-plan/PLAYTEST_ZH.md` and `docs/validation/wardrobe/observer.csv`.
   - Target KPIs before opening payments: `>= 85%` understand Guard/Dodge without verbal hints, Ch.1 clear rate `>= 75%`, Day-1 "want to play again" intent `>= 80%`, zero frustration quits in first 5 minutes.
   - Fix every friction point uncovered by real humans before soft launch!
3. **F3 — Android Real-Device & Play Asset Delivery Verification**:
   - Export signed release AAB (`export/build/doggyknight-release.aab`) with `assetPackInstallTime` PAD, test via `bundletool` on real Android arm64 device + verify `zipalign -c -P 16` (`16 KB` Google Play mandatory compliance).
4. **F4 — Soft-Launch SDK Activation (ONLY with explicit owner order)**:
   - On dedicated branch `release/v1.4.0-store`, flip the 5 SDK flags to `true`, host `store/privacy/index.html` on live HTTPS URL, upload `store/console/skus_app_store.json` + `skus_google_play.csv` + `game_center_manifest.json`.
   - Verify all 12 SKUs in **StoreKit 2 Sandbox** & **Google Play Billing Test Track**: purchase, cancel, interrupted write recovery, cross-device **Restore Purchases**, and rewarded ad opt-in.
5. **F5 — Soft Launch Telemetry & App Store Editorial Pitch**:
   - Soft-launch in 1–2 test regions (e.g., Taiwan / Hong Kong / Canada) for 14 days; tune Ch.2–Ch.6 difficulty curve & starter offer timing against real **D1 (`>= 42%`) / D7 (`>= 18%`)** retention and **ARPPU**.
   - Submit **App Store Editorial Nomination** (`App Store Connect → Promote Your App`) using our prepared pitch in `store/APP_STORE_EDITORIAL_PITCH.md` (highlighting 100% hand-painted Arthurian storybook art, 120Hz ProMotion, MFi controller, 30 Game Center trophies, ethical zero-paywall design, and trilingual craftsmanship) **3–4 weeks before global launch date**!

---

## 3. Exact Verification Commands & Definition of Done (Every Batch)

Run **ALL** of these after every batch before creating/updating a Draft PR:

```bash
# 1. Re-import all textures (including new Plan B HD mipmaps)
godot --headless --path /home/antigravity/QuantumPrediction/DoggyKnight --import

# 2. Mobile Preflight (8/8 gates: icons, ART_ORDER_02/03/04, HD_ART_MANIFEST, 18 store cards, console kit, 5 SDK fail-closed, 500 MiB budget, 100% trilingual i18n)
python3 export/preflight_mobile.py

# 3. Full Godot Regression Suite (all 8 active directories must report 0 failed, 0 broken files)
for d in tests/core tests/mobile tests/line_a tests/line_b tests/line_c tests/line_d tests/integration tests/equipment tests/routes; do
  echo "=== $d ==="
  bash tools/run_tests.sh "$d"
done

# 4. Web Test Suite (32/32 PASS)
node --test tests/web/*.test.cjs

# 5. Live OpenGL Before/After Visual Capture (540x960 on Xvfb :99)
PLANB_CAPTURE_DIR="/tmp/planb_after" DISPLAY=:99 godot --rendering-driver opengl3 --windowed --resolution 540x960 --path /home/antigravity/QuantumPrediction/DoggyKnight res://tools/capture_planb_compare.tscn

# 6. Dual-Platform Real PCK Export & Isolated Readback (< 500 MiB, PLANB_HD_PCK_OK + PACK_OK)
rm -rf /tmp/pck_check && mkdir -p /tmp/pck_check/iso
godot --headless --path /home/antigravity/QuantumPrediction/DoggyKnight --export-pack "Android AAB" /tmp/pck_check/android.pck
godot --headless --path /home/antigravity/QuantumPrediction/DoggyKnight --export-pack "iOS" /tmp/pck_check/ios.pck
(cd /tmp/pck_check/iso && godot --headless --main-pack /tmp/pck_check/android.pck -s /home/antigravity/QuantumPrediction/DoggyKnight/export/verify_packed_game.gd)
(cd /tmp/pck_check/iso && godot --headless --main-pack /tmp/pck_check/ios.pck -s /home/antigravity/QuantumPrediction/DoggyKnight/export/verify_packed_game.gd)
rm -rf /tmp/pck_check
```

---

## 4. Copy-Paste Starter Prompt for Claude Fable 5.2 High

Copy and send the block below directly to **Claude Fable 5.2 High** in your next session:

```text
You are taking over full Sovereign Studio leadership of "The Golden Knight" (QuantumPrediction/DoggyKnight, Godot 4.7.2) to bring it to App Store Game of the Year quality.

Step 1 — Read these exact files first before proposing or editing anything:
1. AGENTS.md and CLAUDE.md
2. docs/handoff/CLAUDE_FABLE_5_2_HIGH_MASTER_HANDOFF.md (our complete master plan & exact remaining asset inventory)
3. docs/PROJECT_STATE.md and docs/status/LINE_INT.md
4. docs/HD_ART_MANIFEST.json

Step 2 — Verify live git & PR state:
- Confirm current branch (`feat/v130-planb-batch1-hd-visuals`, Draft PR #80 on top of `claude/sleepy-hawking-8cvkvl`), working tree, and CI status.
- Remember all guardrails: keep all 5 live SDK flags strictly `false`, never overwrite legacy ART_ORDER_01–04 assets, store all new Plan B HD art as WebP Q94 under `assets/illustrated/hd/` with `mipmaps/generate=true` and `docs/HD_ART_MANIFEST.json`, stay within the `500 MiB` PCK ceiling, keep replies concise in Traditional Chinese (繁體中文), and never merge PRs without my explicit approval.

Step 3 — Ask me whether to:
(A) Merge Draft PR #80 (v1.3.0 Plan B Batch 1) first and immediately launch Plan B Batch 2 (Ch.2–3 12 2K arenas, 7 remaining hero splashes, Ch.1–3 story panels & Camp 2K + OpenGL before/after comparisons), OR
(B) Proceed directly to Phase 2 (v1.4.0 Apple Design Award gameplay/lighting/audio/haptics polish) first.
```
