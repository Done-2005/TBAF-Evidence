# Disk / GPU Collector Report

## Disk
- Adapter: `WindowsDiskCollector.collect()` uses PowerShell `Get-Counter` for `\PhysicalDisk(_Total)\Disk Read Bytes/sec`, `Disk Write Bytes/sec`, `% Idle Time`.
- Supported metrics: `disk_read_bytes_per_s` (OK/ERROR), `disk_write_bytes_per_s` (OK/ERROR), `disk_util_pct` (OK derived / UNAVAILABLE on counter failure).
- Read/write separation: collected/reported as distinct fields (not combined).
- Utilization semantics: derived from `% Idle Time` as `100-idle`, clamped 0-100, and marked `source=PhysicalDisk_%IdleTime_derived;not_saturation;may_be_imprecise`. Throughput is **not** interpreted as saturation.
- Missing/malformed counter: returns `ERROR` for throughput and `UNAVAILABLE` for util with reason (no zero).

## GPU
- Adapter: `WindowsGpuCollector` detects `nvidia-smi` via `shutil.which`.
- If unavailable: returns `UNAVAILABLE` (`nvidia_smi_not_found`) for util/memory metrics with no zero coercion. Detection evidence is represented by reason.
- If available: queries `utilization.gpu,utilization.memory,memory.used,memory.total` (`--format=csv,noheader,nounits`); parses MiB to bytes for memory totals/used.
- Malformed output/timeout/nonzero exit: `ERROR` with reason.
- No CUDA/driver/package/GPU utility installation attempted. Intel iGPU not treated as NVIDIA-equivalent metrics.
