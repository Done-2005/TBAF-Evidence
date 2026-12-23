# Scheduler Integration Report

## Implementation (`run002_collector_coordinator.py`)
- 1s monotonic schedule preserved (`run_coordinated_schedule` uses injected monotonic clock/sleep).
- In-process CPU/memory collectors invoked as fast callables.
- Disk/GPU use persistent worker interfaces; stale outputs are marked UNAVAILABLE with stale reason and not reused as fresh OK measurements.
- Process snapshot worker invoked only on 30-sample cadence.
- Slow optional collectors do not silently block schedule: duration/lateness/staleness recorded per sample; missing/stale/error status explicit.
- Scheduled sample is preserved; no missing->zero coercion.
- Distinguishes scheduling error (`abs(actual_t_s-scheduled_t_s)`) from consecutive-sample interval (not used).
- Emits evaluator-compatible fields (`scheduled_t_s`,`actual_t_s`,`normalized_cpu_pct`,`missing`) and preserves evaluator reset semantics/binding (`max_tick_delta_s=0.100s`).

## Validation
- Synthetic/mock tests only; no live periodic monitoring, no real persistent workers started.
