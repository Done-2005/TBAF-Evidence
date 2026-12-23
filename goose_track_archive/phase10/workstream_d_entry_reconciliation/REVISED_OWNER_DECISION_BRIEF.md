# Revised Owner Decision Brief — Workstream D Entry

**Date:** 2026-12-12
**Status:** PREPARED_FOR_OWNER_REVIEW — NOT AN EXECUTION AUTHORIZATION
**Supersedes for review only:** `evidence/phase10/workstream_d_entry_decision_package/D_ENTRY_DECISION_BRIEF.md` (preserved unchanged)
**Reconciliation basis:** `D_ENTRY_RECONCILIATION_REPORT.md`
**`ODR-D-010`:** `NOT_GRANTED`
**Owner approvals granted:** NONE

---

## 1. What changed and why

The original package was honest about being non-authorizing, but four of its technical recommendations contradict repository evidence:

1. **Endpoint:** per-token CE/perplexity is invalid cross-tokenizer and is rejected. Replacement is R1 (conditional BPC), R2 (task endpoint), or R3 (feasibility study).
2. **Model/config:** the package said none exists. A partial Phase 9 config and executed Stage D checkpoints/results exist. The task is to **amend**, not invent.
3. **N/seeds:** the package proposed N=3 with ad hoc seeds. The preregistered design is N=5 `[42–46]`. A reduced design must be an explicit pilot amendment using preregistered seeds.
4. **Interchange:** the package said no artifact set exists. The exact `nrtf_encoded.json`/`rtf_encoded.json` exist with matching SHA-256. Authority is absent; wheels-only is a design change.

Additionally, the blocker inventory is expanded from 6 to all 14 carried-forward blockers plus the 3 open D risks, with corrected statuses.

No owner decision below is granted by this document.

---

## 2. Decision table

| ID | Requirement | Corrected status | Revised decision requested | Recommended option |
|---|---|---|---|---|
| ODR-D-001 | D-REQ-001/002 — accept A/B evidence | B evidence exists; review not recorded | Record D-entry acceptance with corrected counts (NRTF 68 pass / 1 failed / 1 N/A; RTF 68/0/2; regressions 58/58 both) and an adapter contract | ACCEPT with corrections |
| ODR-D-002 | D-REQ-003 — C review/waiver | C INCONCLUSIVE; no D waiver record | Record a **narrow** waiver: D inherits no C performance claim; P10-R-004/006/007 limits preserved; C calibration/RUN_002/pilot/publication not imported | WAIVE_FOR_D_SCOPE (narrow) |
| ODR-D-003 | D-REQ-004/005 — endpoint/estimand | `UNRESOLVED_BLOCKING` | Reject Option A; select R1, R2, or R3; attach analysis rules; R1 conditional on alignment audit | R1 if loss claim required, else R3 |
| ODR-D-004 | D-REQ-006 — model/config | Partial config + executed artifacts exist; fields unresolved | Amend Phase 9 config; fix init, schedule, eval cadence, checkpoint policy, stop criteria, hardware; attach engine feasibility | AMEND, do not invent |
| ODR-D-005 | D-REQ-010 — N/seeds | Preregistered N=5 `[42–46]`; package N=3 ad hoc | Adopt S1 (N=5) or S2 (N=3 pilot, seeds 42–44, no effect claim); reject `1337`/`20261212` | S1, else S2 |
| ODR-D-006 | D-REQ-007 — runtime/determinism | Runtime captured, not approved; policy is PyTorch-specific | Rewrite for Goose; single machine; CPU-only unless separately proven; record actual nondeterminism; accept gaps explicitly | APPROVE REVISED POLICY |
| ODR-D-007 | D-REQ-008 — interchange authority | Artifacts exist/hashes match; `CAM-RTF-AUTH` unapproved | Approve I1 (recorded artifacts) or I2 (regenerate + supersede); name adapter version/hash | I1 (smallest work) |
| ODR-D-008 | D-REQ-009 — semantic equivalence | `IR-C2-011 NOT_VERIFIED` | Record verification (I1) or explicit scope-out with consequences (I2); no silent drop | Verify if I1; scope-out if I2 |
| ODR-D-009 | D-REQ-004 — `CAM-GOOSE-IDENT` | Engine identity missing; checkpoints do not substitute | Provide engine/model-spec artifact path/version/SHA-256; confirm identity object definition | PROVIDE (blocking) |
| ODR-D-010 | D-REQ-011 — execution authorization | `NOT_GRANTED` | Keep `NOT_GRANTED` until ODR-D-001..009 are recorded and approved | NOT_GRANTED |

---

## 3. Evidence pointer per decision

- **ODR-D-001:** `WORKSTREAM_B_SUMMARY.json:4,22-42`; `D_GATE_REQUIREMENT_MATRIX.json:39-42`.
- **ODR-D-002:** `REAL_MODEL_VALIDATION_GATE_LOCK.json:20`; `RISK_AND_BLOCKER_REGISTER.md:33-36`; `WORKSTREAM_C_SUMMARY.json:5-10`; `WORKSTREAM_C_EXIT_ASSESSMENT.md:45`.
- **ODR-D-003:** `CAMPAIGN_CONFIG_V1.json:106-110`; `model_benchmark_config.json:26-29`; `INTERCHANGE_MANIFEST.json:31,43`; `STATISTICAL_ANALYSIS_PLAN_V2.json:42-74`.
- **ODR-D-004:** `model_benchmark_config.json:4-42`; `CAMPAIGN_CONFIG_V1.json:55-85`; `CAMPAIGN_CONFIG_AMENDMENT_V1.json:15-99`; `STAGE_D_RESULTS.json`; `stage_d/checkpoints/*.sha256`.
- **ODR-D-005:** `SEED_REGISTRY_V1.json:7-95`; `CAMPAIGN_CONFIG_V1.json:9-16`; `CAMPAIGN_CONFIG_AMENDMENT_V1.json:7-14`; `REAL_MODEL_VALIDATION_PROTOCOL.md:35`.
- **ODR-D-006:** `RUNTIME_FREEZE_RECORD.json:3,287-296`; `CAMPAIGN_CONFIG_V1.json:99-104`; `GOOSE_CAPABILITY_AND_TRAINING_FEASIBILITY_REPORT.md:139-140`.
- **ODR-D-007:** `CAMPAIGN_CONFIG_V1.json:23-24,32-33`; `INTERCHANGE_MANIFEST.json:19-48`; `RISK_AND_BLOCKER_REGISTER.md:21`.
- **ODR-D-008:** `RISK_AND_BLOCKER_REGISTER.md:12`; `INTERCHANGE_MANIFEST.json:46`; `STAGE_D_LIMITATIONS.md:5`.
- **ODR-D-009:** `CAMPAIGN_CONFIG_AMENDMENT_V1.json:17-20`; `RISK_AND_BLOCKER_REGISTER.md:22`.
- **ODR-D-010:** `OWNER_DECISION_REGISTER.md:19`; `EXECUTION_AUTHORIZATION_BOUNDARIES.md:17,45-46`.

---

## 4. Consequences the owner should see before deciding

1. **Choosing R1 without an alignment audit** would recreate the original defect under a new name. R1 is only defensible if the alignment audit is authorized and passes.
2. **Choosing S2 (N=3 pilot) with an effect claim** would be a protocol deviation and would not be defensible.
3. **Choosing I2 (regenerate)** means D results are not comparable to the historical `STAGE_D_RESULTS.json`; this must be disclosed.
4. **Approving ODR-D-004 without ODR-D-009** still leaves the engine identity unpinned; the gate requires an exact artifact.
5. **Any approval here does not authorize execution.** ODR-D-010 is separate and remains `NOT_GRANTED`.

---

## 5. Minimum path to D eligibility (unchanged in structure)

1. Record ODR-D-001..009 with approving or sufficient decisions.
2. Fix the model/config including engine identity and stop criteria.
3. Fix N/seeds and the endpoint in the separate D authorization.
4. Rewrite the determinism policy for Goose.
5. Resolve or explicitly scope out interchange authority and semantic equivalence.
6. Only then consider ODR-D-010 as a separate, explicit human authorization.

**Stop condition:** this brief ends the Phase 10 reconciliation. It does not start Workstream D.
