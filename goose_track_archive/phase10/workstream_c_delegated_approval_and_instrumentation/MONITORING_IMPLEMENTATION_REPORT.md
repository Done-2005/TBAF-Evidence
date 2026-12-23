# Monitoring Implementation Report

## Scope
Bounded source implementation only (synthetic-test validated). No live capture.

## Implemented
- `run002_monitoring.py` provides:
  - Monotonic scheduled/actual timestamp capture fields (`scheduled_t_s`, `actual_t_s`/`actual_start_t_s`, `actual_end_t_s`, monotonic/perf start-end, UTC audit timestamp).
  - Per-sample scheduling error: `tick_delta_s = actual_t_s - scheduled_t_s`; `abs_tick_delta_s`.
  - Overhead: `overhead_s = actual_end_t_s - actual_start_t_s`.
  - CPU/memory/disk read bytes/s/disk write bytes/s/disk util%/GPU util%/GPU memory util%/process count collectors as pluggable callables.
  - Explicit status model `OK|UNAVAILABLE|ERROR`; unavailable/error values remain `null` (never coerced to zero).
  - Evaluator-compatible mapping via `sample_to_drift_input()` preserving exact evaluator field names/meaning.
  - Evaluator-reset event flag: missing or `abs_tick_delta_s > 0.100s` (approved binding).
  - Raw JSONL evidence writer (`write_jsonl`), summary JSON writer (`write_json`), SHA-256 manifest writer (`write_manifest`).
  - Process snapshot record helper including documented 30s-snapshot limitation.
  - Quiet-window classifier enforcing DEC-QW-006: zero evaluator-reset events required for evaluator-eligible PASS; any reset => `INCONCLUSIVE_FOR_SUSTAINED_EVALUATION`; gap >5s by abs tick delta => `INVALIDATED`.
  - Default-deny live execution guard (`assert_no_live_execution`).

## Evaluator compatibility (critical)
- Existing evaluator (`run002_drift.sustained_above_threshold`) was **not modified**.
- Evaluator checks per-sample scheduling error `abs(actual_t_s - scheduled_t_s) <= max_tick_delta_s` and resets on missing/tick-bad samples. Monitoring generates matching fields.
- Distinction preserved: scheduling error != consecutive-sample interval; missing sample and evaluator reset tracked separately.

## Limitations
- Collectors are interfaces/placeholders for real OS collectors; no live OS sampling performed.
- No background scheduler/thread/daemon was started.
- No Windows-specific live counter integration executed (kept testable/pure via injected collectors).
- Resource-threshold evaluation engine beyond sample/evidence primitives is minimal; quiet-window PASS/INCONCLUSIVE/INVALIDATED rules for evaluator-reset events are implemented, but full sustained-resource policy evaluation against real streams requires authorized live capture + integration.
