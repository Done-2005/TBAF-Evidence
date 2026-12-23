# Process Worker Optimization Report

## Problem
Smoke test process snapshot ~1172.901 ms (single-shot diagnostic). Too expensive for 1s tick.

## Implementation
- `ProcessSnapshotWorker.collect_snapshot()` in `run002_persistent_collectors.py`.
- Coordinator schedules snapshots only every 30 samples (30s at 1s cadence) by default; no per-1s enumeration.
- Captures/minimizes: pid, name, working-set memory bytes/status; CPU% only if reliable stateful delta is provided (default unavailable). Command line excluded/minimized.
- Timestamps include monotonic + UTC.
- Worker failure returns explicit ERROR record with limitation; restart/health tracked.
- Limitation preserved: 30s process snapshots cannot prove absence of short-lived activity between snapshots.

## Remaining risk
- Real Windows snapshot backend still PowerShell/CIM-shaped; persistent session/native API wiring needed for real capture efficiency.
