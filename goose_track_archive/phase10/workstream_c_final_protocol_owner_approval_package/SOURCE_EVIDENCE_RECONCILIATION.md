# Source Evidence Reconciliation

## Sources (both verified, unchanged)
- `workstream_c_protocol_owner_decisions_refined/` — manifest SHA-256 `bfc7a70a23f2f38905295b89dee24514fbb457df190eaf72b66e2e671ad1d8bd` (8 entries, bad=0). Preserved unchanged.
- `workstream_c_final_threshold_consistency_audit/` — manifest SHA-256 `24b3a87fa83ef77918c818ebb54dfc99efbda43d5492b8251009c03a78200827` (5 entries, bad=0). Preserved unchanged.

## Reconciliation
| Topic | Refined proposal | Audit finding | Final consolidated recommendation |
|---|---|---|---|
| Tick delta meaning | tick_delta_s = actual-scheduled (scheduling error) | Confirmed by code: `abs(actual-sched) <= max_tick_delta_s`; not inter-sample interval | Adopted; explicit distinction recorded |
| CAL max/p95 tick jitter | max <=250ms, p95 <=100ms | INCOMPATIBLE with 0.1s evaluator default; 250ms would reset; p95-at-limit allows resets | max <= approved evaluator max_tick_delta_s binding; if 0.100s then max<=100ms, p95<=50ms; no silent default inheritance |
| CAL missing/timing-gap | 0 missing clock timestamps; <=1 timing-gap/run if <=2x approved | 0 missing ok; timing-gap tolerance risky for evaluator compatibility | 0 missing clock timestamps; 0 samples exceeding approved max_tick_delta_s for PASS |
| QW missing/gap tolerance | missing/ERROR <=1%, consecutive <=3, timing gaps <=0.5%, no gap >5s | INCOMPATIBLE with evaluator reset semantics; can PASS while evaluator resets repeatedly | Evaluator-eligible PASS requires 0 evaluator-reset events; any reset => INCONCLUSIVE_FOR_SUSTAINED_EVALUATION; gap>5s INVALIDATED |
| QW disk/GPU semantics | separated; UNAVAILABLE not zero | Consistent | Adopted as hard rule |
| OD-05 | UNSET | UNSET | UNSET / MEASUREMENT_REQUIRED |
| Evaluator code | N/A | checks scheduling error, not interval deviation; missing/tick-bad reset counter | No code change; binding must be explicitly approved |

## No-conflict statements
- Audit corrections are accepted as recommended protocol-owner position for this package (not as approved protocol facts).
- No source package was modified.
- Where audit tightened refined proposal, the tighter/corrected rule is carried forward.
