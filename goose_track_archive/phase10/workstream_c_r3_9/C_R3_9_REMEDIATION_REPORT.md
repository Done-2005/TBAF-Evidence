# C-R3.9 Remediation Report

## Verdict
**C_R3_9_READY_FOR_INDEPENDENT_REVIEW**

`PILOT_AUTHORIZATION = NOT_GRANTED`  
`RUN_002_AUTHORIZATION = NONE`  
Workstream D/E: **NOT STARTED**.

## Scope
Implementation remediation + synthetic/unit/static validation only. No pilot, no `run_002` execution, no real workloads, no training/inference, no env/dependency changes, no tokenizer/package rebuilds, no Git/publish/upload, no Workstream D/E.

## Inputs reviewed
- C-R3.8 author package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_8/`
- C-R3.8 independent review: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_8_independent_review/` (F-C38-IR-001..006)
- Controlling approved amendment: C-R3.7-AMEND-01 (C-R3.8 binding preserved)

## What was remediated

### F-C38-IR-001 (MAJOR, blocking) — REMEDIATED
- A7 CI/halfwidth is now computed independently per schedule A and per schedule B using the same approved estimand/bootstrap settings (`ratio_hat=exp(median(log(m_rtf_p/m_nrtf_p)))`, B=10000, seed=20261205, 95% percentile, joint matched-pair resampling, exponentiated endpoints).
- `a7_halfwidth_by_schedule` records per-schedule `ratio_hat`, `ci_lower`, `ci_upper`, `ci_halfwidth_pct`, `ci_halfwidth_pass`.
- `per_metric_pass` requires `CI_HALF_WIDTH_PASS_A AND CI_HALF_WIDTH_PASS_B AND CV_A_PASS_ALL_FOUR`.
- Pooled A+B CI is retained only as `pooled_descriptive_only` and cannot satisfy the A7 halfwidth gate.
- Missing/insufficient/invalid/non-finite/malformed schedule evidence fails closed.

### F-C38-IR-002 (MODERATE, blocking) — REMEDIATED
- Removed `holm_alpha` and `holm_family` from required config validation and from emitted comparison metadata.
- Config rejects legacy `holm_alpha`/`holm_family` presence.
- No p-values, no adjusted p-values, no Holm sequence/decision, no alpha significance gate, no hidden fallback. Deprecated helper functions remain non-authoritative and unused.

### F-C38-IR-003 (MINOR) — REMEDIATED
- `CV_SCHEDULE_ERROR` emitted for missing/malformed schedule median structures.
- Legacy pooled CV fields retained as descriptive/non-gating only; not used by gate.

### F-C38-IR-004 (MINOR) — REMEDIATED
- Bootstrap API enforces locked params by default (B=10000, seed=20261205, alpha=0.05/95%).

### F-C38-IR-006 (OBSERVATION) — PARTIALLY_REMEDIATED
- Bounded malformed-input/schema hardening added (type/list/object/probe/nan/inf checks and CV schedule structure errors). Deep adversarial schema fuzzing remains outstanding.

## Tests
- `80 passed, 0 failed, exit code 0` (15.81s)
- Command: `cd "C:/Users/Done m s/RTF-V5"; $env:PYTHONPATH='NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl'; python -m pytest -q .../test_c_r3_9.py .../test_c_r3_8.py .../test_c_r3_3.py .../test_c_r3_4.py`
- Environment: Windows win32, Python 3.12.10, pytest 9.2.0.

## Boundaries / non-claims
- No pilot or run_002 executed. No real workloads.
- C-R3.8 and C-R3.2–C-R3.7 artifacts unchanged.
- No Git/publish/upload.
- No Workstream D/E.
- Readiness for independent review only; not operational readiness and not execution authorization.
- Plan-lock patch/addendum is required before any execution authorization review (see PLAN_LOCK_IMPACT_AND_BINDINGS.json).
