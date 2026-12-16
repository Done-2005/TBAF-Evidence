# OWNER_APPROVAL_RECORD

- Phase: `TBAF_PHASE4E_DETERMINISM_EXECUTION_001`
- Date (UTC): 2026-12-15
- Source: explicit owner message in-session ("Owner authorization" block)

## Recorded decisions (explicit owner approvals/dispositions)

| Decision | Owner disposition | Recorded as |
|---|---|---|
| A | ACCEPT — Four-arm primary panel | APPROVED |
| B | ACCEPT — Defer rtf_candidate conditional ablation | APPROVED |
| C | ACCEPT — Three seeds | APPROVED |
| D | ACCEPT — 4.0 cumulative GPU-hour ceiling; stop and return at 3.8 hours | APPROVED |
| E | ACCEPT — Corrected M3 configuration SHA-256 | APPROVED |
| F | AUTHORIZE — Narrow determinism gate, maximum 0.05 GPU-hours | APPROVED/AUTHORIZED (gate only) |
| G | Independent human reviewer required; NOT YET DESIGNATED | OUTSTANDING (not satisfied) |
| H | DEFER — Preregistration lock | DEFERRED (not approved/locked) |
| I | DEFER — Full training campaign authorization | DEFERRED (not approved) |

## Non-authorizations (explicit)

- F does **not** authorize I (full training campaign).
- H (preregistration lock) remains deferred.
- I (full training campaign) remains deferred.
- No publication, no Git commit/push, no frozen-evidence modification, no dataset/tokenizer/model/architecture changes authorized.

## Machine-readable mirror

See `OWNER_APPROVAL_RECORD.json` in this package (same content).
