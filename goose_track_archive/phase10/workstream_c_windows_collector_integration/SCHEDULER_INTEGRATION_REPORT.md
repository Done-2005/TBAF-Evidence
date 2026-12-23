# Scheduler Integration Report

## Implementation (`run002_capture.py`)
- `plan_schedule(start_monotonic_s, interval_s=1.0, count)` produces deterministic 1-second scheduled timestamps.
- `run_scheduled_capture(...)` uses injected `monotonic_now`/`sleep_fn`/`perf_now`/collectors (no live daemon started; no real sleep loop run in tests beyond injected function).
- For each scheduled sample: sleeps until scheduled time (if needed), collects sample via `run002_monitoring.collect_sample` (monotonic authoritative), preserves scheduled/actual timestamps, computes signed/absolute scheduling error (`tick_delta_s`, `abs_tick_delta_s`), preserves missing/collector errors, classifies evaluator reset with approved binding `max_tick_delta_s=0.100s`.
- Distinguishes scheduling error from consecutive-sample interval (only per-sample scheduled-vs-actual error used for evaluator/reset logic; no interval deviation used).
- Does not silently skip failed samples; missing values not coerced to zero.
- Produces evidence package: raw monitoring JSONL, process snapshot JSONL, capture metadata JSON, collector environment JSON, monitoring summary JSON, raw-byte SHA-256 manifest. Incomplete/failed capture cannot be marked `CAPTURE_COMPLETED` when missing samples present.

## Default-deny entry point
- `main()` refuses by default; supports `--dry-run-validate` static/dry-run only. `--execute-live-capture` requires authorization record validation and still refuses in this task/context.
