# Risk and Scope Impact (Remediation Proposal)

**Status:** PROPOSAL ONLY — NO REMEDIATION AUTHORIZED.  
**Source:** `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/reviews/ARTIFACT_BINDING_FORENSIC_2026-12-11/` (verdict `MULTIPLE_FINDINGS_CONFIRMED`).

## Scope boundary
This document proposes minimal documentary/binding corrections only. It does not select a canonical calibration spec, does not modify code/data/manifests, does not grant approvals/legal clearance/execution authorization, and does not change project phase.

## Per-finding impact analysis

### Finding A — Calibration specification identity (7834 vs 4561)
- **Could alter benchmark methodology?** *Potentially YES if handled incorrectly.* The two spec files are different (7053 vs 8358 bytes, different hashes). Selecting/superseding a spec without material-difference review could change calibration scope, thresholds, stop conditions, or operator requirements. The proposal therefore requires a material-difference review and explicit owner decision before any canonical binding.
- **Could change calibration scope or statistical assumptions?** *Potentially YES.* Unknown until material-difference review is completed. No assumption is made that 4561 and 7834 are method-equivalent.
- **Could affect RUN_002 implementation identity?** No direct code effect. But calibration spec may constrain how/when RUN_002 evidence is interpreted; wrong canonical spec could create governance mismatch.
- **Could imply approval not granted?** Yes, if a draft is labeled "canonical/approved/authorized" without decision record. Proposal forbids this.
- **Must be resolved before future bounded calibration authorization can be considered?** **YES (blocking).** A single canonical, explicitly approved calibration spec (exact path+SHA-256) must be bound before any bounded calibration authorization can be considered. Current state: neither spec approved; controlling lock binds neither.

### Finding B — run002_drift.py identity (abe61 bound; 6520 historical; consolidated traceability omission)
- **Could alter benchmark methodology?** No, if limited to documentary traceability amendment referencing already-bound hash `abe61...`. Must not change code or select r3_1.
- **Could change calibration scope or statistical assumptions?** No.
- **Could affect RUN_002 implementation identity?** No if documentary only. It would reduce ambiguity by making existing binding explicit in consolidated traceability. Replacing/retargeting hash would affect identity and is forbidden without separate authorized decision.
- **Could imply approval not granted?** Low risk; traceability note is not approval.
- **Must be resolved before future bounded calibration authorization can be considered?** **RECOMMENDED YES (low-effort, high-clarity).** Not a code defect, but consolidated traceability should explicitly include run002_drift.py `abe61...` to remove avoidable ambiguity.

### Finding C — Approval terminology ambiguity
- **Could alter benchmark methodology?** No.
- **Could change calibration scope or statistical assumptions?** No.
- **Could affect RUN_002 implementation identity?** No.
- **Could imply approval not granted?** **YES — core risk.** Current labels can be misread as legal clearance/provenance clearance or as more than pending status. Any correction must explicitly preserve pending/not-cleared/not-authorized states.
- **Must be resolved before future bounded calibration authorization can be considered?** **YES (blocking).** Terminology/state separation must make clear that technical acceptance != provenance verification != legal clearance != human/formal protocol approval != execution authorization, especially for corpus legal items currently marked TECHNICALLY_ACCEPTED / PENDING_LEGAL_REVIEW.

## Cross-cutting risks
| Risk | Impact | Mitigation |
|---|---|---|
| Silent canonical-spec selection | High governance/provenance defect | Require D-A1/D-A2 owner decision; no assistant selection |
| Rewriting historical registers | Audit-history loss | Additive/superseding records only; preserve originals |
| Manifest/hash churn in controlling lock package | Traceability noise | Prefer additive amendment artifact; amend lock package only when explicitly authorized |
| Terminology "cleanup" that upgrades status | Unauthorized approval/legal clearance | Superseding clarification must map to same or stricter pending states unless explicit authorized decision exists |
| Conflating doc remediation with execution readiness | Boundary violation | Every remediation artifact must state "no execution authorization granted" |
| Superseding spec introduces method changes | Benchmark/calibration validity risk | Material-difference review + owner approval + fresh hash/manifest + no execution |

## Issues that must be resolved before a future bounded calibration authorization can be considered
1. **A (blocking):** Canonical calibration spec selected by authorized owner, material differences resolved, spec approved by exact hash/path, and binding made unambiguous.
2. **C (blocking):** Terminology/state separation corrected so technical acceptance cannot be read as legal clearance/approval/authorization; corpus legal states remain pending unless explicitly cleared by authorized legal decision.
3. **B (recommended before authorization):** Consolidated traceability explicitly binds `run002_drift.py` `abe61...` (and notes `6520...` historical only).
4. **Existing external blockers remain (unchanged):** formal human/protocol approvals, legal/provenance clearance, runtime freeze/accepted-risk, OD-05, instrumentation calibration evidence, quiet window evidence, pilot variance/budget, final bindings, explicit bounded calibration authorization. Remediation proposal does not satisfy these.
