# CPU / Memory Collector Report

## CPU
- Adapter: `WindowsCpuCollector.collect_total_pct()` (stateful, `GetSystemTimes` delta).
- Semantics: first sample initializes baseline and returns `UNAVAILABLE` with reason `initializing_first_sample_delta_required` (correct delta initialization; no fake zero). Subsequent samples compute busy/total delta: `( (kernel_d + user_d) - idle_d ) / (kernel_d + user_d) * 100`, clamped 0-100.
- Units: percent (`pct`).
- Process CPU: explicit `UNAVAILABLE` (`process_cpu_requires_stateful_delta_sampler`) unless a stateful sampler is wired in future authorized capture integration. No unreliable instantaneous value fabricated.
- Errors: exceptions captured as `ERROR` with reason; no zero coercion.

## Memory
- Adapter: `WindowsMemoryCollector.collect()` uses `GlobalMemoryStatusEx`.
- Metrics/units (explicit bytes/pct): `memory_total_bytes` (bytes), `memory_available_bytes` (bytes), `memory_used_bytes` (bytes), `memory_used_pct` (pct).
- Process memory: `collect_process_memory_bytes(pid)` uses `OpenProcess` + `GetProcessMemoryInfo` working set bytes. Access denied/unavailable returns `UNAVAILABLE` with PID context; failures return `ERROR`.
- No non-OK coercion to zero.
