# Independent Review — C-R3.9 Plan-Lock Addendum

## Verdict
**C_R3_9_PLAN_LOCK_ADDENDUM_ACCEPTED_WITH_CONDITIONS**

This acceptance is documentary/protocol-binding only. It does **NOT** authorize pilot execution, RUN_002 execution, real workloads, training, inference, Workstream D, or Workstream E.

`PILOT_AUTHORIZATION = NOT_GRANTED`
`RUN_002_AUTHORIZATION = NONE`

## 1) Base-lock authority and integrity (independently verified)
- Authoritative base lock: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_8/C_R3_8_CONTROLLING_BENCHMARK_PLAN_LOCK.json`
- SHA-256: `51da16cc27aa18936ad6e4b720271f0da43c49a6eb0283eca87e4171c088d9a9` (expected `51da16cc27aa18936ad6e4b720271f0da43c49a6eb0283eca87e4171c088d9a9`) — MATCH
- Bytes: `7861` (expected 7861) — MATCH
- Identity/status: `C-R3.8-CONTROLLING-BENCHMARK_PLAN_LOCK` / `CONTROLLING_FOR_C_R3_8_REMEDIATION_ONLY_NOT_EXECUTION_AUTHORIZATION`; execution gates `NOT_GRANTED`/`NONE`.
- Historical C-R3.4 lock: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_4/C_R3_4_PLAN_LOCK.json` SHA-256 `35c24337ba80d672b6af639f4d5da439888bc07d7ff76d658a31a94f45e0c5de` bytes 12044 — MATCH; recorded by C-R3.8 as `HISTORICAL_PRESERVED_NOT_MODIFIED`.
- Authority ambiguity: **none**. C-R3.8 self-declares controlling and supersedes C-R3.4; C-R3.9 review/plan-lock-impact artifacts reference C-R3.8.

## 2) Addendum manifest and source-provenance verification (independently verified)
- Addendum manifest: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_plan_lock_addendum/PLAN_LOCK_ADDENDUM_MANIFEST.sha256`
- Entry count: **17** (expected 17) — MATCH
- Raw-byte SHA-256 mismatches: **0**; missing: **0**; unexpected files: **0**; self-excluding: **YES**
- `_SOURCE_REFS.json`: **33** entries (expected 33), all resolved with matching raw-byte SHA-256 and byte counts — **0 mismatches**
- C-R3.9 package manifest hash: `1c760a457d90f145164e1690959981ff184af344d3ce967eb659915146954976` (matches expected) and all 28 C-R3.9 manifest entries verified present/matching.
- C-R3.9 independent review manifest hash: `e94d10f68f11086090ab519413ce4304fde5d93be9e9e0c73979e6c297902d8a` (matches expected) and all 11 review manifest entries verified present/matching.
- Base C-R3.8 lock unchanged; C-R3.9 and C-R3.9 independent review unchanged; historical C-R3.4 unchanged.

## 3) Binding review results
### BIND-A7-001 — PASS
- Binds approved estimand `ratio_hat=exp(median(log(m_rtf_p/m_nrtf_p)))` (matches C-R3.8 and C-R3.9 stats implementation).
- Joint matched-pair resampling independently within Schedule A and Schedule B confirmed in `run002_analysis.py` (`for sid in ["SCHEDULE_A","SCHEDULE_B"]`, per-schedule medians only).
- B=10000, seed=20261205, 95% percentile, exponentiated endpoints enforced by strict_locked stats/config.
- Halfwidth formula `((CI_upper-CI_lower)/2)/ratio_hat*100`, inclusive `<=10%` confirmed.
- Both schedules required: `a7_halfwidth_gate_pass` requires both; `per_metric_pass=(a7_halfwidth_gate_pass and r["cv_ok"])`.
- Pooled A+B is `pooled_descriptive_only` with `DESCRIPTIVE_ONLY_NOT_A_GATE_DO_NOT_USE_FOR_PASS_FAIL`; not used in gate/winner/authorization path.
- Invalid/insufficient/missing/non-finite/nonpositive/malformed/mismatch evidence fails closed.
- Field names/decision-path references match actual implementation.

### BIND-HOLM-001 — PASS
- `holm_alpha`/`holm_family` forbidden/absent; config rejects legacy presence.
- No raw/adjusted p-value decision gate, no Holm sequence/winner decision, no active alpha threshold for winner selection (analysis emits explicit False/removed/NOT_APPLICABLE fields; no decision use).
- Deprecated helpers (`holm_adjust`, `sign_test_pvalue_greater`) remain only in `run002_stats.py`; no imports/usages in analysis/config/report/runner. Addendum does **not** overstate removal — it correctly marks them non-authoritative/unreachable.
- Four-metric transparency scope retained only; not a winner criterion. No new winner criterion.
- A5/A6.2/A10/CV-A and other non-Holm gates preserved.

### BIND-CVA-001 — PASS
- Block-level median CV, ddof=1, separate per side/schedule, all 4 combos required (`A/RTF,A/NRTF,B/RTF,B/NRTF`).
- No pooling / no ratio-CV / no max-side aggregate substitute as gate.
- Fail-closed with CV_SCHEDULE_ERROR / CV_INVALID / CV_INSUFFICIENT_OBSERVATIONS / CV_GT_10PCT as applicable.
- Legacy pooled CV fields descriptive-only; gate uses per-combo results.
- Preserved, not redesigned.

### BIND-DESC-001 / BIND-EXEC-001 — PASS WITH OBSERVATION
- Pooled A7 and legacy pooled CV fields explicitly descriptive-only and prohibited as acceptance/winner/authorization inputs.
- Execution boundary default-deny preserved; addendum grants no pilot/RUN_002/D/E authorization.
- Observation (F-ADDREV-001, LOW): legacy top-level pooled CI mirror fields in code (e.g. `ratio_hat`, `ci_halfwidth_pct` top-level mirror lines 486-494) are not individually enumerated in `DESCRIPTIVE_ONLY_FIELDS.json`, though covered by general "any pooled A+B CI/halfwidth field" prohibition and R39-IR-001 carry-forward. No gate bypass observed.

## 4) Successor-lock consistency
- Base/addendum identity+hash explicit: **yes**. Explicit supersession/precedence: **yes**. No conflicting duplicate bindings: **yes**. No unrelated semantic changes: **yes**. Downstream consumers identified: **yes**. Deterministic verification procedure: **yes**. Normative/implementation/descriptive distinction: **yes**.
- Convention finding (F-ADDREV-002, MEDIUM): C-R3.8 established a consolidated controlling plan-lock JSON artifact (`C_R3_8_CONTROLLING_BENCHMARK_PLAN_LOCK.json`) superseding C-R3.4. C-R3.9 is a versioned addendum package to be applied together with unchanged C-R3.8 base lock. The addendum is sufficient as a documentary binding patch, but a **separate derived consolidated controlling successor lock (or an explicitly accepted convention record) is still required before any execution-authorization review** to avoid manual base+addendum interpretation burden.

## 5) Review-condition disposition
- R39-IR-001: accurately carried forward (descriptive-only/no bypass observed). Open observation remains documentary only.
- R39-IR-002: accurately carried forward as partial/open; exhaustive adversarial nested-schema fuzzing not performed; **no complete schema-hardening closure claimed**.

## 6) New/residual findings
- F-ADDREV-001 (LOW, OPEN_OBSERVATION): legacy top-level pooled CI mirror fields not individually enumerated in DESCRIPTIVE_ONLY_FIELDS.json; covered by general prohibition; no bypass.
- F-ADDREV-002 (MEDIUM, OPEN_CONDITION): separate derived consolidated controlling successor lock / explicit convention acceptance required before execution-authorization review.

## 7) Remaining operational blockers
- BLK-001: this addendum review issued; any follow-up condition resolution remains required as applicable.
- BLK-002: consolidated controlling successor lock / convention acceptance required before execution-authorization review.
- BLK-003..BLK-013: OD-05 unresolved; PILOT_VARIANCE_AND_BUDGET.json missing; runtime env hashes unresolved; instrumentation calibration missing; quiet-window/background-load evidence missing; corpus/workload readiness+license/manifest freeze unresolved; nested malformed-input/schema hardening partial (R39-IR-002/C-R3.4-IR-F-003); final prelaunch bindings incomplete; separate explicit pilot authorization required; separate explicit RUN_002 authorization required; Workstream D/E not started.

## 8) Execution authorization statement
No execution authorization granted by this review. `PILOT_AUTHORIZATION = NOT_GRANTED`. `RUN_002_AUTHORIZATION = NONE`.
