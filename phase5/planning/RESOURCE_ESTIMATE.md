# Phase 5 Resource Estimate (DRAFT)

**Training status:** TRAINING NOT AUTHORIZED. TRAINING NOT STARTED. NO EXPERIMENTAL RESULTS GENERATED.

## Hardware reference (observed)
- GPU: NVIDIA GeForce RTX 3050 6GB Laptop GPU (6144 MiB)
- System RAM: ~16.9 GB
- Torch: 2.13.0+cu130, CUDA available

## Measured baseline (Phase4H, same GPU/model family)
- 12 runs (3 seeds × 4 arms), TinyShakespeare subset, ctx=256, 2441 steps
- Trainable params: 4.82M–5.63M (vocab-dependent)
- Peak CUDA allocated: 605–753 MB; reserved: 713–864 MB
- Wall-clock: ~9.6–11.3 min/run
- Total: ~2.08 GPU-hours
- Checkpoint size: ~23 MB/run

## Phase 5 estimate (30 runs = 3 arms × 2 datasets × 5 seeds)
- **VRAM:** expected <= ~1.5 GB allocated for 5M/ctx256/microbatch16 (fits 6GB) if config similar; must recheck after per-arm 5M configs locked.
- **Time:** 10–20 min/run (dataset-dependent) => ~5–10 GPU-hours optimistic; **8–15 GPU-hours realistic** including eval/metrics.
- **System RAM:** 16 GB borderline but workable with streaming/windowed loading; avoid loading large corpora fully in duplicate.
- **Local storage:** checkpoints ~0.7 GB (30×23MB) + logs/results/manifests/figures ~0.5–1.5 GB => **~1.5–3 GB**.
- **GitHub:** ~0.7 GB checkpoints exceeds normal-file comfort; use Git LFS or GitHub Releases; never claim hash-only = downloadable.

## Risks
- Dataset size/length may increase tokenization time and memory.
- BPB/reconstruction instrumentation adds compute.
- RTF source-text metrics may be NOT COMPARABLE/NOT SUPPORTED (not a resource issue but a validity issue).
- 30 sequential runs are feasible but require stable power/thermals.
