# Tick-Delta Implementation Findings (run002_drift.py)

## Scope
Read-only inspection of `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/run002_drift.py`, function `sustained_above_threshold()` (and `classify_breach_sequence()` for context). No source changes.

## Exact implementation (as read)
- Signature: `sustained_above_threshold(samples, *, threshold, required_consecutive=5, max_tick_delta_s=0.1)`
- Validates: `required_consecutive >= 1`; `threshold` finite; `max_tick_delta_s` finite.
- Orders samples: `ordered = sorted(list(samples), key=lambda r: float(r["scheduled_t_s"]))` (by scheduled time ascending).
- Per sample (in order): requires fields `scheduled_t_s`, `actual_t_s`, `normalized_cpu_pct`; `missing = bool(s.get("missing", False))` (default False if absent); coerces/validates finite floats for sched/actual/cpu.
- Tick check: `tick_ok = (not missing) and (abs(actual - sched) <= max_tick_delta_s)`
- If `not tick_ok`: `run = 0; continue` (resets consecutive counter; does NOT evaluate CPU).
- If `tick_ok` and `cpu > threshold`: `run += 1`; when `run >= required_consecutive` and not yet breached, sets `breached=True`, `first_breach_index = i - required_consecutive + 1`.
- If `tick_ok` and `cpu <= threshold`: `run = 0`.
- Returns `{sustained_breach, required_consecutive, threshold, max_tick_delta_s, first_breach_index}`.

## Findings (precise)

1. **How `scheduled_t_s` is used:** required finite float; used as sort key and as the scheduled/reference timestamp in delta calculation.
2. **How `actual_t_s` is used:** required finite float; used as observed timestamp in delta calculation.
3. **How tick delta is calculated:** `abs(actual - sched) <= max_tick_delta_s` (absolute scheduling error between actual and scheduled timestamp for the same sample). Units are seconds by parameter name/value context but code only requires finite numbers.
4. **What 0.1s default represents:** default `max_tick_delta_s=0.1` is the maximum allowed absolute **scheduled-vs-actual timestamp error** for a sample to be considered tick-ok. It is **not** an inter-sample interval deviation (no consecutive-sample interval is computed). It is **not** CPU threshold.
5. **Missing samples reset counter:** YES. `missing=True` makes `tick_ok` False => `run = 0; continue`.
6. **Delayed samples reset counter:** YES, when delay causes `abs(actual-sched) > max_tick_delta_s` (`tick_ok` False => reset). A delayed sample within tolerance does not reset by itself.
7. **Same timebase/sampling assumptions as proposed monitoring design:** COMPATIBLE IF monitoring provides monotonic seconds for both `scheduled_t_s` and `actual_t_s` (same domain), one record per scheduled tick, with `missing` flag. The evaluator does NOT enforce monotonic clock source; it only sorts and compares numeric values. It assumes one sample per scheduled tick observation and evaluates "consecutive samples in scheduled order" — this matches the proposed 1s scheduled tick design. It does NOT compute inter-sample intervals; therefore interval jitter is only indirectly relevant insofar as it manifests as scheduled-vs-actual error.

## Additional semantics relevant to audit
- A sample can be non-missing but tick-bad (late/early beyond tolerance) and will reset the counter.
- `normalized_cpu_pct` is still required/validated as finite even when missing/tick-bad (code reads/validates before tick_ok branch uses cpu? actually it validates fields/casts cpu before tick_ok; then may continue on tick bad). Missing+tick-bad samples still require cpu field present/finite in current code.
- No max-gap-over-interval rule exists; no percentage missing rule exists; no timestamp-unit enforcement exists.
- `classify_breach_sequence` classifies breach-window patterns only; independent of tick timing.

## Conclusion
The evaluator's `max_tick_delta_s` is **per-sample scheduling error tolerance** (`|actual-scheduled|`), default 0.1s (code default, not approved prelaunch binding). Missing or late/early-beyond-tolerance samples reset the sustained counter.
