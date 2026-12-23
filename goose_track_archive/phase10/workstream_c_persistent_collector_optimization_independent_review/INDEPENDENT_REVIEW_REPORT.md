# Independent Review Report — Persistent Collector Optimization

- Review ID: `WORKSTREAM_C_PERSISTENT_COLLECTOR_OPTIMIZATION_INDEPENDENT_REVIEW_001`
- Date: 2026-12-10
- Review type: read-only independent technical review (no source/test/manifest/lock/evidence modification)
- Reviewed implementation package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_persistent_collector_optimization/` (manifest SHA-256 `66fad07b05358eb7da2b268a8a8fe8a0fe5f70915f442fcae1be54b12476d267`)
- Reviewed implementation paths:
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/run002_persistent_collectors.py`
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/run002_collector_coordinator.py`
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/run002_drift.py`
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_9_persistent_optimization.py`

## 1) Evidence integrity and provenance
- Optimization package manifest verified: 9 entries, bad_count=0 (recomputed SHA-256 for every listed file matched manifest). Package manifest SHA-256 confirmed: `66fad07b05358eb7da2b268a8a8fe8a0fe5f70915f442fcae1be54b12476d267`.
- Referenced prior manifests/lock verified unchanged by SHA-256:
  - `workstream_c_windows_collector_integration/IMPLEMENTATION_MANIFEST.sha256` = `4184c779a679e16734958c18268e12ac03eb1b7a7d676a3437a813a97904b370`
  - `workstream_c_windows_collector_smoke_test/SMOKE_TEST_MANIFEST.sha256` = `9272a36eb7d54268dbdb564aeebd1c23440dba5643e8cc8d3799db04e218fb5f`
  - `workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json` = `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5`
- Implementation files exist at stated paths; evidence package descriptions match file presence and stated synthetic scope. No missing/unlisted evidence detected within the reviewed package manifest.

## 2) Persistent worker correctness
- `PersistentWorker.read()` catches `TimeoutError` and generic exceptions, records `ERROR`/last_error/duration, and returns explicit error payloads (no OK on failure). Start/read missing-config paths return/record `UNAVAILABLE`/`ERROR` explicitly.
- Restart is bounded only by caller discipline (no max-restart limit/backoff). Stop swallows stop_fn exception risk via finally and marks STOPPED (or preserves ERROR) — bounded but no timeout guard on stop_fn.
- No-stale-as-fresh: coordinator compares `last_success_monotonic_s` to sample time and converts stale OK metrics to `UNAVAILABLE` with stale reason; it does not reuse stale OK values. (Worker also stores `last_good_payload` but coordinator does not emit it.)
- Disk raw cumulative mode: first sample establishes baseline and returns `UNAVAILABLE (initializing_first_disk_baseline)` (no fake zero). Subsequent samples compute `(delta_bytes)/(dt)` using monotonic sample time. Negative delta => `ERROR` (`..._negative_counter_reset_or_rollover`) and baseline updated to current totals (safe reset). Non-positive dt => `ERROR` (`disk_non_positive_time_delta`). Missing/malformed/non-finite handled as UNAVAILABLE/ERROR.
- Read/write throughput remain separate keys (`disk_read_bytes_per_s`, `disk_write_bytes_per_s`).
- Disk utilization is parsed separately (`disk_util_pct`); unavailable reason preserved; note `derived_not_saturation` passed through as MetricReading.error when provided (not labeled saturation).
- GPU worker returns explicit UNAVAILABLE/ERROR for worker failures and per-metric unavailable reasons; no fabricated OK readings.
- Process snapshots sanitize fields to pid/name/memory_bytes/memory_status/cpu_pct/cpu_pct_status; no command line field emitted. CPU% defaults `UNAVAILABLE` unless provided by payload; no stateful CPU% delta computed in worker (so not fabricated).
- Gaps: no worker read/stop timeout enforcement; no restart exhaustion limit; `max_collector_duration_s` unused.

## 3) Scheduler and evaluator compatibility
- Coordinator uses 1s scheduled times via injected `sleep_fn(max(0, scheduled-now))` and monotonic clock; preserves scheduled sample records.
- Process snapshots occur only when `(sequence_index + 1) % process_snapshot_every_n_samples == 0` (default 30) — 30s cadence at 1s schedule; no per-1s enumeration in coordinator.
- Optional slow collectors: coordinator records duration/lateness/staleness/status and continues loop; however collection is synchronous (blocking) — it does not silently corrupt data, but it can block schedule timing. "Non-blocking" claim not fully supported.
- Late/missing/failed/stale are distinguishable via metric status/error, `missing`, `collector_errors`, `schedule_lateness_s`, `abs_schedule_error_s`, `evaluator_reset_event`, worker metadata.
- `scheduled_t_s`, `actual_t_s`, `normalized_cpu_pct`, `missing` are emitted by `run002_monitoring.collect_sample()` and preserved by coordinator; evaluator compatibility test passes with `run002_drift.sustained_above_threshold`.
- Scheduling error remains `abs(actual_t_s - scheduled_t_s)` (`abs_tick_delta_s` from monitoring; coordinator also reports `abs_schedule_error_s`). `APPROVED_MAX_TICK_DELTA_S=0.100` is imported/used; `run002_drift.py` unchanged.
- No missing metric coerced to zero. (`collect_sample` sets `normalized_cpu_pct=0.0` only as evaluator-input placeholder but marks missing/cpu_metric_usable false and evaluator_reset_event true; this is pre-existing semantics and remains explicit.)
- `run002_drift.py` unchanged and compatible (regression + optimization evaluator-compat test pass).

## 4) Overhead accounting and live-backend readiness
- `PersistentPowerShellJsonlSession` is an adapter shell only (injected starter/reader/stopper; no real process/JSONL protocol/timeout/restart). Not robust for real use as-is.
- Disk collection has no concrete persistent real backend wired in this implementation; `DiskCounterWorker` is a contract consuming injected payloads. Real Windows adapters in `run002_windows_collectors.py` remain per-invocation subprocess calls.
- Process enumeration is moved off the 1s coordinator path by 30-sample cadence; but the actual snapshot read is still synchronous and backend remains injectable/unwired.
- GPU remains optional and adapter-shaped; real `nvidia-smi` path is still per-invocation in existing adapter, not a persistent loop. No driver/CUDA changes.
- Overhead accounting is partial: sample overhead/lateness/tick delta and worker read durations are recorded; CPU/memory durations hardcoded 0.0; startup/IPC/serialization/shutdown/restart costs not measured.
- Cannot claim CAL-005/CAL-007 met. Synthetic tests prove logic only. Real persistent backend wiring plus authorized bounded live smoke/calibration is required.

## 5) Protocol preservation
- Reviewed code preserves approved bindings: `APPROVED_MAX_TICK_DELTA_S=0.100`; evaluator reset on missing/tick bad/cpu not OK; no missing->zero; 1s schedule; 30s process cadence; disk read/write separated; util not saturation; GPU optional explicit unavailable; default-deny capture guard unchanged elsewhere. `run002_drift.py` diff not required and file unchanged. No A7/CV-A/Holm/metric/acceptance-rule changes observed. OD-05 not set.

## 6) Test quality / reproducible verification
- Reproduced in this review run: selected suites passed (`113 passed, 0 failed, 0 errors`, 13.82s) including the 8 new persistent-optimization tests.
- Coverage is adequate for the bounded synthetic contract (disk cooked/raw/reset/missing/malformed, timeout/restart/shutdown, 30s cadence/failure, GPU unavailable/timeout, stale-not-reused, evaluator compatibility).
- Material gaps (not executed): no real worker subprocess/PowerShell JSONL session tests, no true async non-blocking collector test, no restart-exhaustion test, no stop/read timeout enforcement test, no clock-jump/huge-delta sanity test, no concurrent producer/consumer race test, no live overhead measurement.

## Verdict
`INDEPENDENT_REVIEW_ACCEPTED_WITH_CONDITIONS`

The synthetic/mock implementation is internally consistent for the stated bounded contract and is suitable to be considered for a separately authorized, bounded live-backend wiring and smoke-test task **only** under the conditions below. This is not authorization to perform live capture/calibration/QW/pilot/RUN_002.

## Conditions / blockers before live-wiring smoke authorization
1. Implement a real persistent backend (not stub) for disk (preferred: persistent PowerShell counter session or PDH/native equivalent) with bounded read/stop timeouts, JSONL framing/error handling, restart limit/backoff, and explicit stale/timeout semantics.
2. Make slow optional collectors truly non-blocking for the 1s sample path (worker thread/process with latest-good cache + freshness timestamps) or explicitly bound max collection wait well below CAL-005/CAL-007 and record blocking as failure.
3. Wire process snapshots to a real bounded backend on 30s cadence off the 1s path; keep command-line exclusion/minimization.
4. Confirm GPU path is either bounded per-sample within budget or moved to optional worker/cache; keep UNAVAILABLE explicit.
5. Complete overhead accounting (cpu/memory callable duration, worker IPC/read/serialization, startup/shutdown/restart costs, process snapshot cost) and run an explicitly authorized bounded live smoke/calibration measuring CAL-005/CAL-007.
6. Resolve/retain existing external blockers (OD-05 measurement binding, runtime/corpus legal/redistribution/freeze approvals, pilot/RUN_002 authorization) — unchanged.

## Claims supported / not supported
- Supported by evidence: manifest/hash integrity; referenced prior hashes; code paths exist; synthetic tests pass as reported; stale OK data not reused; evaluator-compatible fields/semantics preserved in synthetic tests; disk reset/negative delta/raw baseline handling; process cadence 30 samples; GPU unavailable explicit.
- Not yet supported: real persistent backend exists; PowerShell JSONL session robust; per-sample PowerShell startup eliminated in real execution; slow collectors non-blocking in real runtime; CAL-005/CAL-007 overhead/latency compliance; live calibration/QW readiness; any execution authorization.
