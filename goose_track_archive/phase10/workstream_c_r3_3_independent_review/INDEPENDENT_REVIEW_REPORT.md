# C-R3.3 Independent Review Report

- Review ID: C-R3.3-IR-01
- Date: 2026-12-07T00:00:00+05:30
- Reviewed package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_3/`
- Author verdict reviewed: `C_R3_3_READY_FOR_INDEPENDENT_REVIEW`
- Verdict: **C_R3_3_REVISION_REQUIRED**

## Scope / boundaries
Read-only independent review. No reviewed/historical files modified. No manifests regenerated. No deps/env changes. No real workloads/pilots/benchmarks/training/inference. No `run_002 --execute`. No authorization granted. No git/publish/upload. Synthetic test rerun only in isolated temp copy `C:\Users\Done m s\AppData\Local\Temp\opencode\c_r3_3_ind_review_final`.

## 1) Package integrity
- Manifest (`C_R3_3_MANIFEST.sha256`, sha256 `d740c1ea4ee70a43ace1dd56a97e3e78fb3ecda8e82966208720503c11d28f8e`): 25 entries, all listed hashes match actual bytes, self-excluding=true, extra-in-manifest=0. **BUT missing-from-manifest=1:** `C_R3_3_LOCK_AND_MANIFEST_VERIFICATION.json` exists in package and is not listed. `_pytest_tmp.txt` is a temp artifact included in package/manifest.
- Plan lock (`C_R3_3_PLAN_LOCK.json`, sha256 `ce38a467fe936a437c43fb1cc5ee55dd6d228cef0578b706b3ab3022880fa23d`): 30 bound entries checked (13 control + 10 implementation/test + 7 historical refs) ? all hash/size matches. No self-reference, no manifest reference, no verification-file reference. Pending markers present (PILOT_VARIANCE_AND_BUDGET.json/RUNTIME_ENV_HASHES/INSTRUMENTATION_CALIBRATION_EVIDENCE = PENDING_NOT_VERIFIED; OD-05 numeric fields unresolved).
- Historical C-R3.2 F-001 mismatch is accurately recorded as historical (`expected 4acdabdf...`, actual `5b125cc...` matches current C-R3.2 closure bytes) and is **not** a C-R3.3 package hash mismatch.
- Assessment: **FAIL** due to incomplete/stale manifest (F-001/F-006 recurrence).

## 2) Protocol correctness (C-R2.2 sources inspected)
Sources: `STATISTICAL_DESIGN_REVISION.md` (sha `df1e3ec1eb4305d05916b527bd6b33f5e76c9680fef36e33df340cc06831f91cc`), `AMENDMENT_CONDITIONS.json` (sha `e12150da095689e63d85126c5b947233bf114a3586e8eeb3d049bec86ee1a60e`), `REVIEW_FINDING_TRACEABILITY.json` (sha `6e3cd6ac086a04d7c5e9c02dba34a2ab49851e7f501d3948c2b5c87e892f3e2d`).

### A10 winner predicate
A10 requires (1) PASS under A7, (2) A5 paired ratio CI excludes 1.0 in declared favorable direction via favorable_ratio, (3) favorable_ratio>=1.10 and CI lower bound >=1.10, (4) SCHEDULE_A and SCHEDULE_B results same-sign and both exclude 1.0 under A6.2, (5) all mandatory gates pass, (6) warm winner-eligible metric only.
- Implementation (`run002_analysis.py`): enforces 1/2/3/5/6, family completeness, and same-direction via per-schedule "all paired differences favorable" sign + combined pooled CI excludes 1.0. **Gap (MAJOR):** does not compute per-schedule CIs and does not require each schedule's CI to exclude 1.0 per A6.2/A10.4. Uses pooled combined CI for MME/CI-excludes-1.0.

### P-value / Holm
- No p-value winner gate used (`p_value_gate_used=False`, no p_raw/holm_ok in decision). Config rejects `p_value_winner_gate=true`. `sign_test_p_value_two_sided` exists but is unused by analysis (non-decision comment). **Pass for F-002 gate removal.**

### AMB-001 / COND-07-04 (Holm)
COND-07-04 requires exact family list, alpha 0.05 and adjusted-p sequence frozen in plan lock; tokenizer-native metrics excluded. A10 does not define a p-value statistic or p-value gate. C-R3.3 retains family/alpha metadata and marks adjusted-p status `BLOCKED_PENDING_PROTOCOL_DEFINED_P_VALUE_SOURCE`; does not fabricate adjusted p-values; does not use as gate. **Correctly isolated/not concealed** but COND-07-04 remains unclosed and execution-blocking. Formal clarification needed.

### A7 CV / AMB-002
A7 requires block-level CV <=0.10 and block-level-median CI halfwidth <=10%. Implementation computes CV over per-block medians per tokenizer side across both schedules (`cv_rtf_pct`, `cv_nrtf_pct`), uses `max` for gate, records inputs/method. **F-003 per-pair-ratio defect is fixed.** Remaining unfrozen choices: sample std ddof=1, cross-schedule pooling per side, max-side aggregation, zero-mean handling. AMB-002 unresolved but not concealed; execution-blocking for strict conformance.

## 3) Implementation/test inspection
- `run002_analysis.py`: no p-value gate; hard-fails invalid warm cells, missing/malformed drift fallback, malformed/incomplete schedule evidence. Secondary context excluded. Gates/family checks present. Reports no execution.
- `run002_config.py`: rejects `p_value_winner_gate=true`; rejects unresolved prelaunch for execution; contamination rejection.
- `run002_runner.py`: `--execute` refused (exit 3); `--input` without `--dry-run-validate` refused (exit 3).
- `run002_stats.py`: sign-test helper retained but not used by analysis; cv_pct sample ddof=1.
- `run002_drift.py`: deterministic fitted percent-change; no inferential p-value.
- Weak/unvalidated: per-schedule CI-excludes-1.0 missing; probe spacing/r_max consistency not enforced; timer-tick metadata absence not enforced end-to-end; unknown extra config fields not rejected.

## 4) Synthetic test rerun
- Command: `python -m pytest -q run_002_impl/tests`
- Isolated copy: `C:\Users\Done m s\AppData\Local\Temp\opencode\c_r3_3_ind_review_final` (run_002_impl only)
- Environment: Windows-11-10.0.26300-SP0, Python 3.12.10, pytest 9.2.0
- Result: **20 passed, 0 failed, 0 skipped, exit 0** (1.16s)
- Adequacy: **PARTIAL**. Covers key F-002/F-003/F-004/F-007 regressions but misses A6.2/A10.4 per-schedule CI requirement (main protocol gap), CV boundary/aggregation semantics, and several malformed-input cases.

## 5) Prior finding dispositions
- F-001: PARTIALLY_REMEDIATED (C-R3.3 manifest incomplete; verification json unlisted).
- F-002: PARTIALLY_REMEDIATED (p-value gate removed; A6.2/A10.4 per-schedule CI still missing).
- F-003: REMEDIATED_WITH_PROTOCOL_AMBIGUITY (block-level medians used; AMB-002 unresolved).
- F-004: PARTIALLY_REMEDIATED (targeted hard-fails added; scope limited).
- F-005: PARTIALLY_REMEDIATED (20 semantic tests pass; gaps remain).
- F-006: PARTIALLY_REMEDIATED (policy documented; packaging sequencing defect recurred).
- F-007: REMEDIATED (boundaries preserved/tightened).

## 6) Verdict
**C_R3_3_REVISION_REQUIRED**

AMB-001/AMB-002 are documented and not concealed; they block execution/pilot and relevant closure but are not the only basis for revision. Revision is also required for manifest incompleteness and A6.2/A10.4 per-schedule CI enforcement.

PILOT_AUTHORIZATION = NOT_GRANTED
RUN_002_AUTHORIZATION = NONE
