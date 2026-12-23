# Owner Decision Register (Workstream D Entry)

**Date:** 2026-12-12
**Status:** AWAITING OWNER DECISIONS — NONE GRANTED HERE

Fill/record decisions. Do not mark granted unless owner explicitly provides them.

| Decision ID | Requirement | Decision requested | Options / recommendation | Owner decision | Owner/date | Notes |
|---|---|---|---|---|---|---|
| ODR-D-001 | D-REQ-001/002 | Accept Workstream A/B evidence for D entry (including B non-defect observations) | ACCEPT (recommended) / REJECT | PENDING |  | B observations: RTF fit probe PROBE_MISUSE; NRTF B08 lossy OOV contract-limited |
| ODR-D-002 | D-REQ-003 | C evidence review/waiver for D-entry scope | WAIVE_FOR_D_SCOPE (recommended) / REVIEWED_ACCEPTED_FOR_D_SCOPE / REJECT | PENDING |  | C is INCONCLUSIVE/descriptive; no RUN_002/calibration gate imported |
| ODR-D-003 | D-REQ-004/CAM-ENDPOINT | Primary endpoint/estimand | Approve Option A (eval CE loss+perplexity; paired within-seed delta; descriptive) / other | PENDING |  | See ENDPOINT_AND_ESTIMAND_PROPOSAL.md |
| ODR-D-004 | D-REQ-006 | Model identity + complete training config | PROVIDE/FIX (required; cannot be invented) | PENDING |  | See MODEL_AND_TRAINING_CONFIGURATION_PROPOSAL.md |
| ODR-D-005 | D-REQ-010 | N and seed list | N=3 seeds [42,1337,20261212] (recommended) / N=5 / other | PENDING |  | Max 1 concurrent run; 1 infra rerun max/cell |
| ODR-D-006 | D-REQ-007/CAM-HW/CAM-DET | Runtime target + gap acceptance + determinism policy | APPROVE proposal (recommended) / modify | PENDING |  | See RUNTIME_AND_DETERMINISM_DECISION.md |
| ODR-D-007 | D-REQ-008/CAM-RTF-AUTH | RTF artifact scope/authority | Option A wheels-only (recommended) / Option B interchange set | PENDING |  | See INTERCHANGE_AUTHORITY_DECISION.md |
| ODR-D-008 | D-REQ-009/IR-C2-011 | Semantic equivalence disposition | SCOPE_OUT for wheels-only D (recommended) / require verification | PENDING |  | See SEMANTIC_EQUIVALENCE_DISPOSITION.md |
| ODR-D-009 | D-REQ-004 | CAM-GOOSE-IDENT disposition | Provide model identity (same as ODR-D-004) / block | PENDING |  | No model identity found in evidence |
| ODR-D-010 | D-REQ-011 | Separate Workstream D execution authorization | NOT GRANTED (default). May be issued only after ODR-D-001..009 resolved. | NOT_GRANTED |  | Must remain separate decision |

## Minimum to make D eligible for execution authorization

All ODR-D-001..009 recorded with approving/sufficient decisions + ODR-D-004 model/config fixed. Then ODR-D-010 may be considered as a separate authorization.
