# Timing Instrumentation Calibration Design (Design Only — NOT PERFORMED)

## Scope
Design for calibrating timing instrumentation used by run_002 monitoring/drift evidence. No calibration executed. No thresholds invented.

## Current state
- `run002_drift.py` evaluates `scheduled_t_s`/`actual_t_s` tick deltas against `max_tick_delta_s` (default 0.1 in code, not approved binding).
- No timer capture, no calibration routine/artifact, no acceptance thresholds in code/config/protocol.

## Calibration targets
1. **Monotonic scheduling clock** (`time.monotonic_ns` / `perf_counter_ns`) — used for scheduled/actual sample timestamps.
2. **Wall-clock audit timestamp** (`datetime` UTC / `time.time_ns`) — audit only; not for delta gating.
3. **Sleep/scheduler jitter** — observed `actual_t_s - scheduled_t_s` under no-op sampling.
4. **Sampling loop overhead** — collection duration (`actual_end_t_s - actual_start_t_s`).

## Reference / comparison method (proposed)
- Primary reference: Python `time.get_clock_info('monotonic')` and `time.get_clock_info('perf_counter')` resolution/implementation metadata (reported by runtime; not an external lab reference).
- Cross-check: compare monotonic and perf_counter deltas over the same bounded interval (both monotonic-domain clocks) for consistency.
- External reference (if available/authorized later): OS high-resolution performance counter/QPC via ctypes or PowerShell `Get-Date`/`[System.Diagnostics.Stopwatch]` frequency; record as comparison only.
- No external NTP/GPS/atomic reference assumed available.

## Resolution and repeatability checks (proposed)
- Record clock resolution from `get_clock_info`.
- Run N no-op ticks at candidate interval(s) (interval/value of N = UNDEFINED_REQUIRES_PROTOCOL_OWNER_APPROVAL).
- Compute per-tick delta error: `actual_t_s - scheduled_t_s`; report min/max/mean/median/p95/max_abs.
- Compute inter-sample interval distribution from actual timestamps.
- Repeatability: repeat the no-op tick series M times (M = UNDEFINED_REQUIRES_PROTOCOL_OWNER_APPROVAL) and compare distributions.

## Measurement uncertainty (proposed reporting)
- Report observed jitter distribution (not a certified uncertainty bound).
- Report clock resolution, sample count, dropped/missing ticks, environment identity/ref.
- Mark uncertainty as "observed empirical jitter under recorded conditions; not a metrological calibration certificate."

## Calibration record format
Use `phase10.workstream_c.preflight.instrumentation_calibration_record.v1` (template schema exists). Minimum populated fields when performed:
- `schema`, `status` (`PERFORMED_PENDING_REVIEW` etc.), `controlling_lock` ref/hash, `runtime_freeze_ref`.
- `components[]` entries with: component name, clock/source, reference method, resolution, raw samples/ref path+sha256, computed stats (min/max/mean/p95/max_abs/jitter), pass/fail=`BLOCKED_OR_UNDEFINED` unless criteria approved, notes.
- `overall_result`: `PASS|FAIL|BLOCKED` (BLOCKED when criteria undefined).
- `review`: reviewer/date/decision.

## Failure / invalidation behavior
- Any missing raw evidence, missing runtime freeze ref, or malformed record => INVALIDATED/BLOCKED.
- Any env/package/config/harness change after calibration => INVALIDATED (requires new capture).
- Missing samples or clock-domain mismatch => FAIL/BLOCKED.
- If acceptance criteria undefined => result BLOCKED (`UNDEFINED_REQUIRES_PROTOCOL_OWNER_APPROVAL`); do not claim pass.

## Acceptance criteria
- No numeric acceptance thresholds defined by controlling protocol/C-R3.9 lock for timer jitter/resolution/repeatability.
- `max_tick_delta_s` default 0.1 exists in code but is NOT an approved prelaunch calibration threshold.
- Any acceptance threshold/tolerance/sample-count criterion requires protocol-owner approval before use.

## Not performed
No calibration runs executed. No evidence generated.
