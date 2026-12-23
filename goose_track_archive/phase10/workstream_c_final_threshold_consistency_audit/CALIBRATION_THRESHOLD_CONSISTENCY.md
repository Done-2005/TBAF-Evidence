# Calibration Threshold Consistency

## Proposed values under audit
- p95 absolute tick jitter <= 100 ms (proposed).
- Max absolute tick jitter <= 250 ms (proposed).
- Evaluator default `max_tick_delta_s = 0.1s = 100 ms` (code default, NOT approved).
- Quiet-window timing-gap limits: timing gaps > approved max_tick_delta_s <=0.5% (9 samples/30min) and no gap >5s (proposed).

## Compatibility finding: **INCOMPATIBLE / AMBIGUOUS AS WRITTEN**

### 1. Calibration jitter vs evaluator tolerance
- Evaluator uses `abs(actual-sched) <= max_tick_delta_s` (100ms default). Any sample >100ms resets sustained counter.
- Proposed calibration allows `max abs tick_delta_s <= 250ms`. A 250ms sample would **fail** evaluator tick_ok under 100ms default (and would reset counter). Therefore "max abs 250ms" is incompatible with default 0.1s.
- Proposed calibration allows `p95 abs <= 100ms`. This means up to 5% of samples may exceed 100ms. Under 0.1s evaluator default, those samples reset the counter; frequent resets can prevent sustained-breach detection. Also calibration "PASS" could coexist with evaluator-unusable jitter.

### 2. Quantity name alignment
- "Tick jitter / tick_delta_s = actual_t_s - scheduled_t_s" in proposals is the **same quantity** as evaluator's `abs(actual-sched)` check. This is conceptually aligned.
- It is **not** inter-sample interval deviation. The refined proposal should state this explicitly (it mostly does) and avoid "gap" language that could be read as inter-sample interval.

### 3. Quiet-window timing-gap limit vs evaluator
- QW proposal allows timing-gap samples (abs tick_delta_s > approved max_tick_delta_s) <=0.5% (9/1800) and no gap >5s. Each such sample resets evaluator counter. A quiet window could pass QW capture policy while containing 9 evaluator-resetting samples distributed through the window, making sustained-above-threshold detection unreliable/impossible depending on placement.
- "No gap >5s" is ambiguous: gap in scheduled-vs-actual error (5s late) is catastrophic and also an evaluator reset; if interpreted as missing wall-clock interval, evaluator has no such concept.

## Smallest defensible correction (recommended)
1. **Define one canonical term:** `tick_delta_s = actual_t_s - scheduled_t_s`; `abs_tick_delta_s = abs(tick_delta_s)`; this is per-sample scheduling error (same quantity used by `run002_drift.sustained_above_threshold`).
2. **Compatibility rule:** approved calibration max abs_tick_delta_s MUST be <= approved `max_tick_delta_s` binding used by evaluator; p95 should be strictly below it (recommended p95 <= 50ms if binding is 100ms) to avoid frequent resets.
3. **Reconcile numeric proposals (protocol-owner decision required):**
   - Option A (compatible with current code default 0.1s): set calibration `max abs_tick_delta_s <= 0.100s` and `p95 abs_tick_delta_s <= 0.050s` (or <=0.100s with 0-gap expectation). This is operationally conservative; may be hard on Windows.
   - Option B (relax evaluator binding): protocol owner may approve `max_tick_delta_s` = 0.250s (or other) for evaluator/config binding, then calibration max <= that binding and p95 <= 0.100s. **But this requires an explicit approved config/binding and must not silently change code default.**
4. **Do not silently change evaluator/default.** Any non-0.1s binding must be an explicit approved prelaunch parameter.
5. **Quiet-window timing-gap samples:** for a window used as evaluator input, any sample with `abs_tick_delta_s > approved max_tick_delta_s` or `missing==true` resets counter. Therefore PASS policy should require 0 such samples in evaluator-critical windows, or treat >0 as BLOCKED/INCONCLUSIVE for sustained-threshold evaluation (not PASS). If a small tolerance is desired, it must be justified against evaluator reset semantics.

## Status
Threshold values remain PROTOCOL_OWNER_DECISION_REQUIRED. No empirical evidence supports either 100/250ms or 100ms-default compatibility on this machine.
