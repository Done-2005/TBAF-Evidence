# GPU and Process Collector Report

## GPU
- GPU remains optional/bounded. `GpuCollectorWorker` + session wiring (`collect_gpu`) added; unavailable/error explicit; no fabricated readings.
- NVIDIA telemetry mechanism (when used) is nvidia-smi command path in existing adapter; persistent loop/NVML not implemented in this bounded task. Intel iGPU not assumed equivalent.
- If persistent GPU telemetry cannot be safely implemented, it remains explicitly UNAVAILABLE.

## Process snapshots
- Process snapshots remain on 30s cadence (`process_snapshot_every_n_samples=30`).
- Snapshot payload is minimized to pid/name/memory bytes/status/cpu status; command line excluded.
- Background `AsyncProcessSnapshotCache` available for non-blocking wiring; coordinator keeps 30s cadence.
- Limitation retained: 30s snapshots cannot prove absence of short-lived activity between snapshots.

## Limitations
- No real persistent GPU/process backend process started/validated.
- Process CPU% unavailable unless a valid stateful delta is supplied.
