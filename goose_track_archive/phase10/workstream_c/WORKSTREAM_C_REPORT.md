# Phase 10 — Workstream C Report: Reproducible Performance Benchmarking

- **Verdict**: `WORKSTREAM_C_INCONCLUSIVE`
- **Run**: `run_001`
- **Generated**: 2026-12-05T06:16:24+0530
- **Scope**: Workstream C only. No Workstream D/E, no Goose campaign, no package rebuild, no source changes, no Git/publication.

## 1. Executive summary

- Both verified packages were benchmarked independently under their own API contracts on the 13th Gen Intel(R) Core(TM) i5-13420H (8 cores / 12 threads, 15.7 GiB RAM).
- 256 worker processes executed; 0 invalid/interrupted; total run wall 812.1 s.
- Encode-side throughput, latency, cold import/load, process CPU and peak RSS were recorded. Tokenizer-isolated CPU/memory are `NOT_AVAILABLE` and process-wide figures are labelled as such.
- Natural-language NL-medium (10–100 MB) and independently sourced multilingual corpora are `NOT_AVAILABLE` from the approved corpus; synthetic-derived scaling is never presented as natural-language performance.
- **No performance winner is declared.** No numeric winner threshold was preregistered and token semantics/output work differ between the tokenizers.

## 2. Packages, models, and environment

- **RTF 0.2.2rc1**: version `0.2.2rc1`, module `C:\Users\Done m s\AppData\Local\Temp\opencode\phase10_a\venv_rtf_022rc1\Lib\site-packages\rtf\__init__.py`
- **NRTF 0.1.0**: version `0.1.0`, module `C:\Users\Done m s\AppData\Local\Temp\opencode\phase10_a\venv_nrtf_cleanroom\Lib\site-packages\nrtf_aww_cleanroom\__init__.py`
- RTF wheel SHA-256 `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64`
- NRTF wheel SHA-256 `ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17`
- RTF snapshot SHA-256 `731e7389b67deb0946301f988bce761ea2f34060d3bd3c5427d59a140edb7ef5`
- NRTF snapshot SHA-256 `ed2b81ff1c9bdb0a04209ad77f3fd380a3c618538ad74286c7df21c0fee75df2`
- Approved corpus SHA-256 `869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc`
- Power plan: `Power Scheme GUID: 381b4222-f694-41f0-9685-ff5bb260df2e  (Balanced)`
- Idle observation (60 s): mean 23.004%, min 16.234%, max 35.609%, p95 28.829%

## 3. Coverage and comparability

### Directly comparable (identical input bytes, same machine)
- Encode throughput (docs/s, chars/s, bytes/s), encode latency per doc, cold import time, cold snapshot load time.

### Tokenizer-native only (not a cross-tokenizer speed ranking)
- Decode throughput on each tokenizer's own id stream, end-to-end encode+decode latency, tokens/sec.
- Reason: different token semantics and output work (RTF typed canonical atoms vs NRTF whole-word ids with OOV dropping). `tokens/sec` is labelled tokenizer-native, non-comparable.

### Availability gaps (recorded NOT_AVAILABLE, not substituted)
- `natural_language_NL_small`: NOT_AVAILABLE: approved corpus is synthetic, not natural language
- `natural_language_NL_medium_10_100MB`: NOT_AVAILABLE: approved corpus total is ~13 KB; no external download permitted
- `independent_multilingual_sources`: NOT_AVAILABLE: fixed authored sample used instead; no external source

## 4. Encode throughput (directly comparable, descriptive)

RTF emits a typed canonical atom stream with EOS; NRTF emits whole-word ids with EOS. Output work and token semantics differ, so decode/e2e/tokens-per-second are not cross-tokenizer speed rankings.

See `CROSS_TOKENIZER_DESCRIPTIVE_COMPARISON.md` for the full table and bootstrap CIs. Medians with CV flags are in `aggregates/AGGREGATES.json` and `aggregates/VARIABILITY.json`.

## 5. Variability and confidence

- Statistics: median/mean/std/MAD/CV, p50/p95/p99, 10000 percentile-bootstrap resamples at 95% CI (seed 20261205).
- Cell-metrics flagged `INCONCLUSIVE_FOR_PERFORMANCE_CLAIM` (CV > 10%): **108 / 108** (100.0%).

Because the large majority of preregistered cell-metrics exceed the 10% CV threshold, the preregistered statistics **do not support any performance claim** (absolute or relative). This is the primary driver of the `WORKSTREAM_C_INCONCLUSIVE` verdict.

**RTF large-input warm-process instability (observational, tokenizer-native):** RTF encode on large synthetic inputs was CPU-bound (~97% of one core) with peak RSS ≤ 120 MB (no swap/leak), yet throughput varied substantially between repetitions and fresh processes. Detail:

| workload | RTF encode CV% | RTF encode median ms | RTF enc chars/s median |
|---|---|---|---|
| `longform_100x10k` | 62.8 | 811.6 | 1,269,371 |
| `derived_medium_10mb` | 25.6 | 16,109.7 | 659,273 |
| `scaling_1048576` | 15.6 | 1,845.6 | 568,170 |
| `code_mixed_1mb` | 18.5 | 178.4 | 5,608,995 |
| `scaling_262144` | 37.9 | 126.8 | 2,070,633 |

A single-rep smoke encode of the same 10 MB workload measured ≈5.7 s, versus ≈12–22 s per rep in the warm loop. The mechanism is not established here and is **not** asserted as a defect; NRTF did not show the same instability. Those cells are correctly flagged INCONCLUSIVE.

| workload | tokenizer | metric | CV% |
|---|---|---|---|
| `adversarial_boundary` | nrtf | encode_latency_ms | 91.45 |
| `adversarial_boundary` | nrtf | decode_latency_ms | 62.44 |
| `adversarial_boundary` | nrtf | e2e_latency_ms | 75.27 |
| `adversarial_boundary` | rtf | encode_latency_ms | 24.09 |
| `adversarial_boundary` | rtf | decode_latency_ms | 35.66 |
| `adversarial_boundary` | rtf | e2e_latency_ms | 23.24 |
| `code_mixed_1mb` | nrtf | encode_latency_ms | 21.03 |
| `code_mixed_1mb` | nrtf | decode_latency_ms | 23.25 |
| `code_mixed_1mb` | nrtf | e2e_latency_ms | 21.89 |
| `code_mixed_1mb` | rtf | encode_latency_ms | 18.47 |
| `code_mixed_1mb` | rtf | decode_latency_ms | 32.28 |
| `code_mixed_1mb` | rtf | e2e_latency_ms | 17.44 |
| `derived_medium_10mb` | nrtf | encode_latency_ms | 28.20 |
| `derived_medium_10mb` | nrtf | decode_latency_ms | 30.21 |
| `derived_medium_10mb` | nrtf | e2e_latency_ms | 29.05 |
| `derived_medium_10mb` | rtf | encode_latency_ms | 25.65 |
| `derived_medium_10mb` | rtf | decode_latency_ms | 25.71 |
| `derived_medium_10mb` | rtf | e2e_latency_ms | 25.59 |
| `len_long` | nrtf | encode_latency_ms | 95.42 |
| `len_long` | nrtf | decode_latency_ms | 79.63 |
| `len_long` | nrtf | e2e_latency_ms | 80.86 |
| `len_long` | rtf | encode_latency_ms | 50.27 |
| `len_long` | rtf | decode_latency_ms | 76.98 |
| `len_long` | rtf | e2e_latency_ms | 50.33 |
| `len_medium` | nrtf | encode_latency_ms | 62.40 |
| `len_medium` | nrtf | decode_latency_ms | 51.88 |
| `len_medium` | nrtf | e2e_latency_ms | 55.04 |
| `len_medium` | rtf | encode_latency_ms | 63.84 |
| `len_medium` | rtf | decode_latency_ms | 89.72 |
| `len_medium` | rtf | e2e_latency_ms | 62.92 |
| `len_short` | nrtf | encode_latency_ms | 95.24 |
| `len_short` | nrtf | decode_latency_ms | 69.05 |
| `len_short` | nrtf | e2e_latency_ms | 75.43 |
| `len_short` | rtf | encode_latency_ms | 62.17 |
| `len_short` | rtf | decode_latency_ms | 74.69 |
| `len_short` | rtf | e2e_latency_ms | 60.90 |
| `longform_100x10k` | nrtf | encode_latency_ms | 40.42 |
| `longform_100x10k` | nrtf | decode_latency_ms | 23.80 |
| `longform_100x10k` | nrtf | e2e_latency_ms | 24.14 |
| `longform_100x10k` | rtf | encode_latency_ms | 62.83 |

(… 68 more in `PROTOCOL_COMPLIANCE.json`)

## 6. CPU and memory (process-wide)

CPU is process-wide via Windows `GetProcessTimes`; memory is process-wide peak working set via `GetProcessMemoryInfo`. Neither is tokenizer-isolated. Cells with measured wall < 0.5 s are labelled `CPU_MEASUREMENT_COARSE`.

| workload | tokenizer | CPU % of 1 core | peak RSS MB | quality |
|---|---|---|---|---|
| `adversarial_boundary` | RTF 0.2.2rc1 | 99.8 | 30.4 | OK |
| `adversarial_boundary` | NRTF 0.1.0 | 81.5 | 22.9 | CPU_MEASUREMENT_COARSE |
| `code_mixed_1mb` | RTF 0.2.2rc1 | 96.0 | 31.8 | OK |
| `code_mixed_1mb` | NRTF 0.1.0 | 103.6 | 23.9 | CPU_MEASUREMENT_COARSE |
| `derived_medium_10mb` | RTF 0.2.2rc1 | 97.3 | 119.5 | OK |
| `derived_medium_10mb` | NRTF 0.1.0 | 96.3 | 60.1 | OK |
| `len_long` | RTF 0.2.2rc1 | 94.5 | 24.0 | CPU_MEASUREMENT_COARSE |
| `len_long` | NRTF 0.1.0 | 105.2 | 21.2 | CPU_MEASUREMENT_COARSE |
| `len_medium` | RTF 0.2.2rc1 | 94.8 | 23.9 | CPU_MEASUREMENT_COARSE |
| `len_medium` | NRTF 0.1.0 | 96.4 | 21.2 | CPU_MEASUREMENT_COARSE |
| `len_short` | RTF 0.2.2rc1 | 96.3 | 23.9 | OK |
| `len_short` | NRTF 0.1.0 | 94.6 | 21.2 | CPU_MEASUREMENT_COARSE |
| `longform_100x10k` | RTF 0.2.2rc1 | 91.1 | 33.8 | OK |
| `longform_100x10k` | NRTF 0.1.0 | 97.8 | 25.4 | OK |
| `multilingual_11docs` | RTF 0.2.2rc1 | 84.3 | 24.0 | CPU_MEASUREMENT_COARSE |
| `multilingual_11docs` | NRTF 0.1.0 | 55.6 | 21.4 | CPU_MEASUREMENT_COARSE |
| `nl_all_360` | RTF 0.2.2rc1 | 88.2 | 24.1 | OK |
| `nl_all_360` | NRTF 0.1.0 | 101.8 | 21.3 | CPU_MEASUREMENT_COARSE |
| `nl_train_251` | RTF 0.2.2rc1 | 85.4 | 23.9 | CPU_MEASUREMENT_COARSE |
| `nl_train_251` | NRTF 0.1.0 | 108.6 | 21.3 | CPU_MEASUREMENT_COARSE |
| `scaling_1024` | RTF 0.2.2rc1 | 90.3 | 23.7 | CPU_MEASUREMENT_COARSE |
| `scaling_1024` | NRTF 0.1.0 | 135.3 | 21.2 | CPU_MEASUREMENT_COARSE |
| `scaling_1048576` | RTF 0.2.2rc1 | 97.9 | 81.2 | OK |
| `scaling_1048576` | NRTF 0.1.0 | 96.1 | 37.9 | OK |
| `scaling_16384` | RTF 0.2.2rc1 | 97.7 | 24.6 | OK |
| `scaling_16384` | NRTF 0.1.0 | 97.9 | 21.8 | CPU_MEASUREMENT_COARSE |
| `scaling_256` | RTF 0.2.2rc1 | 79.5 | 23.8 | CPU_MEASUREMENT_COARSE |
| `scaling_256` | NRTF 0.1.0 | 91.4 | 21.2 | CPU_MEASUREMENT_COARSE |
| `scaling_262144` | RTF 0.2.2rc1 | 97.2 | 39.2 | OK |
| `scaling_262144` | NRTF 0.1.0 | 97.0 | 25.4 | CPU_MEASUREMENT_COARSE |
| `scaling_4096` | RTF 0.2.2rc1 | 90.0 | 24.1 | CPU_MEASUREMENT_COARSE |
| `scaling_4096` | NRTF 0.1.0 | 82.6 | 21.4 | CPU_MEASUREMENT_COARSE |
| `scaling_64` | RTF 0.2.2rc1 | 77.0 | 23.7 | CPU_MEASUREMENT_COARSE |
| `scaling_64` | NRTF 0.1.0 | 101.9 | 21.2 | CPU_MEASUREMENT_COARSE |
| `scaling_65536` | RTF 0.2.2rc1 | 97.4 | 27.3 | OK |
| `scaling_65536` | NRTF 0.1.0 | 86.5 | 22.8 | CPU_MEASUREMENT_COARSE |

## 7. Cold start

`cold` = fresh process per repetition; OS page/file cache is **not** cleared, so this is not a cold-disk measurement.

| workload | tokenizer | import ms | load ms | first encode ms | first decode ms | warm e2e ms | peak RSS MB |
|---|---|---|---|---|---|---|---|
| `adversarial_boundary` | RTF 0.2.2rc1 | 131.6 | 1.43 | 55.28 | 5.69 | 44.74 | 29.6 |
| `adversarial_boundary` | NRTF 0.1.0 | 38.0 | 0.35 | 2.18 | 2.47 | 5.99 | 22.6 |
| `code_mixed_1mb` | RTF 0.2.2rc1 | 126.6 | 1.40 | 268.08 | 19.76 | 196.66 | 31.6 |
| `code_mixed_1mb` | NRTF 0.1.0 | 33.1 | 0.33 | 14.04 | 22.26 | 43.38 | 24.1 |
| `derived_medium_10mb` | RTF 0.2.2rc1 | 194.8 | 1.37 | 9,461.27 | 1,504.06 | 17,923.03 | 119.1 |
| `derived_medium_10mb` | NRTF 0.1.0 | 45.7 | 0.34 | 374.08 | 773.47 | 3,418.84 | 59.7 |
| `longform_100x10k` | RTF 0.2.2rc1 | 134.2 | 1.46 | 590.32 | 72.41 | 863.78 | 33.8 |
| `longform_100x10k` | NRTF 0.1.0 | 34.5 | 0.31 | 33.09 | 70.73 | 103.81 | 25.7 |
| `multilingual_11docs` | RTF 0.2.2rc1 | 139.6 | 1.39 | 1.38 | 0.05 | 1.50 | 23.9 |
| `multilingual_11docs` | NRTF 0.1.0 | 33.9 | 0.30 | 0.07 | 0.05 | 0.06 | 21.2 |
| `nl_all_360` | RTF 0.2.2rc1 | 129.7 | 1.45 | 11.59 | 0.93 | 16.32 | 24.1 |
| `nl_all_360` | NRTF 0.1.0 | 35.2 | 0.31 | 0.54 | 1.00 | 1.84 | 21.2 |
| `nl_train_251` | RTF 0.2.2rc1 | 131.5 | 1.53 | 7.64 | 0.71 | 8.14 | 24.0 |
| `nl_train_251` | NRTF 0.1.0 | 40.0 | 0.32 | 0.39 | 0.71 | 1.54 | 21.2 |
| `scaling_1048576` | RTF 0.2.2rc1 | 122.4 | 1.37 | 594.47 | 60.17 | 2,048.84 | 79.8 |
| `scaling_1048576` | NRTF 0.1.0 | 29.6 | 0.30 | 34.66 | 75.39 | 145.52 | 37.8 |

## 8. Scaling (synthetic; not natural language)

Fixed repeated-sentence tiers. These show scaling shape only; they are not natural-language performance.

| chars | RTF enc chars/s (med) | NRTF enc chars/s (med) | RTF CV% | NRTF CV% |
|---|---|---|---|---|
| 64 | 595,728 | 4,429,119 | 78.2 | 37.0 |
| 256 | 597,380 | 9,575,747 | 45.3 | 40.6 |
| 1,024 | 1,751,459 | 18,946,215 | 65.5 | 77.9 |
| 4,096 | 930,529 | 25,334,735 | 60.0 | 95.0 |
| 16,384 | 1,663,545 | 33,227,450 | 34.0 | 74.2 |
| 65,536 | 1,492,401 | 30,857,201 | 33.1 | 50.5 |
| 262,144 | 2,070,633 | 38,863,845 | 37.9 | 27.2 |
| 1,048,576 | 568,170 | 20,118,847 | 15.6 | 45.8 |

## 9. Limitations and anomalies

See `LIMITATIONS_AND_ANOMALY_REGISTER.md`. Key items: synthetic-only approved corpus; no natural-language NL-medium/multilingual sources; process-wide (not tokenizer-isolated) CPU/memory; cold = fresh process (page cache warm); Windows CPU timer resolution ~15.6 ms (cell-level aggregates used); NRTF OOV-drops non-Latin/code text on decode (tokenizer-native decode only).

## 10. Winner determination

**No winner is declared.** No preregistered numeric threshold exists and token semantics differ. The evidence supports descriptive encode-side comparisons only; it does not support a cross-tokenizer speed winner, and it does not support natural-language performance claims.

## 11. Verdict rationale

The benchmark executed mechanically (`256` worker processes, 0 invalid), but the preregistered 10% CV rule was violated by 108/108 cell-metrics. On this shared desktop the measured distributions are too variable to support absolute or relative performance claims. Contributing factors: sub-millisecond per-rep times on small workloads, RTF large-input warm-process instability, and concurrent agent-side tooling during part of the run window. Independent natural-language NL-medium/multilingual coverage is also `NOT_AVAILABLE` under the approved corpus. A dedicated quiet re-run (and/or larger per-rep batches for small workloads) would be required before any performance claim, and is a separate authorized effort.

## 12. Artifact index

- `PROTOCOL_COMPLIANCE.md`
- `WORKLOAD_DEFINITIONS.md`
- `CROSS_TOKENIZER_DESCRIPTIVE_COMPARISON.md`
- `COMPARABILITY_ASSESSMENT.md`
- `LIMITATIONS_AND_ANOMALY_REGISTER.md`
- `REPRODUCIBILITY.md`
- `COMMAND_LOG.md`
- `RAW_MEASUREMENTS_INDEX.json`
- `WORKSTREAM_C_SUMMARY.json`
- `PROTECTED_EVIDENCE_INTEGRITY.json`
- `aggregates/AGGREGATES.json`
- `aggregates/VARIABILITY.json`
- `aggregates/CPU_MEMORY.json`
- `aggregates/COLD_WARM.json`
- `aggregates/SCALING.json`
- `aggregates/COMPARABILITY.json`
- `SHA256SUMS.txt`

