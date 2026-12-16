# Resource Plan Final (DRAFT)

**Status:** DRAFT. Estimates only.

## Hardware (observed)
- NVIDIA GeForce RTX 3050 6GB Laptop GPU (6144 MiB)
- System RAM ~16.9 GB
- PyTorch 2.13.0+cu130, CUDA available

## Baseline (measured Phase4H)
- 5M-class causal transformer, ctx256, microbatch16, 2441 steps: 605–753 MB peak alloc, 713–864 MB reserved, 9.6–11.3 min/run, ~23 MB checkpoint.

## Phase 5 estimates
| Item | Estimate |
|---|---|
| VRAM/run | ~0.7–1.5 GB allocated (expected), <2.0 GB reserved if config stays near baseline; fits 6GB |
| Time/run | 10–20 min (dataset/metric dependent) |
| Total GPU-hours (30 runs) | 5–10 h optimistic; 8–15 h realistic |
| Checkpoints | 30 × ~23 MB = ~0.7 GB |
| Logs/results/manifests/figures | ~0.5–1.5 GB |
| Total local | ~1.5–3 GB |
| GitHub | Checkpoints require Git LFS or Releases; no normal >100MB push; hash-only is not model publication |

## Storage/publication controls
- Per-run checkpoint SHA-256 recorded in manifest.
- Model cards required per model family.
- If artifact not publishable: disclose size, SHA-256, storage location, access limitation.
- Existing Downloads chart workspace preserved: `%USERPROFILE%\Downloads\RTF_Research_Paper_Charts\` (20 planned figures, SVG+PNG_300DPI+Source_Data).

## No fake outputs
No charts/results/checkpoints generated in this planning phase.
