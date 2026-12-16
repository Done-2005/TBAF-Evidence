# FIGURE_CATALOG

Package: `TBAF_RESEARCH_PUBLICATION_FIGURES_001`
Date (UTC): 2026-12-15
Status: Figures prepared from existing verified evidence only (no new experiments).

## Group A — Intrinsic tokenizer comparison (existing, preserved)
Source package: `TBAF_RESEARCH_PAPER_FIGURE_COMPLETION_001` (manifest 41/41 BAD=0, verified). Figures copied as-is (not regenerated).

| ID | File | Title / Content | Status |
|---|---|---|---|
| A1/Fig01 | `figures/intrinsic_tokenizer/fig01_capability_matrix.svg` | Capability/support matrix across tokenizer arms | EXISTING (preserved) |
| A2/Fig02 | `figures/intrinsic_tokenizer/fig02_fertility.svg` | Tokenizer fertility comparison | EXISTING (preserved) |
| A3/Fig03 | `figures/intrinsic_tokenizer/fig03_vocabulary_composition.svg` | Vocabulary composition / size-composition view | EXISTING (preserved) |
| A4/Fig04 | `figures/intrinsic_tokenizer/fig04_unk_and_oov.svg` | UNK/OOV behavior | EXISTING (preserved) |
| A5/Fig05 | `figures/intrinsic_tokenizer/fig05_preservation.svg` | Byte/character preservation (where measured) | EXISTING (preserved) |
| A6/Fig06 | `figures/intrinsic_tokenizer/fig06_encode_latency.svg` | Encode latency | EXISTING (preserved) |
| A7/Fig07 | `figures/intrinsic_tokenizer/fig07_decode_latency.svg` | Decode latency | EXISTING (preserved) |
| A8/Fig08 | `figures/intrinsic_tokenizer/fig08_encode_throughput.svg` | Encode throughput / performance | EXISTING (preserved) |
| A9/Fig09 | `figures/intrinsic_tokenizer/fig09_length_scaling.svg` | Sequence-length / scaling behavior (where supported) | EXISTING (preserved) |
| A10/Fig10 | `figures/intrinsic_tokenizer/fig10_memory.svg` | Memory usage (explicit measurement scope per figure/caption in source package) | EXISTING (preserved) |
| A11/Fig11 | `figures/intrinsic_tokenizer/fig11_robustness.svg` | Robustness findings | EXISTING (preserved) |

Intrinsic tables (copied): `tables/intrinsic_metrics/table01`–`table09` (.md/.csv).

## Group B — Model-behaviour evaluation (new, from completed campaign)
Source: `TBAF_PHASE4H_CAMPAIGN_EXECUTION_001` (manifest 52/52 BAD=0), reconciled by `TBAF_POST_CAMPAIGN_INDEPENDENT_EVIDENCE_AUDIT_001` (0 per-run / 0 aggregate mismatches).

| ID | File | Title / Content | Status |
|---|---|---|---|
| B1 | `figures/model_behaviour/B1_training_loss_progression_sparse.svg` | Training loss progression (sparse recorded step samples; 28 points/run) | COMPLETE (sparse; full per-step log not available) |
| B2 | `figures/model_behaviour/B2_final_training_loss.svg` | Final training-loss comparison (per-seed + mean±pop std) | COMPLETE |
| B3 | `figures/model_behaviour/B3_validation_bits_per_token.svg` | Validation bits-per-token (per-seed + mean±pop std) | COMPLETE |
| B4 | `figures/model_behaviour/B4_test_bits_per_token.svg` | Test bits-per-token (per-seed + mean±pop std) | COMPLETE |
| B5 | `figures/model_behaviour/B5_seed_variability.svg` | Seed variability (population std) for val/test/loss | COMPLETE |
| B6 | `figures/model_behaviour/B6_training_gpu_hours.svg` | Training GPU-hours per run | COMPLETE |
| B7 | `figures/model_behaviour/B7_wall_clock_minutes.svg` | Wall-clock training time per run | COMPLETE |
| B8 | `figures/model_behaviour/B8_peak_gpu_memory.svg` | Peak GPU memory allocation per run | COMPLETE |
| B9 | `figures/model_behaviour/B9_train_vs_test_scatter.svg` | Training loss vs test bits/token (descriptive scatter) | COMPLETE |

## Group C — Resource/performance (covered)
Resource figures are included as B6-B8 (campaign-measured). Intrinsic performance/memory figures are A6-A10 (existing). No new performance benchmarks run.

## Tables
- Intrinsic: `tables/intrinsic_metrics/table01`–`table09` (copied, preserved).
- Model behaviour: `tables/model_behaviour/T10_model_run_results.*`, `T11_model_aggregates.*`.
- Resource: `tables/resource_metrics/T12_resource_accounting.*`.

## Gaps / not available
- Full per-step training-loss trace (dense): NOT AVAILABLE in preserved run records. B1 uses sparse `step_records` (28 sampled points per run) as recorded; no reconstruction performed.
- New intrinsic figures not already in the 11 existing figures: not generated (existing package preserved; no new tokenizer experiments/benchmarks).
- Per-run system RAM / GPU temperature time series: NOT AVAILABLE (only pre/post GPU snapshots and peak CUDA allocation recorded).
