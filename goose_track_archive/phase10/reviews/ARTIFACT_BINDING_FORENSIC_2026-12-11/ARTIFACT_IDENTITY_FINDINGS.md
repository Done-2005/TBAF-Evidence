# Artifact Identity Findings (Read-Only Forensic)

**Verdict:** `MULTIPLE_FINDINGS_CONFIRMED`  
**Date:** 2026-12-11  
**Scope:** Read-only verification of DeepSeek Q11 artifact-binding / terminology findings. No files modified, no manifests regenerated, no approvals/statuses changed, no execution.

## Evidence inspected (read-only)
- Calibration spec files/manifests:
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_calibration_decision_package/BOUNDED_CALIBRATION_EXECUTION_SPECIFICATION.md`
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_calibration_decision_package/IMPLEMENTATION_MANIFEST.sha256`
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_technical_decision_reconciliation/BOUNDED_CALIBRATION_EXECUTION_SPEC_DRAFT.md`
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_technical_decision_reconciliation/IMPLEMENTATION_MANIFEST.sha256`
- run002_drift copies/manifests/refs:
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_1/run_002_impl/run002_drift.py`
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_2/run_002_impl/run002_drift.py`
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_3/run_002_impl/run002_drift.py`
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_4/run_002_impl/run002_drift.py`
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_8/run_002_impl/run002_drift.py`
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/run002_drift.py`
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r39_ir_002_condition_remediation/run_002_impl/run002_drift.py`
  - `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r39_ir_002_route_a_remediation/run_002_impl/run002_drift.py`
  - `.../workstream_c_r3_8/C_R3_8_MANIFEST.sha256`, `.../workstream_c_r3_9/C_R3_9_MANIFEST.sha256`, `.../workstream_c_r3_9/_SOURCE_REFS.json`
  - `.../workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json`, `SOURCE_TRACEABILITY.json`, `CONSOLIDATED_PLAN_LOCK_MANIFEST.sha256`
- Decision/approval records:
  - `.../workstream_c_final_decision_review/CONSOLIDATED_DECISION_REGISTER.json`
  - `.../workstream_c_final_decision_review/FINAL_TECHNICAL_DECISION_REVIEW.md`
  - `.../workstream_c_final_decision_review/REMAINING_APPROVALS_AND_BLOCKERS.md`
  - `.../workstream_c_formal_approval/FORMAL_APPROVAL_STATUS_REGISTER.json`
  - `.../workstream_c_formal_approval/CAL001_CAL008_FORMAL_DECISION_RECORDS.json`
  - `.../workstream_c_formal_approval/SPEC_RUNTIME_BUDGET_BINDING_DECISIONS.json`
  - `.../workstream_c_formal_approval/BOUNDED_CALIBRATION_AUTHORIZATION_TEMPLATE.json`
  - `.../workstream_c_formal_approval/FORMAL_APPROVAL_PACKAGE.json`

## 1) Calibration specification identity

**Finding: ARTIFACT BINDING DRIFT / AMBIGUITY CONFIRMED (documentary binding gap).**

| File (exact path) | SHA-256 | Bytes | Role/status (from inspected records) |
|---|---|---:|---|
| `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_calibration_decision_package/BOUNDED_CALIBRATION_EXECUTION_SPECIFICATION.md` | `7834c1bd34aaab012eb565f2cbdf844ab528bd71fa8078fe446b11fe4d187cbe` | 7053 | Earlier calibration-decision-package spec doc. Manifested in `workstream_c_calibration_decision_package/IMPLEMENTATION_MANIFEST.sha256`. Not referenced by current formal-approval records. Package header states DRAFT/no approvals granted. |
| `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_technical_decision_reconciliation/BOUNDED_CALIBRATION_EXECUTION_SPEC_DRAFT.md` | `4561a3edfe2b37f3e5bc7482f870f4b518cced7d20944fa36dc3378fd653f570` | 8358 | Later reconciliation draft spec. Manifested in `workstream_c_technical_decision_reconciliation/IMPLEMENTATION_MANIFEST.sha256`. Explicitly referenced by formal approval/template/decision-review records as DRAFT / NOT FORMALLY APPROVED / PENDING. |

- Files are **different** (different names, sizes, hashes, content).
- Known draft hash `4561a3ed...` **matches** the expected file `BOUNDED_CALIBRATION_EXECUTION_SPEC_DRAFT.md` (verified).
- The other known hash `7834c1bd...` matches `BOUNDED_CALIBRATION_EXECUTION_SPECIFICATION.md` (verified).
- **Controlling designation:** No calibration-spec hash/path is bound inside `C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json` (no `4561`, no `7834`, no calibration-spec name). The C-R3.9 consolidated lock/source traceability also do not mention calibration spec.
- **Current formal records consistently reference** `4561a3ed...` (DRAFT) in: `CAL001_CAL008_FORMAL_DECISION_RECORDS.json`, `SPEC_RUNTIME_BUDGET_BINDING_DECISIONS.json`, `BOUNDED_CALIBRATION_AUTHORIZATION_TEMPLATE.json`, `FINAL_TECHNICAL_DECISION_REVIEW.md`, `REMAINING_APPROVALS_AND_BLOCKERS.md`, `FORMAL_APPROVAL_PACKAGE.json`. No record marks it approved.

**Conclusion:** DeepSeek’s “two calibration spec hashes” observation is **confirmed**. This is a real documentary binding-drift/ambiguity risk (which spec is the intended controlling draft), but **not** evidence of execution/approval. The “controlling” spec is not formally approved and not bound by the C-R3.9 lock.

## 2) run002_drift.py identity

**Finding: HISTORICAL DIFFERENCE CONFIRMED; CURRENT CONTROLLING BINDING PARTIALLY DOCUMENTED (no wrong-hash evidence).**

Distinct hashes/copies found (all read-only):
- `6520e32cd5033ed4d4101c6dd6140538ae152593c6f7545e95a92921d9f5bc35` (4036 bytes): `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_1/run_002_impl/run002_drift.py` (historical r3_1 copy; differs from later).
- `abe61efb151e5e2d4e96bed89276d03afb2ea3e97b389ebdc4f787e0b5f0ed70` (4664 bytes): byte-identical in
  - `workstream_c_r3_2/run_002_impl/run002_drift.py`
  - `workstream_c_r3_3/run_002_impl/run002_drift.py`
  - `workstream_c_r3_4/run_002_impl/run002_drift.py`
  - `workstream_c_r3_8/run_002_impl/run002_drift.py`
  - `workstream_c_r3_9/run_002_impl/run002_drift.py`
  - `workstream_c_r39_ir_002_condition_remediation/run_002_impl/run002_drift.py`
  - `workstream_c_r39_ir_002_route_a_remediation/run_002_impl/run002_drift.py`

Substantive difference: r3_1 vs r3_9 are **not identical** (111 vs 125 lines). The later `abe61...` copies are identical to each other.

Controlling references:
- `workstream_c_r3_8/C_R3_8_MANIFEST.sha256` lists `run_002_impl/run002_drift.py` = `abe61...`
- `workstream_c_r3_9/C_R3_9_MANIFEST.sha256` lists `run_002_impl/run002_drift.py` = `abe61...`
- `workstream_c_r3_9/_SOURCE_REFS.json` points to `workstream_c_r3_8/run_002_impl/run002_drift.py` = `abe61...` (4664 bytes)
- `workstream_c_final_decision_review/FINAL_TECHNICAL_DECISION_REVIEW.md` states `run002_drift.py` unchanged `abe61...`
- `C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json` and `SOURCE_TRACEABILITY.json` / `CONSOLIDATED_PLAN_LOCK_MANIFEST.sha256` do **not** contain an explicit `run002_drift.py` hash entry (traceability lists other run_002 impl files but omits run002_drift.py).

Known hash `abe61efb...` **matches** the expected C-R3.9 controlling copy (`workstream_c_r3_9/run_002_impl/run002_drift.py`).

**Conclusion:** DeepSeek’s “at least two run002_drift.py versions” is **confirmed** as a historical/versioned-copy fact. The C-R3.9/R3.8 bound version is `abe61...`. The omission from consolidated lock/source-traceability is a documentation/binding gap, but there is **no evidence** the controlling package points to the old r3_1 hash.

## 3) Approval-register terminology

**Finding: TERMINOLOGY AMBIGUITY CONFIRMED (semantic/label inconsistency; no granted approval/authorization found).**

### TERM-001 (MEDIUM) — corpus legal items labeled `TECHNICALLY_ACCEPTED` in formal register
- Location: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_formal_approval/FORMAL_APPROVAL_STATUS_REGISTER.json`
  - `CORPUS-AUTHORSHIP-PROVENANCE`: `technical_status=TECHNICALLY_ACCEPTED`, `formal_status=PENDING_LEGAL_REVIEW`
  - `CORPUS-LICENSE`: `TECHNICALLY_ACCEPTED` / `PENDING_LEGAL_REVIEW`
  - `CORPUS-RESEARCH-USE`: `TECHNICALLY_ACCEPTED` / `PENDING_LEGAL_REVIEW`
  - `CORPUS-REDISTRIBUTION-PUBLICATION`: `TECHNICALLY_ACCEPTED` / `PENDING_LEGAL_REVIEW`
  - `CORPUS-FREEZE-CHANGE-CONTROL-OWNER`: `TECHNICALLY_ACCEPTED` / `PENDING_HUMAN_APPROVAL`
- Cross-reference inconsistency: `CONSOLIDATED_DECISION_REGISTER.json` uses `CORPUS-PROVENANCE-LEGAL` `status=LEGAL_CLEARANCE_REQUIRED`, `formal_governance_approval=HUMAN_REVIEW_REQUIRED`, `legal_clearance_approval=NOT_CLEARED_PENDING_LEGAL_REVIEW`, `execution_authorization=NOT_AUTHORIZED`.
- Rules say “Technical acceptance is not formal approval. No approvals fabricated.” but do **not** explicitly say “not legal clearance” in that register.
- Risk: a reader could misread TECHNICALLY_ACCEPTED as legal clearance/provenance clearance. Actual state remains pending/not cleared.

### TERM-002 (LOW) — label inconsistency for runtime/bindings
- `FORMAL_APPROVAL_STATUS_REGISTER.json`: `RUNTIME-FREEZE-CHOICE-A` and `FINAL-PRELAUNCH-BINDINGS` marked `technical_status=TECHNICALLY_ACCEPTED`, formal pending.
- `CONSOLIDATED_DECISION_REGISTER.json`: same subjects marked `RECOMMENDED_PENDING_FORMAL_APPROVAL` / `PENDING_OWNER_SELECTION`.
- No granted approval/authorization, but labels diverge.

### TERM-003 (LOW) — guarded but broad term
- `TECHNICALLY_ACCEPTED` is broad. Guardrails exist (no APPROVED items; `BOUNDED-CALIBRATION-AUTHORIZATION` is `NOT_AUTHORIZED`; all formal statuses pending/not authorized). Ambiguity is wording-level, not a granted-authorization record.

**No silent normalization performed.**

## 4) Cross-reference integrity

- **XR-001 (binding gap):** C-R3.9 controlling benchmark plan lock does **not** reference a calibration spec hash/path (neither `4561...` nor `7834...`).
- **XR-002 (consistent but pending):** Formal approval records/final decision review consistently reference `4561a3ed...` (DRAFT, not approved). `7834...` is not referenced by current formal-approval records.
- **XR-003 (status agreement with terminology drift):** Final decision review, remaining blockers, consolidated register, and formal approval register all indicate **no formal approvals granted** and **no execution authorization**. Terminology is inconsistent (TERM-001/002).
- **XR-004 (historical distinguishable):** Historical vs current files are distinguishable by path/hash. Binding gap remains for calibration spec in controlling lock.
- **XR-005 (partial run002 binding):** R3.8/R3.9 manifests/source refs bind `run002_drift.py` to `abe61...`; consolidated lock/source-traceability omit explicit run002_drift entry.
- **XR-006 (preserved):** Pilot `NOT_GRANTED`, RUN_002 `NONE`, bounded calibration `NOT_AUTHORIZED`, Workstream D/E `NOT_STARTED` (as recorded). No granted execution authorization found.

## 5) Limitations

- Read-only inspection only; no code execution/tests/rebuilds.
- Did not compare every historical calibration-spec text semantically beyond hash/size/path/manifest references; hashes prove difference but this report does not adjudicate which draft should be controlling.
- Consolidated C-R3.9 lock is benchmark-plan controlling; absence of calibration-spec binding there may be by scope, but it creates a real cross-artifact ambiguity given downstream approval templates reference a spec hash.
- No remediation applied.

## Final verdict

`MULTIPLE_FINDINGS_CONFIRMED`

- **Confirmed drift/binding gap:** two different calibration spec files/hashes exist; current formal records reference `4561...` draft but C-R3.9 controlling lock binds neither spec.
- **Confirmed historical difference (not wrong-binding evidence):** two `run002_drift.py` hashes exist historically (`6520...` r3_1 vs `abe61...` r3_2+); controlling R3.8/R3.9 manifests/source refs point to `abe61...`; consolidated traceability omits run002_drift entry.
- **Confirmed terminology ambiguity:** `TECHNICALLY_ACCEPTED` used for corpus legal/pending items in formal register conflicts semantically with consolidated “LEGAL_CLEARANCE_REQUIRED/NOT_CLEARED_PENDING_LEGAL_REVIEW” and can be misread as legal clearance; no granted approval/clearance/authorization found.

No remediation or execution authorization is granted.
