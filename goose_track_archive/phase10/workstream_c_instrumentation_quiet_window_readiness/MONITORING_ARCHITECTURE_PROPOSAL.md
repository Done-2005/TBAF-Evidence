# Monitoring Architecture Proposal (Minimum, Design Only — NOT IMPLEMENTED)

## Objective
Define the smallest reliable implementation to capture quiet-window/instrumentation evidence compatible with existing `run002_drift.py` evaluation inputs, without changing protocol semantics.

## Hard constraints
- No implementation in this task. No measurements. No installs/env changes.
- Prefer existing installed libraries and OS interfaces; do not install dependencies.
- Distinguish unavailable metrics from zero-valued metrics (`status=OK|UNAVAILABLE|ERROR`, `value=null` when unavailable).
- Do not silently substitute unsupported metrics.
- Do not invent acceptance thresholds. Code defaults in `run002_drift.py` are not approved prelaunch bindings.

## Proposed component (minimal)
Add a **single monitoring module** (new file) plus a **small CLI entry point** (or runner subcommand) — only when implementation is authorized.

### 1. Sampler interface (proposed)
`collect_sample(*, scheduled_t_s, monotonic_source, collectors, sample_index, window_id) -> SampleRecord`

Required `SampleRecord` fields:
- `schema`: `phase10.workstream_c.monitoring.sample.v1`
- `window_id`, `sample_index`
- `scheduled_t_s` (float, monotonic seconds from window start/reference)
- `actual_t_s` (float, monotonic seconds at collection time; same clock domain as scheduled)
- `tick_delta_s` (`actual_t_s - scheduled_t_s`)
- `missing` (bool) — true when required timing/collection failed
- `timestamp_utc` (ISO-8601 string) — audit only, not used for tick math
- `metrics`: object with per-metric records
- `collector_errors`: list (empty when none)

Per-metric record shape (for CPU/memory/GPU/IO):
- `name`
- `status`: `OK` | `UNAVAILABLE` | `ERROR`
- `value`: number | null
- `unit`
- `source`: collector name/method
- `details`: object (optional; e.g., PID, device id)

### 2. Metric collectors (minimal set)

| Metric | Preferred source (Windows, no new deps) | Fallback | Unavailable rule |
|---|---|---|---|---|
| CPU utilization (`normalized_cpu_pct`) | Python stdlib + Windows perf counter via `typeperf "\\Processor(_Total)\\% Processor Time"` or PowerShell `Get-Counter` invoked as subprocess (read-only) | `Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor` (formatted; jittery) | If command unavailable/nonzero/parse fail: `status=UNAVAILABLE/ERROR`, `value=null`, sample marked `missing=true` for threshold evaluation |
| System memory | `Get-CimInstance Win32_OperatingSystem` (TotalVisibleMemorySize/FreePhysicalMemory) or `GlobalMemoryStatusEx` via ctypes (stdlib) | none | null+UNAVAILABLE/ERROR |
| Process memory (runner) | `psutil` NOT assumed; use `Get-Process -Id $PID` / CIM / ctypes `GetProcessMemoryInfo` | none | null+UNAVAILABLE/ERROR |
| GPU utilization/memory | `nvidia-smi --query-gpu=utilization.gpu,memory.used,memory.total --format=csv,noheader,nounits` if present | Windows perf counters / CIM (often unavailable) | If no NVIDIA tool or no GPU metric: `status=UNAVAILABLE`, `value=null` (NOT 0) |
| Disk/IO activity | Windows perf counters (`\\PhysicalDisk(_Total)\\Disk Bytes/sec`, transfers/sec) via typeperf/Get-Counter | CIM raw counters with delta computation | null+UNAVAILABLE/ERROR; do not report 0 when unknown |
| Background process observation | `Get-Process` snapshot summary (count, top CPU/memory names) — metadata only | none | ERROR/UNAVAILABLE with message |

All collectors must return structured status; exceptions are captured into `collector_errors` and metric status.

### 3. Timebase and synchronization
- Use `time.monotonic_ns()` (or `time.perf_counter_ns()`) as the single scheduling/actual clock domain for `scheduled_t_s`/`actual_t_s`.
- Record `time.get_clock_info('monotonic').resolution` and `time.get_clock_info('perf_counter').resolution` in run metadata (calibration/design evidence; actual capture only when authorized).
- Schedule samples at fixed interval `dt_s` from `t0 = monotonic()`; `scheduled_t_s = i*dt_s`; sleep until next tick using monotonic deadline (`time.sleep(max(0, scheduled_t_s - elapsed))`).
- `actual_t_s` captured immediately before/after metric collection (record both `actual_start_t_s`/`actual_end_t_s`; use start for tick delta, retain end).
- `tick_delta_s` computed in same monotonic domain.
- UTC timestamps are auxiliary audit fields only.

### 4. Missing-sample / invalidation behavior
- If a required collector fails or parse fails: mark that metric `ERROR`, keep `value=null`.
- If CPU metric required for drift gate is unavailable/error/missing: set sample `missing=true` and do not fabricate normalized_cpu_pct.
- If tick collection occurs after deadline beyond configured max tick delta: record actual delta; evaluator will reset breach run (existing behavior).
- Missing samples are retained in raw log; never dropped silently.
- Unknown metrics are not coerced to zero.

### 5. Evidence/log persistence (proposed)
- Raw JSONL: one sample per line (`monitoring_samples.jsonl`).
- Summary JSON: window metadata, clock info, collector inventory, counts (ok/missing/error/unavailable), hash of raw JSONL, runtime freeze ref.
- Manifest: SHA-256 raw-byte hashes for artifacts.
- All outputs under a run-specific evidence directory; no overwrite.

### 6. Compatibility with existing evaluator
- Existing `run002_drift.sustained_above_threshold` can consume mapped sample dicts containing `scheduled_t_s`, `actual_t_s`, `normalized_cpu_pct`, `missing`.
- Mapping layer (new, when implemented) must:
  - map CPU metric `value` to `normalized_cpu_pct` only when `status==OK` and numeric finite.
  - set `missing=true` when CPU metric unavailable/error.
  - preserve raw sample record; do not discard.

## Minimum implementation recommendation
Implementation is necessary (current harness cannot capture). Keep it minimal: one collector module + one schema/manifest writer + tests; no changes to A7/stats/analysis semantics.
