# Overhead Accounting Report (F-005)

## Implemented
- CPU/memory collector durations measured with injected `perf_now` around callable (`_timed_reading`); `duration_ms` and `measured=True` recorded. No hardcoded 0 for measured callable durations.
- Disk/GPU worker `last_duration_ms` captured by worker read path and exposed in cache/health metadata.
- Coordinator records per-collector overhead records (`per_collector_overhead`) with source (`in_process_callable_perf_counter` or `latest_cache_nonblocking`) and age for cached optional collectors.
- Sample scheduling/collection overhead remains recorded by existing monitoring fields (`overhead_s`, `sample_collection_duration_ms`, `abs_schedule_error_s`).

## Separated/not double-counted
- In-process CPU/memory duration: measured per sample.
- Background worker read duration: worker health `last_duration_ms` (background), not added into sample CPU/memory call duration.
- Cached optional-collector sample cost: cache lookup/age check only (near-zero); reported as `latest_cache_nonblocking`.

## Limitations
- Startup/IPC/serialization/shutdown/restart are not fully itemized as measured real-process totals in coordinator output (no real process run). Session/worker health exposes restart/error/last_duration but not a complete lifecycle accounting ledger.
- Synthetic timings do not support CAL-005/CAL-007 compliance claims.
