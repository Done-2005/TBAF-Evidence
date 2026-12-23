# STATISTICAL_ANALYSIS_PLAN_V2
Generated: 2026-12-04T08:30:16.429024+05:30
Status: DESIGN_ONLY_NOT_AUTHORIZED

## Primary endpoint
- Status: **UNRESOLVED_BLOCKING**. Candidate: final test loss on frozen test split per run.
- Estimand: mean difference (NRTF-RTF) in final test loss across 5 independent seeds under identical approved config/splits/budgets.
- Fixed-before-execution rule: primary endpoint/estimand must be approved before campaign; **no post-hoc endpoint selection**.

## Secondary endpoints (exploratory unless promoted with approval)
- Train/val/test loss curves, convergence step/AUC, throughput tokens/s, source bytes/chars processed, grad clip/fail counts, checkpoint reload success, runtime.

## Per-seed aggregation
- Report per-seed raw values first. Aggregates: n, mean, sample std, median, min, max.

## Confidence intervals / small n
- Proposed: bootstrap percentile 95% CI (B>=10000) over seeds for mean/median difference; t-interval only as sensitivity if assumptions stated. Requires approval.
- n=5 is low power; CIs descriptive, not proof.

## Paired vs unpaired
- Proposed: paired-by-seed sensitivity + unpaired descriptive summary. Requires approval.

## Missing/invalid/outliers
- No silent drops. Invalid runs excluded from primary effect only with predeclared reason; counted in invalid-rate.
- Outliers: no automatic exclusion; report robust summaries; exclusion requires evidence/approval.

## Multiplicity
- Single predeclared primary endpoint. Secondary exploratory; adjust (Holm/BH) only if promoted to confirmatory pre-execution.

## Practical significance / reruns / early stopping
- Practical threshold: PROPOSED_REQUIRES_APPROVAL.
- Max reruns: PROPOSED max 1 infra-failure rerun/cell; not independent seed.
- Early stopping: no outcome-based stopping; only safety/integrity stops.
- Invalid threshold: PROPOSED >20% invalid in any tokenizer cell => BLOCKED.

## n=5 limitations
- Cannot support definitive small-effect superiority, NL/domain-shift/generalization, or high-confidence tail claims.
- Can support descriptive comparison, variance/stability signal, and go/no-go for larger campaign.
