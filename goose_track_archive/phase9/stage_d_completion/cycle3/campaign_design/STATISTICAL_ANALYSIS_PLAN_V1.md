# STATISTICAL_ANALYSIS_PLAN_V1
Generated: 2026-12-04T08:17:27.989574+05:30
Status: DESIGN_ONLY_NOT_AUTHORIZED

## 1. Scope
Plan for exactly 5 independent seeds per tokenizer (10 runs total) on frozen synthetic Stage D corpus. Small sample size limits inferential strength.

## 2. Endpoints
- **Primary (proposed, requires approval)**: final test loss or task metric defined by approved Goose eval procedure on frozen test split, reported per seed. UNRESOLVED until eval metric is finalized.
- **Secondary**: train/val loss curves, convergence step, throughput (tokens/s, source-bytes/s), gradient clip/fail counts, checkpoint reload success, runtime.
- **Comparability caveat**: token-level metrics not cross-tokenizer comparable unless normalized and mathematically justified.

## 3. Per-seed reporting
For every run: seed, tokenizer, all config hashes, raw metric values, eval split counts, tokens/source-bytes processed, exit status, anomalies.

## 4. Aggregate reporting
Per tokenizer/metric: n, mean, std (sample), median, min, max, 95% CI. With n=5, CI is wide; report as descriptive uncertainty, not strong proof.

## 5. Comparative analysis
- Use paired analysis by seed only when runs are intentionally paired by same seed/config and pairing assumption is justified; otherwise unpaired/descriptive.
- Report effect size (absolute diff, relative diff) with uncertainty.
- If normality/independence assumptions are doubtful, prefer bootstrap CI or descriptive nonparametric summary; state assumptions.
- **Do not** claim significance as substitute for effect size or practical relevance.

## 6. Missing/failure/outliers
- Missing run: NOT silently dropped; status recorded. Analysis reports complete-case n and sensitivity note.
- Failed/crashed/diverged run: record under FAILURE_STOP_EXCLUSION_POLICY; excluded from aggregate only with predeclared reason.
- Outliers: no automatic exclusion; investigate and report. Any exclusion requires documented cause.

## 7. Multiple comparisons
If multiple endpoints tested, label primary vs secondary; control/report multiplicity (e.g., Holm/BH) or explicitly state exploratory.

## 8. Power/limits
n=5 per group is low power for small/moderate effects. Protocol must state "inconclusive" when CIs overlap materially or effect is smaller than measurement noise. No definitive winner claim from underpowered or confounded metrics.
