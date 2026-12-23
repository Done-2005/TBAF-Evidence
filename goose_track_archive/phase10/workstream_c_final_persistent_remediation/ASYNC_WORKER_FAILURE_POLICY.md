# Async Worker Failure Policy

## AsyncLatestResultWorker
- Single background thread/loop (no overlapping jobs, no per-failure thread creation).
- On success (`OK`): updates latest cache with produced monotonic timestamp; resets failure streak.
- On failure (exception or explicit ERROR result): increments failure_count, records last_failure_reason; retains previous good cache payload (does not convert stale to fresh OK) and attaches last_error_record metadata.
- Restart policy: bounded by `max_restart_attempts` within `restart_window_s`; exponential backoff `restart_backoff_s * 2^(n-1)` capped by `max_backoff_s`.
- Recovery: a later success resets failure streak and returns `OK` cache updates.
- Exhaustion: sets `terminal_failure`, status `TERMINAL_FAILURE`, stops polling; latest cache marked terminal (stale/terminal metadata preserved).
- Shutdown: stop event + bounded join + worker.stop(); status becomes STOPPED unless terminal.

## AsyncProcessSnapshotCache
- Single background thread; request_snapshot() is non-blocking.
- Overlap rule: if in_progress or pending request exists, new request rejected with `in_progress_overlap_prevented`; counter incremented.
- Completion stores latest snapshot with produced_monotonic_s; coordinator freshness check decides stale/fresh at read time.
- Shutdown bounded (stop/wake/join timeout/worker.stop).

## Limits
- Python cannot forcibly kill a blocked callable thread; control path is non-blocking but stuck backend threads require backend timeout/OS process control.
