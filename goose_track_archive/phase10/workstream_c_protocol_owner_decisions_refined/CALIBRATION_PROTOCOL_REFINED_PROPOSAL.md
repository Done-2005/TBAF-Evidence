# Calibration Protocol Refined Proposal (Workstream C)

Status: REFINED PROPOSAL ONLY — NOT APPROVED — NOT EXECUTION AUTHORIZATION.
Controlling lock: C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK (SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5, verified unchanged). R39-IR-002 CLOSED (not reopened).
Source package: workstream_c_protocol_owner_decisions/ manifest 76bd97436efbb22b1039a4f4720da85e08a96ed9220d9fd5e4670e0a57a88cf4 (verified).

## Retained starting configuration (proposed)
- 3 calibration runs × 120 samples/run = 360 scheduled samples.
- 1.0s sampling interval; 120s per run; ~6-8 min total.
- Monotonic clock authoritative for measurement timebase (`scheduled_t_s`, `actual_t_s`, durations).
- UTC timestamps for audit only (not used for tick math).

## Refined unambiguous definitions

### 1. Clock resolution (recording)
- Record `time.get_clock_info('monotonic').resolution` and `time.get_clock_info('perf_counter').resolution` in seconds in collector_environment/calibration record.
- Proposed target: each <= 0.001s. If unavailable/unreadable => INCONCLUSIVE/BLOCKED.

### 2. Monotonic/perf_counter cross-check
- Comparison interval: 60.0s nominal (monotonic elapsed >= 60.0s).
- Procedure: capture `mono_start, perf_start`; wait until `mono_end-mono_start >= 60.0`; capture `mono_end, perf_end`.
- `delta_mono = mono_end-mono_start`; `delta_perf = perf_end-perf_start`; `delta_ref=60.0s`; `error_s = abs(delta_mono-delta_perf)`; `rel_error = error_s/delta_ref`.
- Proposed tolerance (explicit): `error_s <= max(0.005 * delta_ref, 0.250s)` (= 0.300s at 60s). **Protocol-owner must confirm this interpretation** because the original "0.5% or 250ms" is ambiguous (min vs max). The refined rule uses `max` (less strict at 60s) — PROTOCOL_OWNER_DECISION_REQUIRED.

### 3. Scheduled-vs-actual sampling error / 4. Tick delta
- `scheduled_t_s[i] = t0 + i*interval_s` (monotonic).
- `actual_t_s` = monotonic timestamp at sample collection start (same clock domain).
- `actual_end_t_s` = monotonic timestamp after collection.
- `tick_delta_s = actual_t_s - scheduled_t_s` (signed).
- `abs_tick_delta_s = abs(tick_delta_s)`.
- `overhead_s = actual_end_t_s - actual_start_t_s`.

### 5. Missing-sample counting
- `missing_sample`: scheduled tick exists but required timestamp (`scheduled_t_s` or `actual_t_s`) unavailable, or collector loop aborted.
- `collector_error`: collector attempted and failed (metric status ERROR).
- `timing_gap_sample`: timestamps present but `abs_tick_delta_s > approved_max_tick_delta_s`.
- Counts reported per run: `n_scheduled`, `n_collected_ok`, `n_missing_timestamp`, `n_collector_error`, `n_timing_gap`.
- Missing clock timestamp count must be 0.

### 6. Per-run vs cross-run aggregation
- Primary pass/fail evaluation is **PER RUN**. Each of the 3 runs must individually satisfy all applicable limits.
- Cross-run pooled stats are reported for visibility only and **may not** be used to pass a run that individually fails.
- A failed or inconclusive run => calibration package not PASS.

### 7. Statistics
- Report per run (and pooled visibility): `n_scheduled, n_missing, min, max, mean, median, p95, p99, max_abs, stddev` for `tick_delta_s`/`abs_tick_delta_s` and for `overhead_s` and inter-sample intervals.
- Percentiles: linear interpolation over sorted non-missing values; method recorded. `max_abs = max(abs(x))` over non-missing.
- p99 reported but not gating when N<100 (instability note recorded).

### 8. Limits apply per run
- Proposed limits apply independently to each run (not pooled).

### 9. Pass / fail / inconclusive states
- **PASS**: complete evidence, all required criteria approved and satisfied for every run, runtime freeze ref present, env unchanged.
- **FAIL**: complete evidence shows a required criterion violated (threshold exceeded, missing timestamps, hash mismatch, wrong machine/clock domain, invalidation condition).
- **INCONCLUSIVE/BLOCKED**: evidence incomplete, criteria undefined/unapproved, runtime freeze missing, required collector unavailable, or wrong/ambiguous conditions prevent determination. INCONCLUSIVE is not PASS.

### 10. Invalidation conditions
- Required raw artifact missing or SHA-256 mismatch.
- Runtime freeze ref missing or environment changed (package/driver/OS/Python/power-plan/hardware/collector implementation).
- Wrong machine.
- Clock-domain mismatch.
- Missing clock timestamps.
- Criteria fail with complete evidence.
- Stale (>30 days or any env change, whichever first; env-change preferred).

## Proposed limits (PROTOCOL_OWNER_DECISION_REQUIRED — not approved)
- Clock resolution target: <= 1 ms (monotonic and perf_counter).
- Cross-check tolerance: `<= max(0.5% * 60s, 250ms)` (explicit interpretation required).
- Tick jitter p95 abs: <= 100 ms; max abs: <= 250 ms. (Do **not** inherit `run002_drift.py` default `max_tick_delta_s=0.1` as approved requirement; 0.1s code default is only a contextual reference.)
- Sampling overhead p95: <= 200 ms; max: <= 500 ms.
- Missing clock timestamps: 0. Timing-gap tolerance: <=1 per run only if `max_abs_tick_delta_s <= 2 * approved_max_tick_delta_s` and cause recorded (depends on approved max_tick_delta_s).

## Non-bindings
No threshold is approved. No calibration performed. No code/config changes.
