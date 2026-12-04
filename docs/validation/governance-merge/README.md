# Governance verdict — ASGA criteria pending

2026-12-04, Asia/Hong_Kong. This is a source-integration review, not a mobile-store
release approval. [Owner scope](../../requests/20261204-INT-governance-merge.md).

**Requested ASGA review: BLOCKED — the intended rules have not been provided.**
The repository, available rules and retrieved project context did not define
ASGA. A clarification is pending. The engineering assessment below is explicitly
not an invented ASGA score, certification or independent reviewer approval.
The owner has already authorized merging; no repeat merge permission is needed.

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
  conflict-free; its draft state remains until the named review is resolved.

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
| Actual rendered shop/roster/combat and durable browser reload | Previous environment lacks WebGL 2; no new composed game frames or browser-persistence test | BLOCKED for release verification |
| Physical phones/controller and native purchases/consent | No physical-device test; native services not active | NOT_RUN; release prerequisite |
| ASGA compliance | Missing definition/rubric | BLOCKED |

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

The ordinary engineering evidence supports keeping these two fixes. It does not
resolve the user-specified ASGA gate. Once the owner supplies the rules, apply
them to this exact evidence, refresh the head/base/protections, and use a merge
commit guarded by the reviewed head SHA only if the requested review passes.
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
