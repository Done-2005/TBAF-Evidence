# GOOSE_STAGE_B_PERFORMANCE_REPORT
- Generated: 2026-12-03T20:29:57.684275+05:30
- Runtime: Goose in-process/TinyCC, Windows, same machine as Stage A.
- Method: 3 wall-clock runs of same Goose perf script (warmup inside script); report median/spread. Not GPU, not multithreaded.

## Runs (seconds, whole-script wall clock)
[
  {
    "run": 1,
    "seconds": 0.14910292625427246,
    "rc": 0,
    "stdout_tail": [
      "matmul16x16_reps=200",
      "matmul32x32_reps=50",
      "elem4096_reps=500",
      "softmax128_reps=1000",
      "fwd_bwd_16_reps=200"
    ]
  },
  {
    "run": 2,
    "seconds": 0.08231782913208008,
    "rc": 0,
    "stdout_tail": [
      "matmul16x16_reps=200",
      "matmul32x32_reps=50",
      "elem4096_reps=500",
      "softmax128_reps=1000",
      "fwd_bwd_16_reps=200"
    ]
  },
  {
    "run": 3,
    "seconds": 0.07763338088989258,
    "rc": 0,
    "stdout_tail": [
      "matmul16x16_reps=200",
      "matmul32x32_reps=50",
      "elem4096_reps=500",
      "softmax128_reps=1000",
      "fwd_bwd_16_reps=200"
    ]
  }
]

- median: 0.082318s
- min: 0.077633s
- max: 0.149103s

## Script workload
matmul16x16 x200, matmul32x32 x50, elem4096 x500, softmax128 x1000, fwd/bwd 16-dim tanh x200.

## Caveats
Goose JIT/TinyCC in-process timing; not comparable to optimized BLAS/Python without qualifiers. No GPU/multithreading claims. Memory not precisely measured.
