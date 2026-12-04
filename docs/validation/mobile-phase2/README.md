# Mobile Phase 2 — a passive shop and durable purchase mock

2026-12-04, Hong Kong. Branch `codex/mobile-phase2`, based on Phase 1 `29abb217f0f80c9613ee17276719a7e2b7e0bb4d` / draft #52. The owner requested continuation. This is a Phase 2 development candidate; Phase 1 rendering/device gates carry forward. Phase 3 advertisements and Phase 4 native purchases remain unimplemented.

[Draft #53](https://github.com/QuantumPrediction/DoggyKnight/pull/53) contains implementation `b65c957c7fb64d63ddcaf1eee08c00eb50b70d55` (tree `fe47465c76beb4109036f8762a4993925bf427cb`). Public **v29** deployed from Site source `c2e0765b857c1519d40fb860b5fa87872050b7c3`. [Independent shop test](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?visit=shop). [Release receipt](release.json).

## What players can now try

The title and armory open the Royal Outfitter. Normal progress sees a catalogue preview with purchasing unavailable. **Open independent purchase test** switches to a persistent, separately labelled mock save; `?visit=shop` opens it directly. No money is charged and it does not credit the normal save. Back to normal returns to the original adventure. Mock purchases remain across game relaunches on the tested local filesystem; durable browser IndexedDB reload is still unverified.

The following 24 changes are implemented, not a claim of 24 independently rendered or player-approved upgrades:

| # | Change | Observable behavior |
|---|---|---|
| 1 | Original outfitter artwork | Painted woodland merchant behind the shop; [provenance](art.md). |
| 2 | Four shop sections | Featured, heroes, journey fund and passive currency packs. |
| 3 | Title shop entry | A separate shop action alongside Settings. |
| 4 | Armory shop entry | The equipment workshop opens the same shop without overlapping modals. |
| 5 | Purchase settings | Sound, music, vibration and a visible restore action. |
| 6 | Shop restore action | Remains visible in the fixed footer while browsing. |
| 7 | Explicit mock mode | USD reference prices and a no-charge notice; no fabricated live-store price. |
| 8 | Persistent test profile | Independent game save and independent mock receipt journal. |
| 9 | Live wallet | Coins and gems update only after successful local commit. |
| 10 | Two-step purchase | Review first; cancellation has initial confirmation focus. |
| 11 | Owned state | Already owned individual heroes and permanent products cannot be bought again. |
| 12 | Earnable alternatives | Moon Sage and Ranger show gold/shard alternatives beside purchase information. |
| 13 | Bundle transparency | Lists newly unlocked heroes and discloses fixed price/no prorating. |
| 14 | First-victory invitation | Eligibility follows a real first clear and 60 completed gameplay seconds. |
| 15 | One-time invitation | Safely saved results only, immediate dismiss, no expiry countdown. |
| 16 | Starter delivery | Leaf Compass Lv.1, 400 gold and 40 gems, once. |
| 17 | Ten named fund milestones | Uses actual existing rooms across the six chapters. |
| 18 | Late fund purchase | Already completed milestones are credited on purchase. |
| 19 | Automatic later rewards | Future milestone clears credit the fund and show actual awards in results. |
| 20 | Duplicate equipment handling | Disclosed eight forging shards; existing upgrade level is preserved. |
| 21 | Pending delivery recovery | Failed save leaves a receipt to retry instead of requiring another purchase. |
| 22 | Clear purchase outcomes | Cancellation, pending approval, failure, full wallet, empty restore and success. |
| 23 | Mobile menu behavior | Safe-area layout, scrolling details, focus confinement, back navigation and return focus. |
| 24 | Mock outcome controls | Settings can simulate success, cancellation, failure or pending approval. |

## Products and progression

| Product | USD design price | Delivery |
|---|---:|---|
| Starter Pack | 1.99 | 400 gold, 40 gems, Leaf Compass Lv.1; one time |
| Permanent Remove Ads | 4.99 | Cached ad-free right; remaining rewarded placements wait for Phase 3 |
| Moon Sage / Forest Ranger | 1.99 / 2.99 | Permanent unlock; existing free earning routes remain |
| Shield Warden / Storm Weaver | 3.99 each | Permanent playstyle unlock; trial rules remain from Phase 1 |
| All Heroes | 11.99 | Current six heroes; excludes ad-free and fund rewards |
| Stage Growth Fund | 8.99 | Dawn Knight immediately; ten milestones below |
| Currency packs | 1.99 / 4.99 / 9.99 / 19.99 | 120 / 360 / 800 / 1,800 gems; consumable |

| Cleared room | Gems | Equipment |
|---|---:|---|
| 1-1 | 40 | — |
| 1-3 | 60 | — |
| 1-6 | 80 | Oathplate |
| 2-3 | 80 | — |
| 2-6 | 100 | — |
| 3-6 | 100 | Star Hourglass |
| 4-3 | 120 | — |
| 4-6 | 120 | — |
| 5-6 | 140 | — |
| 6-6 | 160 | Avalon Grail |

The fund totals 1,000 gems. Ten milestones do not mean ten invented chapters. First-clear shards, the selected free hero target and mastery from Phase 1 remain the replay goals. Purchases add an optional route and playstyles; all existing stages remain playable with the starter. No forced ad, energy timer, expiring starter offer, streak loss or difficulty increase intended to sell relief is added. Retention and conversion effects have not been measured.

## Service and save boundaries

`PurchaseService` implements `init`, `getOfferings`, `purchaseProduct`, `restorePurchases` and `getEntitlements`. Only `CommerceMockSaveStore` at its fixed namespace can construct the mock provider. A normal SaveStore cannot construct the mock purchase provider. The game remains fully playable when the purchase service is unavailable.

Schema v13 adds an optional commerce record and a verified starter ownership flag. v1–v11 retain their previous three-class rights; v12 migration does not manufacture those legacy rights. Earned rights and purchase rights remain separate. A verified empty provider snapshot can revoke purchase rights; a failed or corrupt provider response cannot.

The mock saves a provider receipt before delivering it, commits wallet/rights/transaction ID together, then acknowledges. Replaying the same ID does not pay twice. Interrupted acknowledgement, failed wallet write, corrupt receipt journal and full-wallet recovery are covered. Restoring non-consumables does not reproduce spent starter/currency consumables. Duplicate gear yields the disclosed shards. Fund claims have stable milestone IDs.

Local `iap_view` and `iap_purchase_success` hooks contain product ID plus a mock marker. Success emits after the first durable local commit, never for cancellation, restore or callback replay. No analytics is transmitted. Session/stage/ad events and a consent-aware analytics sink are subsequent integration work.

**Production limit:** this local mock is not receipt validation, a cloud wallet or cross-device grant authority. Before real payments, Phase 4 must supply RevenueCat/Capacitor, store products/localized prices, account-bound reconciliation, durable delivery/grant authority, refund semantics and device sandbox tests. Restored starter ownership prevents resale, but does not re-create its consumed rewards. Clearing browser data can remove local consumable progress. Do not sell real products through this mock.

## Verification and review gate

The final full game run passed **1,187/1,187**, mobile checks **56/56**, and web tests **21/21**. Public **v29** is deployed; its browser file/hash and WebAssembly diagnostic passed. Final machine results and file hashes: [checks.json](checks.json). Publication: [release.json](release.json). Commands:

```sh
TEST_TIMEOUT=900 tools/run_tests.sh
tools/run_tests.sh mobile
node --test tests/web/*.test.cjs
python export/build_web.py export/build/mobile-phase2
```

The shop has 112 combinations of section/product/confirmation across 360×640 and 390×844, with and without simulated notches. These are headless layout checks, not screenshots or physical touch checks. The exported PCK independently exercises cancel, purchase, late fund delivery, restore, relaunch and normal-save isolation alongside the prior campaign verifiers.

Failed candidates are retained in the check index: a type inference error, an undeclared test variable, an initial container that grew to 591 logical pixels, missing EventBus/results contract entries, a release compilation variable-shadowing error, a title signal callback reading a void return and an output directory contaminated by editor import sidecars. Two early full runs reached the default 300-second limit; the unchanged final suite passed with a 900-second allowance. The build now rejects script errors even when Godot returns exit code zero. Known Godot shutdown resource warnings remain.

The public v28 browser file diagnostic was recovered this turn and passed engine compilation and all game hashes. The browser still lacks WebGL 2; local Xorg could not create its display sockets. No new gameplay screenshots, actual composed-shop rendering, durable browser storage reload, listening, physical controllers or iOS/Android playtests are claimed. Existing gallery images belong to earlier versions. Stop at Phase 2 review before Phase 3; do not merge, activate real purchases or claim store readiness.
