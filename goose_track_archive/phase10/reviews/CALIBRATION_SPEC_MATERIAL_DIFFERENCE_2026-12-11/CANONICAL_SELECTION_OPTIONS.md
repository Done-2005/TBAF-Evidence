# Canonical Selection Options (Decision Support Only)

**Status:** NO CANONICAL SPEC SELECTED. NO RECOMMENDATION. Owner decision required.

## Path A — Select Specification A (earlier) subject to owner approval
- **Spec:** `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_calibration_decision_package/BOUNDED_CALIBRATION_EXECUTION_SPECIFICATION.md`
- **SHA-256:** `7834c1bd34aaab012eb565f2cbdf844ab528bd71fa8078fe446b11fe4d187cbe`

### Advantages
- Simpler/shorter draft (7053 B); already manifested in its package.
- Explicitly states no thresholds self-approved (avoids embedding contested numeric gates if owner prefers to decide later).
- Historical provenance clear (calibration decision package).

### Risks
- Materially looser/less specified than B: no 3x120 standard run structure, no confidence class, weaker missing/gap rules (>5 consecutive or >10% vs B's zero-missing/0.100s gap tolerance), different overhead rule (50ms/5%/200ms cycle vs p95<=200ms/max<=500ms per collector per tick), fewer required schema fields/artifacts.
- Conflicts with current pending formal-approval records that already reference Spec B hash/path (`SPEC_RUNTIME_BUDGET_BINDING_DECISIONS.json`, `BOUNDED_CALIBRATION_AUTHORIZATION_TEMPLATE.json`, CAL decision records references).
- Missing explicit gates present in B (budget approval, corpus freeze/change-control owner + legal clearance, final prelaunch bindings, spec hash/version approval, post-approval execution boundary).
- May be insufficient as an execution contract without additional binding decisions.

### Required changes (if chosen)
- Owner records explicit selection of A by hash/path (new decision record; no silent selection).
- Supersede/addendum current formal-approval records that reference B (or explicitly rebind them to A) — but preserve historical records unchanged.
- Resolve material deltas vs B (thresholds/run structure/artifacts/gates): either accept A's looser contract explicitly or create superseding spec.
- Bind canonical spec in C-R3.9 lock context via authorized amendment/addendum if desired.

### Approval requirements
- D-A1/D-A2/D-A3 owner decisions.
- Explicit owner approval of A by exact hash.
- Re-approval/review of any downstream records rebound from B to A.

### Statistical/experimental assumptions change?
- Yes vs B: different run structure, missing/gap/overhead thresholds, restart policy, evidence volume, confidence interpretation.

### Required downstream revalidation
- Revalidate formal approval package references (B->A).
- Revalidate CAL-001..008 evidence mapping and stop/threshold assumptions.
- Reconfirm resource budget/overhead limits and artifact schema expectations.

## Path B — Select Specification B (later reconciliation draft) subject to owner approval
- **Spec:** `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_technical_decision_reconciliation/BOUNDED_CALIBRATION_EXECUTION_SPEC_DRAFT.md`
- **SHA-256:** `4561a3edfe2b37f3e5bc7482f870f4b518cced7d20944fa36dc3378fd653f570`

### Advantages
- More explicit/run-ready as a draft contract: 3x120 standard structure, confidence classes, detailed schema/required artifacts, explicit CAL-001..008 thresholds/invalidations, raw-vs-summary consistency check.
- Already referenced by current pending formal-approval records (spec binding/template/CAL decision refs).
- Explicitly enumerates approval/authorization gates and post-approval boundary.

### Risks
- Not formally approved; not bound by C-R3.9 controlling lock.
- Materially stricter/different from A; some thresholds may be harder to satisfy (0 missing timestamps, 0.100s gap tolerance, overhead p95<=200ms/max<=500ms per collector per tick, no 0.5s probe). Could invalidate runs that might have been acceptable under A.
- Contains specific numeric/calibration decisions that still require owner/legal/budget/runtime approvals.
- Larger/more complex; risk of hidden assumptions (e.g., GPU sustained >=95% for >60s => INVALID/ABORT) needing owner acceptance.

### Required changes (if chosen)
- Owner records explicit selection of B by hash/path (new decision record).
- Confirm no material-difference objections vs A (owner acceptance of stricter rules).
- Bind B explicitly in controlling-lock context via authorized additive amendment/addendum (C-R3.9 currently binds neither).
- Ensure CAL-001..008 threshold values in B are the exact values owner intends to approve (they are currently pending).

### Approval requirements
- D-A1/D-A2/D-A3 owner decisions.
- Explicit owner approval of B by exact hash (CAL-SPEC-APPROVAL).
- CAL-001..008, runtime freeze/accepted-risk, budget, final prelaunch bindings, corpus freeze/change-control owner + legal clearance, bounded live calibration authorization remain required as listed.

### Statistical/experimental assumptions change?
- Yes vs A: stricter thresholds, fixed run structure, confidence classification, restart policy, artifact/schema requirements.

### Required downstream revalidation
- Confirm current formal records referencing B remain correct after owner review (paths/hashes already match).
- Validate that implementation/evidence collection plan can produce B's required schema/artifacts.
- Confirm controlling-lock binding strategy.

## Path C — Produce a new superseding specification (owner-authorized)
- **Spec:** NEW (path/hash TBD only if authorized later)

### Advantages
- Can resolve material conflicts between A and B explicitly.
- Can cleanly bind one canonical hash and remove ambiguity.
- Can incorporate owner decisions on disputed thresholds/structure/gates.

### Risks
- Highest process cost/time.
- Creates a new unapproved draft requiring fresh review/approval cycle.
- Risk of introducing new inconsistencies if not tightly scoped.

### Required changes (if chosen)
- Owner decision D-A2 to supersede.
- Draft new versioned spec file (new filename) preserving A and B unchanged.
- Material-difference disposition table mapping each A/B delta to resolved decision.
- New SHA-256 manifest, new approval records, rebinding of downstream references.

### Approval requirements
- D-A1/D-A2/D-A3 plus fresh CAL/spec approvals as applicable.
- Owner approval of superseding spec by exact hash.

### Statistical/experimental assumptions change?
- Depends on chosen content; must be explicitly documented in superseding spec.

### Required downstream revalidation
- Full downstream rebinding (formal approval package, decision registers, lock binding/addendum, evidence templates).
- Reconfirm all threshold/assumption-sensitive artifacts.

## Comparison note (neutral)
- B is newer and more referenced by current pending formal records, but recency/frequency is **not** a selection criterion.
- A is older and less prescriptive; simplicity is not a selection criterion either.
- The only defensible selection basis is an explicit owner decision after material-difference acceptance.
