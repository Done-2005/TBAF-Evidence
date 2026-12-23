# Agreements and Disagreements — Nemotron vs DeepSeek (Phase 10)

**Scope:** Comparative analysis of two completed independent advisory reviews. Not a controlled model benchmark. Not project authorization.

## Agreements (evidence-supported)

1. **Execution is blocked / not authorized (strong agreement).**
   - Nemotron Q1/Q12: "execution remains entirely unauthorized and unexecuted" [SUPPLIED FACT]; "No part of the pipeline (pilot, RUN_002, calibration, QW, benchmark, training, inference) is authorized or executed."
   - DeepSeek Q1: "nothing has been executed" [VE], citing lock status `READY_FOR_INDEPENDENT_REVIEW_NOT_ACCEPTED_NOT_EXECUTION_AUTHORIZATION`, `execution_authorized false`, pilot `NOT_GRANTED`, run_002 `NONE`, calibration `NOT_AUTHORIZED`.

2. **Empirical evidence is missing; project is unproven (strong agreement).**
   - Nemotron Q1/Q10: maturity is "design/readiness effort, not a validated research project"; no executed/approved results demonstrating contribution.
   - DeepSeek Q1: "high in control discipline, low in empirical maturity"; "central RTF/NRTF claims remain design-stage hypotheses."

3. **Workstream C is not ready for execution (agreement).**
   - Nemotron Q5: only bounded smokes passed; calibration not executed/authorized; draft spec unapproved.
   - DeepSeek Q5: "design-complete and execution-blocked"; lists concrete missing gates (OD-05, instrumentation calibration, quiet window, runtime freeze/accepted-risk, pilot variance/budget, bindings, formal approvals, legal clearance, explicit written authorization).

4. **Legal/provenance clearance is a real blocker (agreement).**
   - Nemotron Q3/Q7: corpus legal/provenance/use/redistribution/freeze-owner clearance PENDING (NOT CLEARED); synthetic/local declaration not legal clearance.
   - DeepSeek Q3/Q5/Q7: hash identity is not legal clearance; legal/publication gate unresolved.

5. **Runtime is not frozen/reproducibility is unresolved (agreement).**
   - Nemotron Q3/Q8: runtime not frozen/approved, bare-metal non-immutable, missing hashes/image digest/wheel-origin hashes/standalone CUDA toolkit/full thermal telemetry.
   - DeepSeek Q3/Q9: same limits; recommends runtime hash manifest + image digest + freeze/accepted-risk decision.

6. **Process/documentation is heavy relative to empirical progress (agreement).**
   - Nemotron Q6: "heavy on governance and documentation relative to actual research progress."
   - DeepSeek Q6: "ratio of governance artifacts to empirical artifacts is inverted"; cites overlapping registers/memos/manifests with zero executed calibration/benchmark results.

7. **Continue only conditionally (agreement on direction, partial on conditions).**
   - Nemotron Q12: continue conditionally; pause execution until formal approvals, legal/provenance clearance, runtime freeze resolved.
   - DeepSeek Q12: continue but change emphasis; timebox approvals/legal, complete minimum scientific gates, one bounded calibration then one confirmatory benchmark, freeze doc set, no Workstream D/E, fix version ambiguity; methods-paper fallback if approvals time out.

8. **No reviewer recommends execution now (agreement).**
   - Nemotron: "No. Do not execute..." (Q12) / no approval/execution recommendation.
   - DeepSeek: "I cannot and do not authorize any execution; these are recommendations only." (Q12/end).

## Partial agreements

1. **Copy-3 architecture coherence.** Both say architecture internals are not supplied and cannot be validated. DeepSeek (Q2) additionally assesses the surrounding benchmark/decision-method layer as coherent on paper based on lock extract [DS] — documentary, not implementation evidence.
2. **Benchmark/method defensibility.** Both say no execution-validated result exists. Nemotron (Q4) says method is underspecified in its packet; DeepSeek (Q4) says defensible on paper conditional on calibration/variance/power/halfwidth-scale clarity. Difference is largely evidence-exposure driven.
3. **Main risks.** Overlap on measurement validity, runtime reproducibility, approval/legal blockage. Nemotron emphasizes authorization/provenance deadlock; DeepSeek emphasizes measurement/statistical fragility and adds verified artifact-binding risks (Q11).
4. **Next steps.** Overlap on approvals/legal/runtime freeze before execution and bounded calibration first. DeepSeek adds synthetic estimator dry-run, OD-05/halfwidth clarification, CV-n justification, legal-in-parallel, and timebox/descope fallback.
5. **Authorization boundaries.** Both separate technical acceptance from formal approval/execution authorization. Nemotron frames broken approval limbo; DeepSeek credits boundary separation as strength but flags "TECHNICALLY_ACCEPTED" label on legal items as terminology hazard (Q11).

## Disagreements

1. **Benchmark methodology specified/defensible now? (material, evidence-exposure-driven)**
   - Nemotron Q4: "method is not specified well enough to be defensible" (no spec/formulas/acceptance thresholds/statistical plan in supplied context).
   - DeepSeek Q4/Q2: "methodologically defensible on paper" conditional on calibration/variance/power/halfwidth-scale definition; cites A7/CV-A/HOLM-C rules from lock extract.
   - Cause: DeepSeek received lock extract with A7/CV-A/HOLM-C norms; Nemotron prompt did not include that extract.

2. **Artifact-governance inconsistency severity (evidence/access difference).**
   - DeepSeek Q11 reports verified findings: two calibration spec hashes (`BOUNDED_CALIBRATION_EXECUTION_SPECIFICATION.md` `7834...` vs `BOUNDED_CALIBRATION_EXECUTION_SPEC_DRAFT.md` `4561...`) and at least two `run002_drift.py` versions (`6520...` in r3_1 vs `abe6...` later). Also notes register terminology inconsistency.
   - Nemotron did not report these (no workspace inspection shown; inline context only).

3. **Next-milestone framing (question-wording difference).**
   - Nemotron Q9 answered requested 3 milestones (authorization/legal clearance; runtime freeze/cal readiness; bounded calibration if authorized).
   - DeepSeek Q9 answered "evidence would most improve confidence" (different question wording).

## Not assessed / insufficient evidence

- Copy-3 internal architecture correctness/implementation fidelity (both).
- Actual calibration/QW/OD-05/benchmark/RUN_002/pilot results (none).
- Corpus contents/license/legal status beyond supplied statements.
- Runtime actual state beyond supplied notes/hashes.
- Novelty vs prior art.
- Full Nemotron-vs-DeepSeek evidence parity (Nemotron recovered from DB prompt; no standalone Nemotron evidence package).

## Net assessment

- **High-confidence agreement:** blocked/unexecuted/unproven; legal/provenance + runtime freeze unresolved; docs exceed empirical evidence; no execution now.
- **Evidence-sensitive disagreement:** benchmark "underspecified" (Nemotron packet) vs "defensible on paper but unvalidated" (DeepSeek lock extract) — both conditionally supportable given different inputs.
- **Actionable unique DeepSeek finding:** verified spec/version and run002_drift artifact drift; requires project confirmation/binding control (advisory).
