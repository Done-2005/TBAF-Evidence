# Disk Collector Optimization Report

## Problem
Smoke test: per-invocation PowerShell disk counter collection ~2303.929 ms (single-shot diagnostic). Unsuitable for 1s schedule and 200ms p95 overhead target.

## Implementation
- `run002_persistent_collectors.py` `DiskCounterWorker` (persistent worker interface; no per-sample PowerShell startup).
- Modes:
  - **Cooked mode:** accepts `disk_read_bytes_per_s`, `disk_write_bytes_per_s`, optional `disk_util_pct`.
  - **Raw cumulative mode:** accepts `read_bytes_total`, `write_bytes_total`, `sample_monotonic_s` (+ optional util). Computes bytes/sec deltas over monotonic time delta; first sample initializes baseline and returns UNAVAILABLE (`initializing_first_disk_baseline`) rather than fake zero.
- Semantics:
  - Read/write separated.
  - Utilization only when provided/reliable; marked derived/not-saturation where applicable.
  - Negative delta/non-positive dt/counter reset/rollover => ERROR (never fake zero), baseline updated safely.
  - Missing counters => UNAVAILABLE; malformed payload => ERROR.
  - Worker health/status/restarts tracked; bounded stop.
- `PersistentPowerShellJsonlSession` adapter shell included (not started) for future persistent-session wiring.

## Remaining risk
- Real persistent PDH/session backend still needs authorized live smoke/calibration; this pass validates logic/synthetic behavior only.
