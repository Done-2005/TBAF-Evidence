# FIGURE_CAPTIONS

All model-behaviour figures are descriptive only (n=3 seeds per arm: 20261213, 20261214, 20261215). No tokenizer winner, no model-superiority claim, no source-text compression claim, no source-text likelihood-equivalence claim.

## A1/Fig01–A11/Fig11 (intrinsic, preserved)
See `TBAF_RESEARCH_PAPER_FIGURE_COMPLETION_001` captions/provenance. Copied without modification.

## B1. Training Loss Progression (Sparse Recorded Samples)
Training loss vs. step for 12 runs (4 arms × 3 seeds). Lines/markers show recorded `step_records` only (28 sampled points per run; e.g. 1,10,50,100,...,2441). A full per-step trace was not available in preserved run records; values were not reconstructed. Loss is the run's training objective on that arm's own tokenized stream and is not cross-tokenizer comparable as source-text quality/loss. Y-axis is log10-scaled for visibility.

## B2. Final Training Loss by Arm
Per-seed final training loss (step 2441) with mean ± population standard deviation (n=3). Descriptive only. Training loss is measured on each arm's token stream; lower loss does not establish cross-tokenizer superiority or source-text generalization.

## B3. Validation Bits-per-Token by Arm
Per-seed validation bits/token (final checkpoint) with mean ± population standard deviation (n=3), evaluated on locked 36-word validation windows (34 windows). **Caveat (F-004):** bits/token is computed per tokenizer token stream (different vocabularies/tokenizations) and is NOT source-text-normalized; do not interpret as equivalent source-text compression, source-text likelihood, or universal tokenizer superiority.

## B4. Test Bits-per-Token by Arm
Per-seed test bits/token (final checkpoint) with mean ± population standard deviation (n=3), evaluated on locked 36-word test windows (34 windows). **Caveat (F-004):** bits/token is computed per tokenizer token stream (different vocabularies/tokenizations) and is NOT source-text-normalized; do not interpret as equivalent source-text compression, source-text likelihood, or universal tokenizer superiority.

## B5. Seed Variability (Population Std)
Within-arm population standard deviation across 3 seeds for final training loss, validation bits/token, and test bits/token. Descriptive variability only; n=3 is small and not a significance test. Bits/token metrics carry F-004 caveat.

## B6. Training GPU-Hours by Run
Measured GPU-hours per run (CUDA event timing in runner) with per-seed points and mean ± population std (n=3). Budget context: cumulative ceiling 4.0 GPU-h, stop/return 3.8 GPU-h, used before campaign 0.014374 GPU-h, cumulative after campaign 2.099649 GPU-h.

## B7. Wall-Clock Training Time by Run
Wall-clock minutes per run (includes tokenizer load/fit, training, evaluation, checkpoint save) with per-seed points and mean ± population std (n=3). Not pure GPU kernel time.

## B8. Peak GPU Memory Allocation by Run
Peak CUDA allocated memory (`torch.cuda.max_memory_allocated`) per run, with per-seed points and mean ± population std (n=3). Measurement scope is PyTorch CUDA allocated peak per run process, not total system/VRAM usage across all processes.

## B9. Training Loss vs Test Bits-per-Token (Final Checkpoint)
Per-run scatter of final training loss vs test bits/token. Descriptive only; does not imply training loss alone establishes generalization, and axes are tokenizer-stream-dependent (F-004 applies to bits/token).

## Table captions
- **T10:** Per-run model results (12 runs). `n_params` is trainable parameter count (excludes 256x256 causal_mask buffer in state_dict; +65,536 elements; F-001).
- **T11:** Per-arm descriptive aggregates (mean/pop std, n=3). Same caveats as above.
- **T12:** Resource accounting (GPU-hours/wall-clock) and budget reconciliation.
