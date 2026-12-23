# C-R3.1 Independent Review Report

- Review: `C-R3.1-IR-01`
- Date: 2026-12-06T00:00:00+05:30
- Target: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_1/`
- Author verdict reviewed: `C_R3_1_READY_FOR_INDEPENDENT_REVIEW`
- Review type: independent, read-only documentary/source/static/synthetic-test verification

## Verdict

**C_R3_1_REVISION_REQUIRED**

## Scope and boundary

Inspected the complete C-R3.1 package (including all `run_002_impl/` source/tests, including `__pycache__` files listed in manifest), C-R3 review/package, accepted C-R2.2 amendment/review, and relevant historical manifests. No reviewed package files were modified. No benchmarks/pilot/smoke/training/inference executed. Static tests were rerun only in an isolated temp copy.

## Package integrity / provenance

- C-R3.1 manifest: **35 entries**, self-excluding (`C_R3_1_MANIFEST.sha256` not listed) — verified.
- All 35 listed raw-byte SHA-256 hashes: **verified** (0 bad, 0 missing).
- Unlisted package files: **none**.
- C_R3_1_PLAN_LOCK bound artifacts: **25** entries, all existing-file hashes **verified**.
- Pending/unresolved markers in lock are explicit (`REQUIRED_AT_FINAL_PRELAUNCH_LOCK`, `REQUIRED_AT_PRELAUNCH`, `PENDING_AUTHORIZED_PILOT_EXECUTION`, `PENDING_EXECUTION`) — no fake verified hashes detected.
- Accepted C-R2.2 amendment hash matches bound value: `e12150da095689e63d85126c5b947233bf114a3586e8eeb3d049bec86ee1a60e`.
- Historical manifests verified unchanged: C-R2.2 (17), C-R2.2 independent review (10), Workstream A (11), Workstream B (326), pre-execution locks (6), planning review (5), corpus (19), C-R3 (11), C-R3 independent review (8) — all OK.
- `PILOT_VARIANCE_AND_BUDGET.json` not present in C-R3.1 package.

## C-R3 finding closure verification (F-001..F-008)

| Finding | Author disposition | Review result | Execution blocking? |
|---|---|---|---|
| C-R3-F-001 | REMEDIATED_WITH_CONSISTENT_PENDING_STATUS | Accepted with minor note | Yes (numeric prelaunch values still unresolved) |
| C-R3-F-002 | IMPLEMENTATION_PREPARED_EXECUTION_STILL_BLOCKED | Partially remediated / revision required | Yes |
| C-R3-F-003 | REMEDIATED | Accepted (labeling present; lock-binding gap noted) | Yes |
| C-R3-F-004 | REMEDIATED_FOR_EXISTING_ARTIFACTS | Partially remediated / revision required | Yes |
| C-R3-F-005 | REMEDIATED_IN_NEW_VERSION | Accepted | No |
| C-R3-F-006 | REMEDIATED | Accepted | No |
| C-R3-F-007 | ACKNOWLEDGED_STILL_BLOCKING_EXECUTION | Accepted | Yes |
| C-R3-F-008 | ACKNOWLEDGED_STILL_BLOCKING_EXECUTION | Accepted | Yes |

### F-001 (OD-05 numeric identity fields)
`OD05_NUMERIC_FIELD_RESOLUTION.json` consistently marks `probe_interval_n`, `r_max`, and `wall_time_cap_s` as `REQUIRED_AT_FINAL_PRELAUNCH_LOCK`; states no numeric values invented; explains why not frozen/derivable from accepted evidence and why preflight/final prelaunch lock is required; prohibits post-result mutation. C-R3.1 lock/report/spec use the same label. **Accepted for documentary consistency** (values remain unresolved).

### F-002 (run_002 implementation)
New implementation exists under `run_002_impl/` and is separate from run_001. It encodes several C-R2.2 constants/rules (schedules, warm/cold metric families, favorable ratio direction, breach table, drift fallback shape, runner refusal). But it is **not end-to-end C-R2.2-compliant** as prepared (see findings F-002/F-003/F-004 below): no schedule A/B evaluation pipeline, no Holm family application, no full gate/winner decision, incomplete validation/enforcement.

### F-003 (run_001 exclusion)
Run_001 scripts (`bench_worker.py`, `run_benchmarks.py`, `analyze.py`, `build_report.py`) and selected run_001 tools are marked `NONCOMPLIANT_FOR_RUN_002`, `required_for_execution=false` in C-R3.1 inventories. Historical files unchanged (historical manifests verified). C-R3.1 did not overwrite run_001.

### F-004 (hash binding)
All bound existing hashes verify. Pending values are explicit markers, not fake hashes. **Gap:** lock binds only 25 artifacts (source evidence + 8 impl python files) and omits schemas/spec/inventories/test spec/static validation/readiness/review request/remediation report/finding closure/OD05 resolution/tests and run_001 reference scripts. This contradicts the closure claim that config/schema/test/report files are bound.

### F-005 (closure terminology)
No misleading `CLOSED_BY_PLAN_LOCK` token appears in C-R3.1 package. C-R3.1 uses pending/prepared terminology. Historical C-R3 closure unchanged.

### F-006 (authorization token)
Exact line present: `RUN_002_AUTHORIZATION = NONE` (`C_R3_1_REMEDIATION_REPORT.md`, `RUN002_IMPLEMENTATION_SPEC.md`). Readiness states pilot authorization `NOT_GRANTED` and run_002 authorization `NONE`. Runner refuses `--execute`.

### F-007/F-008 (execution blockers)
Runtime/env/tool/interpreter/package hashes unresolved (`REQUIRED_AT_PRELAUNCH`/`TBD_AT_PRELAUNCH`). Final numeric prelaunch fields unresolved. Pilot/COND-02-02/AT-15/quiet-window/corpus finalization/prelaunch manifest verification unresolved. No blocker promoted to satisfied.

## Implementation review (code)

- `run002_config.py`: validates core constants and required pending markers; rejects nulls/non-marker strings; rejects `run_id` != run_002. Gaps: allows `allow_run_001_reference` escape with broad `run_001` string check; does not validate cell-class primary mapping, schedule structure, per-cell numeric constraints, or provenance binding fields.
- `run002_stats.py`: median/ratio/favorable_ratio/percentile bootstrap/Holm/CV/same_sign implemented; deterministic bootstrap verified. Holm is unused by analysis.
- `run002_drift.py`: STATE_DRIFT rule (slope p approx OR fitted pct change) and breach N/C classification implemented; sustained missing/tick reset implemented. Gaps: no probe interval/r_max/wall cap enforcement; p-value is normal approximation (not frozen validated method); missing probe semantics limited.
- `run002_analysis.py`: computes paired ratio + favorable CI and applies per-row checks; cold metrics marked descriptive-only. Gaps: schedule signs are caller-supplied (no A/B computation), no Holm/family aggregation, no gate/provenance checks, CV supplied externally, no alternate-variant exclusion.
- `run002_report.py`: structural report with `RUN_002_AUTHORIZATION = NONE`; hardcodes overall winner NOT_DECLARED and does not evaluate C-R2.2 decision.
- `run002_runner.py`: dry-run validation + unresolved-field listing + `--execute` refusal. Good safety boundary; not a prelaunch gate evaluator.

## Static/synthetic test verification

Author claim reproduced independently in isolated temp copy: **18 passed in 0.32s** (`python -m pytest -q run_002_impl/tests`, exit code 0).

Coverage is **insufficient** for a C-R2.2 compliance claim. Tests cover a small happy path and selected unit behaviors but miss schedule-pair evaluation, Holm integration, MME/CI boundary failures, latency warm candidate, CV/CI-halfwidth failures, gate-fail rejection, drift fallback integration, runner refusal/reporting, config rejection matrix, and missing-probe/tick boundary cases.

## Required remediation before acceptance

1. **F-001 (MAJOR):** Complete C-R3.1 plan-lock binding to include all required control artifacts/schemas/spec/tests/readiness/review request/closure/OD05 and run_001 NONCOMPLIANT reference scripts (or correct closure claim precisely).
2. **F-002 (MAJOR):** Implement end-to-end C-R2.2 analysis: schedule A/B inputs, per-schedule favorable direction, Holm family adjustment/recording, gate evaluation, deterministic winner decision, and complete report/provenance fields.
3. **F-003 (MAJOR):** Tighten config/drift/primary/alternate validation to enforce C-R2.2 cell-class mapping, probe/r_max/wall-cap/warmup semantics, missing probe/tick handling, and secondary-context-only exclusion.
4. **F-004 (MODERATE):** Expand synthetic tests to cover the missing C-R2.2-critical behaviors and boundary/failure cases.

## Final separated statuses

1. C-R3 finding remediation: **PARTIAL / REVISION REQUIRED** (F-001/003/005/006/007/008 handled for documentary boundary; F-002/F-004 incomplete)
2. Implementation correctness: **REVISION REQUIRED** (not end-to-end C-R2.2-compliant)
3. Static/synthetic test confidence: **LIMITED** (18 passed, coverage insufficient)
4. Documentary plan-lock readiness: **NOT_READY**
5. Execution readiness: **BLOCKED**
6. Pilot authorization: **NOT_GRANTED**
7. Run_002 authorization: **NONE**

RUN_002_AUTHORIZATION = NONE
