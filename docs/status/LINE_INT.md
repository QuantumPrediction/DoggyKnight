# 營地遊藝與戰鬥復起 · v33 試玩版

2026-12-05（香港）。分支 `codex/camp-games-workshop`，從商業整合基線 `ac092edc0` 開出；完成 66 項本輪升級。逐幀驗證的程式版本為 `5a31df9b2`，兩尺寸共 232 張原生 OpenGL 比較畫面，完整回歸 1,238 項通過。保留正式手機驗收與 Antigravity 整合簽核。

[66 項改動、ASGA 裁決及實圖](../validation/camp-workshop-v33/README.md) · [試玩入口](https://doggy-knight-playtest.quantumprediction.chatgpt.site/camp/#pastimes) · [渲染任務](https://github.com/QuantumPrediction/DoggyKnight/actions/runs/47472320436)

<!-- previous-checkpoint -->
# Integration checkpoint — Dual-AI Unified Candidate (Sprints 1–5 + PR #55/#56/#57/#58)

2026-12-04 (Hong Kong). Branch `antigravity/dual-ai-commercial-foundation` ([Draft #54](https://github.com/QuantumPrediction/DoggyKnight/pull/54)) unifies `codex/mobile-phase2` (#53), Antigravity Sprints 1–5, and ChatGPT PRs #55 (`art/order-01-store-ui`), #56 (`codex/portrait-playfeel`, v30), #57 (`codex/storybook-fieldcraft`, v31), and #58 (`codex/illuminated-bestiary`, v32). [Protocol](../collab/DUAL_AI_PROTOCOL.md) · [ASGA Playbook](../collab/ASGA_PLAYBOOK.md) · [ART_ORDER_01_STORE_AND_UI](../collab/ART_ORDER_01_STORE_AND_UI.md) · [I18N_ORDER_01_EN_JA](../collab/I18N_ORDER_01_EN_JA.md) · [OpenGL Audit](../validation/dual-ai-foundation/README.md).

- Integrated & Live OpenGL Accepted ChatGPT PRs:
  - [PR #55](https://github.com/QuantumPrediction/DoggyKnight/pull/55) (`art/order-01-store-ui`): 8 WebP + 4 JSON store/hero/prop art assets — OpenGL **PASS**.
  - [PR #56](https://github.com/QuantumPrediction/DoggyKnight/pull/56) (`codex/portrait-playfeel`, v30): 6-hero diagonal motion & camp wake-up, starfall/HUD playfeel ([驗證](../validation/portrait-playfeel/README.md)) — unified & OpenGL **PASS**.
  - [PR #57](https://github.com/QuantumPrediction/DoggyKnight/pull/57) (`codex/storybook-fieldcraft`, v31) & [PR #58](https://github.com/QuantumPrediction/DoggyKnight/pull/58) (`codex/illuminated-bestiary`, v32, impl `65f2cbd`): 120 visual upgrades across chapter crests, boss bar, combo/evolution, 16 painted trick icons, enemy ordnance shaders & recovery provisions ([v31 紀錄](20261204-storybook-fieldcraft.md) · [v32 交接](20261204-illuminated-bestiary.md) · [v32 驗收清單](../validation/illuminated-bestiary/README.md)) — unified & OpenGL **PASS**.
- Completed Antigravity Sprints 1–5: Dual-AI studio protocol & work orders; S1 visual fixes, 20 MB WAV prune & `ForgeExchange`; S2 36-room `ArenaProp` cover & `healing_fountain`, `LocaleService` `zh_TW ↔ en`, `NativeStoreBridge` 12 SKU fail-closed contract & `RewardedAdService`; S3 18-gear/4-element i18n, `RetentionRewards` 7-day welcome carnival & 12h offline royal patrol hub in `JourneyPanel`; S4 `docs/*` mobile export exclusion + 47 Lossy WebP PNG imports, Korean font guard, global `store/` ASO + 13+ compliance pack, `export/release_audit.py`; S5 unified PR #56/#57/#58 integration + 29 large `.webp.import` Lossy WebP q=0.90 (`67.95 MB < 80 MB`), 100% pure English `EquipmentScreen` + PR #57/#58 EN ledger/recovery strings (**1,056 keys / 478 EN**), `RewardedAdService` Ad-Free VIP Free Revive (`Failure`) & atomic 2× Victory Coins 3/day (`Results`), `tests/mobile/test_sprint5_monetization.gd`.
- Verification: `python3 export/release_audit.py` **AUDIT PASS (`67.95 MB`)**, **26 live OpenGL Xvfb frames** (`360×640`, `540×960`, `390×844` notched), official **`TEST_TIMEOUT=900 bash tools/run_tests.sh` 1,228 / 1,228 PASS** (`0 failed, 0 broken files`, 0 script errors). Known Godot exit resource warnings persist.
- Remaining / Next: Dispatch `docs/collab/I18N_ORDER_01_EN_JA.md` for remaining story `en` + full `ja` copywriting; await owner approval for Draft PR #54 review/merge sequencing, real billing/ad SDK activation, native Android AAB / iOS Xcode signing, and physical-device playtest. No merge on GitHub or real payment/ad activation performed.

[本次交接前的完整整合紀錄](LINE_INT_before_illuminated_bestiary.md)
