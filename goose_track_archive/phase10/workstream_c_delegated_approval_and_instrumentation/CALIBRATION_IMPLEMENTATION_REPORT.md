# Calibration Implementation Report

## Scope
Bounded source implementation only (synthetic-test validated). No live calibration.

## Implemented (`run002_calibration.py`)
- Approved binding/constants recorded in code for validation: `max_tick_delta_s=0.100s` (DEC-CAL-007 explicit binding), p95 abs tick delta <=0.050s, max <=0.100s, zero missing clock timestamps, zero tick exceedances, overhead p95<=200ms/max<=500ms, 3 runs x 120 samples @1s.
- Cross-check formula: `error_s = abs(delta_mono_s - delta_perf_s)`, pass when `error_s <= max(0.005*delta_ref_s, 0.250s)`.
- Per-run validation (`validate_run_records`) computes/checks summary stats and required pass conditions.
- Aggregate validation (`validate_calibration_runs`) requires >=3 runs, per-run primary PASS; pooled descriptive only/no rescue.

## Limitations
- No live calibration runs executed; no empirical confirmation that target machine meets approved limits.
- DEC-CAL-005 overhead and DEC-CAL-007/QW-007 numeric limits remain provisional/subject to empirical validation as recorded.
- No clock-resolution probe against real hardware clocks performed.
