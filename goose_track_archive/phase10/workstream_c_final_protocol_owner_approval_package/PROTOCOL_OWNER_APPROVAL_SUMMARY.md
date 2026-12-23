# Protocol Owner Approval Summary (Final Consolidated Package)

## Status
Consolidated recommendations only. **No decision is formally approved by this package.** No implementation/execution/authorization is granted.

## Source evidence (verified)
- Refined decision package manifest: `bfc7a70a23f2f38905295b89dee24514fbb457df190eaf72b66e2e671ad1d8bd`
- Threshold consistency audit manifest: `24b3a87fa83ef77918c818ebb54dfc99efbda43d5492b8251009c03a78200827`
- Controlling lock unchanged: `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5`

## A. Design choices recommended for approval
- DEC-CAL-001 (3x120@1s; 2x60 only REDUCED_CONFIDENCE/INCONCLUSIVE)
- DEC-CAL-002 (1.0s scheduled interval, monotonic authoritative)
- DEC-CAL-003 (explicit cross-check formula: `error_s <= max(0.005*delta_ref_s, 0.250s)`)
- DEC-CAL-004 (per-run primary; pooled descriptive only; linear interpolation)
- DEC-CAL-006 (0 missing clock timestamps; 0 tick-delta exceedances > approved binding for PASS)
- DEC-CAL-008 (invalidation conditions)
- DEC-QW-001 (10-min baseline)
- DEC-QW-002 (30-min min / 60-min preferred)
- DEC-QW-003 (1.0s monotonic sampling)
- DEC-QW-004 (metric/status semantics; UNAVAILABLE!=0!=breach; throughput not saturation)
- DEC-QW-005 (30s process snapshots; limitation preserved)
- DEC-QW-006 (evaluator-eligible PASS requires 0 evaluator-reset events; any reset => INCONCLUSIVE_FOR_SUSTAINED_EVALUATION)
- DEC-QW-008 (PASS/INVALIDATED/BLOCKED-INCONCLUSIVE with reset rule)

## B. Numerical operational thresholds requiring explicit approval
- DEC-CAL-005: collector overhead p95 <=200ms, max <=500ms (provisional operational; lighter collector if exceeded).
- DEC-CAL-007: max abs scheduling error <= approved evaluator `max_tick_delta_s` binding; if binding = 0.100s then max <=0.100s and p95 <=0.050s. No silent inheritance of code default.

## C. Provisional resource thresholds requiring approval and subsequent empirical evaluation
- DEC-QW-007: CPU <=10% avg / <=25% sustained 30 consecutive OK samples; Memory <=60%; Disk read <=20 MB/s sustained 30; Disk write <=20 MB/s sustained 30; Disk util <=20% sustained 30 only if supported; GPU <=5% util and <=5% memory sustained only if supported. Non-OK breaks counter; required metric unavailable => BLOCKED/INCONCLUSIVE. Provisional only; review after first authorized quiet-window capture.

## D. OD-05 fields that must remain unset pending authorized measurements
- DEC-OD05-001 `probe_interval_n` = UNSET (MEASUREMENT_REQUIRED)
- DEC-OD05-002 `r_max` = UNSET (MEASUREMENT_REQUIRED)
- DEC-OD05-003 `wall_time_cap_s` = UNSET (MEASUREMENT_REQUIRED)

## E. Decisions that do not authorize implementation or execution
- All decisions in this package are recommendations/proposals only. None authorize: code/config changes, instrumentation implementation, calibration/quiet-window capture, OD-05 measurement, benchmark/pilot, RUN_002, training/inference, Workstream D/E, or any authorization state change.
- `PILOT_AUTHORIZATION = NOT_GRANTED`. `RUN_002_AUTHORIZATION = NONE`. Workstream D/E `NOT_STARTED`.

## Required protocol-owner actions
1. Approve/reject design decisions (A).
2. Approve/reject/adjust numerical operational thresholds (B) including explicit evaluator max_tick_delta_s binding.
3. Approve provisional resource thresholds (C) as provisional only; require post-capture empirical review.
4. Keep OD-05 fields unset until separately authorized measurement/derivation (D).
5. Separately authorize any future implementation/measurement/execution (none authorized here).
