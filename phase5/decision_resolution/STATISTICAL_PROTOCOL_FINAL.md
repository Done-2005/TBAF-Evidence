# Statistical Protocol (Final Draft for Owner Review)

**Status:** DRAFT. NOT LOCKED.

## Design
- Arms: BPE Baseline, Flat RTF, Factored RTF (Experimental Model-Side Representation).
- Datasets: Programming, Mathematics (independent; no merged score).
- Seeds: 5 per arm per dataset. Proposed fixed schedule: `[20261221,20261222,20261223,20261224,20261225]`.
- Total planned runs: 3 × 2 × 5 = 30.

## Per-run reporting (mandatory)
All individual seed results reported (no hiding). Fields: arm/dataset/seed, config hash, tokenizer identity hash, split hash, param counts, train/val/test loss, BPB or NOT COMPARABLE, BPT, OOV counts/rates/policy, structured reconstruction, source-text reconstruction status, tokens/bytes, wall-clock, step time, tokens/s, bytes/s, peak alloc/reserved VRAM, GPU-hours, checkpoint SHA-256, status.

## Aggregate statistics (per dataset × arm × metric)
- n, mean, sample standard deviation.
- 95% CI: bootstrap percentile (10,000 resamples, fixed RNG seed) as primary; t-interval (df=4) as sensitivity. Label method.
- Pairwise difference vs BPE: mean difference and 95% CI.
- Effect size: Hedges' g (bias-corrected) with small-sample caution.

## Missing-run / exclusion rules
- No silent reruns/replacements. Failed/incomplete runs remain in manifest with status/log/error.
- Primary analysis uses completed valid runs only; report n actually used.
- Any exclusion requires pre-specified technical reason (e.g., OOM before first eval, corrupted checkpoint hash mismatch) documented in run manifest.
- If a seed fails, do not substitute a different seed unless owner approves a prereg amendment.

## Interpretation limits
- 5 seeds = limited uncertainty resolution; do not claim broad generalization to all programming languages or math domains.
- No winner from one metric. Discuss BPB (where valid), BPT, OOV, reconstruction, params, compute together.
- RTF BPB may be NOT COMPARABLE; do not force ranking on invalid metric.
