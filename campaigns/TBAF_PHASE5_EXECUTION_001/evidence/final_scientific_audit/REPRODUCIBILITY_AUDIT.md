# Reproducibility Audit

Generated: 2026-12-17T09:39:33
Scope: read-only audit of artifacts and reproducibility claims.

## Evidence reviewed
- `configs/run_matrix.json` (30 runs), `configs/phase5_prereg_locked.json` / SHA256 file.
- Per-run `config.json`, `train.log`, `result.json`, `checkpoint.pt`.
- `results/run_completion_matrix.json/.csv`, `all_runs_raw.json`, `per_run_results.csv`, `aggregate_stats.json`, `pairwise_vs_bpe.json`.
- `datasets_prepared/*` manifests and dataset provenance docs.
- Chart manifests and package manifests.

## Checks

### R-001 Artifact completeness [PASS]
- 30/30 expected runs present.
- 30/30 have config/log/result/checkpoint.
- 30/30 status COMPLETED.
- 0 invalid JSON, 0 identity mismatches.

### R-002 Hash verification [PASS]
- Checkpoint SHA-256 recorded in each `result.json` matches actual checkpoint bytes for 30/30.
- Chart manifest hashes sampled OK; no missing files from manifest.

### R-003 Numerical recomputation [PASS, limited scope]
- Aggregate means / pairwise BPT diffs recomputed from `all_runs_raw.json`/per-run results: no mismatches.
- Confirms internal arithmetic consistency, not independent rerun reproducibility.

### R-004 Config consistency [PASS]
- All runs match locked training knobs: max_steps=1000, eval_every=100, microbatch=8, grad_accum=4, lr_peak=3e-4, lr_min=3e-5, warmup_steps=49, weight_decay=0.1, betas [0.9,0.95], eps 1e-8.
- Dataset/arm/seed identity matches matrix and config.

### R-005 Dataset split integrity [PASS]
- Test/val UTF-8 byte counts in results match dataset manifests exactly (MBPP test 119956/val 19039; GSM8K test 729560/val 392784).

### R-006 Environment reproducibility [PARTIAL]
- Environment captured in results: platform `Windows-11-10.0.26200-SP0`, Python 3.12.10, torch `2.10.0+cu130`, GPU `NVIDIA GeForce RTX 3050 6GB Laptop GPU`.
- Full OS package list/container image/hardware telemetry not fully pinned in run artifacts.
- Determinism is best-effort (`torch.use_deterministic_algorithms(True)` wrapped in try/except pass).

### R-007 Independent third-party reproduction [NOT ACHIEVED]
- No external rerun performed.
- Internal hash/consistency checks do not constitute independent reproduction.

### R-008 Rerun safety / immutability [PASS]
- `run_campaign.py` skips runs where `result.json` status is COMPLETED; campaign completed without reruns.
- Audit is read-only and writes only to `evidence/final_scientific_audit/`.

## Claim boundary
- Allowed: "Artifacts complete; hashes verified; internal aggregates recomputed; configs/splits consistent."
- Not allowed: "Independently reproduced", "bitwise deterministic", "publication-ready reproducibility" without external rerun and stronger environment pinning.
