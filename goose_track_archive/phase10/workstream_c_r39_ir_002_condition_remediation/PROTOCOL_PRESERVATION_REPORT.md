# Protocol Preservation Report (COND-RA-001/002/003)

## Scope
- COND-RA-001: tighten A-07 canonical report validation only (`run002_report.py` + required test updates).
- COND-RA-002: capture/reconcile final passing test outputs in new package.
- COND-RA-003: record explicit residual limitations.

## Unchanged
- `run002_config.py`, `run002_analysis.py`, `run002_stats.py`, `run002_runner.py`, `run002_drift.py` unchanged vs route-a remediation copy (byte-identical SHA-256 verified in traceability).
- No A-01..A-06 logic reopened/changed.
- A7 estimand/bootstrap semantics unchanged.
- Independent A/B schedule gates unchanged.
- CV-A rules unchanged.
- Holm/p-value winner gate remains removed.
- Descriptive-only fields remain non-acceptance inputs.
- Default-deny execution behavior unchanged.
- No benchmark acceptance semantics/threshold/schedule semantics changed.
- Controlling plan lock unchanged (SHA-256 `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5`).

## Validation
- Targeted A-07/A-01..A-06 suite: 27 passed, exit 0.
- Full synthetic regression (C-R3.9/C-R3.8/C-R3.3/C-R3.4 + route-a): 107 passed, exit 0.
- No real workloads/benchmarks/pilot/RUN_002/training/inference executed.
