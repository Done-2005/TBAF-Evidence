# C-R3.8 Implementation Changelog

## Scope
- Package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_8/`
- Baseline copied from C-R3.4 `run_002_impl` into `workstream_c_r3_8/run_002_impl` (historical C-R3.4 preserved).
- No execution/pilot/workloads/benchmarks/training/inference. No env/dependency changes. No tokenizer/package rebuild. No git/publish/upload.

## Code changes (C-R3.8 remediation copy)
1. `run002_stats.py`
   - Implemented A7 correction A: `ratio_hat = exp(median(log(m_rtf_p/m_nrtf_p)))` via `paired_log_ratios`/`ratio_hat_from_pairs`.
   - Replaced bootstrap with joint matched-pair percentile bootstrap over log-ratio median (`B` default 10000, `seed` 20261205, alpha 0.05); exponentiates CI endpoints; returns `ci_halfwidth_pct`, `point_log_median`, method/estimand metadata. Fail-closed on invalid/non-positive/non-finite/missing/malformed/length mismatch/insufficient resamples.
   - Implemented CV-A: `cv_pct(values, ddof=1)` = sample std (ddof=1) / abs(mean) * 100; fail-closed on ddof!=1, n<2, zero mean, non-finite.
   - Marked `holm_adjust` / `sign_test_pvalue_greater` as deprecated/non-authoritative; removed from decision path.

2. `run002_config.py`
   - Rejects removed Holm/p-value active control fields (`p_value_source`, raw/adjusted p-value fields etc.).
   - Enforces HOLM-C flags as false when present (`p_values_computed`, `holm_adjusted_p_values_computed`, `holm_decision_computed`, `holm_procedure_used`, `alpha_decision_threshold_used`, `winner_decision_uses_p_values`, etc.).
   - Relaxed `primary_warm_variant_rule` acceptance to include existing locked value while preserving validation.

3. `run002_analysis.py`
   - Switched to A7 log-ratio paired bootstrap estimand/CI (`favorable_ratio` applied to ratio_hat; CI transformed appropriately).
   - Replaced provisional AMB-002 CV with CV-A per-side/per-schedule ddof=1 over block-level medians; all 4 combos (A/RTF,A/NRTF,B/RTF,B/NRTF) required; fail-closed with reason codes. Legacy pooled max-side CV retained only as descriptive non-gating field.
   - Removed Holm/p-value decision outputs/gates; set `holm_adjusted_p_values_status=REMOVED_BY_C_R3_7_AMEND_01_HOLM_C`; no p-values/adjusted p-values/alpha gate.
   - Added amendment/estimand/CV-rule metadata and resolved AMB-001/AMB-002 statuses.

4. `run002_report.py`
   - Report schema bumped to `phase10.workstream_c.run_002.report.v2_c_r3_8`.
   - Adds amendment id, protocol-owner approval status, `execution_performed=False`, `run_002_authorization=NONE`, `pilot_authorization=NOT_GRANTED`, HOLM-C removal status, and explicit limitations (no execution, no p-values/Holm/alpha gate, A7 correction A, CV-A).

5. `run002_runner.py`
   - Import compatibility for copied impl dir execution (try relative then absolute). No execution behavior enabled; execute remains refused.

6. Tests
   - Added `tests/test_c_r3_8.py` (A7 correction, bootstrap contract, CI half-width boundary, fail-closed invalids, CV-A ddof=1/boundary/fail-closed, config HOLM-C rejection, report contract, stats contract).
   - Updated `tests/test_c_r3_4.py` / `tests/test_c_r3_3.py` expectations where they asserted pre-amendment placeholder semantics (AMB-001 blocked pending p-value source; AMB-002 provisional pooled CV; runner module-path assumptions for copied dir). Changes are semantic-alignment updates, not weakening of safety/execution refusals.

## Historical preservation
- `workstream_c_r3_4/run_002_impl` unchanged.
- C-R3.4 plan lock unchanged.
- C-R2.2/C-R3.5/C-R3.6/C-R3.7 artifacts unchanged.
