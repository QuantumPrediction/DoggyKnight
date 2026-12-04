# ASGA 治理裁決 — VETO：整體遊戲合併仍缺必要實證

2026-12-04, Asia/Hong_Kong. This is a source-integration review, not a mobile-store
release approval. [Owner scope](../../requests/20261204-INT-governance-merge.md).

擁有人現已提供並要求長期採用 [ASGA Playbook](../../ASGA_PLAYBOOK.md)。原文 SHA-256：
`8d41231625b4dba28502a99be582f4f21fa90d3d9f1f28ccbe4a85eb4a7b8ba6`。
先前「缺少 ASGA 定義」的障礙已解除。此次裁決依原文第 2 節審計師的核心風險門檻及第 4 節 Tier 3 流程執行。
合併授權已存在，無須重複批准；但既有授權不代表尚未驗證的項目已通過。

**ASGA 整體遊戲升級合併裁決：VETO。** 範圍仍為 `d9188279 → e7850c4` 的
整條開發歷史，包含戰鬥、移動、動畫、角色、進度與商店，不能縮小為兩項購買資料修正以取得 PASS。
本次是讀取原始碼、差異與既有日誌的審查，沒有重新執行遊戲測試。
已逐檔核對四個來源及五份日誌指紋；`184099b → e7850c4` 只有文件／證據變更。

## 四角色證據

- **監證師：** 購買資料兩項根因已有紅燈重現及修正：損壞的 provider 權益被存檔清理器轉成空權益；可解析但結構損壞的收據檔被當作新帳戶。
  目前拒絕發生在 `game/profile/entitlement_resolver.gd:20` 及 `platform/mock_purchase_backend.gd:92`。
  對照 `red-regressions.log:27`、`:1122` 與 `mobile-tests.log:27`、`:102`。
- **架構師：** 保留 `game/commerce/commerce_catalog.gd:3` 的商品 SSOT，及
  `platform/purchase_service.gd:11` 的固定 mock 存檔隔離；不增加服務、SDK 或改動數值。
  原本的全遊戲合併規格要求實際操作與呈現證據，不能用資料層通過取代。
- **代碼詩人：** 修正在原有邊界拒絕無效資料，複用既有目錄與存檔契約，沒有新增平行購買系統。
  本輪僅整合治理入口及證據，未修改遊戲實作。整體視覺／操作打磨尚不能認證：
  `tests/mobile/test_shop_ui.gd:70` 是模擬尺寸／瀏海與矩形檢查，
  `tests/mobile/test_shop_flow.gd:75` 是場景重建與本機檔案檢查，均非實機畫面或瀏覽器持久重開。
- **審計師：VETO。** 既有 **1,190 game（含 59 mobile）、21 web** 與正式匯出包檢查通過，
  來源為 `game-tests.log:1795`、`mobile-tests.log:169`、`web-tests.log:22` 及
  `build-verification.log:129`。但 `../mobile-phase2/checks.json:85` 明列實際瀏覽器遊玩、
  原生渲染、實機及瀏覽器持久重開未驗。`game-tests.log:1796` 保留退出資源警告，
  尚未辨明是測試物件、引擎或正式玩法的生命週期問題；不能把它們宣稱為已修復，也不能據此虛稱已證實正式遊戲的運行中洩漏。

原文將「手機觸控與效能未驗、資源洩漏」列為核心風險審查項目。解除否決需在同一候選完成
實際渲染／遊玩、手機觸控與效能、關閉瀏覽器後恢復存檔，並定位及驗證退出警告。
必要實作修正後重跑適用的完整測試。可繼續已授權且不依賴裝置的工作；不得把 VETO 寫成 ASGA PASS。

**Merge: prepared, not executed.** [PR #53](https://github.com/QuantumPrediction/DoggyKnight/pull/53)
now targets the actual default branch `claude/sleepy-hawking-8cvkvl`. It includes
the existing dependent work from PRs #23–52. All earlier PRs remain open; none has
been closed, squashed, force-pushed or reported as merged by this review.

## Reviewed source and evidence

- Default baseline: `d9188279e0b4720dd35b7b7532f42a9dbb6f4b8e`.
- Initial candidate: `919bc772e6724d3f262b86ed5e718a143f9be0b5`, tree
  `7640f72bc7a96e307bdaa777b216856137daad36`.
- Reviewed source fix: `184099bc54c6da8693c9b0e3769cea3d261dc34c`, tree
  `2980fca9ace59928b79034d9edbef429f9a3f3d7`.
- The initial 31 PR heads form one chain containing 78 commits above the default.
  The source fix adds one commit. All 62 tested ancestry relations pass; both
  baseline and fixed-source merge trees equal their respective candidate trees.
  [Original PR snapshot](stack-before-review.json) · [Ancestry](ancestry.json).
- All 37 prior Phase 2 source/art hashes and four archived log hashes matched
  before editing. Historical Phase 2 results are not presented as runs of the fix.
- PR #53 has no submitted reviews or review threads, no commit statuses and no
  check runs at inspection. The protected-branch list and ruleset list are empty.
  This is not a green GitHub Actions result. GitHub reports the retargeted PR as
  conflict-free; it remains a draft because the required ASGA gates have not passed.

## Engineering assessment

| Criterion | Evidence | Result |
| --- | --- | --- |
| Correct integration target and preserved history | Live refs, 31-head chain, exact `git merge-tree` equality | PASS |
| Malformed entitlement replies preserve ownership | Twelve invalid variants plus explicit empty/refund and earned-rights cases | PASS after fix |
| Damaged provider journal preserves rights and evidence | Eight parseable malformed records; original file fingerprint retained; restore/purchase blocked until recovery | PASS after fix |
| Backup and transaction recovery | Valid backup recovery, idempotent delivery, failed write/ack, wallet cap and restore checks | PASS |
| Existing gameplay and migration regression | 1,190 tests, zero failed/broken files | PASS |
| Focused mobile/profile/commerce regression | 59 tests included in the full suite | PASS |
| Web packaging/navigation regression | 21 tests, zero failed | PASS |
| Release-mode packed game | Six characters, shop cancel/buy/restore/reload, normal-save isolation, six chapters/36 rooms and production resources verify in the final PCK | PASS |
| Credentials in changed source | 1,029 changed UTF-8 files scanned for private-key, GitHub-token and AWS-key patterns; zero hits | PASS for these patterns only |
| Actual rendered shop/roster/combat and durable browser reload | Previous environment lacks WebGL 2; no new composed game frames or browser-persistence test | BLOCKED for required gameplay review |
| Physical phones/controller and native purchases/consent | No physical-device test; native services not active | NOT_RUN; release prerequisite |
| ASGA whole-game merge | Definition supplied; mandatory gameplay/device/persistence evidence absent and exit warnings unattributed | VETO |

Commands: `TEST_TIMEOUT=900 tools/run_tests.sh`, `tools/run_tests.sh mobile`,
`node --test tests/web/*.test.cjs`, and
`python export/build_web.py export/build/governance-ready`.
The test source matches the source-fix commit; subsequent handoff/evidence changes
do not change the game. Raw logs and fingerprints are indexed by [checks.json](checks.json).
The cold build's first import reported 72 missing-resource errors, including two
theme parse errors before import completed. The second import, release export
and packed-game verification each reported zero errors or script/parse errors.
The [build excerpt](build-verification.log) retains the initial errors and final
verification; the repetitive raw progress log is identified by its SHA-256.

## Findings and fixes

**G-01 — malformed provider replies could erase ownership (P2, fixed).**
`EntitlementResolver.reconcile` accepted any dictionary tagged verified, then
coerced malformed values through the local-save sanitizer. For example,
`ad_free: "true"` erased an existing Ad-Free flag. Provider input now rejects
wrong types, unknown entitlement keys/character IDs and invalid timestamps
before modifying the profile. A deliberately verified empty dictionary remains
a valid revocation; independently earned heroes survive.

**G-02 — parseable damaged mock journals could become fresh accounts (P2, fixed).**
`MockPurchaseBackend._account` checked invalid JSON but accepted records such as
`{}` or a receipt collection of the wrong type. Save sanitization hid the damage,
allowing restore to revoke cached rights and later purchases to overwrite the
original evidence. The provider now validates the raw journal structure and
every receipt before using sanitized progress. It returns failure without
replacing the file. Restoring the original valid journal recovers ownership;
a valid backup still works without repeating currency grants.

Both defects were reproduced against the old source: the focused run had **58
tests, two failures, zero broken files**. [Red run](red-regressions.log). The final
suite adds the backup-recovery case and passes **59/59**. These affect the isolated
web mock and future service reliability; no live billing or real charge was active.

**G-03 — merging the old PR base would leave the default branch unchanged (resolved
preparation).** PR #53 originally targeted Phase 1. It now targets the actual
default branch so a guarded merge can include the dependent development history.
This change is metadata only and has not merged any source.

## Remaining decisions and operating limits

The engineering evidence supports keeping the two fixes. The supplied ASGA
criteria now yield VETO for the original whole-game merge scope. Complete the
missing required checks and warning attribution, refresh head/base/protections,
and use a head-SHA-guarded merge only when the requested review passes or the
owner explicitly changes that requirement with the actual limitations understood.
Such a scope decision is not evidence that an unrun technical check passed.
Verify the resulting default tree and actual PR states before reporting success.
Do not silently close the dependent PRs as individually reviewed or merged.

The existing shutdown warnings persist: the full run reports 27 ObjectDB
instances, 21 resources, three CanvasItems, one GodotBody2D and one dummy texture.
They are recorded, not treated as fixed by passing assertions. Rendering, real
phone performance/controls, listening, long sessions and independent player
feedback remain unverified; no 9/10, retention or revenue claim follows.

Schema remains v13. Prices, gameplay and phase boundaries are unchanged. No
native SDK, ad playback, external analytics or real payment is enabled. Public
v29 was not redeployed and predates these fixes. No Windows/recovery package or
store submission was produced. Phase 3 has not begun. If integration later needs
rollback, revert the integration merge through a reviewed PR while preserving
history; do not reset the shared default branch.
