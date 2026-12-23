# C-R3.1 Remediation and run_002 Implementation Preparation Report

- Date: 2026-12-06T00:00:00+05:30
- Parent: C-R3 (`C_R3_ACCEPTED_WITH_CONDITIONS`)
- Package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_1/`
- Scope: documentary remediation + static implementation preparation only.

## F-001 OD-05 numeric identity/timing labels
`probe_interval_n`, `r_max`, `wall_time_cap_s` are standardized to **`REQUIRED_AT_FINAL_PRELAUNCH_LOCK`** everywhere in C-R3.1. No numeric values invented. Source inspection: C-R2.2 defines probe/drift/cap semantics but no numeric probe_interval_n/r_max/wall_time_cap_s; COND-03-03/COND-01-03 require non-null frozen values in amended plan lock. Classification: depends on execution environment/preflight and final prelaunch lock (not frozen by accepted protocol, not deterministically derivable from accepted evidence, not pilot-dependent except through normal preflight context). Post-result mutation prohibited.

## F-002 C-R2.2-compliant run_002 implementation (prepared)
New versioned code under `run_002_impl/` (no run_001 overwrite): config validation, stats, drift/breach classification, analysis, report, runner-refusal CLI. Implements/encodes SCHEDULE_A/B, CELL_CLASS_AND_DRIFT_RULE_V1, STATE_DRIFT + mandatory FRESH_PROCESS_WARM fallback, STEADY_STATE_WARM/FRESH_PROCESS_WARM, SECONDARY_CONTEXT_ONLY rule, favorable_ratio direction, warm-only winner family, cold descriptive-only, Holm, per-metric PASS, same-sign both schedules, MME>=1.10 and CI excludes 1.0, breach classification (N/C table), sustained-sample missing-tick rule, explicit REQUIRED_* prelaunch fields, run_001 config rejection. Static synthetic tests passed (no real workloads).

## F-003 run_001 noncompliance labeling
All run_001 reference artifacts marked `NONCOMPLIANT_FOR_RUN_002` and `required_for_execution=false` for run_002 in C-R3.1 inventories. Historical files unchanged.

## F-004 cryptographic binding
`C_R3_1_PLAN_LOCK.json` binds raw-byte SHA-256 for existing OD-05/OD-08/BLK-07/LOCK_CONDITION_CLOSURE, accepted C-R2.2 conditions/binding/manifest/review/readiness, C-R3 lock/review verdict/findings, corpus manifest files, and new C-R3.1 implementation/config/schema/test artifacts. No placeholder represented as verified hash; unresolved runtime/pilot/prelaunch artifacts marked REQUIRED_AT_PRELAUNCH / REQUIRED_FROM_AUTHORIZED_PILOT / PENDING.

## F-005 condition wording
C-R3.1 uses `STRUCTURALLY_PREPARED_PENDING_*` / `DOCUMENTARY_RESOLVED_PENDING_*` wording; does not alter historical C-R3 closure file.

## F-006 authorization status
RUN_002_AUTHORIZATION = NONE
Pilot authorization: NOT_GRANTED.

## F-007/F-008 unresolved execution dependencies (explicit)
Remain unresolved: runtime tool/env hashes, interpreter/package identities, instrumentation validation hash, final numeric prelaunch fields, pilot values/evidence, COND-02-02, AT-15, quiet-window evidence, corpus availability/hashes finalization, prelaunch-generated manifest verification. No plan-lock/execution readiness claimed.

## Static validation
See `RUN002_STATIC_VALIDATION_REPORT.json`.

## Final status
- Finding remediation status: COMPLETE_FOR_DOCUMENTARY_AND_IMPLEMENTATION_PREPARATION_WITH_EXECUTION_BLOCKERS_EXPLICIT
- Implementation preparation status: PREPARED_STATIC_ONLY_NOT_EXECUTION_VALIDATED
- Plan-lock readiness: NOT_READY_FINAL_PRELAUNCH_VALUES_PENDING
- Execution readiness: BLOCKED
- Pilot authorization: NOT_GRANTED
- Run_002 authorization: NONE

RUN_002_AUTHORIZATION = NONE
