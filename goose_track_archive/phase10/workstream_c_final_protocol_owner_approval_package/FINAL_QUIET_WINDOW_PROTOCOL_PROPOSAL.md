# Final Quiet-Window Protocol Proposal (Workstream C)

## Status
**RECOMMENDED FOR PROTOCOL-OWNER APPROVAL — NOT APPROVED / NOT EXECUTED.** Documentary consolidation only. No live monitoring/capture performed, no instrumentation implemented.

## Source evidence
- Refined decision package: `workstream_c_protocol_owner_decisions_refined/` (manifest SHA-256 `bfc7a70a23f2f38905295b89dee24514fbb457df190eaf72b66e2e671ad1d8bd`, verified).
- Threshold consistency audit: `workstream_c_final_threshold_consistency_audit/` (manifest SHA-256 `24b3a87fa83ef77918c818ebb54dfc99efbda43d5492b8251009c03a78200827`, verified).

## Quantity definitions (must not be conflated)
1. **Scheduling error (tick delta):** `tick_delta_s = actual_t_s - scheduled_t_s`; `abs_tick_delta_s = abs(tick_delta_s)`. Checked by existing evaluator.
2. **Consecutive-sample interval:** difference between actual timestamps of adjacent samples (distinct; not checked by evaluator).
3. **Missing sample:** scheduled sample with no valid observation / missing required clock timestamp / `missing==true`.
4. **Evaluator reset:** missing or scheduling-error sample that breaks consecutive-sample counter (`missing==true` OR `abs_tick_delta_s > approved max_tick_delta_s`).

## Recommended quiet-window design (approval required)
- **Baseline:** 10 minutes.
- **Capture:** 30-minute minimum; 60 minutes preferred.
- **Sampling:** 1.0 second scheduled monotonic interval.
- **Process snapshots:** every 30 seconds (pid/name/cpu%/memory/rss/command line where available; top CPU/memory and total process count).
- **Required metrics:** timestamp_utc, monotonic_s, cpu_total_pct, memory_used_pct/available, disk read bytes/s, disk write bytes/s, process count, collector errors. Optional: GPU util/memory/util temp/power (only if supported), disk utilization % (only if supported).

## Recommended quiet-window rules (explicit approval required)
- **Evaluator-eligible PASS requires zero evaluator-reset events:** no `missing==true`, no required clock timestamp missing, no `abs(actual_t_s - scheduled_t_s) > approved max_tick_delta_s`.
- **Any evaluator-reset event => `INCONCLUSIVE_FOR_SUSTAINED_EVALUATION`** (not evaluator-eligible PASS). Diagnostic counts may be recorded separately but not used for evaluator eligibility.
- **Gaps:** `abs_tick_delta_s > 5s` or missing actual interval >5s => INVALIDATED (define gap unambiguously as scheduling error or missing actual interval; either invalidates).
- **Distinguish and report separately:** missing samples, collector errors, resource breaches, unsupported telemetry, evaluator-reset/timing-gap events.
- **Calibration prerequisite:** quiet window invalid/inconclusive when calibration is not PASS under approved criteria.

## Resource thresholds (provisional, approval + subsequent empirical evaluation required)
- CPU total <=10% avg and <=25% for sustained 30 consecutive OK samples.
- Memory <=60% sustained.
- Disk throughput: read <=20 MB/s sustained 30 consecutive OK samples; write <=20 MB/s sustained 30 consecutive OK samples. Throughput is not saturation.
- Disk utilization % (only if supported): <=20% sustained 30 consecutive OK samples.
- GPU (only if supported): <=5% util and <=5% memory sustained.
- Non-OK sample breaks sustained counter. Unsupported optional metric = UNAVAILABLE (not counted as missing/breach/zero). Required metric unavailable => BLOCKED/INCONCLUSIVE.

## Disk/GPU semantics (hard rules)
- Keep disk read throughput, disk write throughput, and disk utilization % separate.
- Throughput must not be called saturation.
- GPU telemetry may be `UNAVAILABLE` if unsupported.
- `UNAVAILABLE` must never be represented as zero or a resource breach.

## Process snapshot limitation (preserved)
30-second process snapshots cannot prove absence of short-lived activity between snapshots. This limitation must be recorded in any capture artifact.

## Not approved / not measured
No quiet-window capture performed. Resource thresholds are provisional operational proposals only and require empirical review after first authorized capture.

## Boundaries
`PILOT_AUTHORIZATION = NOT_GRANTED`. `RUN_002_AUTHORIZATION = NONE`. Workstream D/E `NOT_STARTED`.
