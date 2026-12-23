# GOOSE_STAGE_C_PERFORMANCE_REPORT
- Generated: 2026-12-03T20:52:43.320687+05:30
- Runtime: Goose in-process/TinyCC, Windows, CPU only.
- Training run: 400 steps, seq_len 8, d_model 16, 1 block, 256 train samples cycling; wall 1.283s (includes evals/prints/checkpoint emit).
- Grad check run: 0.11781883239746094s for 13 param checks incl. finite differences.
- Inference reload run: 0.314s.

## Caveats
Not GPU/multithreaded. Not extrapolated to large models. JIT/in-process timing only.
