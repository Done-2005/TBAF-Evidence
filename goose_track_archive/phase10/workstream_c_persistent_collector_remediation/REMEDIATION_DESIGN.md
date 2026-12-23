# Remediation Design (F-001..F-005)

## Scope / boundaries
- Implementation + deterministic synthetic/mock validation only.
- No live collectors/processes started, no live smoke/calibration/quiet-window capture, no periodic real monitoring, no benchmark/pilot/RUN_002, no training/inference.
- No env/dependency/package/driver/CUDA changes, no Git/publication, no OD-05 values, no historical evidence modification.
- Preserved: `PILOT_AUTHORIZATION=NOT_GRANTED`, `RUN_002_AUTHORIZATION=NONE`.

## Inputs (read-only references)
- Independent review package manifest: `c9a7ef5688778a548aec404f8fabb4f43fe32bf60161d3cf8b85ba288adff112`
- Optimization package manifest: `66fad07b05358eb7da2b268a8a8fe8a0fe5f70915f442fcae1be54b12476d267`

## Design
- **F-001**: Added `PersistentJsonlSubprocessSession` (real bounded JSONL subprocess/session abstraction) with injectable `popen_factory`/clock, request IDs, newline-delimited JSON framing, buffered stdout reader, stderr capture, malformed/EOF/child-exit handling, bounded read timeout, bounded stop with kill/terminate fallback, bounded restart attempts with backoff/window, and explicit errors. No stale/unrelated response accepted as fresh success.
- **F-002**: Added `run002_persistent_windows_backend.py` wiring persistent session to disk/process/GPU workers. Disk counter identity documented (`\PhysicalDisk(_Total)\Disk Read Bytes/sec`, `Disk Write Bytes/sec`, `% Idle Time` optional derived). Raw cumulative baseline+monotonic delta semantics preserved; read/write separated; util distinct/not saturation. Backend is adapter-wired; not started live.
- **F-003**: Added `AsyncLatestResultWorker` / `AsyncProcessSnapshotCache` background cache. Coordinator reads latest cache only (non-blocking) and enforces freshness/age gates; stale/missing => UNAVAILABLE, never fresh OK. Process snapshots remain 30s cadence.
- **F-004**: `PersistentWorker` enforces `max_read_duration_s`, `max_stop_duration_s`, restart attempts/window/backoff, terminal failure state. `max_collector_duration_s` is enforced in coordinator as max-age/freshness bound (documented). No dead unused config.
- **F-005**: CPU/memory callable durations measured with injected `perf_now` (no hardcoded 0). Worker last duration/health exposed; sample overhead/lateness still recorded. Startup/IPC/serialization/shutdown/restart not fully measured as real-process totals (synthetic scope).

## Compatibility
- `run002_drift.py` unchanged.
- 1s schedule, 30s process cadence, evaluator fields/semantics, `max_tick_delta_s=0.100`, no missing->zero, default-deny unchanged.
