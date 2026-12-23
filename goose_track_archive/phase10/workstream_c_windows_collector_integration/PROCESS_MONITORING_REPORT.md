# Process Monitoring Report

## Adapter
- `collect_process_snapshot(timeout_s, top_n)` uses PowerShell CIM `Win32_Process` to capture process rows.
- Fields captured (where available): pid, name, working_set_bytes (memory), command_line.
- Inaccessible/unavailable fields: command line may be null/denied => `command_line_status=UNAVAILABLE`; process CPU percent is `UNAVAILABLE` (`process_cpu_requires_delta_sampler`) because reliable CPU% requires stateful deltas.
- Output structure: `collector_status`, `total_process_count`, `top_memory`, `top_cpu` (currently memory-ranked proxy; CPU marked unavailable), `limitation`.
- Limitation preserved: "30s process snapshots cannot prove absence of short-lived activity between snapshots".
- Snapshot scheduling hook exists in `run_scheduled_capture(... process_snapshot_every_n_samples=30, process_snapshot_fn=...)` (deterministic/injected; not live-started).
- Errors/timeouts/permission issues return `collector_status=ERROR` with reason; no zeroed evidence.
