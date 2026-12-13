# Dual-AI Commercial Foundation & Sprint 1 (S1-1 ~ S1-4) — Live Visual & Test Validation

Date: 2026-12-04 · Branch: `antigravity/dual-ai-commercial-foundation` (based on `codex/mobile-phase2` `184099b` / Draft PR #53).

## Implemented Scope (方案一：雙 AI 主權工作室 + Sprint 1 全部修復)

1. **Dual-AI Studio Governance & Active Art Work Order (SSOT)**
   - `docs/collab/DUAL_AI_PROTOCOL.md`, `docs/collab/ASGA_PLAYBOOK.md`, and `AGENTS.md`: establishes ChatGPT vs. Antigravity directory ownership, Three Iron Laws (end stacked PRs, Native Godot 4 Android AAB + iOS Xcode superseding Capacitor WebView, mandatory live OpenGL render gate), and formal ASGA 4-pillar criteria (answering `docs/requests/20261204-INT-governance-merge.md`).
   - `docs/collab/ART_ORDER_01_STORE_AND_UI.md`: aligned SSOT art order for ChatGPT Batch 1–3 (`class_codex/{shield_warden,storm_weaver,dawn_knight}.webp` + `art_phase1_heroes.json`, `shop/pack_starter_bundle.webp`, `shop/growth_fund_banner.webp`, `shop/gems_tiers_sheet.webp`, `shop/commerce_badges_sheet.webp`, `arena_props_sheet.webp`); explicitly forbids redrawing `royal_outfitter.webp` and `ui_icons.png`.

2. **S1-1: Visual Defect Elimination (Zero Re-Painting Needed)**
   - **S1-1A Golden Retriever Shopkeeper Reveal (`ui/common/ui_kit.gd`, `ui/shop/shop_panel.gd`):** Reset `custom_minimum_size = Vector2.ZERO` in `UiKit.place_backdrop` before resizing illustrated backdrops; proportionally fitted `/shop/` backdrops top-aligned with `0.68` horizontal bias, and replaced the opaque top header scrim in `ShopPanel` with a transparent `_build_merchant_window()` + upper-left StorySerif `"王室商店"` plaque so the Golden Retriever shopkeeper sits clearly above the product sheet on both `360×640` and `390×844` notched screens.
   - **S1-1B Empty Star Green-Tip Bleed (`ui/illustrated/art_catalog.gd`):** Trimmed top `24.0` px on `StoryArt.cell("ui_icons", 2, 1)` (`star_empty`) where Row 0 Col 2 (`icon_exp`) bled 22 px across the 25% grid boundary. Verified completely spotless on both large and small empty stars in `results_1_6_360x640.png`.
   - **S1-1C Camp Heart & Grounded Merlin (`game/camp/camp_goldie.gd`, `game/camp/camp_config.tres`):** Replaced the boxy white petting prompt with a soft floating glowing heart (`MinigameUi.draw_heart` + warm radial halo); lowered Merlin's `merlin_offset` and `cast_layouts` y-offsets from `-20` → `-4` so Merlin sits solidly behind the wooden table instead of floating in the treetops.
   - **S1-1D HUD & Revive Polish (`ui/hud/hud.gd`, `ui/screens/failure.gd`):** Preserved `ArtDirector` illustrated HUD icons, styled `level_badge` as a crisp heraldic shield, and upgraded the revive snack icon to `StoryArt.ui_icon("icon_snack")`.

3. **S1-2: Combat HUD Occlusion, CJK Wrapping & Armory / Starter UX**
   - `ui/hud/combat_readout.gd`, `ui/hints/guard_coach.gd`, `ui/hud/hud.gd`: compacted `CombatReadout` (`78×42` opaque → `70×32` translucent pill, `METER_Y = 20.0`), slimmed `GuardCoach` (`HEIGHT = 32.0`, translucent), moved `character_label` under the top-left HUD plate, and updated `tests/line_a/test_warning_readout.gd` to reference `CombatReadout.METER_Y`.
   - `ui/common/ui_kit.gd`, `ui/screens/results.gd`, `ui/screens/failure.gd`: switched `wrapped_label` and `_goal_row` to `AUTOWRAP_ARBITRARY` + `SIZE_EXPAND_FILL`, fixing right-edge CJK clipping (`還差 20 角`, `55 秒內過關`).
   - `ui/equipment/equipment_screen.gd`: tightened banner (`34 → 26`), title (`17 → 14`), and filter grid separation (`4 → 2`), opening substantial vertical room for equipment cards.
   - `ui/shop/starter_invitation.gd`: promoted `ViewStarter` to golden primary CTA (`&""`) placed first, demoted `SkipStarter` to secondary (`&"ButtonAlt"`), and wired `pack_starter_bundle.webp` auto-load.
   - `i18n/strings.csv`: removed engine pixel jargon (`60 像素` → `近距離`).

4. **S1-3: Asset Bloat Pruning (~20 MB Saved)**
   - Removed 15 dead duplicate `.wav` + `.wav.import` music loops in `assets/music/` (`title`, `field`, `boss`, `camp`, `story`, `field_2..6`, `boss_2..6`; `assets/music/` reduced from 43 MB → 23 MB). Kept active `.ogg` loops + 3 `.wav` jingles (`victory`, `fail`, `chapter_clear`).
   - Updated `tests/line_c/test_audio_fx_polish.gd`, `tests/line_c/test_v26_world.gd`, and `tests/line_c/test_v27_world.gd` to validate active `.ogg` loops and assert zero duplicate loop `.wav` files remain.

5. **S1-4: 1,500-Gem & Dead Hero-Shard Economy Ceiling Fix + Art Auto-Wire**
   - `game/commerce/forge_exchange.gd`: deterministic, authoritative gem & hero-shard sink (Royal Forge Chest 1× 60 gems / 10× 540 gems with 10-pull epic pity via `reward_serial`, Star-Iron Crate, Royal Coin Pouch, Hero-Shard Refining) using existing v13 save fields via atomic `SaveService`.
   - `ui/shop/shop_panel.gd` & `ui/screens/class_select.gd`: upgraded Featured, Growth Fund milestone cards, and Currency Forge Exchange cards; wired runtime auto-load hooks for `ART_ORDER_01_STORE_AND_UI.md` (`art_phase1_heroes.json`, `pack_starter_bundle.webp`, `growth_fund_banner.webp`, `gems_tiers_sheet.webp`, `commerce_badges_sheet.webp`).
   - `tests/mobile/test_forge_exchange.gd`: validates spending past the 1,500-gem ceiling, 10-pull pity, direct conversions, insufficient-balance guards, and `ShopPanel` execution.

## Before vs. After Live OpenGL Visual Audit (`Godot 4.7.2 + Xvfb Mesa llvmpipe`)

Baseline BEFORE frames were captured directly from clean `origin/codex/mobile-phase2` (`184099b`) via `tools/visual_audit_capture.tscn`; AFTER frames were captured on `antigravity/dual-ai-commercial-foundation`.

| Surface | BEFORE (`origin/codex/mobile-phase2`) | AFTER (Sprint 1) | Verified Improvement |
| :--- | :--- | :--- | :--- |
| Royal Shop (`360×640`) | `frames/before/before_shop.png` | `frames/shop_featured_360x640.png` | Blurred 5.7× foliage wall → clear smiling Golden Retriever shopkeeper behind oak counter + StorySerif plaque + gold-framed value-tagged cards |
| Royal Shop Growth Fund (`360×640`) | `frames/before/before_shop.png` | `frames/shop_growth_360x640.png` | Styled milestone progress cards & visual claim badges under live merchant window |
| Royal Shop Forge Sink (`360×640`) | *(absent)* | `frames/shop_forge_cards_360x640.png` | `鍛造寶箱 ×1` / `鍛造十連箱` / `星鐵鍛造匣` / `碎片淬鍊` cards with crisp `10抽保底` / `9折必中` tags clear of scrollbar |
| Royal Shop Notched (`390×844`) | *(not captured)* | `frames/shop_featured_390x844_notch.png` | Safe-area compliant notched portrait framing with full Golden Retriever shopkeeper visibility |
| 1-4 Guard Combat HUD (`360×640`) | `frames/before/before_hud_1_4.png` | `frames/hud_1_4_guard_360x640.png` | Bulky opaque readout + tall coach covering bottom-left → translucent `70×32` pill + slim coach + heraldic level shield |
| 1-6 Victory Results (`360×640`) | `frames/before/before_results_1_6.png` | `frames/results_1_6_360x640.png` | Green gem triangle bleed on empty stars & cramped goal text → spotless empty stars (`24px` top trim) + crisp `AUTOWRAP_ARBITRARY` goal rows |
| Failure / Revive (`360×640`) | `frames/before/before_failure_1_4.png` | `frames/failure_screen_360x640.png` | Clipped CJK & pixel snack icon → unclipped CJK wrapping + illustrated `StoryArt.ui_icon("icon_snack")` |
| Armory Workshop (`360×640`) | `frames/before/before_armory.png` | `frames/armory_360x640.png` | Oversized 13-button header → compacted header & tighter filter grid revealing both Row 1 and Row 2 gear cards |
| Camp Fireside (`360×640`) | `frames/before/before_camp.png` | `frames/camp_360x640.png` | Boxy white petting square & Merlin floating in treetops → glowing floating heart & Merlin grounded behind the wooden table (`y = -4`) |
| 6-Character Select (`360×640`) | *(baseline)* | `frames/class_select_360x640.png` | Clean 6-hero grid ready to auto-load `art_phase1_heroes.json` portraits from ChatGPT Batch 1 |

## Post-Edit Automated Regression Verification (Godot 4.7.2 Headless)

Executed after final Sprint 1 edits across **17 targeted test suites** covering every modified subsystem (**349 / 349 PASS**, 0 script errors, 0 broken files):

| Suite Filter | Result | Coverage |
| :--- | :--- | :--- |
| `mobile` | **62 / 62 PASS** | `ShopPanel`, `StarterInvitation`, `HeroClassSelect`, `ForgeExchange`, 112 safe-area bounds |
| `equipment` | **65 / 65 PASS** | `EquipmentScreen` header tightening, atelier displays, crafting & payment |
| `test_camp` | **64 / 64 PASS** | Grounded Merlin (`camp_config.tres`), floating heart (`camp_goldie.gd`), camp chapters & stories |
| `test_screens` | **14 / 14 PASS*** | `results.gd`, `failure.gd`, `UiKit` (`*test_buttons_squash_when_pressed` requires `--fixed-fps 60` on unthrottled headless VM; identical behavior verified on untouched `origin/codex/mobile-phase2`) |
| `test_illustrated` | **5 / 5 PASS** | `StoryArt` & `art_catalog.gd` `star_empty` 24px trim |
| `test_hud` | **20 / 20 PASS** | `hud.gd`, heraldic shield, HUD polish |
| `test_tactics_readout` | **8 / 8 PASS** | Compact `CombatReadout` tactics display |
| `test_warning_readout` | **9 / 9 PASS** | `CombatReadout.METER_Y` SSOT & warning layout |
| `test_guard_learning` | **23 / 23 PASS** | Slimmed `GuardCoach` & guard lesson lifecycle |
| `test_audio_fx_polish` | **5 / 5 PASS** | `.ogg` loops & zero duplicate `.wav` assertion |
| `test_v26_world` | **11 / 11 PASS** | Chapter 2–4 `.ogg` music loops & results/failure tips |
| `test_v27_world` | **12 / 12 PASS** | Chapter 5–6 `.ogg` music loops & world integrity |
| `test_export_presets` | **11 / 11 PASS** | Export preset & store build hygiene |
| `test_v24_tricks` | **21 / 21 PASS** | Trick descriptions (`60 像素` → `近距離`) |
| `test_field_reward_receipt` | **5 / 5 PASS** | Results receipt & missed-threshold star reporting |
| `test_class_select_score` | **10 / 10 PASS** | `HeroClassSelect` portrait & input handling |
| `test_story_and_class_input` | **4 / 4 PASS** | Story & class select keyboard/touch navigation |

## PR #55 (`art/order-01-store-ui`, `d5a526b`) Live OpenGL Acceptance — **PASS**

Integrated all 8 WebP + 4 JSON files delivered by ChatGPT under `ART_ORDER_01_STORE_AND_UI.md` and audited every asset live in Godot 4.7.2 OpenGL at `360×640` and `540×960`:
- **Batch 1 Hero Banners (`shield_warden.webp`, `storm_weaver.webp`, `dawn_knight.webp` + `art_phase1_heroes.json`):** Verified in `frames/class_select_shield_warden_540x960.png`, `frames/class_select_storm_weaver_360x640.png`, and `frames/class_select_360x640.png`. All 6 hero cards share uniform horizontal action framing, exact `portrait_xywh_in_asset` head alignment, and consistent storybook brushwork.
- **Batch 2 Shop Art (`pack_starter_bundle.webp`, `growth_fund_banner.webp`, `gems_tiers_sheet.webp`, `commerce_badges_sheet.webp` + `catalog_art.json`):** Verified in `frames/shop_featured_540x960.png`, `frames/shop_starter_detail_360x640.png`, `frames/shop_growth_360x640.png`, `frames/shop_currency_forge_360x640.png`, and `frames/shop_forge_cards_360x640.png`. Aligned `BADGES_SHEET_SLOTS` reading order (`0=monthly_pass`, `1=all_heroes`, `2=remove_ads`, `3=forge_chest`) and added square focal icon crops for `starter_pack` (compass) and `growth_fund` (Dawn Knight) in `ui/shop/shop_panel.gd`.
- **Batch 3 Arena Props (`arena_props_sheet.webp` + `arena_props_art.json`):** Verified clean 4×2 RGBA sprite sheet (`1024×512`), zero bleed, ready for Sprint 2 arena prop placement.
- **Post-Integration Regression:** `mobile` **62/62**, `test_class_select_score` **10/10**, `test_story_and_class_input` **4/4**, `test_illustrated` **5/5** (**81/81 PASS**, 0 script errors).

## Sprint 2 Complete (`S2-1` ~ `S2-3`) — Live OpenGL & Regression Audit

1. **S2-1 Tactical Battlefield Cover & Healing Fountains (`game/combat/arena_prop.gd`, `arena.gd`, `enemy_projectile.gd`, `level_session.gd`):**
   - Places chapter-themed props from PR #55's `arena_props_sheet.webp` across all 36 rooms (`Ch.1` hay bale + paw crate, `Ch.2` moss rune pillar + brazier, `Ch.3` ice crystal + fountain, `Ch.4` pirate barrel + crate, `Ch.5` crystal + brazier, `Ch.6` shadow obelisk + brazier), with Room 3 featuring an interactive `healing_fountain` (+3 vigor/3.5s within 24px).
   - Non-piercing enemy projectiles block cleanly against props; `_free_spot` avoids prop bases; `clear()` preserves stage props; all 36 layouts maintain `>=40px` clearance from `PLAYER_START` and `>=60px` navigable corridor.
   - Live OpenGL frames verified grounded (`GROUND_CONTACT = (128, 204)`, `WORLD_SCALE = 0.125`): `frames/arena_props_ch1_360x640.png`, `frames/arena_props_ch3_fountain_360x640.png`.
2. **S2-2 Global Multi-Language Foundation (`core/locale_service.gd`, `core/game_state.gd`, `ui/shop/purchase_settings.gd`, `ui/common/ui_kit.gd`, `i18n/strings.csv`, `project.godot`):**
   - Forensic font audit proved bundled fonts (`StorySans.otf`, `StorySerif.otf`, `Cubic_11.ttf`) natively support `zh_TW`, `en`, and `ja`, while lacking `ko` Hangul (blocking Tofu `□□□` shipping).
   - Added persisted `LocaleService` (`user://locale.cfg`, zero v13 save breakage), compact 3-column SFX/Music/Haptics bar + `LanguageToggle` in `PurchaseSettings`, locale-aware wrapping in `UiKit.wrapped_label` (`AUTOWRAP_WORD_SMART` for `en`, `AUTOWRAP_ARBITRARY` for CJK), and 258 storefront/UI/Hero/Shop/Forge/Settings English strings (`i18n/strings.en.translation`) with 100% placeholder parity.
   - Published `docs/collab/I18N_ORDER_01_EN_JA.md` for ChatGPT to finish remaining `en` + full `ja` copywriting.
   - Live English OpenGL frames verified: `frames/shop_en_540x960.png`, `frames/settings_en_360x640.png`, `frames/class_select_en_360x640.png`.
3. **S2-3 Native Godot 4 Commerce & Opt-In Rewarded-Ad Bridge (`platform/native_store_bridge.gd`, `game/commerce/rewarded_ad_service.gd`, `ui/shop/shop_panel.gd`):**
   - `NativeStoreBridge`: canonical 12/12 `SKU_MAP` matching `CommerceCatalog.RULES.products` + Android `GodotGooglePlayBilling` / iOS `InAppStore` detection & readiness report, strictly fail-closed (`LIVE_BILLING_ENABLED = false`).
   - `RewardedAdService`: opt-in `revive`, `double_victory`, and `daily_supply` (+15 gems, 2/day cap) with verified Permanent Ad-Free VIP instant-claim synergy and anti-tamper guard; surfaces in Shop Currency tab only for verified Ad-Free VIPs or when live ads are enabled.
4. **Sprint 2 Post-Edit Regression (10 Suites — 147 / 147 PASS, 0 Script Errors):**
   - `mobile` **65/65** (incl. `test_sprint2_commercial.gd`) · `test_arena_props` **3/3** · `test_arena` **12/12** · `test_enemies` **14/14** · `test_flow` **18/18** · `test_export_presets` **11/11** · `test_platform` **4/4** · `test_strings_and_sfx` **5/5** · `test_class_select_score` **10/10** · `test_illustrated` **5/5**.

## Sprint 3 Complete (`S3-1` ~ `S3-3`) — Retention Loop, Equipment Localization & Full 1,203-Test Regression

1. **S3-1 Complete Equipment & Element Localization (`game/equipment/equipment_inventory.gd`, `game/commerce/commerce_catalog.gd`, `ui/equipment/equipment_screen.gd`, `ui/shop/shop_panel.gd`, `i18n/strings.csv`):**
   - Added SSOT `EquipmentInventory.display_name(id)` and localized `element_name(element)` covering all 18 equipment items (`EQUIP_*`) and 4 elements (`EQUIP_ELEM_*`) in `zh_TW` and `en` (293 total EN strings in `strings.csv`, 100% placeholder parity).
   - Fixed English Armory 3-column hero filter overflow (`clip_text = true`, `OVERRUN_TRIM_ELLIPSIS`, `7pt` font) caught during live OpenGL inspection (`frames/armory_en_360x640.png`) and verified `Leaf Compass` in `frames/shop_en_540x960.png`.
2. **S3-2 Commercial Retention Loop — 7-Day Welcome Carnival & Offline Royal Patrol (`game/progression/retention_rewards.gd`, `ui/characters/journey_panel.gd`, `ui/screens/title.gd`, `game/flow/flow_main.gd`):**
   - Built `RetentionRewards` persisting in `user://retention.cfg` (zero v13 save schema mutation) with atomic `prepare_*`/`commit_*` wired to `FlowMain._retention_transaction` via `SaveService`.
   - **7-Day Knight's Welcome Carnival:** Cumulative non-punishing daily check-in (`Day 1: 150 Coins`, `Day 2: 20 Gems`, `Day 3: 10 Star-Iron`, `Day 4: 5 Hero Shards`, `Day 5: 30 Gems`, `Day 6: 250 Coins + 15 Star-Iron`, `Day 7 Grand Prize: 60 Gems + 10 Hero Shards`), 1 claim per UTC day.
   - **Offline Royal Patrol Rewards:** Scales with `chapters_cleared + 1`, 10m minimum claim threshold, 12h cap (`43,200s`), backward clock-jump safe.
   - Upgraded `JourneyPanel` into the Royal Journey & Rewards Hub and added golden highlight indicator on Title `JourneyButton` when any gift is claimable; visually verified at `360×640` (`zh_TW`) and `540×960` (`en`): `frames/journey_rewards_zh_360x640.png`, `frames/journey_rewards_en_540x960.png`.
   - Covered by `tests/mobile/test_retention_rewards.gd` (4/4 PASS) and updated `tests/core/test_project_settings.gd::test_strings_csv_rows_match_header_columns` for multi-language CSV validation.
3. **S3-3 Full Codebase Exhaustive Regression (`tools/run_tests.sh`):**
   - **Official `TEST_TIMEOUT=900 bash tools/run_tests.sh`: 1,203 / 1,203 PASS** (`0 failed, 0 broken files`, exit code `0`, 0 script errors).

## Sprint 4 Complete (`S4-1` ~ `S4-4`) — Mobile Payload Slimming (`74.43 MB`), Global Store Pack & 1,206/1,206 PASS

1. **S4-1 Mobile Package Slimming (`< 80 MB` Commercial Target Achieved):**
   - Fixed critical `export_presets.cfg` exclusion gap: added `docs/*` (**201 MB** of validation screenshots & markdown) to `exclude_filter` on `Android`, `Android AAB`, `Android Sandbox`, and `iOS`, enforced by `tests/line_d/test_export_presets.gd`.
   - Switched 47 large `assets/illustrated/**/*.png.import` textures (`>= 256 KB`) from Lossless (`compress/mode=0`) to Lossy WebP (`compress/mode=1`, `quality=0.88`) without altering source PNG files or `ART_MANIFEST.json` hashes: `.godot/imported/*.ctex` shrunk **`93.8 MB → 43.96 MB`** (`-49.8 MB`), bringing estimated mobile PCK total to **`74.43 MB`** (`ctex 43.96 + music 22.34 + sfx 0.85 + fonts 4.91 + code/data 2.36`).
   - Re-rendered all 23 live OpenGL frames after WebP compression and visually verified zero quality degradation and zero alpha artifacts on `camp_360x640.png`, `hud_1_4_guard_360x640.png`, `armory_360x640.png`, and `results_1_6_360x640.png`.
2. **S4-2 Korean (`ko`) Font-Guarded Pipeline (`tools/rebuild_story_fonts.py`, `core/locale_service.gd`):**
   - Upgraded `tools/rebuild_story_fonts.py` to subset Kana (`0x3040..0x30FF`) and Hangul (`0xAC00..0xD7A3`, `0x3130..0x318F`) alongside CJK Unified Ideographs from Noto CJK (existing OFL 1.1 license).
   - Added font-glyph guard (`LocaleService._has_korean_font_glyphs()`) so `ko` only activates when BOTH `strings.ko.translation` AND Hangul font glyphs are bundled (zero Tofu `□□□` risk).
3. **S4-3 Global App Store & Google Play Submission Pack (`store/`, `export/release_audit.py`):**
   - Authored commercial v1.0 global ASO listings and privacy policy: `store/listing_en.md`, `store/listing_ja.md`, `store/privacy_policy_en.md`, updated `store/README.md`.
   - Added Commercial v1.0 Compliance Matrix to `store/content_rating_answers.md`, `store/data_safety_answers.md`, and `store/app_privacy_answers.md` locking the **13+ General Audience (Non-Kids / Non-Designed-for-Families)** red line, IAP/StoreKit 2/Play Billing declarations, and Forge Chest 20%/10-pull pity odds disclosure.
   - Added one-command pre-submission auditor `export/release_audit.py` (**AUDIT PASS**, `74.43 MB < 80 MB`) and `tests/mobile/test_release_readiness.gd`.
4. **S4-4 Exhaustive Regression Verification:**
   - **Official `TEST_TIMEOUT=900 bash tools/run_tests.sh`: 1,206 / 1,206 PASS** (`0 failed, 0 broken files`, exit code `0`, 0 script errors).

## Sprint 5 Complete (`S5-1` ~ `S5-3`) — Unified PR #56/#57/#58 Integration, `67.95 MB` PCK, 100% EN Armory, VIP Perks & `1,228 / 1,228 PASS`

1. **S5-1 Unified Dual-AI Integration & Mobile Payload Headroom (`67.95 MB < 80 MB`):**
   - Cleanly merged ChatGPT PR #56 (`codex/portrait-playfeel`, v30, `8af62cf`) and PR #57/#58 (`codex/storybook-fieldcraft` + `codex/illuminated-bestiary`, v31/v32, `8e26209`) with **zero code or asset conflicts**.
   - Switched 29 large lossless `.webp.import` textures (`>= 250 KB` `.ctex`) to Lossy WebP (`compress/mode=1, quality=0.90`) with zero source file or JSON SHA-256 mutation: `.godot/imported/*.ctex` shrunk **`48.72 MB → 37.43 MB`** (`-11.29 MB`), bringing unified mobile PCK down to **`67.95 MB`** (`12.05 MB` headroom below the 80 MB ceiling; `python3 export/release_audit.py` **AUDIT PASS**). Re-audited `shop_featured_540x960.png` & `class_select_shield_warden_540x960.png` with zero visible loss.
2. **S5-2A 100% Pure English Armory & PR #57/#58 EN Strings (`ui/equipment/equipment_screen.gd`, `game/equipment/equipment_inventory.gd`, `ui/screens/field_reward_receipt.gd`, `i18n/strings.csv`):**
   - Localized every Armory UI label (banner, wallet, tabs, filters, cards, fitting room, details, element runes, confirmations, help notebook) and inventory reward/effect helper via `UI_ARMORY_*` / `EQUIP_*` keys preserving exact `zh_TW` copy; also translated PR #57/#58 `UI_CAMPAIGN_*`, `UI_LEDGER_*`, `UI_RECOVERY_*`, and `STAR_*` keys (**1,056 total keys / 478 EN**, 100% placeholder parity).
   - Caught and fixed English featured exhibit caption line-wrap clipping `Not Owned` during live OpenGL inspection (`frames/armory_en_360x640.png`: single-line meta + `68px` case height, zero CJK bleed verified both visually and by `test_english_armory_has_zero_cjk_bleed`).
3. **S5-2B RewardedAdService Perks in Failure & Results (`game/commerce/rewarded_ad_service.gd`, `ui/screens/failure.gd`, `ui/screens/results.gd`, `game/flow/flow_main.gd`):**
   - Added fail-closed `can_offer_revive` (once per stage) and `claim_double_victory` (3/day UTC cap + wallet cap + anti-tamper guard).
   - Verified Permanent Ad-Free VIPs receive instant zero-snack Free Revive on Failure (`recovery["can_free_revive"]`, keeping `_build_result` contract keys 100% intact) and instant atomic 2× Victory Coins on Results via `SaveService`; non-VIPs stay strictly fail-closed hidden while `PlatformAds.ENABLED == false`.
   - Live OpenGL frames audited: `frames/trick_choice_bestiary_360x640.png` (PR #58 painted trick cards + evolution icons), `frames/failure_vip_revive_360x640.png` (PR #58 campfire RestCover + VIP Free Revive), `frames/results_vip_double_360x640.png` (PR #57 illuminated receipt + itinerary + VIP 2× Coins).
   - Covered by `tests/mobile/test_sprint5_monetization.gd` (5/5 PASS).
4. **S5-3 Exhaustive Regression Verification:**
   - **Official `TEST_TIMEOUT=900 bash tools/run_tests.sh`: 1,228 / 1,228 PASS** (`0 failed, 0 broken files`, exit code `0`, 0 script errors).

## Sprint 6 Complete (`S6-1` ~ `S6-4`) — Global 100% Trilingual Launch Master (`zh_TW` / `en` / `ja`), Zero-Tofu Fonts, `68.41 MB` PCK & `1,232 / 1,232 PASS`

1. **S6-1 100% Trilingual Localization & Zero-Leak Runtime (`i18n/strings.csv`, `i18n/story.csv`, `project.godot`, `ui/hud/hud.gd`, `game/camp/camp.gd`, `game/equipment/equipment_inventory.gd`, `game/flow/flow_main.gd`, `platform/gem_store.gd`):**
   - Completed **100% `zh_TW`, `en`, and `ja`** coverage across BOTH `i18n/strings.csv` (**1,080 / 1,080 keys**) and `i18n/story.csv` (**411 / 411 keys**) — **1,491 / 1,491 keys total** with 100% placeholder parity and zero `zh_TW` alteration.
   - Registered all 6 compiled `.translation` resources and `"ja": "ゴールデンナイト"` in `project.godot`; localized the final remaining player-facing hardcoded Chinese labels (`UI_HUD_RESONANCE`, `UI_CAMP_ARMORY`, `EQUIP_TX_*` + `display_name()`, `UI_GEMSTORE_*`). Closed `docs/collab/I18N_ORDER_01_EN_JA.md` as **COMPLETED**.
2. **S6-2 Zero-Tofu Noto CJK Font Rebuild (`assets/fonts/StorySans.otf`, `StorySerif.otf`):**
   - Forensic audit revealed pre-Sprint 6 story fonts lacked 354 Japanese Hiragana/Katakana/Shinjitai glyphs. Rebuilt `StorySans.otf` & `StorySerif.otf` via `tools/rebuild_story_fonts.py` (`2,136` glyphs each, `+0.23 MB` total, keeping estimated mobile PCK at **`68.41 MB`** — `11.59 MB` below the 80 MB ceiling).
   - Verified **0 missing glyphs** across all 1,710 unique trilingual characters on all 3 bundled fonts (`StorySans.otf`, `StorySerif.otf`, `Cubic_11.ttf`) via both `fontTools` and live Godot `Font.has_char()`.
3. **S6-3 Live OpenGL Trilingual Visual Polish (34 Frames Audited) & Operator Runbook (`export/LAUNCH_RUNBOOK.md`):**
   - Live OpenGL inspection caught and resolved 5 cross-locale mobile layout defects:
     - `ui/characters/character_card.gd`: `clip_text` + ellipsis + responsive `6pt` font eliminating Japanese Katakana hero name bleed across adjacent cards (`frames/class_select_ja_360x640.png`, `frames/class_select_en_360x640.png`).
     - `ui/shop/shop_panel.gd`: uniform responsive `6pt`/`8pt` 4-tab bar + compact JA tab/title copy (`特集`/`基金`/`初陣パック`) eliminating English `"Featur"/"Heroe"` clipping and JA right-edge overflow (`frames/shop_en_540x960.png`, `frames/shop_ja_540x960.png`, `frames/shop_featured_360x640.png`).
     - `ui/equipment/equipment_screen.gd`: `7pt` footer buttons so `王室ショップ` renders completely without ellipsis (`frames/armory_ja_360x640.png`).
     - `game/camp/camp.gd` & `game/camp/camp_waystation.gd`: header title clipping + responsive `9pt`/`8pt` sizing and compact 3-column station labels eliminating English `Ch.1 Sword in the Stone` / `Snacks` collision and `Compani…` / `おやつあ…` clipping (`frames/camp_en_360x640.png`, `frames/camp_ja_360x640.png`, `frames/camp_360x640.png`).
     - Verified crisp Japanese & English Trick Choice and opaque Story Dialogue (`frames/trick_choice_ja_360x640.png`, `frames/dialogue_ja_360x640.png`, `frames/dialogue_en_360x640.png`).
   - Upgraded `export/release_audit.py` to enforce 100% EN & JA parity on both CSVs (**AUDIT PASS**) and authored complete Go-Live operator guide `export/LAUNCH_RUNBOOK.md`.
4. **S6-4 Exhaustive Regression Verification:**
   - **Official `TEST_TIMEOUT=900 bash tools/run_tests.sh`: 1,232 / 1,232 PASS** (`0 failed, 0 broken files`, exit code `0`, 0 script errors), including `tests/mobile/test_sprint6_global_i18n.gd` (4/4 PASS) and multi-locale `tests/core/test_story_contract.gd`.

## Sprint 7 Complete (`S7-1` ~ `S7-5`) — PR #59 Unified, Store Icon Overhaul, 30-Tier Knight's Pass, Quests, Wardrobe, Funnel Telemetry & `1,248 / 1,248 PASS`

1. **S7-1 PR #59 (`codex/camp-games-workshop`, v33) Integration, Compression & Store App Icon Overhaul:**
   - Cleanly unified PR #59 (`3a6f9e7`, 66 painted camp minigame, 6-hero battle revival, and live trilingual title upgrades) with zero conflicts; compressed PR #59's 7 large lossless workshop `.webp.import` backgrounds to Lossy WebP q=0.90 (`73.24 → 71.34 MB`, `8.66 MB` below the 80 MB ceiling).
   - Added responsive single-line vow font scaling in `game/minigames/scroll/scroll_minigame.gd` eliminating Japanese Hiragana orphan wraps while preserving PR #59's exact strings and tests. Bumped `project.godot` `config/version` to `0.9.6`.
   - Replaced legacy 32×32 pixel dog launcher icons in `assets/app_icon/*` (`icon_1024.png`, `play_icon_512.png`, `icon.png`, Android Adaptive safe-circle foreground/background/monochrome, `feature_graphic_1024x500.png`, `splash.png`) with Apple `ITMS-90717`-compliant opaque storybook medallion & Camelot art (`test_art_line_c` 9/9 PASS).
2. **S7-2 Daily & Weekly Quests + 30-Tier 《Knight's Pass》 (`game/progression/knight_pass.gd`, `ui/characters/journey_panel.gd`, `ui/screens/title.gd`, `game/flow/flow_main.gd`):**
   - Added 3 UTC-daily + 3 UTC-weekly quests driven by live gameplay (batched combat kill buffer flushed on stage clear for zero 60fps disk I/O) and a 30-tier Free + Golden Pass (`280 Gems` atomic unlock via `SaveService`, Tier 15 Free `Royal Coronation` & Tier 30 Golden `Astral Crown` skin auto-grants), persisted cleanly in `user://knight_pass.cfg` with zero v13 save mutation.
   - Upgraded `JourneyPanel` into a 3-tab Royal Hub (`Rewards / Quests / Pass`) with styled emerald/royal-gold progress bars & baseline-aligned dual-track buttons (`frames/journey_quests_zh_360x640.png`, `frames/journey_pass_en_540x960.png`, `frames/journey_pass_ja_360x640.png`).
3. **S7-3 Hero Cosmetic Wardrobe (`game/progression/wardrobe_service.gd`, `ui/screens/class_select.gd`, `game/actors/player/player.gd`):**
   - Added 4 launch cosmetic outfits (`Royal Blue`, `Coronation`, `Sakura`, `Astral`) persisted in `user://wardrobe.cfg`, surfaced via an above-the-fold Wardrobe chip strip in `HeroClassSelect` (`frames/class_select_wardrobe_sakura_360x640.png`) with live combat/portrait tint preview and auto-wire hooks for GPT `ART_ORDER_02` painted skin banners (`assets/illustrated/skins/<id>.webp`).
4. **S7-4 Commercial Funnel Telemetry, Cloud Save Contract & GPT Art Order 02 (`platform/analytics.gd`, `platform/cloud_save_bridge.gd`, `docs/collab/ART_ORDER_02_HIT_GAME_LAUNCH.md`):**
   - Upgraded `PlatformAnalytics` (`ENABLED = false`) to a consent-gated PII-free funnel ring buffer with GDPR/ATT purge and pluggable Firebase/GameAnalytics provider hook; added SHA-256 verified monotonic `CloudSaveBridge` (`LIVE_CLOUD_ENABLED = false`); published `ART_ORDER_02_HIT_GAME_LAUNCH.md`.
5. **S7-5 Exhaustive Verification:**
   - Added 43 trilingual strings (`1,129` strings + `411` story = **`1,540 / 1,540` keys**, rebuilt Noto CJK fonts to `2,162` code points, **0 missing glyphs** across all 3 bundled fonts).
   - **Official `TEST_TIMEOUT=900 bash tools/run_tests.sh`: 1,248 / 1,248 PASS** (`0 failed, 0 broken files`, exit code `0`, 0 script errors), `python3 export/release_audit.py` **AUDIT PASS (`71.34 MB`)**, **38 live OpenGL Xvfb frames** audited.

## Sprint 8 Complete (`S8-1` ~ `S8-5`) — Viral Climax Polish, Forge Reveal, Shareable Run Cards, Automated `1080×1920` Global Storefront Pack & `1,253 / 1,253 PASS`

1. **S8-1 6-Hero Round Table Climax Cut-In & Layered Fanfare Audio (`ui/hud/cut_in.gd`, `ui/hud/hud.gd`, `core/characters.gd`, `data/player/characters/{moon_sage,forest_ranger}.tres`, `ui/audio/sfx.gd`, `ui/common/ui_kit.gd`):**
   - Forensic test verification caught missing `ultimate_key`/`description_key`/`tactic_key` fields on `moon_sage.tres` and `forest_ranger.tres`; populated both resources and added SSOT `Characters.ultimate_name()`.
   - Live OpenGL inspection caught `CutIn` clipping under HUD `_plate` and truncating the last katakana glyph on 16-char Japanese titles (`円卓合撃！サンダースターフォール`). Added `_plate`/`level_badge`/`pause_button`/`character_label` to `hud.gd` `protected_controls`, added wide `144×20` unobstructed showcase slot, gilded double-bezel, sweeping golden highlight sheen, widened 62% caption fit (`min 4pt`), and `ART_ORDER_02` `round_table_ult_cutin.webp` auto-wiring (`frames/cutin_round_table_360x640.png`, `frames/cutin_round_table_ja_360x640.png`).
   - Added SSOT `Sfx.play_fanfare()` & `UiKit.play_fanfare()` (`epic`, `forge`, `victory`, `ultimate`) honoring `GameState.sound_on`.
2. **S8-2 Knight's Pass Banner Auto-Wire & Pinned Royal Forge Unboxing Reveal (`ui/characters/journey_panel.gd`, `ui/shop/shop_panel.gd`):**
   - Auto-wired `assets/illustrated/shop/knights_pass_banner.webp` inside `JourneyPanel` `PassHeaderCard` and fired epic fanfare on Golden Pass unlock / prestige skin claims.
   - Pinned gleaming golden `ForgeLootReveal` card at the very top of the Currency tab immediately after `_redeem_forge()` (auto-scrolling to top) showcasing `★ 王室鍛造開箱收穫！`, `史詩保底觸發！` highlight on epic hits, Star-Iron/Coins, and newly forged gear (`frames/shop_forge_reveal_360x640.png`).
3. **S8-3 Viral 1-Tap Shareable Victory Card (`ui/screens/results.gd`):**
   - Added `ResultScreen.build_share_text()` (`zh_TW`/`en`/`ja` formatted with stage, `★`, hero, Wardrobe outfit, time, kills, `#DoggyKnight`) and compact `ShareButton` cleanly mounted inside `_report` (zero displacement to fixed `Ch.1 5/6` progress or `Next`/`Rest` departure buttons, `frames/results_share_en_360x640.png`).
4. **S8-4 Automated `1080×1920` Global Storefront Promo Pack (`store/screenshots/generate_store_pack.py`, `store/screenshots/generated/{zh_TW,en,ja}/*.png`):**
   - Built Pillow + Noto Serif/Sans CJK automated promo card generator (auto-wiring `ART_ORDER_02` `promo_frame_portrait.webp` when present, enforcing 0 missing glyphs and 100% opaque RGB output), outputting **15 ready-to-upload `1080×1920` showcase cards** (`5 × 3 locales`). Added `.gdignore` and updated `export/release_audit.py` to sum only packaged non-excluded `.ctex` assets (`+0.00 MB` mobile PCK impact).
5. **S8-5 Exhaustive Verification:**
   - Added 6 trilingual strings (`1,135` strings + `411` story = **`1,546 / 1,546` keys**, rebuilt Noto CJK fonts to `2,165` glyphs, **0 missing glyphs** across all 3 bundled fonts); bumped `project.godot` version to **`0.9.7`**.
   - **Official `TEST_TIMEOUT=900 bash tools/run_tests.sh`: 1,253 / 1,253 PASS** (`0 failed, 0 broken files`, exit code `0`, 0 script errors), including `tests/mobile/test_sprint8_polish_virality.gd` (5/5), `python3 export/release_audit.py` **AUDIT PASS (`70.79 MB < 80 MB`)**, and **42 live OpenGL Xvfb frames + 18 store promo assets** visually inspected.

## PR #60 (`art/order-02-hit-game-launch` Part 1, `35bae80`) Visual & Technical Acceptance — **PASS**

Fast-forwarded ChatGPT's bespoke painted Storefront Icon Family & Excalibur Key Art (`7` authorized art/manifest files, zero code edits, zero merge conflicts):
- **`assets/app_icon/icon_1024.png`** (`1024×1024`, RGB opaque, `ITMS-90717` compliant): radiant Golden Retriever Knight portrait; synced **`play_icon_512.png`** & **`icon.png`** (`512×512`, RGB opaque) directly from `icon_1024.png` so App Store, Google Play, and Android launchers match 100%.
- **`android_foreground.png`** (`432×432`, RGBA, `max_r = 129.89px <= 138px`), **`android_background.png`** (`432×432`, RGB), and **`android_monochrome.png`** (`432×432`, RGBA, `max_r = 130.49px <= 138px`): verified via pixel-radius scan & `test_art_line_c` (**9/9 PASS**) + `test_export_presets` (**11/11 PASS**).
- **`assets/app_icon/feature_graphic_1024x500.png`** (`1024×500`, RGB opaque): Golden Knight pulling glowing Excalibur with Bedivere, Merlin & Camelot; upgraded `store/screenshots/generate_store_pack.py` to generate **3 localized `1024×500` Feature Graphics** (`store/screenshots/generated/{zh_TW,en,ja}/feature_graphic_1024x500.png`) inside GPT's verified right-35% sky title safe zone (`#17292B` ink, 0 Tofu, visually inspected across all 3 locales).

## PR #61 (`art/order-02-hit-game-launch` Part 2, `1640558`) & Sprint 9 Complete (`v1.0.0-rc1`) — Dual-Platform Compliance, `CutIn` Climax Fix, Live Portrait Sync & `1,257 / 1,257 PASS`

1. **PR #61 Live OpenGL Acceptance — PASS (`15` authorized art/manifest files, Lossy WebP q=0.90, zero conflicts):**
   - Visually inspected all 6 bespoke paintings (`royal_coronation.webp`, `sakura_samurai.webp`, `starlight_astral.webp`, `knights_pass_banner.webp`, `round_table_ult_cutin.webp`, `promo_frame_portrait.webp`) + `skins_art.json` both standalone and rendered live in Godot 4.7.2 OpenGL (`frames/class_select_wardrobe_{sakura,coronation,astral}_360x640.png`, `frames/journey_pass_en_540x960.png`, `frames/cutin_round_table_360x640.png`, `frames/cutin_round_table_ja_360x640.png`).
   - Wired `skins_art.json` (`portrait_xywh_in_asset`) into `WardrobeService.portrait_region()` / `portrait_texture()` and `CharacterCard.set_portrait()` so equipping any painted skin updates BOTH the large action banner and the Hero Select card portrait live.
   - Composited all 15 `1080×1920` portrait store cards cleanly with GPT's painted oak-leaf `promo_frame_portrait.webp` (skipping redundant fallback border/rivets in `store/screenshots/generate_store_pack.py`), producing **18 zero-Tofu opaque RGB storefront assets** (`15` portrait + `3` localized `1024×500` Excalibur Feature Graphics).
2. **S9-1 `CutIn` Solo Hero vs. Boss Round Table Climax Fix (`ui/hud/cut_in.gd`, `ui/hud/hud.gd`):**
   - Resolved GPT's flagged bug where presence of `round_table_ult_cutin.webp` hijacked solo ultimates into `"ROUND TABLE! Daybreak Blade"` at 4pt: `is_round_table = round_table` now preserves bespoke solo hero folios (`hud.gd` passes `boss_climax = _boss_level or boss_bar.visible` for Boss Round Table climaxes), and `CutIn._draw()` tracks `rendered_font_size` + gracefully drops the long prefix on narrow slots if font would shrink `< 6pt`.
   - Verified live on notched `390×844` English solo Dawn Knight (`frames/cutin_solo_notch_en_390x844.png`, mounted in `CanvasLayer 10` matching `FlowMain._hud_layer`): **`label='Daybreak Blade'`, `rt=false`, `pts=9`, `rect=(33, 365, 128×28)`**, zero clipping or overlap.
3. **S9-2 App Store & Google Play Mandatory Compliance UI (`ui/shop/shop_panel.gd`, `platform/analytics.gd`, `ui/shop/purchase_settings.gd`):**
   - Added Apple Guideline 3.1.1 / Google Play **Royal Forge Drop Rates & Pity Disclosure** (`ForgeOddsButton` + `ForgeOddsCard`: 20% base epic rate, live 10-pull pity countdown, duplicate conversion, non-epic rewards; verified in `frames/shop_forge_odds_360x640.png`).
   - Added persisted ATT/GDPR consent SSOT (`user://privacy.cfg`, OFF by default, `PlatformAnalytics.load_saved_consent` / `apply_consent`), compact `AnalyticsConsentToggle` + `PrivacyPolicyButton` row, and collapsible `PrivacyInfoCard` (`13+ General Audience`, `Cloud Save Standby`) in `PurchaseSettings` (`frames/settings_privacy_en_360x640.png`).
4. **S9-3 Native Mobile Launch Preflight & Full Regression (`export/preflight_mobile.py`, `tests/mobile/test_sprint9_launch_readiness.gd`):**
   - Added 11 trilingual compliance keys (`1,146` strings + `411` story = **`1,557 / 1,557` keys**, rebuilt Noto CJK fonts to `2,174` code points, **0 missing glyphs** across all 3 fonts) and bumped `project.godot` version to **`1.0.0-rc1`**.
   - `python3 export/preflight_mobile.py`: **PREFLIGHT PASS** (`71.29 MB < 80 MB`, all 6 `ART_ORDER_02` icons/skins/banners/frames, adaptive safe circle `<= 138px`, 18 store assets, all 4 live SDK flags fail-closed).
   - **Official `TEST_TIMEOUT=900 bash tools/run_tests.sh`: 1,257 / 1,257 PASS** (`0 failed, 0 broken files`, exit code `0`, 0 script errors), including `tests/mobile/test_sprint9_launch_readiness.gd` (4/4), and **47 live OpenGL Xvfb frames** audited.

## Sprint 10 Complete (`v1.0.0-rc2`) — Wave 1 Perfection Upgrade (`49` OpenGL Frames, `71.34 MB` PCK & `1,262 / 1,262 PASS`)

1. **S10-1 Pure Dog-Kingdom Story Closure (`i18n/story.csv`, `i18n/strings.csv`):**
   - Eliminated human-wording slips across `zh_TW`/`en`/`ja` (`STORY_L1_AFTER_01`, `03`, `L6_AFTER_02`, `C2L6_BEFORE_01`, `C3_CAMP1_05`, `C3_CAMP2_02/05`, `C3L6_AFTER_04`) and identified the Lady of the Lake explicitly as a snow-white Samoyed water spirit (`STORY_C3_PROLOGUE_03`).
   - Closed all 6 Arthurian continuity & pacing gaps: Ch.1 Old Dog King departure to Avalon, Ch.3 Morgana tea warmth & Lady of the Lake bestowing Avalon's lake-forged scabbard (unifying Ch.5 theft, Ch.6 shadow-binding magic, and Ch.6 lakeside return), Ch.4 Mordred Doberman knight / lone black wolf crest, Ch.5 twin-dragon flight bridge, and Ch.6 Mordred sheltering townsfolk. Cleared stale `"商店稍後開放"` from `UI_CHAR_BUNDLE_ACCESS`.
2. **S10-2 Commercial Economy Rebalance & 30-Day Royal Monthly Blessing (`data/commerce/catalog.tres`, `data/equipment/catalog.tres`, `game/commerce/forge_exchange.gd`, `game/progression/monthly_blessing.gd`, `game/progression/retention_rewards.gd`, `ui/shop/shop_panel.gd`, `ui/screens/failure.gd`, `export/LAUNCH_RUNBOOK.md`):**
   - Synced all 12 SKU prices 1-to-1 between `catalog.tres` & `LAUNCH_RUNBOOK.md` and aligned 4 canonical `gem_packs` (`120/360/800/1800`).
   - Raised `$1.99` `starter_pack` (`40 -> 120 Gems`, `frames/shop_featured_360x640.png`) and resolved Royal Forge vs. Armory price inversion (`40/360 Gems` + boosted `35 Star-Iron / 250 Coins` duplicate epic & `16–24 Star-Iron / 240–360 Coins` non-epic payouts, `frames/shop_forge_odds_360x640.png`).
   - Shipped 30-day `MonthlyBlessing` (`user://monthly_blessing.cfg`, `300 Gems` → `50 Gems + 120 Coins/day` = 5× return + `+10%` Offline Patrol Coins, using PR #55 `monthly_pass` badge, `frames/shop_monthly_blessing_360x640.png`) and non-intrusive golden `GrowthNudge` on `FailureScreen`.
3. **S10-3 One-Hand Controls Ergonomics, Wardrobe Combat Prestige & Co-Op Ultimate (`core/controls_config.gd`, `ui/hud/hud.gd`, `game/actors/player/touch_joystick.gd`, `ui/shop/purchase_settings.gd`, `game/actors/player/player.gd`):**
   - Added persisted `ControlsConfig` (`user://controls.cfg`) supporting **Left-Handed HUD Mirroring** (`frames/hud_left_handed_sakura_360x640.png`) and optional **Double-Tap Ultimate**, wired cleanly inside a safe-area `ScrollContainer`-bounded `PurchaseSettings` (`frames/settings_privacy_en_360x640.png`).
   - Added 35ms melee stutter-step commit forgiveness, stationary parchment melee strike range ring, deterministic animated Wardrobe combat auras/petals/stars & skin-tinted slash trails, and synchronized golden rally pulses on active Round Table companions on Ultimate cast (zero global RNG usage, 59/59 deterministic integration replay tests PASS).
4. **S10-4 Wave 2 Art Work Order & Verification (`docs/collab/ART_ORDER_03_STORY_AND_HEROES.md`, `tests/mobile/test_sprint10_perfection.gd`):**
   - Issued `ART_ORDER_03` to ChatGPT for 7 story continuity panel redraws + Samoyed paws + multi-breed playable heroes Phase 1 (`Sir Lancelot` Shiba Inu & `Sir Tristan` Corgi).
    - Added 15 trilingual strings (`1,161` strings + `411` story = **`1,572 / 1,572` keys**, rebuilt Noto CJK fonts to `2,190` code points, **0 missing** across all 3 fonts), bumped version to **`1.0.0-rc2`**, visually inspected **49 live OpenGL Xvfb frames**, passed `python3 export/preflight_mobile.py` (**PREFLIGHT PASS, `71.34 MB < 80 MB`**), and official **`TEST_TIMEOUT=900 bash tools/run_tests.sh`: 1,262 / 1,262 PASS** (`0 failed, 0 broken files`, exit code `0`, 0 script errors).

## Sprint 11 Complete (`v1.0.0-rc3`) — Wave 2 P1 Engineering Upgrades (`53` OpenGL Frames, `71.39 MB` PCK & `1,267 / 1,267 PASS`)

1. **S11-1 Universal Active Quick-Dash & Perfect Dodge Counter (`core/controls_config.gd`, `game/actors/player/player.gd`, `ui/hud/dash_control.gd`, `ui/hud/hud.gd`):**
   - Added innate active Quick-Dash (`2.2s` CD, `0.22s` speed burst, `0.26s` invulnerability, Shift/E + circular `DashControl` HUD button via decoupled `ControlsConfig` dispatcher keeping `EventBus` frozen contract 100% untouched). Synergizes with `roll` trick (`-0.35s`/stack) and `avalon_aegis` (`-25%`).
   - Evading incoming damage during dash invulnerability triggers **Perfect Dodge!** (`+12` Loyalty, `+50%` counter strike charge via existing `equipment_combat` SSOT, deterministic double golden ring, `"極限閃避!"` popup).
   - Live OpenGL inspection caught `DashLabel` (`閃避`) touching `UltimateLabel` (`王者之劍`) at `360×640`; fixed dynamically via `ultimate_label.position.y - dash_control.size.y - 4.0` and re-verified cleanly on both `frames/hud_dash_right_handed_360x640.png` and `frames/hud_left_handed_sakura_360x640.png`.
2. **S11-2 All-4-Companion Round Table Rally (`game/actors/companions/{companion_spacing,lancelot,tristan,gawain}.gd`):**
   - Connected `EventBus.companion_guard_requested` across all 4 Round Table companions (`Bedivere` shield guard, `Lancelot` instant piercing Lance Charge, `Tristan` restorative `+5` Vigor Harmony Chord + homing note, `Gawain` instant Hammer Slam), with SSOT `CompanionSpacing.publish_fallback_rally()` eliminating duplicate publisher code and supporting non-Bedivere rooms without conflicting with Bedivere's authoritative guard state.
3. **S11-3 Weekly Mutated Endless Trials & Wave-Milestone Chests (`game/progression/endless_season.gd`, `game/progression/run_progression.gd`, `game/flow/flow_main.gd`, `ui/screens/endless_record.gd`, `ui/characters/journey_panel.gd`, `ui/screens/{title,failure}.gd`):**
   - Persists in `user://endless_season.cfg` keyed to `KnightPass.week_key()` (zero v13 save mutation) with 4 rotating Endless-only weekly mutators (`solar_fury`, `gale_tempo`, `avalon_aegis`, `arcane_surge`) and 5 weekly wave-milestone chests (`W5/10/20/30/50`) wired to atomic `SaveService` transactions.
   - Visually verified in `frames/endless_season_record_360x640.png` (preserving exact `EndlessRecordFolio` aspect ratio & copper-border clearance) and `frames/journey_endless_season_360x640.png`.
4. **S11-4 Print-Grade Visual Victory Share Card PNG & `RoundTableHeroes` Loader (`ui/screens/results.gd`, `core/round_table_heroes.gd`, `tests/mobile/test_sprint11_endgame_controls.gd`):**
   - Added `ResultScreen.export_share_card_live()` (offscreen `360×480` GPU `SubViewport` rendering real `StoryDisplay`/`StorySans` trilingual typography, painted hero/skin window, 3 stars, Goldie seal, stage/time/kills, and `#DoggyKnight`, plus clean headless CPU fallback) verified pixel-by-pixel in `frames/victory_share_card_360x480.png`.
   - Added `RoundTableHeroes` auto-wire loader ready for ChatGPT's incoming `ART_ORDER_03` Batch 2 (`lancelot_shiba.webp`, `tristan_corgi.webp`, `art_round_table_heroes.json`) while keeping `Characters.IDS.size() == 6` intact.
   - Added 17 trilingual strings (`1,178` strings + `411` story = **`1,589 / 1,589` keys**, rebuilt Noto CJK fonts to `2,193` code points, **0 missing**), bumped version to **`1.0.0-rc3`**, visually audited **53 live OpenGL Xvfb frames**, passed `/usr/bin/python3 export/preflight_mobile.py` (**PREFLIGHT PASS, `71.39 MB < 80 MB`**), and official **`TEST_TIMEOUT=900 bash tools/run_tests.sh`: 1,267 / 1,267 PASS** (`0 failed, 0 broken files`, exit code `0`, 0 script errors).

## PR #62 (`art/order-03-story-and-heroes`, `00380d3`) & Sprint 12 Complete (`v1.0.0-rc4`) — Story Continuity & Multi-Breed Hero Acceptance, `-5.12 MiB` Real PCK Diet, `58` OpenGL Frames & `1,267 / 1,267 PASS`

1. **PR #62 Live OpenGL Acceptance — PASS (`19` authorized art/manifest files, `75/75` `ART_MANIFEST.json` SHA-256 verified, zero conflicts):**
   - **Batch 1 (13 Repainted Story Slots across `story_1.png`–`story_6.png`, 35 Untouched Slots Pixel-Identical):** Audited all 13 repainted slots + all 6 full `1774×887` sheets pixel-by-pixel plus live Godot 4.7.2 OpenGL `DialogueBox` captures:
     - `story_1.png` `(2,0)` & `(3,0)`: 3 proud arrogant unnamed knights failing on Excalibur; unarmored blue-star bandana Golden Retriever pup leaping toward the sword (`frames/story_prologue4_bandana_pup_360x640.png`).
     - `story_2.png` `(1,0)`, `(2,0)`, `(3,0)`: Generic sleeping Camelot guard dogs; Ch.2 celebration strictly limited to Goldie, Bedivere, Lancelot, Merlin & Green Knight (zero Morgana/Tristan/Gawain/Lady spoilers).
     - `story_3.png` `(1,0)`, `(3,0)`, `(0,1)`: Graceful **fluffy white Samoyed paws** on Lady of the Lake (`frames/story_c3_samoyed_paws_360x640.png`); Ch.3 coronation & Fetch Day strictly excluding Tristan & Gawain.
     - `story_4.png` `(3,0)`: Golden Dog Bowl celebration replaces premature Gawain with townsfolk baker dog.
     - `story_5.png` `(0,0)`, `(1,0)`, `(2,1)`: Bedivere waving farewell beside Golden Bowl at Camelot gates while Goldie & Lancelot set forth (`frames/story_c5_bedivere_farewell_360x640.png`); `(2,1)` depicts Goldie, Lancelot & Gawain climbing snowy slope while preserving `(0,1)` `c5_ending_3` Black Wolf banner matching `c5l6_after.tres`.
     - `story_6.png` `(3,0)`: Goldie handing Excalibur & Avalon scabbard to Lady of the Lake's **fluffy white Samoyed paws** (`frames/story_c6_samoyed_excalibur_360x640.png`).
   - **Batch 2 (`lancelot_shiba.webp`, `tristan_corgi.webp`, `art_round_table_heroes.json`):** Verified both `512×256` RGB Lossy WebP q=0.90 banners & `240×132` portrait crops (exact SHA-256 match, zero human anatomy) and wired `RoundTableShowcaseCard` inside `JourneyPanel` (`Rewards` tab) via `RoundTableHeroes` SSOT (`frames/journey_round_table_heroes_360x640.png`) while preserving `Characters.IDS.size() == 6` launch roster.
2. **Real Android/iOS PCK Diet (`79.92 MiB -> 74.80 MiB`, `-5.12 MiB` Zero-Quality-Loss Reclaim):**
   - Forensic binary inspection of the real exported Godot PCK exposed an `8.35 MiB` blind spot (`project.godot` raw `config/icon` `2.65 MiB` + lossless `1.83 MiB` `.ctex` + offline store graphics + `4.58 MiB` `icudt_godot.dat`) that left PR #62's real PCKs only `83 KiB` below `80 MiB`.
   - Switched `project.godot` `config/icon`, Windows icon, and `ui/screens/results.gd` Victory Share Card seal (`frames/victory_share_card_360x480.png`) to compact `512×512` `res://assets/app_icon/icon.png`; excluded offline-only store/legacy icon files in `export_presets.cfg`; upgraded `export/release_audit.py` to honor Android AAB `exclude_filter` + raw icon/splash + `icudt_godot.dat` (`75.28 MiB` estimate vs. real exported **`74.7972 MiB` Android AAB** / **`74.7973 MiB` iOS** PCK = **`+5.20 MiB` headroom under `80 MiB`**); added `check_art_order_03` gate to `export/preflight_mobile.py`.
3. **Final Verification:** Added 6 trilingual strings (`1,184` strings + `411` story = **`1,595 / 1,595` keys**, rebuilt Noto CJK fonts to `2,198` code points, **0 missing**), bumped version to **`1.0.0-rc4`**, visually audited **58 live OpenGL Xvfb frames**, passed `/usr/bin/python3 export/preflight_mobile.py` (**PREFLIGHT PASS, 5/5 gates**), updated `tests/mobile/test_sprint11_endgame_controls.gd` for live PR #62 art & showcase rendering, and official **`TEST_TIMEOUT=900 bash tools/run_tests.sh`: 1,267 / 1,267 PASS** (`0 failed, 0 broken files`, exit code `0`, 0 script errors).

## Sprint 13 Complete (`v1.0.0-rc5`) — Wave 2 Finale: Playable Multi-Breed Round Table Heroes, Interactive Excalibur Pull, Direct Title Pass Shortcut, `64` OpenGL Frames & `1,271 / 1,271 PASS`

1. **S13-1 True Playable Multi-Breed Round Table Heroes (`core/round_table_heroes.gd`, `ui/illustrated/{actor_skin,worn_gear}.gd`, `game/actors/player/player.gd`, `game/flow/{level_session,flow_main}.gd`, `ui/hud/{hud,cut_in}.gd`, `ui/screens/{class_select,results,title}.gd`, `ui/characters/journey_panel.gd`):**
   - Promoted **Sir Lancelot (Shiba Inu Silver-Lance Knight)** (Ch.2 free / `180 Gems` early, `+12%` move speed, `+28%` extended silver-lance reach + piercing corridor hitting rear aligned enemies) and **Sir Tristan (Corgi Harp Bard Knight)** (Ch.4 free / `240 Gems` early, `+4%` move speed, `-10%` attack CD, Sea-Breeze Ballad `+10` Vigor ultimate heal) into genuinely playable Story & Endless heroes persisted cleanly in `user://round_table_heroes.cfg` (`Characters.IDS.size() == 6` and save schema v13 100% untouched).
   - Wired `ActorSkin` to render high-res painted `party_sheet.png` Rows 1 & 2 sprites (`StoryArt.actor("lancelot"/"tristan", pose)`) with clean facing flip and zero Goldie armor/diagonal bleed; prevented duplicate AI companion spawns in `LevelSession`; synced HUD identity/ultimate labels, solo `CutIn` banner/title, `360×480` Victory Share Card PNG (`frames/victory_share_card_lancelot_360x480.png`), `HeroClassSelect` `RoundTableBar`, and interactive `JourneyPanel` deploy/unlock buttons.
   - Live OpenGL inspection caught Goldie's 4 Wardrobe outfit chips still showing under Lancelot Shiba on `HeroClassSelect`; fixed via `_wardrobe_box.visible = (active_rt == &"")` so breed lore & tactics display immediately above the fold (`frames/class_select_lancelot_shiba_360x640.png`, `frames/combat_lancelot_shiba_360x640.png`, `frames/combat_tristan_corgi_360x640.png`, `frames/journey_round_table_heroes_360x640.png`).
2. **S13-2 Interactive 15-Second Excalibur Sword-in-the-Stone Pull (`ui/screens/excalibur_pull.gd`, `game/flow/flow_main.gd`):**
   - Built tactile hold/tap opening ritual (`ExcaliburPullOverlay` with rising sword medallion, glowing ring gauge, `Haptics.play(&"light"/"heavy")`, and zero-softlock `SkipPullButton`), automatically triggered after Chapter 1 `prologue` on live graphical displays and auto-bypassed in headless test runners (`frames/excalibur_pull_65pct_360x640.png`).
3. **S13-3 Direct Title-Screen Knight's Pass Shortcut (`ui/screens/title.gd`):**
   - Added golden-badged `PassShortcutButton` into Title `CommerceRow` (`ShopButton` | `PassShortcutButton` | `SettingsButton`), opening `JourneyPanel` straight to the `"pass"` tab. Live OpenGL inspection caught `"王室商店"` clipping at `40px`/`8pt`; widened to `Vector2(44, 26)` at `7pt` and re-verified crisp unclipped `"王室商店" | "通行證" | "設定"` (`frames/title_pass_shortcut_360x640.png`).
4. **Final Verification:** Added 17 trilingual strings + updated 2 (`1,201` strings + `411` story = **`1,612 / 1,612` keys**, rebuilt Noto CJK fonts to `2,204` code points, **0 missing glyphs** across `StorySans.otf`, `StorySerif.otf`, and `Cubic_11.ttf` after catching & replacing `✓` → `★` in `UI_RT_ACTIVE_BTN`), bumped version to **`1.0.0-rc5`**, verified real exported mobile PCKs (**Android AAB `74.8255 MiB` / iOS `74.8256 MiB < 80 MiB`**, `+5.17 MiB` headroom), visually audited **64 live OpenGL Xvfb frames**, passed `/usr/bin/python3 export/preflight_mobile.py` (**PREFLIGHT PASS, 5/5 gates**), and official **`TEST_TIMEOUT=900 bash tools/run_tests.sh`: 1,271 / 1,271 PASS** (`0 failed, 0 broken files`, exit code `0`, 0 script errors), including `tests/mobile/test_sprint13_playable_round_table.gd` (4/4).

## Launch Ops Verification & Store Console Kit (`claude/sleepy-hawking-8cvkvl` — Merged Default Branch)

1. **Real Godot 4.7.2 Android APK & Gradle Release AAB 16 KB Verification (`android-16k-verification.json`):**
   - Installed official Godot `4.7.2-stable` export templates and compiled real `export/build/doggyknight-debug.apk` (**`127.81 MiB`**) and Gradle `export/build/doggyknight-release.aab` (**`122.50 MiB`**, estimated single-ABI `arm64-v8a` Google Play download **`97.79 MiB < 200 MiB`**; ephemeral `/tmp` signing keystore and binary build outputs removed after verification).
   - Verified via `export/build_android.sh verify`: `minSdkVersion=24`, `targetSdkVersion=36`, **only `android.permission.VIBRATE`**, **`zipalign -c -P 16` PASS**, **`export/tools/check_16k.py` PASS** (`arm64-v8a` `libc++_shared.so` & `libgodot_android.so` both `LOAD align 16384 -> OK`), and **`jarsigner -verify` PASS (`jar verified.`)**.
2. **iOS TestFlight CI & Commercial Store Console Kit:**
   - Installed preflight-gated `.github/workflows/ios-testflight.yml` (manual `workflow_dispatch`, fail-fast Secrets check, dynamic `short_version`/`bundle_identifier` injection, `upload_to_testflight` dry-run toggle, synced with `export/ci/ios-testflight.yml`).
   - Upgraded `store/privacy_policy_zh-Hant.md` to Commercial v1.0 parity, added `store/privacy_policy_ja.md`, created zero-dependency trilingual static HTTPS site `store/privacy/index.html` (`.gdignore` = `+0.00 MiB` PCK), cleared stale `"尚待開放"` from `UI_SHOP_AD_FREE_DETAIL` (Apple Guideline 2.1 clean), added SSOT 12-SKU generator `store/generate_sku_pack.py` (`store/console/skus_google_play.csv` & `store/console/skus_app_store.json`), and upgraded `export/preflight_mobile.py` to **6/6 PASS**.

## Sprint 14 Complete (`v1.1.0-rc1` on `antigravity/appstore-flagship-v2`) — Unified `PR #63–#69`, Combat Juice, Apple Native Ecosystem, 16s App Preview MP4 & `1,336 / 1,336 PASS`

1. **Unified Consolidation & Repo Hygiene (`PR #63`–`#69` @ `f766c3d`):**
   - Branched cleanly from `refs/remotes/pr/69` (`int/first-testers`, strictly containing `PR #63`–`#68` / `rc6`–`rc18` and default branch `05d783e`) and removed 30,931 lines of bloated unreferenced dump JSON (`docs/validation/first-testers/{baseline,metrics}.json`). Zero edits inside `assets/illustrated/**`.
2. **Apple Native Platform, Accessibility & 30-Trophy Game Center (`core/display_profile.gd`, `core/app_lifecycle.gd`, `core/controls_config.gd`, `core/haptics.gd`, `platform/game_center_service.gd`, `ui/hud/achievement_toast.gd`, `ui/shop/purchase_settings.gd`, `ui/characters/journey_panel.gd`):**
   - **120Hz ProMotion & iPad Aspect Support:** `DisplayProfile` detects refresh rate (`>= 90Hz`), caps at 120fps when `ControlsConfig.high_refresh()` is enabled, and auto-applies on cold boot & foreground resume via `AppLifecycle` (100% headless-safe).
   - **CoreHaptics Semantic Signatures:** Added `hit`, `crit`, `dash`, `combo_milestone`, `excalibur_tick`, `excalibur_burst`, `achievement` profiles and `play_scaled()`.
   - **Fail-Closed Game Center (`LIVE_GAME_CENTER_ENABLED = false`):** 30 curated trilingual Dog Knight achievements (970 pts) + 2 Endless leaderboards (`endless_weekly`, `endless_alltime`) persisted in `user://game_center.cfg` with offline sync queue (`flush_pending`), live HUD `AchievementToast` (anchored cleanly below top HP/EXP bars at `safe.position.y + 44`), and a 4th `"trophies"` tab in `JourneyPanel`.
   - **Accessibility & HUD Ergonomics:** Persisted `colorblind_safe` (Okabe-Ito amber-gold + diagonal hazard hatching across Circle/Sector/Line telegraphs while preserving exact 4-param `_draw_*` override signatures for `VineWarning` compatibility) and `compact_hud` (hiding idle rules while keeping active danger warnings & shield alerts visible), laid out in two crisp unclipped 2-column rows in `PurchaseSettings` (`frames/flagship_settings_a11y_390x844.png`, zero ellipsis).
3. **Combat "Juice", Keynote Excalibur & Storybook UI Cohesion (Zero Physics Determinism Drift):**
   - Pentatonic ascending XP orb pickup cascade (`Sfx.play_pickup_cascade()`), harmonic combo milestone chimes (`Sfx.play_combo_milestone()`), `&"synergy"` / `&"achievement"` fanfares, gilded tapered crescent `SwingTrail` with sparks, dual-technique 8-ray golden synergy nova (`TechniqueBrush`), elastic pop-in outlined `DamageNumber`, royal-emerald & brushed-gold `DashControl` medallion, 12-ray sunburst `ExcaliburPullOverlay` (`frames/flagship_excalibur_keynote_360x640.png`), and compact `HeroClassSelect` spacing fixing 3-line Round Table description clipping on `360×640`.
4. **App Store Storefront Pack, 16.0s `1080×1920` App Preview Trailer & Editorial Kit:**
   - Added `UiKit.force_touch_hints` so Linux OpenGL storefront captures display authentic mobile touch UI (zero PC `Q` hotkeys).
   - Regenerated **15 localized `1080×1920` RGB cards** across 5 distinct biomes/modes (Explosive Synergy Combat, 8 Dog Knights, Roguelite Tricks, Twin Dragons Snow-Peak Boss Climax, Cozy Starlit Campfire) + kept 3 localized `1024×500` Feature Graphics.
   - Produced **16.0s `1080×1920` 30fps App Preview MP4** (`store/preview/app_preview_1080x1920.mp4`, `2.72 MiB`, H.264 High + AAC 48kHz stereo, `.gdignore` = `+0.00 MiB` PCK) with beat-positioned unobstructed captions (`frames/app_preview_contact_sheet.png`).
   - Generated `store/console/game_center_manifest.json`, authored `store/APP_STORE_EDITORIAL_PITCH.md`, and published `docs/collab/ART_ORDER_04_FLAGSHIP_JUICE.md` for ChatGPT/Codex.
5. **Post-Edit Automated & Real-Pack Verification:**
   - Added 74 trilingual keys (`1,317` strings + `411` story = **`1,728 / 1,728` keys**, Noto CJK fonts rebuilt to `2,226` code points, **0 missing glyphs**); bumped version to **`1.1.0-rc1`**.
   - Official **`TEST_TIMEOUT=1200 bash tools/run_tests.sh`: `1,336 / 1,336 PASS`** (`0 failed, 0 broken files, 0 script errors`, including `tests/mobile/test_sprint14_flagship_polish.gd` 8/8 PASS).
   - Web transport suite **`node --test tests/web/*.test.cjs`: `32 / 32 PASS`**.
   - Real exported mobile packs + **`export/preflight_mobile.py` (6/6 PASS)**: **Android AAB `76.22 MiB` (`79,921,360 B`) / iOS `76.22 MiB` (`79,921,424 B`) < `80 MiB`** (`+3.78 MiB` headroom), all **5** live SDK flags strictly fail-closed (`false`).
   - Visually audited 4 Sprint 14 OpenGL frames (`flagship_excalibur_keynote_360x640.png`, `flagship_trophies_360x640.png`, `flagship_settings_a11y_390x844.png`, `flagship_colorblind_toast_360x640.png`), regenerated store cards across `zh_TW`/`en`/`ja`, and `app_preview_contact_sheet.png`.

## Sprint 15 Complete (`v1.1.0-rc2` on `antigravity/appstore-flagship-v2`, Draft PR #70) — `FlagshipArt` SSOT, MFi/Backbone Combat Controller, Real 16 KB AAB + Packed Readback & `1,341 / 1,341 PASS`

1. **`ART_ORDER_04` SSOT Auto-Wire & Heraldic Enamel Medallions (`ui/illustrated/flagship_art.gd`, `ui/hud/achievement_toast.gd`, `ui/characters/journey_panel.gd`, `ui/hud/hud.gd`):**
   - Built `FlagshipArt` SSOT auto-loader covering all 4 incoming `ART_ORDER_04_FLAGSHIP_JUICE.md` paintings (`field_buff_medallions.webp`, `hud_storybook_plate.webp` 24px 9-slice, `flagship_combat_vfx.webp` 2×2, `trophy_medallions.webp` 4×2) with zero hard errors when pending.
   - Shipped crisp procedural 6-category storybook enamel trophy medallions (Story Tome, Boss Shield, Combat Crossed Blades, Roster Paw, Campfire Flame, Endless Hourglass) in `AchievementToast` and all 30 `JourneyPanel` `"trophies"` cards, visually verified in refreshed `frames/flagship_trophies_360x640.png` & `frames/flagship_colorblind_toast_360x640.png`.
2. **Apple MFi / Backbone / DualSense / Xbox Controller Support (`game/actors/player/player.gd`, `ui/characters/journey_panel.gd`, `ui/shop/shop_panel.gd`):**
   - Wired analog left stick (0.22 deadzone) + D-pad movement and combat button bindings (`B/L1` Quick-Dash, `X/R1` Companion Guard / Rally, `Y/A` Ultimate, `Start` Pause) in `GoldiePlayer`, plus `L1/R1` tab cycling & `B` close across `JourneyPanel` and `ShopPanel` (using `InputEvent.is_echo()`).
3. **Keynote Combat Polish, iOS ProMotion Info.plist & Automated PR CI (`ui/hud/combo_counter.gd`, `ui/hud/boss_bar.gd`, `export_presets.cfg`, `.github/workflows/ci-quality-gate.yml`, `docs/IMPOSSIBLE.md`):**
   - Added 4-tier combo heat colors + elastic kill-increment pop in `ComboCounter`, Boss Phase 2 crest scale punch + `&"crit"` haptic in `BossBar`, iOS `CADisableMinimumFrameDurationOnPhone=true` + royal forest-emerald launch storyboard in `export_presets.cfg`, automated PR/push CI gate (`.github/workflows/ci-quality-gate.yml`), and honest frontier ledger (`docs/IMPOSSIBLE.md`).
4. **Fresh Real-Binary, Packed-Readback & Full Regression Verification (`v1.1.0-rc2`):**
   - Official **`TEST_TIMEOUT=1200 bash tools/run_tests.sh`: `1,341 / 1,341 PASS`** (`0 failed, 0 broken files, 0 script errors`, including `tests/mobile/test_sprint15_controller_and_art_hooks.gd` 5/5 PASS).
   - Web transport suite **`node --test tests/web/*.test.cjs`: `32 / 32 PASS`**.
   - Real exported **Android AAB (`76.23 MiB`, `79,930,436 B`) & iOS (`76.23 MiB`, `79,930,500 B`) PCKs** both passed standalone **`export/verify_packed_game.gd`** outside source tree (`PACK_OK`: 6 chapters, 36 rooms, 4 companions, 12 SKUs, 24 audio layers, tests excluded) and **`export/preflight_mobile.py` (6/6 PASS)**.
   - Real compiled **Android Debug APK (`129.21 MiB`) & Gradle Release AAB (`123.90 MiB`, est. single-ABI `arm64-v8a` `98.47 MiB < 200 MiB`)** verified via `export/build_android.sh verify`: API `24→36`, `VIBRATE`-only, `zipalign -c -P 16` PASS, `check_16k.py` `LOAD align 16384 -> OK`, `jarsigner -verify` `jar verified.` (ephemeral `/tmp` keystore & binaries shredded; receipt updated in `android-16k-verification.json`).

## Single Sovereign Studio Takeover & `ART_ORDER_04` Live Delivery (`v1.1.0-rc3` on `antigravity/appstore-flagship-v2`, Draft PR #70) — All 4 Hand-Painted Gouache Sheets Live, OpenGL RID-Retention Fix, Refreshed Store Media & `7/7` Preflight PASS

1. **Governance Transition (`AGENTS.md`, `docs/collab/DUAL_AI_PROTOCOL.md`, `docs/collab/ART_ORDER_04_FLAGSHIP_JUICE.md`, `docs/IMPOSSIBLE.md`):**
   - Formalized owner-authorized Single Sovereign Studio Takeover (Antigravity owns end-to-end engineering + `assets/illustrated/**` production while preserving all prior ChatGPT/Codex `ART_ORDER_01`–`03` work), marking `ART_ORDER_04` **COMPLETED** and `docs/IMPOSSIBLE.md` **F3 RESOLVED** (~99% repo-verifiable / ~82% total App Store Best Game).
2. **All 4 `ART_ORDER_04` Painted Gouache Assets Packed (`q=90` Lossy WebP, `mipmaps/generate=false`) & Registered (`docs/ART_MANIFEST.json`, `84` total textures):**
   - `assets/illustrated/combat/field_buff_medallions.webp` (`512×128 RGBA`, `32.6 KB`, 4× `128×128`) wired into `TreasureChest` & `ArenaProp` healing fountains.
   - `assets/illustrated/ui/hud_storybook_plate.webp` (`256×128 RGBA`, `4.1 KB`, seamless emerald center, 24px 9-slice) wired via 2× HiDPI `HiDpiPlate` (`scale = 0.5`, `alpha = 0.94`) inside `ui/hud/hud.gd` while keeping `_plate.get_rect()` 100% invariant.
   - `assets/illustrated/vfx/flagship_combat_vfx.webp` (`512×512 RGBA`, `126.7 KB`, 2×2× `256×256` golden slash / lightning / comet / emerald gale) wired into `SwingTrail` & `TechniqueBrush`.
   - `assets/illustrated/ui/trophy_medallions.webp` (`512×256 RGBA`, `57.6 KB`, 4×2× `128×128` 6 categories + locked pewter + platinum wreath) wired into `FlagshipArt.draw_trophy_medal()`, `AchievementToast`, and `JourneyPanel` `"trophies"`.
3. **Forensic OpenGL White-Box Root-Cause Fix (`ui/illustrated/flagship_art.gd`, `swing_trail.gd`, `technique_brush.gd`, `arena_prop.gd`, `chest.gd`, `achievement_toast.gd`, `journey_panel.gd`):**
   - Live OpenGL visual audit caught solid white quads where transient `load()`/`AtlasTexture.new()` instances inside `_draw()` lost refcount and freed their GPU RIDs before `RenderingServer` rasterized the frame. Fixed cleanly via node-scoped `FlagshipArt.retain_for(node, path)` (valid Godot identifier metadata key, zero exit leaks, O(1) lookup at 120Hz), member `_vfx_sheet` retention in `_ready()`, `draw_texture_rect_region()`, `TEXTURE_FILTER_LINEAR`, and repo-consistent `mipmaps/generate=false`.
   - Visually verified zero white boxes, crisp hand-painted medallions, gilded HUD oak-leaf corners, and luminous painted combat VFX across `frames/flagship_trophies_360x640.png`, `frames/flagship_colorblind_toast_360x640.png`, regenerated **15 localized `1080×1920` storefront cards**, and regenerated **16.0s App Preview trailer** (`store/preview/app_preview_1080x1920.mp4`, `2.81 MiB`, `frames/app_preview_contact_sheet.png`).
4. **Post-Edit Automated, Real-Pack & 7/7 Preflight Verification (`v1.1.0-rc3`):**
   - Official **`TEST_TIMEOUT=1200 bash tools/run_tests.sh`: `1,341 / 1,341 PASS`** (`0 failed, 0 broken files, 0 script errors`, including strict 4-asset dimension checks in `test_sprint15_controller_and_art_hooks.gd`).
   - Web transport suite **`node --test tests/web/*.test.cjs`: `32 / 32 PASS`**.
   - Real exported **Android (`76.47 MiB`, `80,184,144 B`) & iOS (`76.47 MiB`, `80,184,208 B`) PCKs** (`+3.53 MiB` headroom below 80 MiB) passed external **`verify_packed_game.gd` (`PACK_OK`)**, explicit **`ART04_PCK_OK`** readback, and **`export/preflight_mobile.py` (7/7 PASS incl. new Gate 7 `ART_ORDER_04`)**.

## Final `v1.1.0` 100% Repo-Readiness Polish & Mainline Merge (`claude/sleepy-hawking-8cvkvl`, PR #70 Merged, PRs `#63`–`#69` Closed)

1. **Final Visual & Cross-Locale Defect Elimination:**
   - Fixed English Camp `Continue Quest` overlapping `1-5 Crow Woods` (`game/camp/camp_waystation.gd`) and Japanese Camp `ごきげん` touching the Mood meter (`game/camp/camp.gd` font-metric auto-fit), visually verified across regenerated `en/05_knights_pass_camp.png` and `ja/05_knights_pass_camp.png`.
   - Upgraded `store/preview/build_preview_video.py` `make_outro_frame()` to composite RGBA `promo_frame_portrait.webp` seamlessly over a royal emerald gradient with gilded header badge (`store/preview/app_preview_1080x1920.mp4`, `2.89 MiB`, `frames/app_preview_contact_sheet.png`).
   - Added 5th live OpenGL audit shot `frames/flagship_field_buffs_360x640.png` (Misty Lake Ch.3 Healing Fountain + Elite/Boss Treasure Chests) completing **100% live-rendered OpenGL photographic coverage across all 4 `ART_ORDER_04` painted sheets**.
   - Fixed `.github/workflows/ios-testflight.yml` (synced to `export/ci/ios-testflight.yml`) so `godot --import` and `pip install pillow fonttools` execute BEFORE `export/preflight_mobile.py` (default `short_version=1.1.0`), updated `.github/workflows/ci-quality-gate.yml` to `7 Gates`, updated `export/LAUNCH_RUNBOOK.md`, and bumped `project.godot` to **`1.1.0`**.
2. **Fresh Post-Edit Full Verification (`v1.1.0`):**
   - Official **`TEST_TIMEOUT=1200 bash tools/run_tests.sh`: `1,341 / 1,341 PASS`** (`0 failed, 0 broken files, 0 script errors`); **`node --test tests/web/*.test.cjs`: `32 / 32 PASS`**.
   - Real exported **Android (`76.47 MiB`, `80,184,464 B`) & iOS (`76.47 MiB`, `80,184,512 B`) PCKs** passed external **`verify_packed_game.gd` (`PACK_OK`)**, **`ART04_PCK_OK`**, and **`export/preflight_mobile.py` (7/7 PASS)**.
   - Fresh compiled **`v1.1.0` Android Debug APK (`129.46 MiB`, `135,748,069 B`) & Gradle Release AAB (`124.14 MiB`, `130,170,633 B`, est. single-ABI `arm64-v8a` `99.43 MiB < 200 MiB`)** passed `zipalign -c -P 16`, `check_16k.py` (`LOAD align 16384 -> OK`), and `jarsigner -verify` (`android-16k-verification.json`; ephemeral `/tmp` keystore & binaries shredded).

## Remaining Gates (Honest Disclosure — See `docs/IMPOSSIBLE.md` F1/F2/F4/F5; Repo Readiness = 100%, F3 Resolved)
- **External Store, TestFlight & Physical-Device Gates (`export/LAUNCH_RUNBOOK.md`, `docs/IMPOSSIBLE.md`):** Host `store/privacy/index.html` with live support email, import `store/console/{skus_google_play.csv,skus_app_store.json,game_center_manifest.json}` + 18 promo images + `store/preview/app_preview_1080x1920.mp4`, populate GitHub Actions Apple Secrets & Android upload keystore, trigger `iOS TestFlight` directly on `claude/sleepy-hawking-8cvkvl`, run physical iPhone 120Hz/CoreHaptics/MFi/thermal QA & `G1` 6–8 unguided first-time human playtests, collect Soft Launch D1–D7 retention & live StoreKit 2 sandbox receipts, and submit `store/APP_STORE_EDITORIAL_PITCH.md` 6–8 weeks pre-launch.
- Known Godot exit resource warnings (pre-existing ObjectDB/RID/resource cleanup messages in headless exit) remain unchanged from baseline.
