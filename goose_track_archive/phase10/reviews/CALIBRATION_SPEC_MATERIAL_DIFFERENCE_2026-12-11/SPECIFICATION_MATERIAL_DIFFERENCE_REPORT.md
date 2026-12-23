# Specification Material Difference Report

**Verdict:** `MATERIAL_DIFFERENCES_ESTABLISHED`  
**Date:** 2026-12-11  
**Scope:** Read-only comparison only. No canonical selection, no spec rewrite, no manifest/record/lock modification, no calibration/QW/OD-05/benchmarking/RUN_002/pilot/training/inference, no authorization/phase change.

## 1. Integrity verification (STOP condition not triggered)

| Spec | Path | Expected SHA-256 | Actual SHA-256 | Match | Bytes | mtime (UTC) | ctime (UTC) |
|---|---|---|---|---:|---:|---|---|
| A (earlier) | `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_calibration_decision_package/BOUNDED_CALIBRATION_EXECUTION_SPECIFICATION.md` | `7834c1bd34aaab012eb565f2cbdf844ab528bd71fa8078fe446b11fe4d187cbe` | `7834c1bd34aaab012eb565f2cbdf844ab528bd71fa8078fe446b11fe4d187cbe` | YES | 7053 | 2026-12-11T01:21:55.814916Z | 2026-12-11T01:21:55.814916Z |
| B (later reconciliation draft) | `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_technical_decision_reconciliation/BOUNDED_CALIBRATION_EXECUTION_SPEC_DRAFT.md` | `4561a3edfe2b37f3e5bc7482f870f4b518cced7d20944fa36dc3378fd653f570` | `4561a3edfe2b37f3e5bc7482f870f4b518cced7d20944fa36dc3378fd653f570` | YES | 16259 | 2026-12-11T01:43:02.074647Z | 2026-12-11T01:43:02.073663Z |

Both hashes match. Files are different (name/size/hash/content).

## 2. Detailed content comparison (section-by-section)

See `SPECIFICATION_DIFFERENCE_MATRIX.json` (15 required areas). Summary:

| # | Area | Impact | Key difference (evidence) |
|---:|---|---|---|
| 1 | Purpose and scope | DOCUMENTATION_ONLY | Both bounded calibration-only; prohibit QW/OD-05/RUN_002/benchmark/optimization/training/inference and deny approval/authorization. B adds explicit "not protocol amendment" / reconciliation framing. (A sec 0/15/16; B sec 1/12/16) |
| 2 | Calibration objectives | DOCUMENTATION_ONLY | B makes objectives explicit (PDH/NVML/clock/gap/missing-sample/overhead/valid-invalid-inconclusive criteria, no causal drift truth-claim). A implies similar objectives. (A sec 0/2; B sec 1) |
| 3 | Experimental design | CALIBRATION_SCOPE_IMPACT | A: 10-min active window, min 180 samples @1s, no run structure. B: Standard 3 runs x 120 samples x 1.0s = 360 samples; 4th only if CAL-008 invalidated with cause; reduced-confidence 2x60 only with owner pre-approval, never PASS/never authorizes launch. (A sec 3/13; B sec 3) |
| 4 | Sampling and measurement procedures | CALIBRATION_SCOPE_IMPACT | A allows optional 0.5s stress probe (60 samples) if overhead within budget and owner-approved; process snapshots every 30s/start/end (>=20 for 10 min). B fixes 1.0s ticks, no 0.5s probe; requires per-tick monotonic timestamps/per-sample records for all series; process snapshots start/end/every 30s (>=5/run, >=15/standard). (A sec 3/9; B sec 3/4/6/7/8) |
| 5 | Statistical assumptions | STATISTICAL_METHOD_IMPACT | A: no pass/fail thresholds self-approved. B: 3x120 is minimum evidence (not formal power claim); 2x60 reduced confidence never PASS; confidence class required; only standard non-invalidated run may support launch-governance claims (still needs formal approvals). (A sec 4/16; B sec 3/10/14) |
| 6 | Estimators and variance calculations | STATISTICAL_METHOD_IMPACT | A: median/p95/max jitter; p95/max overhead; counts/rates. B: min/max/mean/median/p95/stddev for tick deltas and per-collector duration/overhead where applicable; missing/timeout/gap/invalidation/restart counts. (A sec 4/10/12; B sec 6/7/10/14) |
| 7 | Acceptance thresholds and stopping conditions | STATISTICAL_METHOD_IMPACT | A: >5 consecutive or >10% missing invalidates; gap >2s or negative delta after monotonic check = clock anomaly; timeout/hang beyond bounded limit => stop; no numeric overhead pass threshold beyond 50ms/200ms rule. B: 0 missing clock timestamps; 0 negative deltas; gap if abs(tick_delta_s-1.0)>0.100s; <=1 gap/run only if abs<=0.250s and cause recorded; 0 consecutive missing; max 1 timeout/restart per collector per run; overhead p95<=200ms max<=500ms per collector per tick; explicit CAL-001..008 invalidation rules. (A sec 4/5/10/14; B sec 5/9/11/13/14) |
| 8 | Resource and runtime limits | IMPLEMENTATION_IMPACT | A: 10-min active sampling window; <=30 min attended; >=180 samples; evidence output <=500 MB; CPU<=85% sustained; working set<=1.5 GB. B: 10 min/run, <=45 min total; max 3 standard + 1 invalidated replacement = 4; 360 valid + up to 120 invalidated; payload <=256 MB total / <=64 MB per run / single raw log <=16 MB; disk free >=10 GB before and >=5 GB remaining; GPU sustained >=95% for >60s or unsafe temp/throttle => INVALID/ABORT. (A sec 13; B sec 11) |
| 9 | Instrumentation and telemetry | IMPLEMENTATION_IMPACT | B requires explicit schema fields (perf_counter_ns, expected_tick_index, tick_delta_s, per-collector per-tick duration, derived busy pct, availability/absence fields, power/clocks/pstate where available, run_id/host_id/platform). A is less prescriptive. (A sec 2/6-12; B sec 6-8/10) |
| 10 | Quiet-window requirements | NO_MATERIAL_IMPACT | Both prohibit QW; require boundary/report statement. (A sec 12/14/15; B sec 1/12/16) |
| 11 | OD-05 requirements | NO_MATERIAL_IMPACT | Both prohibit OD-05 measurement/derivation. (A sec 12/15; B sec 1/12/16) |
| 12 | Safety and failure handling | STATISTICAL_METHOD_IMPACT | A: overhead <=5% of 1s (50ms) and <=200ms absolute per cycle; overage => INVALID; timeout/hang beyond bounded limit => stop; no rerun without owner review. B: overhead p95<=200ms max<=500ms per collector per tick; 1 timeout/restart max per collector per run, restart only once with cause; 0 consecutive missing; >1 timeout/restart => INVALID_ABORTED; preserve partial raw artifacts and mark INVALID_*/ABORTED. (A sec 5/10/11; B sec 7/9/11/13/14) |
| 13 | Data and artifact requirements | IMPLEMENTATION_IMPACT | B mandates per-series raw logs (clock/CPU/memory/disk/GPU/process snapshots), overhead log, raw-vs-summary consistency check output, stop-condition log, CAL-001..008 per-item pass/fail/invalid + confidence class in summary, explicit schema. A requires raw logs/manifest/summary/failure log/SHA-256 but less prescriptive. (A sec 12; B sec 6/10/14) |
| 14 | Reporting and reproducibility | DOCUMENTATION_ONLY | Both require hashes/manifest/immutability. B adds raw-vs-summary consistency check, confidence class, explicit unresolved blockers list in report. (A sec 12; B sec 10/16) |
| 15 | Approval and authorization requirements | EXECUTION_AUTHORIZATION_IMPACT | Both deny execution authorization now. B adds explicit blocking gates: CAL-SPEC approval by hash/version, runtime freeze/accepted-risk decision, resource/budget approval, final prelaunch bindings/scope-limited calibration authorization, corpus freeze/change-control owner + legal clearance, bounded live calibration authorization; plus post-approval execution boundary. A requires spec+CAL-001..008 approval and explicit live-calibration authorization but is less enumerated. (A sec 1/14/16; B sec 0/12/15/16) |

## 3. Scientific impact assessment

See `SCIENTIFIC_IMPACT_ASSESSMENT.json`. Substantive impacts:

- **CALIBRATION_SCOPE_IMPACT (material):** D-001 run structure/evidence volume (3x120/360 standard + 2x60 reduced-confidence vs 180 samples/10-min window); D-002 sampling procedures (optional 0.5s probe removed/added depending on direction; per-run/process snapshot and raw per-series requirements differ).
- **STATISTICAL_METHOD_IMPACT (material):** D-003 confidence/interpretation rules; D-004 required estimators/summaries; D-005 missing/gap/clock thresholds (can classify same raw run differently); D-006 overhead/failure/restart handling.
- **IMPLEMENTATION_IMPACT (material):** D-007 resource/runtime/storage/disk-free/GPU-util abort limits; D-008 instrumentation schema and artifact set.
- **EXECUTION_AUTHORIZATION_IMPACT (material):** D-009 explicit approval gates/bindings (spec hash approval, budget, prelaunch bindings, corpus freeze/change-control owner + legal clearance, post-approval boundary).
- **DOCUMENTATION_ONLY:** D-010 prohibitions equivalent; D-011 framing/provenance wording.
- **NO_MATERIAL_IMPACT:** quiet-window and OD-05 prohibitions equivalent.

**Potential to change outcomes / invalidate comparison:** YES. D-005/D-006 can classify the same observed run differently (e.g., one missing timestamp invalid under B but not necessarily under A's >10% rule; 1.5s gap invalid under B's 0.100/0.250s rule but not under A's >2s anomaly rule; restart allowed once under B but not described under A). D-001/D-003 means evidence sufficient under A may be insufficient under B. D-008 means A-compliant artifacts may be incomplete for B.

## 4. Dependency analysis

See `DOWNSTREAM_DEPENDENCY_MAP.json`.

**Explicit hash references (A):** `workstream_c_calibration_decision_package/IMPLEMENTATION_MANIFEST.sha256` (7834...).
**Explicit hash references (B):** `workstream_c_technical_decision_reconciliation/IMPLEMENTATION_MANIFEST.sha256` (4561...), `workstream_c_formal_approval/SPEC_RUNTIME_BUDGET_BINDING_DECISIONS.json` (4561...), `workstream_c_formal_approval/BOUNDED_CALIBRATION_AUTHORIZATION_TEMPLATE.json` (4561...).

**Filename-only / indirect (A, historical):** calibration decision package `AUTHORIZATION_DECISION_RECORD.json`, `NEXT_STAGE_RECOMMENDATION.md`; precalibration blocker closure `FINAL_PRELAUNCH_BINDING_REGISTER.json`, `NEXT_ACTIONS.md`; project owner decision review `CONSOLIDATED_OWNER_DECISION_MATRIX.json`.

**Filename-only / indirect (B, current pending records):** `workstream_c_formal_approval/CAL001_CAL008_FORMAL_DECISION_RECORDS.json` (path refs, no hash), `workstream_c_final_decision_review/FINAL_TECHNICAL_DECISION_REVIEW.md`, `REMAINING_APPROVALS_AND_BLOCKERS.md` (generic), `FORMAL_APPROVAL_PACKAGE.json` (indirect).

**Missing bindings (current controlling lock):** `workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json` and `SOURCE_TRACEABILITY.json` contain no calibration spec filename/hash.

**Historical vs current:** A references are mostly in earlier/historical packages. B references appear in current formal-approval/final-decision artifacts (all pending/not approved/not authorized). Neither is bound by controlling C-R3.9 lock.

## 5. Decision support (no recommendation)

See `CANONICAL_SELECTION_OPTIONS.md` for full A/B/C paths.

- **Path A (select Spec A / 7834..., owner-approved):** simpler/older draft, fewer explicit gates/fields; but conflicts with current formal-approval records that reference B and is less explicit on schema/confidence/gates. Requires superseding/rebinding current B-referencing records and material-difference acceptance.
- **Path B (select Spec B / 4561..., owner-approved):** already referenced by current pending formal records and more explicit on run structure/schema/thresholds/gates; but not formally approved, not bound by C-R3.9 lock, and materially stricter/different from A (outcome-comparability risk). Requires owner approval by hash and explicit binding/amendment strategy.
- **Path C (new superseding spec):** cleanest if A/B material differences are unacceptable; requires new hash/manifest, fresh review/approval cycle, and rebinding all downstream references. Highest process cost.

No path is selected. No recommendation made based on recency or reference frequency.

## 6. Decisions still requiring project owner (human) approval

1. **D-A1:** Select canonical calibration-spec candidate (Spec A `7834...`, Spec B `4561...`, or new superseding spec). No assistant selection.
2. **D-A2:** Accept material-difference review and decide whether differences are acceptable for intended bounded calibration governance; if not, require superseding spec.
3. **D-A3:** If selecting existing spec, explicitly approve canonical spec by exact path+SHA-256 (separate from execution authorization).
4. **D-A4:** Approve binding/amendment strategy for downstream records (which historical records remain as-is; which pending records need superseding/addendum; whether/how C-R3.9 lock should bind spec).
5. **D-A5:** Approve whether B's stricter thresholds/run structure/confidence rules are the intended calibration contract (if Path B considered) or whether A's looser draft is intended (if Path A considered) — with explicit acceptance of outcome-comparability implications.
6. **D-B1/C1/C2/EXEC-BOUNDARY:** Per remediation proposal — traceability amendment scope, terminology/state-separation policy, superseding clarification register, and reaffirmation that remediation != execution authorization.
7. **External execution blockers (unchanged):** formal human/protocol approvals, legal/provenance clearance, runtime freeze/accepted-risk, OD-05, instrumentation calibration, quiet window, pilot variance/budget, final bindings, explicit bounded calibration authorization. None granted.

**No remediation or research execution is authorized by this task.**
