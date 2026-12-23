# C-R3.8 Review Requirements

## Verdict target
- `C_R3_8_READY_FOR_INDEPENDENT_REVIEW` only if package is internally consistent, tests pass, manifest verifies, and no execution claims are made.

## Independent reviewer must verify
1. Approval record reflects all 5 decisions as `APPROVED_BY_PROTOCOL_OWNER` and does not invent name/signature/external approval/timestamp.
2. C-R3.7-AMEND-01 includes Correction A (A7 log-ratio estimand; joint-pair bootstrap; exp endpoints; half-width formula; both schedules) and Correction B/HOLM-C (no raw/adjusted p-values, no Holm, no alpha decision threshold; transparency scope retained).
3. CV-A is per-side/per-schedule ddof=1, all four combos required, no pooling/no ratio-CV/no max-side substitute; fail-closed reason codes.
4. COND-07-04 amendment preserves original historical text reference and states amended status.
5. Controlling plan lock references approved amendment by path+SHA-256 and marks historical C-R3.4 plan lock preserved.
6. Code changes match amendment (stats/analysis/config/report/runner) and C-R3.4 historical impl is unchanged.
7. Synthetic/unit tests passed with recorded commands/env/counts/exit codes; no execution/pilot claims.
8. `PILOT_AUTHORIZATION=NOT_GRANTED` and `RUN_002_AUTHORIZATION=NONE` stated consistently.
9. Outstanding prelaunch blockers remain open (OD-05, pilot variance/budget, runtime hashes, calibration, quiet-window evidence, corpus/license+manifest freeze, nested malformed-input hardening, prelaunch bindings, explicit authorizations).
10. Manifest is raw-byte SHA-256, self-excluding, and verifies.

## Out of scope
- Any real execution, pilot, run_002 --execute, workloads/benchmarks/training/inference, env/dependency changes, tokenizer/package rebuilds, git/publish/upload, Workstream D/E.
