# C-R3.3 Remediation Report

- Package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_3/`
- Date: 2026-12-07T00:00:00+05:30
- Scope: documentary/implementation/synthetic-validation remediation only. No execution/pilot authorization.
- Historical baselines preserved unchanged: C-R3.2, C-R3.2 independent review, C-R3.1, C-R3, C-R2.2 accepted amendment.

## Findings handled

| Finding | Status | Evidence |
|---|---|---|
| C-R3.2-IR-F-001 stale plan-lock binding | REMEDIATED_IN_C_R3_3_PACKAGE (historical C-R3.2 unchanged) | `C_R3_3_PLAN_LOCK.json`, `C_R3_3_MANIFEST.sha256`, deterministic generation/verifier steps recorded here; C-R3.3 lock binds actual C-R3.3 control/impl/test refs and historical C-R3.2 refs by raw SHA-256. |
| C-R3.2-IR-F-002 unfrozen sign-test/Holm p-value winner gate | REMEDIATED_IN_CODE/DOC (execution still blocked by AMB-001) | `run_002_impl/run002_analysis.py` removes p-value winner gate; `run002_stats.py` retains sign-test only as non-decision diagnostic with warning; `run002_config.py` rejects `p_value_winner_gate=true`; `C_R3_3_PROTOCOL_REQUIREMENT_MAP.json`. |
| C-R3.2-IR-F-003 CV wrong quantity | REMEDIATED_IN_CODE (protocol confirmation still needed for AMB-002) | `run002_analysis.py` computes CV over block-level medians per tokenizer side across schedules, records inputs/method; tests include variable block-median case. |
| C-R3.2-IR-F-004 malformed inputs not hard-failed | REMEDIATED_IN_CODE (scope-limited) | `run002_analysis.py` hard-fails invalid warm-cell inputs and missing/malformed drift fallback; config/runner retain strict validation/refusal. |
| C-R3.2-IR-F-005 insufficient protocol-semantic tests | PARTIALLY_REMEDIATED | New `tests/test_c_r3_3.py` covers F-002/F-003/F-004/F-007 semantic cases; suite is synthetic and still limited (no full C-R2.2 fixture matrix / no real runtime). |
| C-R3.2-IR-F-006 binding sequencing/self-hash ambiguity | REMEDIATED_IN_C_R3_3_PACKAGE_PROCESS | Deterministic order documented: finalize docs/code/tests -> write plan lock (no self hash entry) -> verify bindings -> write manifest last (self-excluding) -> verify manifest. |
| C-R3.2-IR-F-007 execution boundary | PRESERVED/TIGHTENED | `run002_runner.py` refuses `--execute` and requires `--dry-run-validate` for synthetic analysis; report marks no execution/authorizations none. |

## F-002 handling (exact)
- Frozen source used: C-R2.2 `STATISTICAL_DESIGN_REVISION.md` A5.2.1/AC-02h, A6, A7, A10/AC-10k-R; AMENDMENT_CONDITIONS COND-07-04.
- C-R2.2 A10 winner predicate does **not** specify a sign-test/Holm p-value gate. C-R3.3 removed the sign-test/Holm p-value winner gate from `run002_analysis.py` and rejects config `p_value_winner_gate=true`.
- No replacement inferential test added. No unapproved p-value gate affects winner declaration.
- Holm family/alpha retained only as reporting metadata (COND-07-04). Adjusted-p sequence is **not fabricated** because C-R2.2 does not freeze the p-value statistic to adjust; status recorded as `BLOCKED_PENDING_PROTOCOL_DEFINED_P_VALUE_SOURCE` (AMB-001, execution-blocking).

## F-003 handling (exact)
- Frozen source used: C-R2.2 `STATISTICAL_DESIGN_REVISION.md` A7 / AC-07a-R: "CI95_halfwidth(block-level median) / block-level median <= 0.10 AND block-level CV <= 0.10".
- C-R3.3 computes CV over block-level medians (per-block observation medians) per tokenizer side across schedules (`cv_rtf_pct`, `cv_nrtf_pct`), uses `max` for the per-metric PASS gate, and records inputs/method. It does **not** compute CV over per-pair favorable ratios.
- AMB-002 remains: formula/aggregation details not fully explicit in A7; C-R3.3 uses sample std ddof=1 and records method. Execution blocked pending protocol confirmation.

## F-004 handling
- Invalid required warm-cell inputs hard-fail (`INVALID_WARM_CELL...`).
- Missing/malformed drift fresh-process fallback hard-fails.
- Missing/incomplete schedule evidence hard-fails.
- Secondary-context-only remains excluded from primary/winner family (protocol behavior), explicitly recorded.

## Static validation (synthetic only)
- Isolated temp copy: `C:\Users\Done m s\AppData\Local\Temp\opencode\c_r3_3_static_validation_run4` (non-modifying).
- Command: `python -m pytest -q run_002_impl/tests`
- Result: `20 passed, 0 failed, 0 skipped`, exit code `0` (1.09s).
- Environment: Windows-11-10.0.26300-SP0, Python 3.12.10, pytest 9.2.0.
- Limitation: synthetic only; no real workload/runtime/benchmark/pilot/training/inference; no `--execute`.

## Remaining execution blockers
- AMB-001: no protocol-frozen adjusted-p source for COND-07-04 reporting sequence; no p-value gate used.
- AMB-002: A7 CV formula/aggregation details require explicit protocol confirmation.
- OD-05 numeric prelaunch fields unresolved; no PILOT_VARIANCE_AND_BUDGET.json.
- Runtime/env/tool/interpreter/package hashes and instrumentation/quiet-window/corpus/prelaunch evidence unresolved.
- Drift inferential p-value method pending (not execution-usable).
- Separate pilot and run_002 authorizations required.

PILOT_AUTHORIZATION = NOT_GRANTED
RUN_002_AUTHORIZATION = NONE
