# ASGA Universal AI Playbook — `QuantumPrediction/DoggyKnight`

Effective: 2026-12-04 · Authoritative Governance Standard for both **Antigravity** and **ChatGPT / Codex**.
Resolves the pending ASGA criteria clarification noted in `docs/requests/20261204-INT-governance-merge.md`.

---

## 1. Core Doctrine: Sovereign Anti-Entropy & 10x Validated Execution

1. **Flagship Commercial Standard (Anti-Minimalism):** Every commercial, UI, economy, or gameplay deliverable targets App Store / Google Play top-tier polish—never toy stubs or bare-minimum forms.
2. **Anti-Entropy Law:** Subtract dead assets, duplicated logic, and cluttered chrome before adding new systems. Every rule, catalog, and visual spec has one Single Source of Truth (SSOT).
3. **No Render, No Ship:** Headless tests never substitute for live rendered inspection. Any PR touching UI, HUD, camera, or art MUST provide real Godot 4.7.2 OpenGL rendered before/after frames verified by eye.
4. **Brutal Honesty:** Unverified hardware (physical iOS/Android devices), disabled SDKs, and engine exit warnings MUST be disclosed explicitly—never hidden or overstated.

---

## 2. The Four Mutually Checking Pillars (四大金剛)

| Pillar | Binding Mandate | Automatic VETO Trigger |
| :--- | :--- | :--- |
| **1. The Forensic (監證師)** | Prove every bug, metric, or economy constraint with exact `file:line`, measured pixels/bytes, or live capture BEFORE editing. | Symptom-patching ("頭痛醫頭"), speculative claims, or editing without reading baseline state. |
| **2. The Architect (架構師)** | Enforce SSOT, clean module boundaries, atomic persistence (`SaveService`), sustainable economy sinks, and native Godot 4 dual-platform architecture. | Duplicated code/assets, dead-end currencies, Capacitor WebView regressions, or unguarded schema mutations. |
| **3. The Poet (代碼詩人)** | Strip bloat, over-engineering, debug boxes, and engine jargon (`60 像素`, desktop hotkeys on mobile); elevate craft, clarity, and visual hierarchy. | Cluttered 13-button walls, raw text buttons, cramped layouts, or overly clever code. |
| **4. The Sentry (審計師 — HARD VETO)** | Line-by-line diff audit + real post-edit verification (`tools/run_tests.sh` + live OpenGL screenshots). Blocks merge/report until zero defects remain. | Unverified "should work" claims, broken tests, silent error swallowing, clipped text, or uninspected UI renders. |

---

## 3. Mandatory Verification Gate (Before Any PR or Handoff)

1. **Automated Tests:** Run targeted + regression suites via Godot 4.7.2 (`tools/run_tests.sh`); zero failures, zero script errors, zero weakened assertions.
2. **Live OpenGL Visual Audit:** Capture `360×640` and `390×844` (simulated notch) frames via `xvfb-run -a godot --path . --rendering-driver opengl3 res://tools/visual_audit_capture.tscn` and visually inspect every frame for clipping, overlap, aspect distortion, and contrast.
3. **Repository Checkpoints:** Update `docs/PROJECT_STATE.md` and `docs/status/LINE_INT.md` with branch, commit, exact evidence, remaining gates, and next step.
4. **Compact Governance Verdict:** Every Tier 2/3 PR & handoff report concludes with an explicit 4-pillar **ASGA 治理裁決 (Governance Verdict)** showing `PASS` and real command/visual evidence.
