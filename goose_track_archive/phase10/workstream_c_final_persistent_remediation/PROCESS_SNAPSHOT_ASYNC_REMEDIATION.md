# D-001 Process Snapshot Async Remediation

## Before (defect)
Coordinator called `process_worker.collect_snapshot()` synchronously on due 30-sample ticks.

## After
- `AsyncProcessSnapshotCache.request_snapshot(...)` accepts/flags a due request and returns immediately.
- Background daemon thread performs collection (single in-flight job). If request arrives while in progress, returns `accepted:false, reason:in_progress_overlap_prevented` and increments `skipped_overlap_count`.
- Coordinator due-tick behavior: request only (`request_snapshot`) then read `latest()` cache; never waits.
- Freshness/status reported by coordinator metadata: due flag, stale bool, age_s, produced_monotonic_s, worker health, in_progress.
- Old snapshots are not relabeled fresh; stale snapshots remain distinguishable (`stale` true / age > bound).
- Shutdown: stop event + wake + bounded join + worker.stop().

## Synthetic proof
`tests/test_c_r3_9_final_persistent_remediation.py::test_d001_blocked_process_snapshot_does_not_stall_scheduler_and_no_overlap`
- Fake snapshot read blocks on `threading.Event`.
- Coordinator emitted 35 1s samples in <2.0s with blocked snapshot.
- Due tick occurred at index 29 only; overlap request rejected; only 1 actual snapshot call started.
- No completed snapshot until released; after release snapshot completed and was available.

## Limits
- Uses Python thread; cannot force-kill a truly stuck OS/backend call. Real backend must honor timeout.
- Real Windows process snapshot overhead/behavior not live-validated.
