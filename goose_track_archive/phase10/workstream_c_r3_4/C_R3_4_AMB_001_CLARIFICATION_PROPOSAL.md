# C-R3.4 AMB-001 Clarification Proposal (NON-AUTHORITATIVE)

- Status: PROPOSAL ONLY ? NOT ACCEPTED, NOT FROZEN, NOT A PROTOCOL AMENDMENT
- Scope: COND-07-04 / Holm multiplicity / adjusted-p sequence (A10 has no p-value gate)

## Exact inspected sources
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_amendment/c_r2_2_remediation/AMENDMENT_CONDITIONS.json` (sha256 `e12150da095689e63d85126c5b947233bf114a3586e8eeb3d049bec86ee1a60e`)
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_amendment/c_r2_2_remediation/STATISTICAL_DESIGN_REVISION.md` (sha256 `bbfa7bca2a445410cbf4faa579b4fe8d2efba92d04b92707ac782d500016d030`)
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_amendment/c_r2_2_remediation/REVIEW_FINDING_TRACEABILITY.json` (sha256 `0b6be00355daf5f47393ee8511b8c8292b4e84dce43e09c1be9c7f7fc51854c3`)

## What C-R2.2 freezes (accepted)
- COND-07-04: Holm family = enumerated set of directly comparable cell-metric comparisons in combined analysis; exact list, alpha 0.05 and the adjusted-p sequence are frozen in the plan lock; tokenizer-native metrics excluded.
- A10 winner predicate: no p-value/sign-test/Holm gate component.

## What is not frozen / unresolved
- Which p-value statistic is to be Holm-adjusted (sign test? bootstrap-derived? other?) and on which data (per-schedule/per-comparison/combined).
- Whether adjusted p-values are reporting-only or decision-affecting.
- How to reconcile "adjusted-p sequence frozen in plan lock/STATISTICAL_SUMMARY" with A10 having no p-value gate.

## C-R3.4 handling (conservative)
- No p-value statistic fabricated.
- No adjusted-p sequence fabricated.
- `holm_adjusted_p_values_status = BLOCKED_PENDING_PROTOCOL_DEFINED_P_VALUE_SOURCE`.
- No p-value/holm winner gate used; config rejects `p_value_winner_gate=true`.

## Formal clarification needed (requires separately versioned approved amendment)
1. State the exact p-value statistic and input data to be Holm-adjusted, OR state Holm adjusted-p is reporting-only and not required for A10.
2. If reporting-only but required by COND-07-04, define the statistic and freeze the adjusted-p computation source in plan-lock schema.
3. If no valid p-value statistic is frozen, amend COND-07-04 to remove/replace adjusted-p sequence requirement.

Until accepted: **AMB-001 remains BLOCKED_PENDING_FORMAL_PROTOCOL_CLARIFICATION and execution-blocking.**
