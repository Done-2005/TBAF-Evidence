# Phase 5 Statistical and Experimental Plan (DRAFT)

**Training status:** TRAINING NOT AUTHORIZED. TRAINING NOT STARTED. NO EXPERIMENTAL RESULTS GENERATED.

## Campaign (full intended)
- 3 arms × 2 datasets × 5 seeds = **30 training runs**.
- Arms: BPE Baseline, Flat RTF, Factored RTF (Experimental Model-Side Representation).
- Datasets: Programming, Mathematics (separate).
- 5 independent seeds per arm per dataset (same seed schedule across arms): proposed `[20261221, 20261222, 20261223, 20261224, 20261225]` (lock at prereg).

## Controls
- Identical underlying train/validation/test documents within each dataset across all arms.
- Tokenizer fitting on train split only (per dataset).
- Comparable ~5M±1% trainable-parameter models.
- Same training budget/schedule/optimizer family where technically comparable; document any required arm-specific adjustment.
- No test data used for fitting/training.

## Per-run recorded fields
- arm identity (name/version/artifact SHA/vocab/config hash)
- dataset identity/split hashes
- seed, init, deterministic settings
- model config + parameter breakdown + checkpoint hash/size
- train/val/test loss, BPB (or NOT COMPARABLE), BPT
- OOV/unknown counts/rates/policy
- reconstruction results (structured RTF; source-text status)
- tokens/bytes processed, wall-clock, step time, tokens/s, bytes/s
- peak CUDA allocated/reserved, GPU-hours, utilization (or NOT MEASURED)

## Statistics (per dataset, per arm)
- Individual seed results (always reported; no hiding).
- Mean, sample standard deviation.
- 95% confidence interval (primary: bootstrap, 10,000 resamples, fixed RNG seed; sensitivity: t-interval df=4). Method documented in lock.
- Pairwise comparisons vs BPE: mean difference + 95% CI; Hedges' g effect size (small-n caveat).
- No merge of programming and mathematics into one score.
- No winner claim from one metric.

## Interpretation rule
Discuss together: BPB (where valid), BPT, OOV, reconstruction, parameter count, and computational cost.  
Five seeds do not establish generalization to every programming language or mathematical domain.

## Acceptance / completeness gate
Not complete until evidence for all three arms is accounted for and integrity-checked for both datasets (including unsupported/incomparable metrics explicitly marked).
