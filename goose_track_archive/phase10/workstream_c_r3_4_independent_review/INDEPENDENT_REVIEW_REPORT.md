# C-R3.4 Independent Review Report

- Review ID: C-R3.4-IR-01
- Date: 2026-12-07T00:00:00+05:30
- Reviewed package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_4/`
- Author verdict reviewed: `C_R3_4_READY_FOR_INDEPENDENT_REVIEW`
- Verdict: **C_R3_4_ACCEPTED_WITH_CONDITIONS**

## Scope / boundaries
Read-only independent review. No reviewed/historical files modified. No manifests regenerated. No deps/env changes. No real workloads/pilots/benchmarks/training/inference. No `run_002 --execute`. No run_001 scripts used as execution deps. No git/publish/upload. Synthetic test rerun only in isolated temp copy `C:\Users\Done m s\AppData\Local\Temp\opencode\c_r3_4_ind_review_final`.

## 1) Package integrity (independent verification)
- Manifest (`C_R3_4_MANIFEST.sha256`, sha256 `581d6adc4bb74e501083c831e0ec35d8a2f9cc90f2e399e3fb0d3af72debaa3f`): 28 entries, all hashes match raw bytes, self-excluding=true, missing=0, extra=0. Includes `C_R3_4_PACKAGING_VERIFICATION.json`. No temp/cache/pytest artifacts found.
- Plan lock (`C_R3_4_PLAN_LOCK.json`, sha256 `35c24337ba80d672b6af639f4d5da439888bc07d7ff76d658a31a94f45e0c5de`): 36 bound entries (27 package control+impl/test + 9 historical refs), all SHA-256+size match, mismatches=0, missing=0. No self-reference, no manifest reference. Pending markers preserved (PILOT_VARIANCE_AND_BUDGET/RUNTIME_ENV_HASHES/INSTRUMENTATION_CALIBRATION_EVIDENCE = PENDING_NOT_VERIFIED; OD-05 numeric fields unresolved).
- Assessment: **PASS**.

## 2) A6.2/A10.4 per-schedule CI implementation (core)
Sources: `STATISTICAL_DESIGN_REVISION.md` (sha `df1e3ec1eb4305d05916b527bd6b33f5e76c9680fef36e33df340cc06831f91cc`, #5/#6/#7/#10), `AMENDMENT_CONDITIONS.json` (sha `e12150da095689e63d85126c5b947233bf114a3586e8eeb3d049bec86ee1a60e`).
- `run002_analysis.py` computes per-schedule paired-ratio bootstrap CI independently for SCHEDULE_A and SCHEDULE_B (`paired_bootstrap_ratio_ci` per schedule). For each schedule it records ratio_hat/CI, favorable_ratio/CI, `ci_excludes_1_favorable` (fr_low > 1.0), and `mme_ok` (point and CI lower >=1.10).
- Winner gate requires `per_schedule_ci_ok` and `per_schedule_mme_ok_all` and same-sign/both-favorable direction and per-metric pass and gates/family completeness. Pooled combined CI is retained only as `pooled_descriptive_only` (`DESCRIPTIVE_ONLY_NOT_A_GATE`) and is not used in `winner_candidate`.
- Bootstrap method preserved: percentile, matched-pair joint resampling, deterministic seed 20261205, resamples 10000, ci 0.95. Favorable-direction transform correct (throughput direct, latency inverse).
- Missing/malformed schedule evidence hard-fails. Fallback blocks validated. Probe spacing and timer-tick checks present.
- Assessment: **PASS** (remediates C-R3.3-IR-F-002). Minor note: pooled top-level descriptive fields remain but are non-gating.

## 3) AMB-001 / COND-07-04
- COND-07-04 requires family exact list + alpha 0.05 + adjusted-p sequence frozen in plan lock; tokenizer-native excluded. A10 defines no p-value gate/statistic. C-R3.4 does not fabricate adjusted-p sequence/statistic, does not use p-value gate, sets `holm_adjusted_p_values_status=BLOCKED_PENDING_PROTOCOL_DEFINED_P_VALUE_SOURCE`, and config rejects `p_value_winner_gate=true`. No `holm_adjust()` call in `analyze_run`.
- Ambiguity remains unresolved and execution-blocking; correctly isolated. Clarification proposal is non-authoritative.
- Assessment: **BLOCKED_PENDING_FORMAL_PROTOCOL_CLARIFICATION**.

## 4) AMB-002 / A7 CV
- A7 freezes block-level CV <=10% (and block-level median CI halfwidth rule). C-R3.4 uses block-level medians per tokenizer side (not per-pair ratios), max(side CV), ddof=1, zero-mean raises (fail-closed), and records `AMB_002_UNRESOLVED`. Fixes the C-R3.3 per-pair-ratio defect.
- Unfrozen choices (ddof/aggregation/pooling/zero-mean details) remain; not promoted to frozen protocol.
- Assessment: **BLOCKED_PENDING_FORMAL_PROTOCOL_CLARIFICATION** (strict conformance/execution blocked).

## 5) Malformed-input / boundaries
- Confirmed: unknown top-level config fields rejected; probe spacing consistency checked; `timer_ticks_required` supported; invalid warm-cell/missing fallback/incomplete schedule hard-fail; run_001 contamination rejected; unresolved prelaunch rejected for execution; `--execute` refused; `--input` requires `--dry-run-validate`.
- Remaining gaps (scope-limited): nested unknown fields not fully schema-closed; r_max/probe semantic cross-checks incomplete; timer ticks enforced only when declared required; degenerate constant-zero CV case follows helper behavior.
- Execution boundary: **PASS**.

## 6) Synthetic test rerun (isolated)
- Command: `python -m pytest -q run_002_impl/tests`
- Isolated copy: `C:\Users\Done m s\AppData\Local\Temp\opencode\c_r3_4_ind_review_final`
- Env: Windows-11-10.0.26300-SP0, Python 3.12.10, pytest 9.2.0
- Result: **42 passed, 0 failed, 0 skipped, exit 0** (2.93s)
- Adequacy: **PARTIAL but materially improved**. Would detect C-R3.3 pooled-CI regression. Remaining gaps: nested schema unknowns, duplicate pair IDs/non-finite obs adversarial cases, CV boundary/old-vs-new semantic proof, r_max semantic checks, manifest/lock integrity tests.

## 7) Prior C-R3.3 finding dispositions
- C-R3.3-IR-F-001 manifest integrity: **REMEDIATED**.
- C-R3.3-IR-F-002 per-schedule CI enforcement: **REMEDIATED**.
- C-R3.3-IR-F-003 AMB-001: **BLOCKED_PENDING_FORMAL_PROTOCOL_CLARIFICATION**.
- C-R3.3-IR-F-004 AMB-002: **BLOCKED_PENDING_FORMAL_PROTOCOL_CLARIFICATION**.
- C-R3.3-IR-F-005 malformed-input handling: **PARTIALLY_REMEDIATED**.
- C-R3.3-IR-F-006 test adequacy: **PARTIALLY_REMEDIATED**.
- C-R3.3-IR-F-007 temp artifacts: **REMEDIATED**.
- C-R3.3-IR-F-008 execution boundary: **REMEDIATED**.

## 8) Verdict
**C_R3_4_ACCEPTED_WITH_CONDITIONS**

Conditions for any future acceptance/execution consideration (none granted now):
- Resolve AMB-001 and AMB-002 by formal accepted protocol clarification/amendment (no fabricated stats/rules).
- Tighten nested malformed-input/schema validation (including probe/r_max/timer-tick completeness as required).
- Resolve OD-05/prelaunch/runtime/instrumentation/quiet-window/corpus evidence and pilot variance/budget.
- Obtain separate pilot authorization and separate run_002 authorization.

PILOT_AUTHORIZATION = NOT_GRANTED
RUN_002_AUTHORIZATION = NONE
