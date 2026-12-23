# Final Calibration Protocol Proposal (Workstream C)

## Status
**RECOMMENDED FOR PROTOCOL-OWNER APPROVAL — NOT APPROVED / NOT EXECUTED.** Documentary consolidation only. No calibration performed, no instrumentation implemented, no measurements captured, no source/config changes.

## Source evidence
- Refined decision package: `workstream_c_protocol_owner_decisions_refined/` (manifest SHA-256 `bfc7a70a23f2f38905295b89dee24514fbb457df190eaf72b66e2e671ad1d8bd`, verified).
- Threshold consistency audit: `workstream_c_final_threshold_consistency_audit/` (manifest SHA-256 `24b3a87fa83ef77918c818ebb54dfc99efbda43d5492b8251009c03a78200827`, verified). Audit corrections adopted as recommendations in this package.
- Controlling plan lock: `C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK` SHA-256 `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5` (unchanged).

## Quantity definitions (must not be conflated)
1. **Scheduling error (tick delta):** `tick_delta_s = actual_t_s - scheduled_t_s` (seconds, monotonic). `abs_tick_delta_s = abs(tick_delta_s)`. This is the quantity checked by `run002_drift.sustained_above_threshold()`.
2. **Consecutive-sample interval:** `actual_t_s[i] - actual_t_s[i-1]` (distinct quantity; NOT checked by existing evaluator).
3. **Missing sample:** scheduled sample with no valid observation / missing required clock timestamp / `missing==true`.
4. **Evaluator reset:** missing or scheduling-error sample that breaks the consecutive-sample counter (`abs_tick_delta_s > approved max_tick_delta_s` OR `missing==true` => evaluator reset in `sustained_above_threshold`).

Existing evaluator checks scheduling error (1), not consecutive-sample interval deviation (2). Do not modify evaluator implementation.

## Recommended calibration design (approval required)
- **Runs/samples:** 3 runs x 120 samples per run (minimum acceptable 2x60 only as REDUCED_CONFIDENCE/INCONCLUSIVE, not full PASS).
- **Interval:** 1.0 second scheduled interval; `scheduled_t_s[i] = t0 + i*1.0`.
- **Timebase:** monotonic clock authoritative for scheduling/deltas/overhead; UTC recorded for audit correlation only.
- **Statistics:** per-run primary. Pooled statistics descriptive/visibility only and cannot rescue a failed run.
- **Per-sample fields:** scheduled_t_s, actual_start_t_s/actual_t_s, actual_end_t_s, tick_delta_s, abs_tick_delta_s, overhead_s, missing, collector_error, notes.
- **Aggregation (per run, non-missing):** n_scheduled, n_collected, n_missing, min/max/mean/median/p95/p99/max_abs/stddev (linear interpolation percentiles); p99 not gating when N<100.

## Recommended calibration thresholds / rules (explicit approval required)
- **Clock resolution:** <= 1 ms target (record actual). Cross-check over nominal 60s: `error_s = abs(delta_mono - delta_perf); PASS if error_s <= max(0.005*delta_ref_s, 0.250s)` (explicit formula; owner confirms interpretation).
- **Collector overhead (provisional operational):** p95 <= 200 ms, max <= 500 ms. If first authorized capture exceeds, require lighter collector/review; do not treat as execution authorization.
- **Tick/scheduling error binding (correction adopted):** maximum absolute scheduling error MUST NOT exceed the explicitly approved evaluator `max_tick_delta_s` binding. No silent inheritance of code default (`run002_drift.py` default 0.1s is code default only).
  - **If binding approved at 0.100 seconds:** p95 absolute scheduling error <= 0.050 seconds; maximum absolute scheduling error <= 0.100 seconds.
  - If owner binds a different value: calibration max <= approved binding; p95 set conservatively below binding (owner decision).
- **Missing/timestamps:** zero missing clock timestamps. No missing clock timestamps permitted for PASS.
- **Evaluator-reset/timing-gap rule:** 0 samples exceeding approved `max_tick_delta_s` for PASS (recommended for evaluator compatibility). Any exceedance => FAIL/INCONCLUSIVE unless owner explicitly approves a tolerance.
- **Invalidation:** hash/env/machine/clock/timestamp/criteria/staleness issues invalidate capture (per DEC-CAL-008).

## Not approved / not measured
- No numeric OD-05 values. No approved binding inferred from code defaults. No calibration capture performed. Achievability on target remains unconfirmed until first authorized calibration capture.

## Boundaries
`PILOT_AUTHORIZATION = NOT_GRANTED`. `RUN_002_AUTHORIZATION = NONE`. Workstream D/E `NOT_STARTED`. No implementation/execution/authorization granted by this proposal.
