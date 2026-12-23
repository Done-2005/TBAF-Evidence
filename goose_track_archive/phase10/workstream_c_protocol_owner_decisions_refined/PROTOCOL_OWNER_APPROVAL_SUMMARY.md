# Protocol Owner Approval Summary (Workstream C)

Status: READY FOR PROTOCOL-OWNER REVIEW — NOT APPROVED — NOT EXECUTION AUTHORIZATION.

## 1) Design choices that can be approved now (proposed)
- DEC-CAL-001: 3 runs × 120 samples @1s (or 2×60 REDUCED_CONFIDENCE).
- DEC-CAL-002: 1.0s monotonic interval, 120s/run.
- DEC-CAL-004: jitter/overhead statistics and per-run primary aggregation (pooled visibility only).
- DEC-CAL-008: invalidation conditions (hash/env/machine/clock/timestamps/staleness).
- DEC-QW-001: 10-min pre-window baseline.
- DEC-QW-002: 30-min minimum / 60-min preferred quiet window.
- DEC-QW-003: 1.0s monotonic sampling interval.
- DEC-QW-004: required metrics + OK/UNAVAILABLE/ERROR semantics; GPU/disk-util REQUIRED_IF_SUPPORTED; no silent zero.
- DEC-QW-005: 30s process snapshots, excluded-class policy, short-lived-activity limitation.
- DEC-QW-008: PASS/INVALIDATED/BLOCKED-INCONCLUSIVE evidence completeness rules.

## 2) Numerical thresholds requiring explicit protocol-owner approval
- DEC-CAL-003: clock resolution <=1ms target; cross-check tolerance interpretation (`max(0.5%*60s,250ms)=300ms` proposed) — ambiguous in original.
- DEC-CAL-005: overhead p95 <=200ms, max <=500ms.
- DEC-CAL-006: timing-gap tolerance (<=1/run only if <=2× approved max_tick_delta_s) — depends on approved max_tick_delta_s.
- DEC-CAL-007: p95 abs tick_delta_s <=100ms, max abs <=250ms; plus all pass/fail criteria. Do not inherit run002_drift.py 0.1s default as approved.
- DEC-QW-006: missing/ERROR <=1.0%, consecutive <=3, timing gaps <=0.5%, no gap >5s; depends on approved max_tick_delta_s.
- DEC-QW-007: CPU 20%/30s or 50%/5s; memory <20% or <3GB/30s; disk read/write >100MB/s/30s; disk util >50%/30s (if OK); GPU >25%/30s (if OK).

## 3) Values that must remain unset until measurements exist
- DEC-OD05-001 `probe_interval_n` — MEASUREMENT_REQUIRED.
- DEC-OD05-002 `r_max` — MEASUREMENT_REQUIRED.
- DEC-OD05-003 `wall_time_cap_s` — MEASUREMENT_REQUIRED.

## 4) Decisions affecting later implementation but not authorizing execution
- DEC-QW-004 metric schema/status semantics (collector implementation must distinguish UNAVAILABLE vs 0).
- DEC-QW-005 process snapshot fields/command-line handling.
- DEC-CAL-004 statistics/aggregation method (per-run primary, pooled visibility only).
- DEC-QW-008 outcome states may require schema extension when implemented.
- All implementation remains blocked pending approvals and explicit authorization; default deny preserved.

## Approval boundary
Approving these proposals does **not** authorize calibration capture, quiet-window capture, pilot, RUN_002, training, inference, Workstream D/E, or any execution.
