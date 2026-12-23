# C-R3.2 Remediation Report

- Date: 2026-12-07T00:00:00+05:30
- Baseline: C-R3.1 (`C_R3_1_REVISION_REQUIRED` by C-R3.1-IR-01)
- Package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_2/`
- Scope: documentary remediation + implementation + static/synthetic validation only.

## F-001 Provenance binding
Created `C_R3_2_PLAN_LOCK.json` binding raw-byte SHA-256 for all C-R3.2 control artifacts, all `run_002_impl/` source/test files, and run_001 reference scripts explicitly marked `NONCOMPLIANT_FOR_RUN_002` and `required_for_execution=false`. Pending runtime/prelaunch values remain explicit markers (no fake hashes). Lock claims match bound artifact list.

## F-002 End-to-end analysis procedure
`run002_analysis.py` performs end-to-end synthetic analysis: validates config/input; requires SCHEDULE_A and SCHEDULE_B; computes per-schedule favorable direction from observed paired medians (no caller-supplied sign bypass); enforces same favorable direction both schedules; assembles warm-family comparisons; computes raw exact sign-test p-values and Holm-adjusted p-values; evaluates gates; enforces MME/CI/per-metric PASS; excludes SECONDARY_CONTEXT_ONLY; records exclusions; produces deterministic decision record (`CANDIDATE`/`NOT_DECLARED`) and never hardcodes an accepted overall winner.

## F-003 Protocol enforcement
`run002_config.py` enforces CELL_CLASS_AND_DRIFT_RULE_V1 mapping (micro/meso STEADY_STATE_WARM, large FRESH_PROCESS_WARM), alternate policy, required gates, required prelaunch field markers, and rejects run_001 contamination and unresolved-for-execution configs. `run002_drift.py` implements deterministic fitted-percent-change drift detection, sustained-threshold tick checks, and breach classification. `run002_analysis.py` enforces probe/warmup/wall-cap/r_max checks, missing schedule rejection, duplicate rejection, drift fallback requiring fresh-process evidence, and secondary-context exclusion. Inferential drift p-value method is explicitly `PENDING_VALIDATED_METHOD_REQUIRED` and not execution-usable.

## F-004 Synthetic test coverage
Expanded pytest suite to 42 synthetic tests covering schedule success/missing/opposite/same direction, Holm family complete/incomplete/duplicate/adjusted values, MME boundary, CI/favorable direction, latency/throughput direction, CV/CI-half-width failures, failed gate, class variant selection, drift fallback, secondary exclusion, missing probes/r_max/wall-cap/warmup boundaries, missing timer tick / delta boundary, breach boundaries, invalid/missing config, run_001 rejection, unresolved prelaunch rejection, runner execute refusal, report completeness.

## Static validation
Isolated temp copy run: `python -m pytest -q run_002_impl/tests` => 42 passed in 2.11s; exit code 0; passed=42 failed=0 skipped=0. See `C_R3_2_STATIC_VALIDATION_REPORT.json`.

## Final separated statuses
- F-001 provenance binding: REMEDIATED_FOR_C_R3_2_PACKAGE
- F-002 analysis implementation: REMEDIATED_FOR_STATIC_SYNTHETIC_SCOPE
- F-003 protocol enforcement: REMEDIATED_FOR_STATIC_SYNTHETIC_SCOPE
- F-004 test coverage: REMEDIATED_FOR_STATIC_SYNTHETIC_SCOPE
- Static validation: PASS_SYNTHETIC_ONLY
- Documentary plan-lock readiness: READY_FOR_INDEPENDENT_REVIEW_AS_PREPARATION_PACKAGE
- Execution readiness: BLOCKED
- Pilot authorization: NOT_GRANTED
- Run_002 authorization: NONE

RUN_002_AUTHORIZATION = NONE
PILOT_AUTHORIZATION = NOT_GRANTED
