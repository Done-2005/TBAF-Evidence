# C-R3.9 Independent Technical Review

## Verdict
**C_R3_9_ACCEPTED_WITH_CONDITIONS**

`PILOT_AUTHORIZATION = NOT_GRANTED`  
`RUN_002_AUTHORIZATION = NONE`  
Workstream D/E: **NOT STARTED**.

Acceptance is for C-R3.9 remediation package review only. **No execution authorization is granted.** A separate versioned plan-lock patch/addendum binding C-R3.9 gate semantics and its independent review are still required before any execution-authorization review.

## Scope / method (read-only)
- Reviewed package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/` (manifest, source refs, code, tests, docs).
- Confirmed implementation path: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/`.
- No C-R3.2â€“C-R3.9 author/historical artifacts modified. No real workloads/pilot/run_002/training/inference. No env/dependency changes. No Git/publish.
- Independent synthetic verification executed (safe): `80 passed, 0 failed, 0 errors, 0 skipped, exit code 0` (Python 3.12.10, pytest 9.2.0, win32).

## 1) Manifest/provenance verification (independently verified)
- C-R3.9 manifest: **28 entries**, raw-byte SHA-256 verified, **no missing/mismatches/extras**, self-excluding (`C_R3_9_MANIFEST.sha256` not listed). PASS.
- `_SOURCE_REFS.json`: **41 entries**, all resolved, raw-byte SHA-256 and byte counts matched. PASS.
- C-R3.9 is a separate copied implementation under `workstream_c_r3_9/run_002_impl/`; no `workstream_c_r3_8` import path found in C-R3.9 implementation/tests.
- C-R3.8 and prior historical packages unchanged (verified via recorded source hashes/manifests referenced by C-R3.9).

## 2) F-C38-IR-001 (MAJOR) â€” A7 schedule isolation
**Independently closed.**
- `run002_stats.py` uses approved estimand `ratio_hat=exp(median(log(m_rtf_p/m_nrtf_p)))` (median of paired log-ratios), joint matched-pair resampling, percentile CI, exponentiated endpoints; strict_locked default enforces B=10000, seed=20261205, alpha=0.05.
- `run002_analysis.py` computes bootstrap CI/halfwidth independently per SCHEDULE_A and SCHEDULE_B using only that schedule's paired medians; stores `a7_halfwidth_by_schedule` with `ratio_hat/ci_lower/ci_upper/ci_halfwidth_pct/ci_halfwidth_pass`.
- `a7_halfwidth_gate_pass` requires both schedules pass; `per_metric_pass = (a7_halfwidth_gate_pass and r["cv_ok"])` (CV-A gate). Winner candidate requires per_metric_pass plus existing A10/A6.2/CV/gate/family conditions.
- Pooled A+B bootstrap is `pooled_descriptive_only` (`DESCRIPTIVE_ONLY_NOT_A_GATE_DO_NOT_USE_FOR_PASS_FAIL`) and is not used by pass/fail/winner logic.
- Fail-closed: missing/insufficient/nonpositive/non-finite/malformed/length mismatch/param mismatch rejected.
- Mandatory independent regression: pooled halfwidth passed (0.000000%) while Schedule B failed (37.998030%); analysis blocked overall (`a7_halfwidth_gate_pass=False`, `per_metric_pass=False`, `winner_candidate=False`). Inverse arrangement also blocked.

## 3) F-C38-IR-002 (MODERATE) â€” HOLM-C removal
**Independently closed.**
- `run002_config.py` rejects `holm_alpha` and `holm_family` if present and rejects active Holm/p-value/alpha decision controls when set.
- `run002_analysis.py`/`run002_report.py` emit no `holm_alpha`/`holm_family`; no p-values/adjusted p-values/Holm sequence/decision/alpha decision gate in authoritative path. Status flags mark HOLM removed.
- Deprecated `holm_adjust`/`sign_test_pvalue_greater` remain in stats but are non-authoritative and unreachable from analysis/config/report/runner decision path.
- Four-metric transparency scope retained (`encode_chars_per_s, encode_bytes_per_s, encode_docs_per_s, encode_latency_ms_per_input`); no new winner criterion.

## 4) CV-A / bootstrap / malformed input
- CV-A: ddof=1, per-side/per-schedule, all 4 combos required, no pooling/ratio-CV/max-side substitute as gate. `CV_SCHEDULE_ERROR` emitted for missing/malformed schedule median structure; legacy pooled CV fields descriptive/non-gating only. PASS.
- Bootstrap API strict lock default enforced (B=10000, seed=20261205, alpha=0.05); bad params rejected independently. PASS.
- Malformed-input handling: fail-closed for validated paths (missing schedule/pairs/keys/types/empty/duplicate/NaN/inf/nonpositive/invalid params/auth flags). Bounded only; exhaustive adversarial schema fuzzing not performed.

## 5) Synthetic test verification
- Independent run matched author: **80 passed, 0 failed, 0 errors, 0 skipped, exit code 0**.
- Historical-copy test adjustments reviewed: `test_c_r3_8.py` uses `strict_locked=False` only for small-resample determinism unit check (locked-default rejection covered by C-R3.9 tests) and adds HOLM-field rejection assertions; `test_c_r3_4.py` accepts tightened descriptive-only note prefix. Neither weakens safety, execution refusal, or protocol gates.

## 6) Execution boundary / plan-lock / authorization
- Execution refusal/default-deny intact (`--execute` refused; `--input` requires `--dry-run-validate`; config denies execution/pilot authorization; no real workload path).
- C-R3.9 does not authorize execution.
- Plan-lock binding gap is accurately disclosed: a separate versioned plan-lock patch/addendum binding C-R3.9 gate semantics and its independent review are required before any execution-authorization review.
- Operational prelaunch blockers remain open (OD-05, pilot variance/budget, runtime env hashes, instrumentation calibration, quiet-window/background-load evidence, corpus/workload/license+manifest freeze, nested malformed-input/schema hardening completion, final prelaunch bindings). 
- Workstream D/E not started.

## New/residual findings
- **R39-IR-001 (OBSERVATION):** pooled legacy top-level CI fields remain as descriptive mirrors (not used by gate) â€” minor confusion risk.
- **R39-IR-002 (OBSERVATION):** nested malformed-input/schema hardening bounded, not exhaustively proven.

## Final review decision
**C_R3_9_ACCEPTED_WITH_CONDITIONS** â€” F-C38-IR-001 and F-C38-IR-002 are independently closed. C-R3.9 is acceptable for remediation review with conditions; it is **not** execution authorization.
