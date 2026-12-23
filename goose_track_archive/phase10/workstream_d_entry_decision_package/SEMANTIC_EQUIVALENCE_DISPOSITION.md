# Semantic Equivalence Disposition (D-REQ-009)

**Date:** 2026-12-12
**Status:** PROPOSAL FOR OWNER APPROVAL — NOT APPROVED

## Evidence

- IR-C2-011 (Cycle 2/4, carried forward): **NOT_VERIFIED** — "Semantic equivalence historical vs regenerated interchange not verified." (`planning/RISK_AND_BLOCKER_REGISTER.md`)
- D gate hard gate: "Semantic equivalence (historical vs regenerated interchange) resolved or explicitly scoped out".
- No verification record found.

## Options

### Option A (recommended if D is wheels-only): Explicit scope-out
- Declare IR-C2-011 NOT VERIFIED and OUT OF SCOPE for Workstream D.
- D makes no claim about historical vs regenerated interchange semantic equivalence.
- Condition: D uses only A-verified tokenizer wheels (D-REQ-008 Option A).

### Option B: Verify before D
- Requires authorized technical work to compare historical vs regenerated interchange artifacts (exact sets, hashes, semantic comparison procedure, result record).
- Not performed; would need separate scoped authorization.

## Recommendation

Option A, conditioned on D-REQ-008 Option A.

## Owner decision required

- [ ] Scope out IR-C2-011 for wheels-only D (accept not-verified limitation)
- [ ] Require verification before D (blocks D; requires separate work)
