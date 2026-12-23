# Independent Review Report — R39-IR-002 Route A

## Verdict
`R39_IR_002_ROUTE_A_ACCEPTED_WITH_CONDITIONS`

## Scope / independence
- Reviewer role: independent read-only review (no source/test/config/historical evidence modified).
- Reviewed package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r39_ir_002_route_a_remediation/` (manifest SHA-256 `8e0e50c668719f8dd570ea8d60d96f851b56b935b557bcef16acfeba508bd470`, entries 38, bad=0).
- Assessment package verified: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r39_ir_002_technical_assessment/` (manifest SHA-256 `fe72d23299f25b2c3ac9e0e365138670bf5e6f1159f214323631a31fdaed2496`, entries 6, bad=0).
- Controlling lock verified unchanged: `.../C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json` SHA-256 `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5` (matches expected `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5`).
- Decision record verified: `PROTOCOL_OWNER_DECISION = ROUTE_A_BOUNDED_TECHNICAL_HARDENING`; `PILOT_AUTHORIZATION = NOT_GRANTED`; `RUN_002_AUTHORIZATION = NONE`; Workstream D/E NOT_STARTED.

## What was inspected
- Remediation manifest/hashes (all 38 entries verified).
- Before/after source diffs for `run002_config.py`, `run002_analysis.py`, `run002_stats.py`, `run002_report.py`; confirmed `run002_runner.py` and `run002_drift.py` byte-identical to C-R3.9 base.
- Traceability, test results, changelog, protocol-preservation report, updated disposition.
- Targeted test file `tests/test_c_r3_9_route_a.py` (25 tests) and captured test output files.
- Independent rerun of the recorded regression command (synthetic tests only): **105 passed, 0 failed**.

## A-01..A-07 assessment (summary)
- A-01 (config nested types/unknown keys): **PASS (bounded)**. `validate_config` now rejects wrong-typed `statistical_rules/drift/breach_classification/provenance_bindings/fields/gates` and rejects unknown keys in `statistical_rules`, `statistical_rules.drift`, `breach_classification`. Locked values/semantics unchanged. Residual: unknown keys still allowed inside `provenance_bindings` and `fields` (not in A-01 stated gap; bounded).
- A-02 (block/timer hardening): **PASS**. `_validate_block` rejects non-object blocks, unknown block keys, non-string/empty block_id/pair_id, negative scheduled/actual tick times, unknown timer-tick keys; bool warmup_discarded rejected. No drift math changed.
- A-03 (cell/probe unknown keys/negative index/basic types): **PASS (bounded)**. Unknown cell/probe keys rejected; negative probe index rejected; basic type checks added. `schedule` key is allowlisted because `analyze_run` injects it before validation (needed for existing behavior) — this also means a caller-supplied `schedule` key is not rejected; low risk but noted.
- A-04 (gate unknown key/malformed record): **PASS**. Unknown gate names and unknown gate-record keys rejected; gate record must be object with bool `pass`.
- A-05 (unknown top-level input/schedule key/bad id types): **PASS**. Unknown top-level input keys and unknown per-schedule keys rejected; pair_id validated as non-empty string in `_collect_pairs`.
- A-06 (bool-as-number): **PASS**. `_finite` now explicitly rejects bool/non-int/non-float before float coercion; locked by new tests and existing stats API test.
- A-07 (report malformed shape fail-closed): **PASS WITH CONDITION**. Malformed known canonical shapes are rejected (non-dict result/provenance, comparisons wrong type/missing required comparison fields, wrong-typed family/gates/descriptive_or_excluded/limitations/decision_reasons). However validation is only applied when canonical fields are present; a dict missing canonical fields (e.g. missing `comparisons`) is accepted for legacy compatibility. This is weaker than full fail-closed schema validation but bounded and documented.

## Protocol preservation
Independently verified by diff inspection:
- A7 estimand/bootstrap logic unchanged (no edits in A7 computation sections; `run002_stats.py` only `_finite` guard added).
- Per-schedule independent A/B gate logic unchanged (`a7_halfwidth_by_schedule` / both-schedules pass logic intact).
- CV-A per-side per-schedule ddof=1 all-four-required logic unchanged.
- No Holm/p-value winner gate reintroduced; config still rejects legacy Holm/p-value gate fields.
- Descriptive-only handling unchanged.
- `run002_runner.py` and `run002_drift.py` byte-identical to C-R3.9 base (default-deny preserved).
- No benchmark acceptance semantics/threshold changes.

## Test evidence
- Targeted: 25 passed, 0 failed, exit 0 (recorded). The 25 tests map to A-01..A-07 and one valid-input regression.
- Regression: recorded result states 105 passed, 0 failed, exit 0. Independent rerun by reviewer (same command/scope, synthetic tests only) confirmed **105 passed, 0 failed**.
- Evidence integrity issue (see conditions): `TEST_OUTPUTS/regression_pytest.txt` in the remediation package contains an older failing run (`2 failed, 103 passed`) and does not match the final recorded/passing result.

## Residual risks / limitations
- No exhaustive adversarial fuzzing/property-based testing (carried forward; not performed).
- No authoritative numeric size/depth limits defined by A-01..A-07; none invented.
- A-07 accepts legacy/minimal dicts missing canonical fields (bounded compatibility choice).
- A-03 allowlists internal `schedule` key (injected by code) — caller-supplied `schedule` key not rejected.
- Unknown keys inside `provenance_bindings` / `fields` / gate element objects beyond defined checks remain unbounded by A-01 as written.
- Nested list element type validation is partial for structures not covered by A-01..A-07.

## Disposition
- R39-IR-002 / BLK-SCHEMA-HARDENING-R39-IR-002 / F-CONSREV-003 / F-C38-IR-006: **ACCEPTED_WITH_CONDITIONS (NOT CLOSED)**.
- Conditions do **not** authorize pilot/RUN_002/execution. They block closure claim only; pilot/RUN_002 remain separately blocked by existing authorization/evidence blockers.

## Authorization boundary
`PILOT_AUTHORIZATION = NOT_GRANTED`. `RUN_002_AUTHORIZATION = NONE`. Workstream D/E remain `NOT_STARTED`. No execution performed.
