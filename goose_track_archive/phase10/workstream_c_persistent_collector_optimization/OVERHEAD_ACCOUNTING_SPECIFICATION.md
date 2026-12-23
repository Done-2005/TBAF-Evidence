# Overhead Accounting Specification

## Metrics (reported separately)
1. **Per-collector invocation duration**: `per_collector_overhead[collector].duration_ms` (cpu/memory/disk worker/gpu worker).
2. **Per-sample monitoring overhead**: `overhead_s = actual_end_t_s - actual_start_t_s` and `sample_collection_duration_ms`.
3. **Background worker overhead**: worker health `last_duration_ms` / worker status; worker runtime is not attributed to sample CPU unless measured.
4. **Process snapshot overhead**: snapshot `collection_duration_ms` (30s cadence only), separate from 1s sample overhead.
5. **GPU collection overhead**: `gpu_worker.duration_ms` / worker health.
6. **Scheduling lateness**: `schedule_lateness_s = actual_t_s - scheduled_t_s`; `abs_schedule_error_s`; evaluator scheduling error remains `abs_tick_delta_s`.

## Rules
- Do not claim calibration p95/p99 from single-shot or synthetic timings.
- Do not claim calibration success from synthetic tests.
- Proposed calibration requirements remain unchanged: p95 abs scheduling error <=50ms; max abs scheduling error <=100ms; sampling overhead p95 <=200ms; sampling overhead max <=500ms.

## Evidence fields
Raw JSONL records carry scheduling/overhead/collector status fields; summary aggregates tick/overhead stats (descriptive only).
