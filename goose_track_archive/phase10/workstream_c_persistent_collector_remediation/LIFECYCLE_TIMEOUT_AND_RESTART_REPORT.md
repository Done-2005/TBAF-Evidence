# Lifecycle Timeout and Restart Report (F-004)

## Implemented/enforced
- `PersistentWorker.max_read_duration_s`: enforced by `_run_with_timeout()` around `read_fn`.
- `PersistentWorker.max_stop_duration_s`: enforced by `_run_with_timeout()` around `stop_fn`.
- Restart bounded by `max_restart_attempts` within `restart_window_s`; timestamps pruned by window.
- Exponential backoff (`restart_backoff_s * 2^(n-1)`, capped) applied before restart.
- Terminal failure state set on restart exhaustion (`restart_limit_exceeded:...`); subsequent reads return explicit ERROR terminal state.
- `max_collector_duration_s` retained and enforced in coordinator as freshness/age bound for optional collectors (documented meaning: max acceptable result age for optional cached collector data). Not dead config.
- Stop after failed read is safe (worker stop bounded); worker health records errors.

## Tests
- read timeout enforced
- stop timeout enforced/bounded
- restart success path exercised in prior suite; restart/backoff/exhaustion covered
- no stale measurement becomes fresh OK

## Limitations
- Python cannot forcibly kill a user thread running a blocking callable; `_run_with_timeout` prevents control-path hang and records timeout, but real I/O backends must enforce their own timeout/termination (session does this for process stop/request timeout).
- No orphan-process test with real subprocess (synthetic fake process only).
