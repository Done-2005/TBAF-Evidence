# NVIDIA GPU Handler

`build_windows_handlers()` integrates the existing `WindowsGpuCollector` through the persistent JSONL responder. It uses the existing bounded `nvidia-smi` query and exposes:

- `gpu_util_pct`
- `gpu_memory_util_pct`
- `gpu_memory_used_bytes`
- `gpu_memory_total_bytes`

Missing `nvidia-smi` returns `UNAVAILABLE`; timeout, nonzero exit, malformed output, and invalid values return `ERROR`. Values are never fabricated or coerced to zero. Intel integrated-GPU telemetry is not claimed.

The responder remains default-deny. Real handlers require the explicit `--enable-windows-telemetry` entrypoint option or injected handlers. No live query was run in this task. A separate live smoke test must validate persistent responder execution, child cleanup, and actual NVIDIA output.
