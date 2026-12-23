# Statistical Power Analysis (Phase 5B Planning)

Generated: 2026-12-17 (planning pass)  
Status: **PLANNING ONLY. No runs.**

## 1. Phase 5 observed variability (pilot evidence, verified)

Source: `results/aggregate_stats.json` / Phase 5 audit (n=5 seeds per arm/dataset).

| Dataset | Arm | Test BPT mean | SD | Spread |
|---|---|---:|---:|---:|
| MBPP | BPE | 54.134 | 1.627 | 4.36 |
| MBPP | Flat RTF | 7.825 | 0.442 | 1.27 |
| MBPP | Factored RTF | 7.020 | 0.251 | 0.68 |
| GSM8K | BPE | 9.351 | 0.040 | 0.11 |
| GSM8K | Flat RTF | 4.922 | 0.089 | 0.25 |
| GSM8K | Factored RTF | 4.919 | 0.089 | 0.24 |

**Caution:** MBPP BPE is invalid/overfit (unstable, huge absolute loss). GSM8K is stable but the metric is tokenizer-stream BPT (not byte-comparable). SDs are pilot estimates with high uncertainty at n=5.

## 2. Why n=5 is insufficient

- CI width is dominated by sampling noise; bootstrap percentile CIs are unstable at n=5.
- Hedges g / t-based inference have low power and poor variance estimates.
- A single outlier seed materially moves mean/SD.
- n=5 is acceptable for execution smoke checks, not confirmatory superiority claims.

## 3. Approximate power sizing (planning)

Two-sample, two-sided approximation: `n ≈ 2 * ((z_{1-α/2} + z_{power}) * sd / delta)^2` (normal approx; pilot SD uncertainty means real requirement may be higher).

Using α=0.05 (z=1.96), power=0.80 (z=0.84), sd=0.09 (GSM8K RTF BPT pilot):

| Target delta (BPT) | Pilot SD | Approx n/group |
|---:|---:|---:|
| 0.20 | 0.09 | 7 |
| 0.10 | 0.09 | 26 |
| 0.05 | 0.09 | 102 |
| 0.10 | 0.25 | 196 |

MBPP-like unstable regime (sd ~1.6): detecting 0.5 BPT needs ~161/group — impractical and meaningless given MBPP invalidity.

## 4. Recommendation (statistically justified)

- **Do not use n=5 for confirmatory claims.**
- **Primary recommendation:** **n=20 seeds per arm/dataset cell** for Phase 5B confirmatory runs where pilot SD ~0.09 and minimum practical effect of interest (MDE) is >=0.10 BPT on stable datasets. This gives ~0.7–0.8 power for delta≈0.08–0.10 BPT at sd=0.09 (approx) and materially better CI precision than n=5.
- **Staged option (compute-constrained):** run n=10, re-estimate SD (blinded to preferred outcome), extend to n=20 only for predeclared primary cells where uncertainty remains decision-relevant. No optional stopping for significance.
- **If MDE < 0.05 BPT:** require n>=50 or declare underpowered.
- **Do not select 20 by habit**; 20 is justified here by pilot SD/MDE calculation for the stable GSM8K BPT regime and by being a practical minimum for bootstrap/t CI behavior.

## 5. Multiplicity and analysis rules (preregister)

- 3 arms × 2 datasets = multiple pairwise tests. **Pre-register primary comparison(s)** (recommended: Flat RTF vs BPE on GSM8K as descriptive token-stream comparison; Flat vs Factored as ablation). Treat others exploratory.
- Use Holm correction for confirmatory pairwise tests on the same endpoint family.
- Report per-seed raw values (always), mean, SD, 95% CI (bootstrap percentile and/or t-interval; justify), effect size (Hedges g).
- Label Hedges g/CI as descriptive when n<20 or when metric is non-comparable.
- No claim of superiority from overlapping/unstable CIs.
- No p-hacking / optional stopping / post-hoc primary-endpoint switching.

## 6. Owner decisions

- Confirm n=20/cell or staged 10→20.
- Confirm primary endpoint(s) and MDE (delta).
- Confirm multiplicity correction policy.
- Confirm which dataset/arm cells are confirmatory vs exploratory.
