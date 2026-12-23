# Final Protocol-Owner Decision Recommendations

## Decision table

| Decision ID | Existing proposal | Consistency finding | Recommended final value/policy | Protocol-owner approval required | Empirical measurement required | Downstream dependency |
|---|---|---|---|---|---|---|
| DEC-CAL-001 | 3 runs x 120 samples @1s | Consistent | Approve as proposed (3x120@1s; 2x60 only REDUCED_CONFIDENCE/INCONCLUSIVE) | Yes | No | Calibration capture record |
| DEC-CAL-002 | 1.0s interval, 120s/run | Consistent | Approve as proposed | Yes | No | Monitoring config, QW alignment |
| DEC-CAL-003 | resolution <=1ms; cross-check 0.5% or 250ms over 60s | Ambiguous ("or" / max-vs-min) | Approve resolution target <=1ms; define cross-check as `error_s <= max(0.005*delta_ref, 0.250s)` over 60s nominal (explicit). Owner confirms interpretation | Yes | No (clock info observable at capture) | Calibration record |
| DEC-CAL-004 | per-sample jitter stats; per-run primary aggregation | Consistent after refinement | Approve as refined: per-run primary; pooled visibility only; percentiles linear interpolation over non-missing | Yes | No | Calibration record schema/impl |
| DEC-CAL-005 | overhead p95 <=200ms, max <=500ms | Not empirically justified | Approve as provisional operational limit OR mark MEASUREMENT_REQUIRED; if first capture exceeds, require lighter collector | Yes | Recommended (first calibration run provides evidence) | Collector implementation choice |
| DEC-CAL-006 | 0 missing clock timestamps; <=1 timing-gap/run if <=2x approved max_tick_delta_s | Depends on CAL-007 binding | Approve 0 missing clock timestamps. Timing-gap tolerance: 0 samples exceeding approved max_tick_delta_s for PASS (recommended for evaluator compatibility); any exceedance => FAIL/INCONCLUSIVE unless owner approves explicit tolerance | Yes | No | Calibration validity |
| DEC-CAL-007 | p95 abs <=100ms, max abs <=250ms; PASS/FAIL/INCONCLUSIVE | **Incompatible with evaluator default 0.1s** (250ms max and p95-at-limit allow resets) | Smallest correction: `max abs_tick_delta_s <= approved max_tick_delta_s binding` and `p95 abs_tick_delta_s <= 0.050s` (if binding 0.100s). If owner binds 0.100s: max<=100ms, p95<=50ms. If owner binds different value: calibration max<=binding. Do NOT inherit 0.1s default silently; do NOT approve 250ms max while evaluator binding is 100ms | Yes | Recommended (confirm achievable on target) | Evaluator binding, QW validity, OD-05 preflight |
| DEC-CAL-008 | invalidation conditions | Consistent | Approve as proposed | Yes | No | Calibration record status |
| DEC-QW-001 | 10 min baseline | Consistent | Approve as proposed | Yes | No | QW capture |
| DEC-QW-002 | 30 min min / 60 min preferred | Consistent | Approve as proposed | Yes | No | QW capture |
| DEC-QW-003 | 1.0s monotonic interval | Consistent | Approve as proposed | Yes | No | Monitoring config |
| DEC-QW-004 | required metrics; OK/UNAVAILABLE/ERROR; GPU/disk-util conditional; no silent zero | Consistent | Approve as proposed (design rule) | Yes | No | Collector/schema implementation |
| DEC-QW-005 | 30s process snapshots; excluded classes; limitation noted | Consistent with limitation | Approve as proposed; retain "no proof of absence between snapshots" limitation | Yes | No | Process snapshot artifact |
| DEC-QW-006 | missing/ERROR <=1.0%, consecutive <=3, timing gaps <=0.5%, no gap >5s | **Incompatible with evaluator reset semantics** | For evaluator-eligible PASS: 0 missing clock timestamps, 0 evaluator-reset events (missing or abs_tick_delta_s > approved max_tick_delta_s), 0 gaps >5s. If any reset event occurs => INCONCLUSIVE_FOR_SUSTAINED_EVALUATION (not PASS). Diagnostic-only tolerance may be recorded separately but not used for evaluator eligibility | Yes | No | QW validity, drift evaluation |
| DEC-QW-007 | CPU/memory/disk/GPU provisional thresholds | Not empirically justified; internally definable | Approve as provisional operational rules only with explicit "PROVISIONAL" label; require measurement review after first authorized capture. Keep UNAVAILABLE!=breach!=zero rule as hard rule | Yes | Recommended (first quiet-window capture) | QW invalidation |
| DEC-QW-008 | PASS/INVALIDATED/BLOCKED-INCONCLUSIVE completeness | Consistent after correction | Approve as proposed with CAL-006/QW-006 evaluator-reset rule incorporated | Yes | No | QW record |
| DEC-OD05-001 | probe_interval_n unset | Consistent | Keep UNSET | Yes (later) | Yes | Prelaunch config/binding |
| DEC-OD05-002 | r_max unset | Consistent | Keep UNSET | Yes (later) | Yes | Prelaunch config/binding |
| DEC-OD05-003 | wall_time_cap_s unset | Consistent | Keep UNSET | Yes (later) | Yes | Prelaunch config/binding |

## A. Design decisions suitable for approval now
DEC-CAL-001, DEC-CAL-002, DEC-CAL-003 (with explicit formula), DEC-CAL-004, DEC-CAL-008, DEC-QW-001, DEC-QW-002, DEC-QW-003, DEC-QW-004, DEC-QW-005, DEC-QW-008 (with evaluator-reset rule), OD-05 derivation workflow.

## B. Numerical thresholds suitable for approval as operational rules (explicitly provisional/operational)
DEC-CAL-005 overhead 200/500ms (provisional), DEC-CAL-007 tick jitter max<=100ms/p95<=50ms IF owner also binds max_tick_delta_s=100ms (operational, measurement-confirm later), DEC-QW-007 resource thresholds (provisional operational), DEC-QW-006 reset-event tolerance = 0 for evaluator-eligible PASS.

## C. Decisions that must remain unresolved until measurements exist
DEC-OD05-001 probe_interval_n, DEC-OD05-002 r_max, DEC-OD05-003 wall_time_cap_s. Also final confirmation that CAL-005/CAL-007/QW-007 numeric limits are achievable on target requires first authorized calibration/quiet-window capture.

## Key corrections
- Replace "max abs tick jitter <=250ms" with "max abs tick_delta_s <= approved max_tick_delta_s binding" (recommended 100ms if binding remains 0.1s); p95 <=50ms recommended.
- Replace QW timing-gap/missing tolerance for evaluator-eligible PASS with "0 evaluator-reset events" (missing or tick-delta exceedance). Keep diagnostic counts.
- Define "gap >5s" as abs_tick_delta_s >5s (scheduling error) or missing actual interval >5s; either INVALIDATED.
- Do not silently change `run002_drift.py` default or code.
