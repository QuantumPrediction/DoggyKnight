# Dual-AI Commercial Foundation — Live Visual & Test Validation

Date: 2026-12-04 · Branch: `antigravity/dual-ai-commercial-foundation` (based on `codex/mobile-phase2` `184099b` / Draft PR #53).

## Implemented Scope (方案一：雙 AI 主權工作室啟動包)

1. **Dual-AI Studio Protocol & First Art Work Order (SSOT)**
   - `docs/collab/DUAL_AI_PROTOCOL.md` + `AGENTS.md` cross-link: establishes ChatGPT vs. Antigravity directory ownership, Three Iron Laws (end stacked PRs, Native Godot 4 Android AAB + iOS Xcode superseding Capacitor WebView, mandatory live OpenGL render gate), and formal ASGA 4-pillar criteria (answering `docs/requests/20261204-INT-governance-merge.md`).
   - `docs/collab/ART_ORDER_01.md`: copy-paste-ready OpenAI `image_gen` art order for ChatGPT covering 4 commercial art batches (lower 3 hero banners, Royal Shop pack, crisp HUD emblems, Chapters 1–6 arena cover props).
2. **Asset Bloat Pruning (~20 MB Saved)**
   - Removed 15 unused legacy `.wav` loop duplicates in `assets/music/` (`title`, `field`, `boss`, `camp`, `story`, `field_2..6`, `boss_2..6`; `assets/music/` reduced from 43 MB → 23 MB). Kept active `.ogg` loops + 3 `.wav` jingles (`victory`, `fail`, `chapter_clear`).
   - Updated `tests/line_c/test_audio_fx_polish.gd`, `tests/line_c/test_v26_world.gd`, and `tests/line_c/test_v27_world.gd` to validate active `.ogg` loops and assert zero duplicate loop `.wav` files remain.
3. **1-4 Combat HUD Occlusion Fix, Illustrated Polish & Jargon Cleanup**
   - `ui/hud/combat_readout.gd`: shrunk bulky opaque `78×42` readout into a translucent `70×32` storybook pill.
   - `ui/hints/guard_coach.gd` & `ui/hud/hud.gd`: slimmed `GuardCoach` (`40 → 32`), reduced bottom-control lift, moved `character_label` under the top-left HUD plate, and replaced the 8-bit `level_badge` with a crisp heraldic shield.
   - `game/camp/camp_goldie.gd`: softened stark-white camp petting bubble to translucent storybook parchment.
   - `i18n/strings.csv`: removed engine pixel jargon (`60 像素` → `近距離`).
4. **CJK Wrapping Fix & Illustrated Backdrop Scaling Fix**
   - `ui/common/ui_kit.gd`: switched `wrapped_label` to `AUTOWRAP_ARBITRARY` + `SIZE_EXPAND_FILL` (fixing right-edge CJK clipping like `還差 20 角`); fixed `place_backdrop` so `assets/illustrated/*` backdrops use `STRETCH_KEEP_ASPECT_COVERED` + `TEXTURE_FILTER_LINEAR` instead of zooming 5.7×.
   - `ui/screens/failure.gd`: upgraded revive snack icon to illustrated `StoryArt.ui_icon("icon_snack")` and added bottom scroll padding.
5. **Royal Shop UI Commercial Upgrade & 1,500-Gem / Dead-Shard Economy Fix**
   - `game/commerce/forge_exchange.gd`: authoritative, deterministic in-game gem & hero-shard sink (Royal Forge Chest 1×/10× with 10-pull epic pity, Star-Iron Crate, Royal Coin Pouch, Hero-Shard Refining) using existing v13 save fields with zero schema breakage.
   - `ui/shop/shop_panel.gd`: framed StorySerif merchant header banner, rich illustrated product cards with golden value-anchor tags & brass price pills, integrated Forge Exchange section inside the Currency tab, and runtime auto-wire for `ART_ORDER_01` Batches 1–3 (`ui/screens/class_select.gd`, `ui/illustrated/art_catalog.gd`, `ui/shop/shop_panel.gd`).
   - `tests/mobile/test_forge_exchange.gd`: validates spending past the 1,500-gem ceiling, 10-pull pity, direct conversions, insufficient-balance guards, and ShopPanel integration.

## Live OpenGL Visual Audit (`tools/visual_audit_capture.tscn`, Godot 4.7.2 + Xvfb Mesa llvmpipe)

| Frame | Viewport | Verified Visual Checks |
| :--- | :--- | :--- |
| `frames/shop_featured_360x640.png` | `360×640` | Crisp framed `"王室商店"` banner (no 5.7× stretch), 4-currency wallet pill, gold-framed `初征禮包 [超值首充]` + `US$1.99` pill, zero truncation |
| `frames/shop_forge_cards_360x640.png` | `360×640` | Forge Exchange cards (`鍛造寶箱 ×1`, `鍛造十連箱`, `星鐵鍛造匣`) with `10抽保底`/`9折必中` tags & right-aligned gem pills completely clear of scrollbar |
| `frames/shop_featured_390x844_notch.png` | `390×844` (notched) | Safe-area compliant portrait layout, crisp backdrop framing |
| `frames/hud_1_4_guard_360x640.png` | `360×640` | Crisp heraldic level badge + illustrated HUD icons, wide unobstructed 1-4 battlefield, compact translucent `CombatReadout`, clean `GuardCoach` clearance |
| `frames/class_select_360x640.png` | `360×640` | 6-character grid (lower 3 ready for `ART_ORDER_01` Batch 1), clean CJK wrapping |
| `frames/failure_screen_360x640.png` | `360×640` | Illustrated snack icon on revive button, full unclipped CJK `下一目標：月光賢者，還差 15 角色碎片。` |

### Defects Caught & Fixed by Live Visual Audit (Sentry VETO Loop)
1. **HUD Icon Overflow:** Passing `317×317` `StoryArt.ui_icon` directly into `UiKit.texture_rect` bypassed `ArtDirector`'s `TextureSurface` sizing and blew up icons over the arena. Fixed by preserving `ArtDirector` icon placeholders and styling `level_badge` cleanly.
2. **Shop Card Price Pill Clipping & Zero-Width Title:** Long titles pushed gem pills into the scrollbar, and `SIZE_SHRINK_BEGIN` + ellipsis collapsed titles to width 0. Fixed with `SIZE_EXPAND_FILL` + compact titles (`鍛造寶箱 ×1`) and re-verified visually.

## Remaining Gates (Honest Disclosure)
- ChatGPT `ART_ORDER_01` delivery (Batch 1–4 illustrations) pending Producer dispatch.
- Full global localization (`en`, `ja`, `ko`), native Google Play Billing / StoreKit 2 / AdMob SDK integration, and physical iOS/Android device playtesting remain open.
- Known Godot exit resource warnings (4 ObjectDB / 2 resources in headless tests) remain unchanged from baseline.
