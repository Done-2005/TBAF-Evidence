# Nonblocking Scheduler Report (F-003)

## Implemented
- `AsyncLatestResultWorker` (background thread) polls worker `collect()` and stores latest result + produced monotonic timestamp + health.
- `AsyncProcessSnapshotCache` provides background 30s snapshot cache (available for wiring).
- `run002_collector_coordinator.collect_coordinated_sample()` reads **latest cache only** (`latest()`), never waits for disk/GPU worker I/O. It enforces freshness/age gate (`max_disk_age_s`/`max_gpu_age_s` and `max_collector_duration_s`).
- Stale/missing/late result => `UNAVAILABLE` with stale age reason; never relabeled as fresh OK.

## Proof (synthetic)
`test_blocked_optional_collector_does_not_stall_scheduler`: background disk read blocks on `threading.Event` (real blocking). Scheduler emits 3 scheduled samples in <2.0s wall time while worker remains blocked; disk metrics are UNAVAILABLE/ERROR (no fresh cache). This proves non-blocking scheduler behavior, not just injected clock mutation.

## Process snapshots
- Coordinator still schedules process snapshots on 30-sample (30s) cadence and outside 1s collector hot path logic; snapshot worker remains separate.

## Limitations
- Background worker thread still exists (daemon) and blocked read may continue until backend timeout/stop; control path is non-blocking but underlying real backend must also enforce timeout.
- No real async subprocess backend validated.
