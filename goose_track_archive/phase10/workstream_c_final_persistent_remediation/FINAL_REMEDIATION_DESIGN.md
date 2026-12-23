# Final Persistent Collector Remediation Design (D-001/D-002)

## Scope / boundaries
- Implementation + deterministic synthetic/mock validation only.
- No real responder started, no real subprocess started, no real Windows collectors, no live smoke/calibration/quiet-window capture, no periodic real monitoring, no benchmark/pilot/RUN_002, no training/inference.
- No env/dependency/package/driver/CUDA changes. No Git/publication. No OD-05 values set.
- Historical evidence/review packages/controlling lock unchanged.
- Preserved: `PILOT_AUTHORIZATION=NOT_GRANTED`, `RUN_002_AUTHORIZATION=NONE`.

## Inputs
- Remediation review manifest: `7ce1ec9e2515afae61b1e121c7fb15ab92d4e19cbaae3afd54c19bab72b5dd09`
- Prior remediation package manifest: `63d4bc3e1b1821e709349aca639f6c3bf0337317ef2908d19844951276b6ff92`
- Controlling lock: `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5` (unchanged)

## D-001 fix
- `AsyncProcessSnapshotCache` rewritten as non-blocking request/cache worker: `request_snapshot()` returns immediately; due coordinator tick enqueues/requests only when no job in progress; overlapping due requests rejected (`in_progress_overlap_prevented`); latest completed snapshot read via `latest()` only.
- Coordinator now never calls `process_worker.collect_snapshot()` synchronously. It requests on due 30-sample tick and reads cached latest result/freshness metadata.
- Freshness uses monotonic produced timestamp; stale/missing/no-result-yet remains explicit (`STALE_*`/`NO_RESULT_YET`/age fields). Old snapshot never relabeled fresh.
- Bounded shutdown via stop event + join timeout + worker stop.

## D-002 fix
- Added `run002_windows_persistent_responder.py` (JSONL responder): validates request envelope/id/op/args, emits one JSON response per request, preserves request IDs, writes diagnostics to stderr only, handles malformed/unknown/EOF/shutdown cleanly, rejects oversize line, sanitizes process snapshot (no command_line), default handlers return UNAVAILABLE (no accidental live collection). Handler injection allows protocol tests without Windows APIs/per-request process creation.

## Failure policy / naming
- `AsyncLatestResultWorker` now has bounded failure policy: restart attempts/window/exponential backoff capped, no overlapping jobs (single loop), terminal failure after exhaustion, stale cached value retained but not converted to fresh OK; status/failure/restart counts recorded.
- `max_collector_duration_s` renamed canonically to `max_cached_result_age_s` (age/freshness bound at sample time). Deprecated alias accepted in coordinator for compatibility; no threshold change.
