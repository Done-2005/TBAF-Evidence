# C-R3.9 Implementation Changelog

Base: copied `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_8/run_002_impl/` to `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/`. C-R3.8 package was not modified.

## Code changes

1. `run002_analysis.py` (F-C38-IR-001, F-C38-IR-002, F-C38-IR-003, F-C38-IR-006)
   - Compute A7 bootstrap CI/halfwidth independently per SCHEDULE_A and SCHEDULE_B (`a7_halfwidth_by_schedule`), each with ratio_hat/ci_lower/ci_upper/ci_halfwidth_pct/ci_halfwidth_pass.
   - `a7_halfwidth_gate_pass` requires both schedules pass; `per_metric_pass = a7_halfwidth_gate_pass AND cv_gate_pass`.
   - Pooled A+B bootstrap retained only as `pooled_descriptive_only` (explicitly descriptive, not a gate). Legacy top-level pooled fields retained as descriptive mirror only.
   - Added per-schedule fail-closed A7 reason codes (`A7_CI_HALF_WIDTH_GT_10PCT:*`, `A7_CI_INVALID_OR_INSUFFICIENT:*`).
   - Removed emitted `holm_alpha`/`holm_family` metadata; kept HOLM-C removal status flags (no p-values/Holm/alpha decision).
   - CV-A: emit `CV_SCHEDULE_ERROR` for missing/malformed schedule median structures; retained legacy pooled CV as descriptive non-gating.
   - Minor bounded input hardening: explicit dict/list/type checks for cells/blocks/probe lists/values.
   - Schema version bumped to `phase10.workstream_c.run_002.analysis.v2_c_r3_9` with `a7_halfwidth_gate_rule`.

2. `run002_config.py` (F-C38-IR-002)
   - Reject `holm_alpha` and `holm_family` if present (`must be absent`).
   - Removed required-value checks for `holm_alpha`/`holm_family`.
   - Preserved all other frozen statistical controls and execution/pilot default-deny behavior.

3. `run002_stats.py` (F-C38-IR-004)
   - `paired_bootstrap_ratio_ci` now defaults to `strict_locked=True` and enforces locked params: `n_resamples==10000`, `seed==20261205`, `alpha==0.05` (or ci_level 0.95). Rejects bad types.
   - Existing estimator/bootstrap formula unchanged.

4. `run002_report.py`
   - Schema bumped to `phase10.workstream_c.run_002.report.v2_c_r3_9`.
   - Added explicit A7 per-schedule halfwidth rule note; retained HOLM-C/CV-A notes.

5. `run002_runner.py`, `run002_drift.py`
   - No behavioral change; copied unchanged except package context.

## Test changes (C-R3.9 copy only)

6. `tests/helpers.py` (F-C38-IR-002)
   - Removed `holm_alpha` and `holm_family` from base config to match HOLM-C cleanup.

7. `tests/test_c_r3_8.py` (compatibility adjustment, documented)
   - `test_config_rejects_holm_pvalue_fields_and_requires_amended_flags`: added assertions that legacy `holm_alpha`/`holm_family` are rejected.
   - `test_bootstrap_joint_pairs_seed_deterministic_and_estimand`: passes `strict_locked=False` for small-resample (2000) determinism check; locked default is separately tested in C-R3.9 suite.

8. `tests/test_c_r3_4.py` (compatibility adjustment, documented)
   - `test_pooled_ci_would_pass_but_one_schedule_fails_no_winner`: accepts descriptive note prefix `DESCRIPTIVE_ONLY_NOT_A_GATE...` because C-R3.9 tightens note to include "DO_NOT_USE_FOR_PASS_FAIL".

9. `tests/test_c_r3_3.py`
   - No changes.

10. `tests/test_c_r3_9.py` (new)
    - Adds mandatory A7 per-schedule isolation regressions, HOLM removal regressions, CV-A/integration/malformed-input regressions, and strict bootstrap param enforcement tests.

## Safety invariants preserved
- `--execute` refused (default deny).
- `--input` requires `--dry-run-validate`.
- `execution_authorized`/`pilot_authorized` must be false.
- No real workload execution paths.
- No p-values/Holm/alpha winner-decision logic.
- No new winner criterion; A5/A6.2/A7/CV-A/A10 preserved.
