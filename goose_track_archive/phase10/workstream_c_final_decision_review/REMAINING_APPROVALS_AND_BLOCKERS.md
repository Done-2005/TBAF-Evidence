# Remaining Approvals and Blockers

Record UTC: 2026-12-11T01:47:59.800915Z

## Minimum remaining work (only what is needed)

### Technical work (remaining)
- None required before formal decision review. (Optional only if owner requests: additional read-only runtime captures or an approved-spec hash/finalization pass after approval decisions.)

### Human/project-owner decisions (required)
1. Record formal approval/reject/defer for CAL-001..CAL-008 (can follow technical acceptance).
2. Approve calibration specification (final hash/version) — approval does not authorize execution.
3. Runtime freeze decision: approve freeze with disclosed limitations accepted, or record accepted-risk decision (Choice A recommended).
4. Approve resource/budget.
5. Approve final prelaunch bindings (or explicit scope-limited calibration binding).
6. Issue separate bounded live-calibration authorization only after 1-5 and legal gate are satisfied.

### Legal/provenance decisions (required)
- Corpus authorship/provenance confirmation.
- License/permission-to-use determination.
- Redistribution/publication decision.
- Freeze/change-control owner assignment.
- No legal clearance is claimed by technical review.

### Execution authorization (required, separate)
- Explicit written bounded live-calibration authorization for specific machine/scope/window/operator/stop authority/evidence destination.
- Without it: NOT AUTHORIZED.

## Blockers (current)
- BLK-CAL-DECISIONS-APPROVAL (formal) — OPEN (technically accepted, approval record missing).
- BLK-CAL-SPEC-APPROVAL — OPEN.
- BLK-RUNTIME-HASHES / freeze approval — PARTIALLY_EVIDENCED_STILL_BLOCKED (evidence improved; approval/accepted-risk missing).
- BLK-CORPUS-LICENSE-MANIFEST / legal clearance — TECHNICAL_IDENTITY_VERIFIED_LEGAL_CLEARANCE_PENDING.
- BLK-PILOT-BUDGET / BLK-FINAL-PRELAUNCH-BINDINGS — OPEN.
- BLK-CAL-AUTH — OPEN (NOT_AUTHORIZED).
- BLK-INSTRUMENTATION-CAL / BLK-QUIET-WINDOW / BLK-OD05 — remain OPEN/UNSET (not needed for this decision package; needed for later execution stages as applicable).
- BLK-PILOT-AUTH / BLK-RUN002-AUTH — NOT_GRANTED/NONE (unchanged).

## Explicitly not required now
- No rerun of tests/smokes/diagnostics.
- No new calibration/QW/OD-05 measurements.
- No code changes.
