# RESEARCH_CHART_METHODOLOGY

## Data sources (verified manifests before use)
- Intrinsic figures/tables/data: `TBAF_RESEARCH_PAPER_FIGURE_COMPLETION_001` (manifest 41/41 BAD=0). Copied as-is; not regenerated.
- Model-behaviour campaign: `TBAF_PHASE4H_CAMPAIGN_EXECUTION_001` (manifest 52/52 BAD=0). Per-run `run_result.json`, `RUN_RESULTS.json`, `AGGREGATED_DESCRIPTIVE_RESULTS.json`, `RESOURCE_ACCOUNTING.json`.
- Reconciliation/audit: `TBAF_POST_CAMPAIGN_INDEPENDENT_EVIDENCE_AUDIT_001` (manifest 12/12 BAD=0, 0 per-run / 0 aggregate mismatches).
- Preregistration/alignment: Phase 4G lock (5/5 BAD=0), Phase 4I alignment (7/7 BAD=0).

## Chart selection
- B1: line chart (sparse recorded step samples) for progression. Log10 y-axis due large early-to-late loss range.
- B2/B3/B4/B6/B7/B8: dot/strip plots with per-seed markers + mean±population-std error bars (shows all observations, n=3).
- B5: grouped bar chart for within-arm population std (categorical comparison of variability metrics).
- B9: scatter plot (training loss vs test bpt) for descriptive relationship; no regression/correlation claim.

## Visual standards
- SVG generated programmatically (Python stdlib, no external plotting dependency). Consistent Arial/Helvetica, white background, labeled axes with units, legend, notes/caveats.
- Arm colors fixed: RTF published #1f77b4, AWW candidate #d62728, BPE reference #ff7f0e, Char reference #2ca02c.
- Seed markers fixed: 20261213 circle, 20261214 square, 20261215 diamond.
- Decimal precision: loss 3–6 dp, bits/token 2–6 dp as appropriate, GPU-hours 3–6 dp.

## Validation
- Every plotted aggregate was independently recomputed from raw per-run records (see `verification/FIGURE_DATA_VALIDATION.json`).
- No missing values silently dropped; n=3 for all arms.
- No synthetic/interpolated training-trajectory points added.

## Reproducibility
- Script: `scripts/build_model_behaviour_figures.py` regenerates B1-B9 and model/resource tables from the recorded campaign evidence paths.
- Intrinsic figures are preserved originals (not regenerated) with source provenance copied.
