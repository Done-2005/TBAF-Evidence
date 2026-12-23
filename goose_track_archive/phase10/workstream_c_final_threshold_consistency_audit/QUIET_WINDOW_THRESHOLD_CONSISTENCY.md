# Quiet-Window Threshold Consistency

## Proposed values under audit
- Missing/error <=1.0% (18/1800). Consecutive missing <=3. Timing gaps > approved max_tick_delta_s <=0.5% (9). No gap >5s.
- Calibration validity required. Sustained resource thresholds (CPU/memory/disk/GPU) use consecutive OK samples.
- Evaluator: missing or tick-bad resets sustained counter (`run=0`).

## Consistency finding: **PARTIALLY INCOMPATIBLE**

### A. Can a quiet window pass while evaluator repeatedly resets?
**YES, under current proposal.** Example: 9 timing-gap samples (0.5%) spread every ~200 samples, each with abs_tick_delta_s > approved max_tick_delta_s, no gap >5s, missing <=1% overall. The quiet-window capture would PASS proposed limits. But `sustained_above_threshold` would reset `run` at every such sample, breaking any 30-consecutive-sample sustained CPU breach window and also making "sustained quiet" claims unreliable.

Similarly 3 consecutive missing samples are allowed by proposal but would reset evaluator counter.

### B. Missing/error percentage vs evaluator reset
- Evaluator resets on every missing sample. Percentage limit (1%) does not protect consecutive-run detection.
- Consecutive missing <=3 limits blind spots but still guarantees resets.

### C. Timing-gap vs missing distinction
- Evaluator treats tick-bad (`abs(actual-sched)>max_tick_delta_s`) the same as missing for counter reset (`run=0`).
- Proposal separates "timing gap" and "missing telemetry" for counting — good for diagnostics, but both are evaluator-reset events. Policy must state this.

### D. "No gap >5s" ambiguity
- If "gap" means abs_tick_delta_s >5s: that is an extreme scheduling error; already a reset event; redundant but harmful if interpreted as only limit.
- If "gap" means >5s between actual sample timestamps: evaluator does not measure inter-sample intervals; large inter-sample gaps would likely also appear as scheduled-vs-actual errors for later samples depending on scheduling model. Ambiguous.

### E. Resource sustained thresholds
- Proposed "sustained 30 consecutive OK samples" is compatible with evaluator's consecutive-sample concept, but evaluator's counter is over all samples in scheduled order and resets on missing/tick-bad regardless of resource metric being evaluated.
- Resource-threshold evaluation should use the same reset semantics (non-OK/tick-bad breaks consecutive window) — proposal states this partly; make explicit.

## Recommended clear policy (smallest defensible correction)
1. **Classify evaluator-reset events:** `missing==true` OR `abs_tick_delta_s > approved_max_tick_delta_s` OR required clock timestamp missing => evaluator-reset event.
2. **Quiet-window PASS for evaluator use:** 0 evaluator-reset events in the evaluated window (preferred), OR at minimum 0 missing clock timestamps and 0 tick-delta exceedances beyond approved max_tick_delta_s. Percentage tolerance may be used only for non-evaluator diagnostic captures, explicitly labeled NOT EVALUATOR-ELIGIBLE.
3. **If tolerance retained:** mark window `INCONCLUSIVE_FOR_SUSTAINED_EVALUATION` when any evaluator-reset event occurs; do not claim sustained-breach detection validity.
4. **No gap >5s:** define as `abs_tick_delta_s > 5.0s` or missing interval >5s in actual timestamps; either case => INVALIDATED.
5. **Separate counters:** report missing telemetry, collector errors, timing-gap resets, and resource breaches separately; all evaluator-reset events feed one reset counter.
6. **Calibration prerequisite:** quiet window invalid/inconclusive when calibration is not PASS under approved criteria.

## Status
Quiet-window missing/gap tolerance as written is not compatible with evaluator sustained-counter semantics. Correction requires protocol-owner decision.
