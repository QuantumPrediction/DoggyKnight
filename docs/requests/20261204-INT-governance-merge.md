# Governance review and repository integration

On 2026-12-04 (Hong Kong), the owner explicitly requested an ASGA Governance
Verdict review and merging the repository PR. This supersedes the earlier
draft-only/no-merge session limits. It does not activate real billing, ads,
Phase 3 development or store distribution.

Review baseline: PR #53 at `919bc772e6724d3f262b86ed5e718a143f9be0b5`;
default branch `claude/sleepy-hawking-8cvkvl` at
`d9188279e0b4720dd35b7b7532f42a9dbb6f4b8e`. PRs #23–53 form a dependent
stack. Integrating only #53 into its current Phase 1 base would not update the
default branch. Verify ancestry and final tree before a guarded merge;
preserve source history and do not bypass repository protections.

The owner subsequently supplied ASGA_UNIVERSAL_AI_PLAYBOOK.md and requested it
as the default workflow. Its exact text is now `docs/ASGA_PLAYBOOK.md` (SHA-256
`8d41231625b4dba28502a99be582f4f21fa90d3d9f1f28ccbe4a85eb4a7b8ba6`).
The definition gap is resolved. Apply all four roles to the original whole-game
merge scope; do not narrow the scope after seeing missing evidence. The actual
verdict and unresolved gates are in `docs/validation/governance-merge/README.md`.

Authorized preparatory fixes are limited to defects found in this review:
reject malformed provider entitlement values before changing cached rights;
validate the simulated provider journal before its data can be sanitized into
an empty account. Preserve deliberately verified empty entitlement snapshots
and earned rights, and retain corrupt files for recovery. No schema version,
product prices, gameplay balance or SDK changes are needed.

Acceptance: reproduce each failure, then check malformed replies/journals,
recovery, refund semantics, idempotence, normal-save isolation and the full
regression suite. Verify source/evidence fingerprints and exact stack ancestry.
Record the verdict and unresolved rendering, device and production-payment
gates separately. A development merge is not a store-release decision.
