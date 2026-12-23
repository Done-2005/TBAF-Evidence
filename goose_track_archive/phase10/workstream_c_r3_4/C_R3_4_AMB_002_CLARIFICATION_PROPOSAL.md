# C-R3.4 AMB-002 Clarification Proposal (NON-AUTHORITATIVE)

- Status: PROPOSAL ONLY ? NOT ACCEPTED, NOT FROZEN, NOT A PROTOCOL AMENDMENT
- Scope: A7 / AC-07a-R block-level CV definition

## Exact inspected sources
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_amendment/c_r2_2_remediation/STATISTICAL_DESIGN_REVISION.md` (sha256 `bbfa7bca2a445410cbf4faa579b4fe8d2efba92d04b92707ac782d500016d030`, #7 Per-metric pass rule)

## Frozen by A7 (accepted)
- CV is block-level (not per-pair favorable ratios).
- Threshold: block-level CV <= 0.10.
- Applied per key directly comparable warm cell-metric (and CI halfwidth rule also applies).

## Not explicitly frozen (implementation choices / unresolved)
- Sample vs population standard deviation (ddof).
- Denominator definition when mean is zero/near-zero.
- Per-tokenizer-side vs combined CV.
- Cross-schedule pooling vs per-schedule CV.
- Aggregation (max side, mean, etc.).
- Whether CV computed separately per schedule or across schedules.

## C-R3.4 handling (transparent, not promoted to frozen)
- Uses block-level medians per tokenizer side across schedules (fixes F-003).
- Uses sample std (ddof=1) and max(side CV); zero-mean non-constant -> inf (fail-closed).
- Records method/inputs and `AMB_002_UNRESOLVED` in comparison output.
- Does not claim these choices are frozen protocol requirements.

## Formal clarification needed (requires separately versioned approved amendment)
1. Specify CV formula (ddof, denominator, zero/near-zero handling).
2. Specify observation set (per tokenizer side? per schedule? pooled across schedules?) and aggregation rule.
3. Specify pass/fail when CV undefined.

Until accepted: **AMB-002 remains BLOCKED_PENDING_FORMAL_PROTOCOL_CLARIFICATION and execution-blocking for strict conformance.**
