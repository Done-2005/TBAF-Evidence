# Remediation Decision Proposal (Phase 10 / Workstream C)

**Verdict:** `REMEDIATION_PROPOSAL_COMPLETE`  
**Date:** 2026-12-11  
**Status:** PROPOSAL ONLY — NO REMEDIATION AUTHORIZED. NO APPROVAL/LEGAL CLEARANCE/EXECUTION AUTHORIZATION GRANTED.  
**Source forensic package:** `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/reviews/ARTIFACT_BINDING_FORENSIC_2026-12-11/` (`MULTIPLE_FINDINGS_CONFIRMED`)

## Objective
Propose the minimum evidence-based remediation decisions/actions for confirmed Findings A-C. Planning/decision analysis only. No existing files modified.

## Finding A — Calibration specification identity (CONFIRMED)

### Confirmed evidence
- Earlier spec: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_calibration_decision_package/BOUNDED_CALIBRATION_EXECUTION_SPECIFICATION.md` — SHA-256 `7834c1bd34aaab012eb565f2cbdf844ab528bd71fa8078fe446b11fe4d187cbe` (7053 bytes), historical package manifest entry.
- Later draft: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_technical_decision_reconciliation/BOUNDED_CALIBRATION_EXECUTION_SPEC_DRAFT.md` — SHA-256 `4561a3edfe2b37f3e5bc7482f870f4b518cced7d20944fa36dc3378fd653f570` (8358 bytes), reconciliation manifest entry.
- Different files/content. Current downstream formal-approval records reference `4561...` (DRAFT, not approved). `C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json` binds neither spec. Neither spec is formally approved.

### Necessary decisions to establish one canonical specification (required before remediation)
1. **D-A1 (Authorized protocol/project owner, human):** Identify the single canonical calibration-spec candidate for bounded-calibration planning/approval: `4561...`, `7834...`, or a new superseding spec. No assistant selection.
2. **D-A2 (Owner):** Commission/accept a material-difference review of 7834 vs 4561 (scope, stop conditions, thresholds, sample rules, operator duties, authorization boundaries, evidence requirements). Decide: accept one as-is / produce superseding draft / reject both and re-draft.
3. **D-A3 (Owner):** Explicitly approve the canonical spec by exact path+SHA-256. Spec approval remains separate from execution authorization.

### Existing records requiring explicit binding references (after D-A1-D-A3; do not rewrite history)
- Controlling/binding context (only by authorized lock amendment): `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json` and/or `SOURCE_TRACEABILITY.json` (currently binds neither spec).
- Decision/review records to supersede/addendum (new artifacts): `workstream_c_final_decision_review/CONSOLIDATED_DECISION_REGISTER.json`, `FINAL_TECHNICAL_DECISION_REVIEW.md`, `REMAINING_APPROVALS_AND_BLOCKERS.md`.
- Formal-approval records to supersede/reissue only if owner authorizes: `workstream_c_formal_approval/SPEC_RUNTIME_BUDGET_BINDING_DECISIONS.json`, `CAL001_CAL008_FORMAL_DECISION_RECORDS.json`, `BOUNDED_CALIBRATION_AUTHORIZATION_TEMPLATE.json`, `FORMAL_APPROVAL_PACKAGE.json` (+ manifest). Historical originals preserved.
- New additive binding amendment artifact (preferred minimal path) referencing both historical hashes and the selected canonical hash.

### Human/protocol-owner approvals required
- Authorized protocol/project owner (human) for D-A1/D-A2/D-A3 and any controlling-record amendment.
- Any lock-package amendment requires new manifest/hash for amended package.
- Legal/provenance/corpus approvals remain separate and pending.

### Historical preservation
- Preserve both existing spec files unchanged in place as historical evidence.
- Any superseding record must cite both historical hashes and state "supersedes for binding purpose only" (or equivalent explicit scope).

### If materially different requirements exist
- Do not bind either spec by convenience/recency.
- Produce a comparison artifact listing material deltas.
- Owner decides accept-one / supersede / re-draft.
- Superseding draft = new versioned filename, new SHA-256, new manifest, fresh approval cycle. No in-place overwrite.

## Finding B — run002_drift.py identity (CONFIRMED)

### Confirmed evidence
- Current bound hash: `abe61efb151e5e2d4e96bed89276d03afb2ea3e97b389ebdc4f787e0b5f0ed70` (4664 bytes). Byte-identical in r3_2/r3_3/r3_4/r3_8/r3_9/r39_ir_002_condition_remediation/r39_ir_002_route_a_remediation copies.
- Historical r3_1 hash: `6520e32cd5033ed4d4101c6dd6140538ae152593c6f7545e95a92921d9f5bc35` (4036 bytes), different.
- Bound by: `workstream_c_r3_8/C_R3_8_MANIFEST.sha256`, `workstream_c_r3_9/C_R3_9_MANIFEST.sha256`, `workstream_c_r3_9/_SOURCE_REFS.json`; referenced by final decision review.
- Omitted from: `workstream_c_r3_9_consolidated_plan_lock/SOURCE_TRACEABILITY.json` (other run_002 impl files listed, run002_drift omitted) and no explicit hash in `C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json`.

### Minimum traceability correction (proposed, not executed)
1. **Preferred (additive, no controlling-file edit):** New traceability clarification evidence note (or addendum package) stating canonical controlling implementation for C-R3.8/C-R3.9 = `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/run002_drift.py`, SHA-256 `abe61...`; `workstream_c_r3_1/.../run002_drift.py` SHA-256 `6520...` is historical/non-controlling. Cite existing manifests/_SOURCE_REFS.
2. **If owner authorizes lock-package edit:** Add explicit run002_drift entry to `workstream_c_r3_9_consolidated_plan_lock/SOURCE_TRACEABILITY.json` (path + hash `abe61...`), then regenerate only `workstream_c_r3_9_consolidated_plan_lock/CONSOLIDATED_PLAN_LOCK_MANIFEST.sha256` in same authorized change. No code copy changes.
3. Do not delete/rewrite historical r3_1 copy. Do not replace implementation.

## Finding C — Approval terminology (CONFIRMED)

### Confirmed evidence
- `workstream_c_formal_approval/FORMAL_APPROVAL_STATUS_REGISTER.json`: corpus items `CORPUS-AUTHORSHIP-PROVENANCE`, `CORPUS-LICENSE`, `CORPUS-RESEARCH-USE`, `CORPUS-REDISTRIBUTION-PUBLICATION`, `CORPUS-FREEZE-CHANGE-CONTROL-OWNER` marked `technical_status=TECHNICALLY_ACCEPTED` while formal status is `PENDING_LEGAL_REVIEW`/`PENDING_HUMAN_APPROVAL` (TERM-001). Rules state "Technical acceptance is not formal approval" but not "not legal clearance."
- Conflicts semantically with `CONSOLIDATED_DECISION_REGISTER.json` (`CORPUS-PROVENANCE-LEGAL`: `LEGAL_CLEARANCE_REQUIRED`, `NOT_CLEARED_PENDING_LEGAL_REVIEW`, `NOT_AUTHORIZED`).
- TERM-002: `RUNTIME-FREEZE-CHOICE-A` / `FINAL-PRELAUNCH-BINDINGS` labeled `TECHNICALLY_ACCEPTED` in formal register vs `RECOMMENDED_PENDING_FORMAL_APPROVAL`/`PENDING_OWNER_SELECTION` in consolidated register.
- TERM-003: broad `TECHNICALLY_ACCEPTED` label; guards exist (no APPROVED items; bounded calibration NOT_AUTHORIZED) but ambiguous.

### Proposed terminology/state-separation rules (for future corrective policy/record)
Separate fields/states (no overloaded "accepted" label):
- **technical_assessment:** `NOT_ASSESSED | ASSESSED_TECHNICAL_RISK_NOTED | TECHNICALLY_SUPPORTED_PENDING_REVIEW | TECHNICALLY_REJECTED`
- **provenance_verification:** `NOT_VERIFIED | VERIFIED_TECHNICAL_IDENTITY_ONLY | PROVENANCE_CONTESTED | VERIFIED_PROVENANCE` (identity/hash/lineage only; not legal rights)
- **legal_clearance:** `NOT_REQUESTED | PENDING_LEGAL_REVIEW | LEGALLY_CLEARED | LEGALLY_REJECTED | LEGALLY_CONDITIONED` (authorized legal reviewer/rights holder/counsel only)
- **human_approval:** `NOT_REQUESTED | PENDING_HUMAN_APPROVAL | APPROVED | REJECTED | DEFERRED`
- **formal_protocol_approval:** `NOT_REQUESTED | PENDING_FORMAL_PROTOCOL_APPROVAL | APPROVED | REJECTED | DEFERRED`
- **execution_authorization:** `NOT_AUTHORIZED | AUTHORIZED_BOUNDED_SCOPE | REJECTED | REVOKED`

Mandatory rule: "Technical assessment/support is not provenance verification, not legal clearance, not human approval, not formal protocol approval, and not execution authorization. Legal clearance may be granted only by an authorized legal reviewer/rights holder/counsel. Execution authorization may be granted only by an explicit authorized record within approved scope."

### Corrective handling (minimal)
- Do not rewrite historical registers in place.
- Create a new superseding clarification register/addendum mapping existing items to separated states; preserve all pending/not-cleared/not-authorized states unless an explicit authorized decision exists (none evidenced).
- Map corpus legal items to `provenance_verification=VERIFIED_TECHNICAL_IDENTITY_ONLY` (only where existing identity evidence supports) and `legal_clearance=PENDING_LEGAL_REVIEW` / appropriate human approval pending / `execution_authorization=NOT_AUTHORIZED`.

## Minimal remediation strategy (dependency-ordered)
See `REMEDIATION_DEPENDENCY_PLAN.json`.
1. A: material-difference review (new evidence artifact).
2. A: owner canonical-selection decision record.
3. A: superseding spec only if required (new hash/manifest).
4. A: binding amendment/superseding approval records (no in-place rewrite).
5. B: additive traceability clarification (preferred) or authorized lock-package traceability edit.
6. C: terminology/state-separation policy.
7. C: superseding clarification register/addendum.
8. Post-remediation read-only cross-reference audit.

## Risk and consistency analysis
See `RISK_AND_SCOPE_IMPACT.md`.
- A: could alter calibration scope/method/statistical assumptions if wrong spec selected; blocking before any future bounded calibration authorization consideration.
- B: documentary only if limited to abe61 traceability; no method/code change; recommended before authorization.
- C: high risk of implying unauthorized legal clearance/approval; blocking before any future bounded calibration authorization consideration.
- No proposed correction changes approval/authorization state.

## Exact decisions still required before any remediation can be authorized
1. **D-A1:** Owner selects canonical calibration-spec candidate (4561 / 7834 / new superseding) — no assistant selection.
2. **D-A2:** Owner reviews material differences and decides accept/supersede/re-draft.
3. **D-A3:** Owner formally approves canonical spec by exact path+SHA-256 (if approving).
4. **D-B1:** Owner authorizes run002_drift traceability amendment scope (additive note vs lock-package edit).
5. **D-C1:** Owner (+ legal reviewer/counsel input for legal-state semantics) approves terminology/state-separation policy.
6. **D-C2:** Owner authorizes superseding clarification register/addendum (no historical rewrite).
7. **D-EXEC-BOUNDARY:** Owner reaffirms remediation does not grant calibration/QW/OD-05/RUN_002/pilot/training/inference/Workstream D/E authorization.
8. **External blockers unchanged (blocking for execution, not satisfied by this proposal):** formal human/protocol approvals, legal/provenance clearance, runtime freeze/accepted-risk, OD-05, instrumentation calibration evidence, quiet window evidence, pilot variance/budget, final bindings, explicit bounded calibration authorization.

**No remediation or research execution is authorized by this task.**
