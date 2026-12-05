# Localization Work Order 01 — Full EN Completion & JA (`i18n/strings.csv`, `i18n/story.csv`)

> **Status**: **COMPLETED** (2026-12-04, Sprint 6 on `antigravity/dual-ai-commercial-foundation` / Draft PR #54) — Do NOT duplicate this order.  
> **Completion Summary**: Both `i18n/strings.csv` (`1,057 / 1,057` keys) and `i18n/story.csv` (`411 / 411` keys) now have 100% `zh_TW` / `en` / `ja` parity with 100% placeholder parity and zero `zh_TW` alteration. `assets/fonts/StorySans.otf` & `StorySerif.otf` were rebuilt from Noto CJK (`tools/rebuild_story_fonts.py`) to **0 missing glyphs** across all 1,711 unique trilingual characters, and live OpenGL visual verification passed across `zh_TW`, `en`, and `ja`. Future optional Korean (`ko`) expansion remains deferred to a future `I18N_ORDER_02` (guarded by `LocaleService._has_korean_font_glyphs()`).  
> **Owner**: ChatGPT / Codex (Multilingual Copywriter — closed; completed in Sprint 6)  
> **Reviewer**: Antigravity (Font Glyph & Live OpenGL Layout Audit)  
> **Target Branch**: `antigravity/dual-ai-commercial-foundation` (Draft PR #54)  
> **Allowed Write Paths**: `i18n/strings.csv`, `i18n/story.csv` ONLY (do NOT touch `ui/`, `game/`, `core/`, `project.godot`).

## 1. Forensic Font Verification (Updated in Sprint 6)
- Bundled fonts (`assets/fonts/StorySans.otf`, `StorySerif.otf`, `Cubic_11.ttf`) have **100% verified glyph coverage (0 missing out of 1,711 unique characters)** for **`zh_TW`**, **`en`**, and **`ja` (Hiragana, Katakana, Shinjitai & Traditional Kanji)** after rebuilding `StorySans.otf` & `StorySerif.otf` via `tools/rebuild_story_fonts.py`.
- **DO NOT add `ko` yet**: bundled fonts currently lack Korean Hangul glyphs and `LocaleService._has_korean_font_glyphs()` enforces fail-closed protection against Tofu boxes `□□□`. Korean (`ko`) will be dispatched in `I18N_ORDER_02` only if/when Noto Sans/Serif KR Hangul glyphs are bundled.

## 2. Scope
1. **`i18n/strings.csv`**:
   - Antigravity has already translated **258 core storefront, Title, 6-Hero Select, Royal Shop, Forge Exchange, Settings, and Chapter keys** into `en`.
   - Complete the remaining `en` cells (Camp, Tricks, Events, Enemies, Minigames, Training, Armory, Credits) keeping concise mobile button widths (max ~18–22 chars on buttons).
   - Add a `ja` column and translate **all rows** into warm, charming storybook Japanese (絵本ファンタジー風・です／ます調與騎士口調統一，例如「ゴールデンナイト」「王室ショップ」「鍛造宝箱」).
2. **`i18n/story.csv`**:
   - Add `en` and `ja` columns and translate all 411 story dialogue lines and 18 speaker names with consistent Arthurian storybook charm (no blood/violence tone; playful retriever personality).

## 3. Hard Quality Gates (Zero-Tolerance)
- **Exact placeholder parity**: every `%s`, `%d`, `%02d`, and `{named_token}` must match `zh_TW` in exact count and order.
- **Zero `zh_TW` modifications**: do not alter column 1 (`zh_TW`) or reorder keys.
- **Valid UTF-8 RFC 4180 CSV**: properly quote strings containing commas or newlines.
- **Runtime auto-activation**: once Antigravity imports `i18n/strings.ja.translation` and registers it in `project.godot`, `LocaleService.supported_locales()` automatically exposes `日本語` in Settings!
