# C-R3.8 Formal Amendment / Remediation Report

## Verdict
- **C_R3_8_READY_FOR_INDEPENDENT_REVIEW** (documentary/static + synthetic validation only)

## Scope / constraints honored
- No pilot execution. No `run_002 --execute`. No real workloads/benchmarks/training/inference. No env/dependency changes. No tokenizer/package rebuilds. No Git/publish/upload. No Workstream D/E.
- Historical C-R2.2/C-R3.4/C-R3.5/C-R3.6/C-R3.7 artifacts preserved unchanged.

## Protocol-owner decisions recorded (by user instruction)
- DEC-C-R3.7-A7-CI-OBJECT = APPROVED_BY_PROTOCOL_OWNER (OBJ-A7-2 + Correction A)
- DEC-C-R3.7-AMB002-CV = APPROVED_BY_PROTOCOL_OWNER (CV-A)
- DEC-C-R3.7-AMB001-HOLM = APPROVED_BY_PROTOCOL_OWNER (HOLM-C)
- DEC-C-R3.7-COND0704-FAMILY = APPROVED_BY_PROTOCOL_OWNER (amend COND-07-04; transparency scope retained; Holm removed)
- DEC-C-R3.7-FORMAL-AMENDMENT = APPROVED_BY_PROTOCOL_OWNER (C-R3.7-AMEND-01)

No name/signature/external approval/timestamp was invented.

## Corrections applied
- **A7 (Correction A):** `ratio_hat = exp(median(log(m_rtf_p/m_nrtf_p)))` (exponentiated median of matched log-ratios; NOT ratio of independent medians). Joint matched-pair percentile bootstrap, B=10000, seed=20261205, 95%, log-ratio statistic per resample, exponentiated endpoints. Half-width `((CI_upper-CI_lower)/2)/ratio_hat*100 <= 10%` per warm directly comparable cell-metric and per schedule (A and B independently). Fail-closed on invalid/non-positive/non-finite/missing/malformed.
- **HOLM-C / Correction B:** raw p-values, Holm-adjusted p-values/sequences, Holm winner decisions removed; alpha 0.05 not an active decision threshold. Fixed 4-metric transparency/reporting scope retained only; governed by A5/A6.2/A7/A10/CV-A. No p-value/adjusted-p/significance/Holm output. No new winner criterion.
- **CV-A:** per-side/per-schedule block-level median CV, ddof=1, all 4 combos (A/RTF,A/NRTF,B/RTF,B/NRTF) required; `CV%=(sample_std(ddof=1)/abs(mean))*100`; pass requires n>=2, abs(mean)>0, finite, <=10%. No pooling/no ratio-CV/no max-side substitute. Fail-closed with explicit reason codes.

## Implementation / validation
- C-R3.4 impl copied to `workstream_c_r3_8/run_002_impl` and remediated (stats/analysis/config/report/runner). Historical C-R3.4 unchanged.
- Synthetic tests added/updated. Final combined result: **51 passed, 0 failed, exit code 0** (Python 3.12.10, pytest 9.2.0, Windows). See `SYNTHETIC_TEST_RESULTS.json`.

## Controlling plan lock
- `C_R3_8_CONTROLLING_BENCHMARK_PLAN_LOCK.json` created (C-R3.8 only). References approved C-R3.7-AMEND-01 and preserves A5/A6.2/A10/warm-cold distinctions. Historical C-R3.4 plan lock remains historical.

## Authorization / blockers
- `PILOT_AUTHORIZATION = NOT_GRANTED`
- `RUN_002_AUTHORIZATION = NONE`
- Outstanding blockers remain open: OD-05 numeric ceiling, PILOT_VARIANCE_AND_BUDGET.json, runtime env hashes, instrumentation calibration, quiet-window/background-load evidence, corpus/workload readiness+license/manifest freeze, nested malformed-input/schema hardening (C-R3.4-IR-F-003), complete approved controlling prelaunch bindings, explicit pilot/RUN_002 authorizations.

## Manifest
- `C_R3_8_MANIFEST.sha256` generated (raw-byte SHA-256, self-excluding) after all artifacts.
