# Failures retained in the review record

- Initial regression exposed remaining three-class assumptions in equipment selection and test fixtures. Production selection now maps identities to archetypes; fixtures exercise all six identities and separate presets.
- Variant boolean parsing and an inferred UI type failed under malformed input / late-loaded scenes. Strict boolean checks and explicit types fixed these failures.
- Old save/result key assertions were updated for v12 and journey receipts without removing their prior checks.
- An initial packed verifier expected 61 shards after spending 30 from 90; corrected to 60. The final PCK verifier passes a real disk roundtrip, the isolated earned unlock and all nine shipped artworks.
- Reusing an output directory containing earlier generated/imported files caused the exporter to refuse replacement. The final build uses a dedicated `export/build/mobile-phase1` directory.
- A large binary connector call lost its execution runtime before creating the blob. The shipped art is encoded as quality-95 WebP; all nine immutable Git blob IDs were verified against local content before the source commit. PNG master provenance is retained in `art.md`.
- Final regression: 1,160 passed, zero failed/broken; web: 20 passed. Existing engine shutdown warnings are still present and are not waived as fixed.
- Browser gameplay remains unverified because this browser reports no WebGL 2. No screenshot, visual-quality or device-performance claim is derived from headless layout checks.

- The Site source push exceeded its 64 MiB per-push limit. Retained the failed local commit, staged six new payload chunks (33,093,154 bytes) in an ancestor commit, then pushed the complete build with the exact original final tree. Only the complete v28 archive was saved/deployed.
- The final public-browser handoff was interrupted when the execution/browser environment disconnected. Deployment success was returned before this interruption; no final public diagnostic, rendered frame or browser-save result is inferred. The release receipt and handoff were completed through GitHub after the environment became unavailable.
