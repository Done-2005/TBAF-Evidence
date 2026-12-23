# C-R3.2 Independent Review Report

- Review ID: C-R3.2-IR-01
- Date: 2026-12-07T00:00:00+05:30
- Reviewed package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_2/`
- Author verdict reviewed: `C_R3_2_READY_FOR_INDEPENDENT_REVIEW`
- Verdict: **C_R3_2_REVISION_REQUIRED**

## Scope / boundaries
- Read-only review. No C-R3.2/C-R3.1/historical evidence modified. No manifests regenerated. No deps/env changes. No real workloads/pilots/benchmarks/training/inference. No run_002 --execute. No git/publish.
- Synthetic tests rerun only in isolated temp copy: `C:\Users\Done m s\AppData\Local\Temp\opencode\c_r3_2_ind_review_final`.

## 1) Package integrity
- Manifest (`C_R3_2_MANIFEST.sha256`, sha256=52d4c7fd72390bd2500f1133d87d86964f85e49bd96994f7e43686892912dc24): 25 entries, all hashes match, self-excluding=True, missing_from_manifest=[], extra_in_manifest=[].
- Plan-lock binding verification (`C_R3_2_PLAN_LOCK.json`, sha256=c11e05f39ac15c378b3f3e4ce6665879dcfe781db5c979ddfd0a31bfe3739f1d): 47 bound artifacts checked. **1 mismatch**: `C_R3_2_FINDING_CLOSURE.json` plan-lock expected `4acdabdf5c8ac072b3cbe2eeb85619c21839e49c9b86259d7791627128f6e72e`, actual `5b125cc7aa0500ce0313979fdd576f1583d53953beb2e30adb6794d83410a93c` (manifest matches actual). This is a material F-001-class binding defect.
- Amendment identity: AMENDMENT_CONDITIONS.json sha256 matches expected `e12150da095689e63d85126c5b947233bf114a3586e8eeb3d049bec86ee1a60e`.
- Run_001 refs: 4 scripts bound, all `NONCOMPLIANT_FOR_RUN_002`, `required_for_execution=false`.
- Pending runtime/prelaunch values remain pending markers (PILOT_VARIANCE_AND_BUDGET.json / tool/env/instrumentation/analysis/quiet-window hashes required; OD-05 numeric fields unresolved). No fake prelaunch hashes observed.

## 2) Statistical correctness (code-inspected)
Positive: paired block validation exists; SCHEDULE_A/B required; favorable direction computed from observed paired medians (no caller sign bypass); same-direction-both-schedules enforced; throughput/latency favorable_ratio direction correct; Holm adjustment implemented/applied; family membership/duplicates/missing-schedule handled; MME>=1.10 and CI lower >=1.10 enforced; CI excludes 1.0 enforced; gates required; no hardcoded accepted winner; cold metrics descriptive-only.
Defects:
- **F-002 (MAJOR):** decision uses exact two-sided sign test p-value over paired favorable differences + Holm as winner gate. C-R2.2 A5/A10 specifies paired-ratio CI/favorable_ratio/CI-excludes-1.0/same-sign schedules; it does not freeze this sign-test/Holm p-value gate. Non-protocol inferential substitution.
- **F-003 (MAJOR):** CV computed as CV of per-pair favorable ratios (`r/n` or `n/r`), not block-level median CV required by C-R2.2 A7/AC-07a-R. Per-metric PASS can be wrong.

## 3) Drift/background-load enforcement
- Deterministic fitted percent-change drift check implemented; no inferential slope p-value used (`PENDING_VALIDATED_METHOD_REQUIRED`, `inferential_p_value_usable_for_execution=False`). PASS.
- Sustained threshold tick validation handles missing tick and delta<=0.1 boundary; >0.1 breaks. PASS.
- N/C breach classification matches required boundaries (N==0/1/2 C==1/2 C==2/N>=3). PASS.
- STATE_DRIFT invalidates steady-state primary and requires fresh-process fallback evidence. PASS.
- SECONDARY_CONTEXT_ONLY excluded. PASS.
- Limitations: probe spacing not checked against probe_interval_n; r_max not cross-checked to config resolved value; timer_ticks metadata optional.

## 4) Config/execution boundary
- Config enforces required fields/values, class mapping, alternate policy, gates, family, run_001 contamination rejection, unresolved-prelaunch rejection for execution. PASS.
- Runner default-deny; `--execute` returns refusal (exit code 3). No execution path. PASS.
- Minor: `--input` without `--dry-run-validate` still performs synthetic analysis (no execution) — semantics should be tightened.

## 5) Synthetic test rerun (isolated copy)
- Command: `python -m pytest -q run_002_impl/tests`
- Isolated copy: `C:\Users\Done m s\AppData\Local\Temp\opencode\c_r3_2_ind_review_final` (run_002_impl copied only; no package modification)
- Environment: OS=Windows-11-10.0.26300-SP0, Python=3.12.10, pytest=9.2.0
- Result: **42 passed, 0 failed, 0 skipped**, exit code 0 (2.30s)
- This confirms synthetic reproducibility only. It does not establish C-R2.2 protocol correctness or real benchmark/runtime validity.

## 6) Test adequacy
Coverage includes the requested broad areas, but is not adequate for acceptance because key semantic defects are not detected (CV definition, sign-test/Holm protocol substitution), and several boundary/negative cases are missing (CI-lower-bound-below-1.0 with point>=1.10, missing fallback after drift, timer-tick absence end-to-end, probe spacing/r_max config consistency, strict malformed-input rejection, config rejection matrix).

## 7) Documentary/historical consistency
- C-R3.1 and historical evidence untouched. C-R3.2 is versioned separately.
- C-R3.1 findings mapped in closure, but F-001 closure is undermined by stale closure hash in plan lock.
- No finding should be considered closed by file existence alone.
- Author-reported remediation exceeds independently verified remediation for F-001/F-002/F-003/F-004.

## Findings (summary)
- C-R3.2-IR-F-001 MAJOR: plan-lock hash mismatch for C_R3_2_FINDING_CLOSURE.json (blocks documentary acceptance + execution).
- C-R3.2-IR-F-002 MAJOR: sign-test/Holm p-value gate not frozen by C-R2.2 (blocks documentary acceptance + execution).
- C-R3.2-IR-F-003 MAJOR: CV uses wrong quantity vs C-R2.2 A7 (blocks documentary acceptance + execution).
- C-R3.2-IR-F-004 MODERATE: malformed inputs excluded instead of hard-failed in key paths (blocks execution).
- C-R3.2-IR-F-005 MODERATE: tests do not prove protocol-semantic correctness (blocks documentary acceptance + execution).
- C-R3.2-IR-F-006 MINOR: binding sequencing/self-hash ambiguity.
- C-R3.2-IR-F-007 OBSERVATION: execution/pilot boundaries explicit.

## Verdict
**C_R3_2_REVISION_REQUIRED**

This verdict does not authorize runtime validation, pilot readiness, benchmark readiness, real-world statistical validity, or execution.

PILOT_AUTHORIZATION = NOT_GRANTED
RUN_002_AUTHORIZATION = NONE
