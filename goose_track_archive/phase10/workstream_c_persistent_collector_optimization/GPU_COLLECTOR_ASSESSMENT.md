# GPU Collector Assessment

## Smoke diagnostic
- One-shot `nvidia-smi` invocation: ~93.39 ms (single-shot diagnostic, not calibration). Within 200ms single-invocation target but leaves limited budget.

## Decision
- Retain existing nvidia-smi adapter semantics for correctness/availability; add `GpuCollectorWorker` wrapper for bounded/persistent-worker-style coordination and explicit health/timeout/error handling.
- No persistent `nvidia-smi` loop / NVML / driver / CUDA / package install performed (not authorized/available scope).
- GPU remains optional: if unavailable => UNAVAILABLE with reason; if malformed/timeout => ERROR; no fabricated readings; no stale reuse.

## Recommendation
- If future authorized calibration shows GPU overhead pressure, evaluate a persistent nvidia-smi query loop or already-installed supported interface under a separate bounded authorized task.
