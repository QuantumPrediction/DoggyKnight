# Dual-AI Sovereign Studio Protocol (方案一：雙 AI 主權工作室協議)

Effective: 2026-12-04 · Repository SSOT for `QuantumPrediction/DoggyKnight` (The Golden Knight / 《黃金騎士》).

This protocol establishes the owner-approved **Dual-AI Sovereign Studio (方案一)** workflow between **ChatGPT / Codex** and **Antigravity (with ASGA Governance)** using GitHub as the Single Source of Truth (SSOT).

---

## 1. Studio Roles & Directory Ownership (Zero Git Conflicts)

| Studio Role | Owner AI | Authoritative Write Directories | Core Responsibilities |
| :--- | :--- | :--- | :--- |
| **Art Director & Content / Web Preview Lead** | **ChatGPT / Codex** | `assets/illustrated/**` (new GPT Image paintings/atlases), `docs/ART_MANIFEST.json`, `docs/ART_PROMPTS.json`, `i18n/` (EN/JA/KO localization batches), web preview deployment | Execute `docs/collab/ART_ORDER_*.md` using the original gouache storybook OpenAI `image_gen` style; expand global localization (`en`, `ja`, `ko`); maintain browser playtest preview. |
| **Lead Architect, Core/UI/Commerce Engineer & Live Render Auditor** | **Antigravity (ASGA)** | `core/`, `game/`, `ui/`, `platform/`, `export/`, `data/`, `tests/`, `tools/`, `docs/collab/`, `docs/validation/antigravity/` | Own gameplay/HUD/shop/economy architecture, native Android AAB & iOS Xcode pipeline, asset bloat pruning, and **live Godot 4.7.2 + OpenGL (Xvfb) rendered visual audits** at `360×640` and `390×844` (notched). |
| **Game Producer** | **Repository Owner** | Final commercial decisions, merge approvals, store account/key custody | Approves monetization/scope decisions, dispatches `ART_ORDER_*.md` to ChatGPT, triggers Antigravity integration & visual sign-off, authorizes merges and store releases. |

**Conflict Rule:**
- Neither AI edits the other AI's authoritative directories inside the same active sprint unless explicitly coordinated in a contract under `docs/collab/` or `docs/requests/`.
- Cross-cutting status files (`docs/PROJECT_STATE.md`, `docs/status/LINE_INT.md`) are updated at the end of each completed PR/handoff.

---

## 2. The Three Iron Laws (三大鐵律)

1. **End PR Stacking Entropy (終結堆疊 PR 熵增)**
   - Historical draft PRs `#23–#53` share one linear ancestry chain (`codex/mobile-phase2`, retargeted onto default branch `claude/sleepy-hawking-8cvkvl`).
   - Once the owner merges `#53` (or the unified integration PR), all future work branches directly from the updated default branch as focused, single-purpose PRs. Never accumulate 30+ unmerged stacked branches again.
2. **Native Godot 4 Dual-Platform Mandate (回歸 Godot 4 原生雙平台)**
   - **Supersedes** the Capacitor / WebView packaging route proposed in `docs/requests/20261203-INT-mobile-phase1-plan.md` (Section "Phase 4").
   - Shipping a 65 MB+ WebAssembly/WebGL2 build inside Capacitor WebView risks iOS memory termination (OOM), slow cold starts, and App Store Guideline 4.2 rejection.
   - Production mobile releases MUST use **Godot 4.7.2 native Android AAB** (`export/README.md`, API 36 / NDK r29 / 16 KB pages) and **native iOS Xcode export** (`export/IOS.md`) with native Google Play Billing / StoreKit 2 / AdMob plugins.
   - WebAssembly (`export/WEB.md`) remains strictly for rapid browser playtesting and sharing—never the store binary.
3. **No Blind UI Shipping (實機渲染截圖強制驗收)**
   - Headless layout bounds tests cannot catch stretched backdrops, CJK text truncation, HUD battlefield occlusion, or visual mismatch.
   - Every PR touching `ui/`, `assets/illustrated/`, or camera/HUD presentation MUST be visually verified via real **Godot 4.7.2 OpenGL rendered frames** (`xvfb-run -a godot --path . --rendering-driver opengl3`) at both `360×640` and `390×844` (with simulated notch) before final PASS.

---

## 3. ASGA Governance Criteria (Answers `docs/requests/20261204-INT-governance-merge.md`)

Full universal playbook: `docs/collab/ASGA_PLAYBOOK.md`. Active ChatGPT art order: `docs/collab/ART_ORDER_01_STORE_AND_UI.md`.

`docs/requests/20261204-INT-governance-merge.md` recorded that ASGA criteria were not yet documented in the repository. For all commercial and engineering reviews on `QuantumPrediction/DoggyKnight`, **ASGA (Agentic Sovereign Governance Architecture)** requires passing all four mutually checking pillars:

1. **The Forensic (監證師):** Root-cause proof cited to exact `file:line` or measured artifact. No symptom-patching, no speculative claims, and honest disclosure of unverified hardware/platform gates.
2. **The Architect (架構師):** Single Source of Truth (SSOT), zero duplicated logic/assets, clean module boundaries, schema/save integrity, and sustainable game economy (no dead-end currencies or broken sinks).
3. **The Poet (代碼詩人):** Craft, visual & UX polish, clear idiomatic code without bloat or over-engineering, and natural player-facing copy (zero engine/debug jargon).
4. **The Sentry (審計師 — HARD VETO):** Adversarial diff inspection + real executed verification (`tools/run_tests.sh` + live OpenGL rendered frames for UI/art changes) **after the final edit**. Any unverified claim, hidden error, stub, or visual defect triggers an automatic `VETO` until fixed and re-verified.

---

## 4. Producer 30-Second Handoff Loop

1. **Antigravity** publishes engineering/UI foundation + a numbered art work order (`docs/collab/ART_ORDER_XX.md`) in a draft PR.
2. **Producer** sends ChatGPT/Codex the one-line dispatch prompt at the top of `docs/collab/ART_ORDER_XX.md`.
3. **ChatGPT / Codex** generates 100% style-consistent GPT Image assets into the exact target paths, updates `docs/ART_MANIFEST.json`, and opens a focused PR.
4. **Producer** tells Antigravity: `"PR #XX is ready — integrate and run live visual audit."`
5. **Antigravity** pulls the art branch, wires assets into Godot, runs `tools/run_tests.sh` + live `360×640` / `390×844` OpenGL renders, and issues a Sentry `PASS` (or exact pixel-level revision notes if `VETO`).
