# Review Requirements — C-R3.9 Plan-Lock Addendum

## Required independent checks
- Verify manifest raw-byte SHA-256, self-excluding, exact count.
- Verify base C-R3.8 lock hash/bytes unchanged and correctly identified as authoritative base.
- Verify all `_SOURCE_REFS.json` hashes/bytes.
- Confirm no C-R3.9/review/historical artifact modified.
- Confirm BIND-A7-001 makes per-schedule A+B A7 gate mandatory; pooled A+B descriptive-only and cannot compensate/fail-open.
- Confirm BIND-HOLM-001 rejects `holm_alpha`/`holm_family` and removes all Holm/p-value/alpha decision-path semantics; no new winner criterion; 4-metric transparency scope retained only.
- Confirm BIND-CVA-001 preserves CV-A exactly (ddof=1, 4 combos, fail-closed, no pooling/ratio-CV/max-side substitute).
- Confirm descriptive-only fields are non-gating/non-winner/non-authorization.
- Confirm R39-IR-002 remains open/partial; no exhaustive schema-hardening closure claimed.
- Confirm pilot/run_002 authorization remains `NOT_GRANTED`/`NONE` and no execution authorization is granted.

## Allowed verdicts
- `C_R3_9_PLAN_LOCK_ADDENDUM_ACCEPTED`
- `C_R3_9_PLAN_LOCK_ADDENDUM_ACCEPTED_WITH_CONDITIONS`
- `C_R3_9_PLAN_LOCK_ADDENDUM_REVISION_REQUIRED`
- `C_R3_9_PLAN_LOCK_ADDENDUM_BLOCKED_BY_MISSING_SOURCE_EVIDENCE`
