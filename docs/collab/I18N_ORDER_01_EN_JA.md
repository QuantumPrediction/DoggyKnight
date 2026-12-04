# Localization Work Order 01 — Full EN Completion & JA (`i18n/strings.csv`, `i18n/story.csv`)

> **Owner**: ChatGPT / Codex (Multilingual Copywriter)  
> **Reviewer**: Antigravity (Font Glyph & Live OpenGL Layout Audit)  
> **Target Branch**: `i18n/order-01-en-ja` (branched from latest `antigravity/dual-ai-commercial-foundation`)  
> **Allowed Write Paths**: `i18n/strings.csv`, `i18n/story.csv` ONLY (do NOT touch `ui/`, `game/`, `core/`, `project.godot`).

## 1. Forensic Font Verification (Already Checked by Antigravity)
- Bundled fonts (`assets/fonts/StorySans.otf`, `StorySerif.otf`, `Cubic_11.ttf`) have **100% native glyph coverage** for **`zh_TW`**, **`en`**, and **`ja` (Hiragana, Katakana, Kanji)**.
- **DO NOT add `ko` yet**: bundled fonts currently lack Korean Hangul glyphs (`0/8` tested) and would render Tofu boxes `□□□`. Korean (`ko`) will be dispatched in `I18N_ORDER_02` after Antigravity bundles `NotoSansKR`.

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
