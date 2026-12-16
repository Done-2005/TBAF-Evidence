# TBAF-Evidence

Research evidence package for the TBAF (Tokenizer Benchmarking & Analysis Framework) RTF/NRTF tokenizer study.

## Contents
- `campaigns/TBAF_PHASE4G_PREREGISTRATION_LOCK_001/` — preregistration lock (TBAF-PREREG-LOCK-001).
- `campaigns/TBAF_PHASE4I_FIT_PROTOCOL_ALIGNMENT_001/` — fit-protocol alignment (Option A) + aligned runner/preflight.
- `campaigns/TBAF_B4H01_RTF_VOCABULARY_FORENSICS_001/` — B4H-01 root-cause forensics.
- `campaigns/TBAF_PHASE4E_DETERMINISM_EXECUTION_001/` — narrow determinism gate evidence.
- `campaigns/TBAF_PHASE4H_CAMPAIGN_EXECUTION_001/` — 12-run campaign evidence (run results, aggregates, ledgers, logs, per-run JSON, manifests, env/start/stop records). **Model checkpoints (`final_checkpoint.pt`) intentionally NOT uploaded** due to size; see `campaigns/TBAF_PHASE4H_CAMPAIGN_EXECUTION_001/CHECKPOINT_ARCHIVAL_NOTE.md`.
- `campaigns/TBAF_POST_CAMPAIGN_INDEPENDENT_EVIDENCE_AUDIT_001/` — independent post-campaign audit (`AUDIT_PASSED_WITH_DISCLOSED_LIMITATIONS`).
- `figures/` — intrinsic figure completion package, publication figures package (v1), and redesigned publication figures package (v2) with manifests/validation.

## What this repo does NOT contain
- TBAF framework source (see `TBAF-Benchmarking`).
- Tokenizer product packages (see `RTF-NRTF-Tokenizer`).
- Large model checkpoint binaries (checksums/locations documented).
- Raw GPU/system temp/utilization time series (not available).

## Key locked identities (from evidence)
- Prereg lock: `TBAF-PREREG-LOCK-001`, config SHA-256 `1c1c2308b10a5b9bd837d9b69488ab1c45a02fffb4c7a6fafd867a4c232a3ce8`.
- Locked 36-word model windows: SHA-256 `f95d9dd9...` (267 train / 34 val / 34 test).
- Canonical 32-word fit docs: SHA-256 `feae52eeeb94d9192977137c387d4cd3b36411d855f15c330a04b2e6b21059ff` (300 docs, 9600 words).
- Arms: `rtf_published`, `aww_candidate`, `bpe_reference`, `char_reference` (primary); `rtf_candidate` excluded from primary.
- Seeds: `20261213, 20261214, 20261215` (n=3/arm, 12 runs).

## Mandatory limitations / caveats
- **F-001:** `n_params` is trainable-parameter count; checkpoint state_dict also includes 256×256 causal_mask buffer (+65,536 elements).
- **F-004:** bits/token is tokenizer-stream-dependent (per arm token stream), NOT source-text-normalized; no compression/likelihood/superiority claim.
- **F-005:** determinism evidence narrow only (char_reference, seed 20261213, two independent fresh processes, 100 steps).
- Descriptive only, n=3/arm, single-domain corpus. No statistical significance / winner / superiority claim.
- Audit verdict: `AUDIT_PASSED_WITH_DISCLOSED_LIMITATIONS`.

## Integrity
Each evidence/figure package includes SHA-256 manifests (`MANIFEST.sha256` / `FIGURE_MANIFEST.sha256`). Verify before use.

## Reproduction
See `TBAF-Benchmarking` for framework source and `campaigns/` manifests for exact configs/hashes/commands/runner references.

## Relationship
RTF/NRTF tokenizer products (`RTF-NRTF-Tokenizer`) -> benchmarking framework (`TBAF-Benchmarking`) -> **research evidence (this repo)** -> research paper/figures.

No claim of peer review or scientific acceptance is made by publication of this repository.
