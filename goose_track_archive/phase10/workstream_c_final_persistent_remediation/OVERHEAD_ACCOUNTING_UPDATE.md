# Overhead Accounting Update

## Measured (synthetic/in-process)
- CPU/memory collector callable durations measured via injected `perf_now` around collector call (`measured=True`, source `in_process_callable_perf_counter`).
- Sample collection duration / schedule lateness / overhead_s recorded by existing monitoring.

## Reported separately
- Disk/GPU cached result age and worker last_duration_ms (background worker duration) reported as cache metadata; coordinator does not add background worker duration into in-process CPU/memory call duration.
- Process snapshot path is async request/cache; coordinator records non-blocking metadata only.

## Not fully measured / unavailable in synthetic scope
- Real responder startup/shutdown cost.
- Real JSONL IPC serialization/parsing cost in live process.
- Real restart/orphan cleanup overhead.
- Real Windows collector execution overhead and CAL-005/CAL-007.

These are NOT reported as `0.0ms` compliance values; they remain unmeasured/unavailable for live compliance claims.
