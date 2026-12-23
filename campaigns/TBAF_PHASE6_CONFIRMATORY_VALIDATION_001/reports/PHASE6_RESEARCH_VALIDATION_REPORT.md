# TBAF Phase 6 Confirmatory Research Validation Report (`RTF v0.2.1` & `NRTF Clean-Room Prototype`)

**Campaign ID:** `TBAF_PHASE6_CONFIRMATORY_VALIDATION_001`  
**Preregistration Lock SHA-256:** `334b19359c4ed37cdcde2d705bab90a6b7254783ab96a4da5154d2f9d2c75949`  
**GitHub Source Provenance (`Done-2005/RTF-NRTF-Tokenizer`):** Branch `main`, commit `ca240a5f25f851d69341ea839bbc4aeb6b5fadbf` (100% file-for-file match verified for both local `RTF` and `NRTF` packages)  
**Status:** `COMPLETED (50/50 GPU Runs + Full CPU Intrinsic, Renyi, & Toyc-Style Scaling Suites)`

---

## Abstract

We execute and verify a preregistered, confound-controlled evaluation of **Relational Token Framework (`RTF 0.2.1`, Copy-3 MIT)** and an internal **clean-room `NRTF` prototype (`nrtf-aww-cleanroom-prototype 0.1.0`, `NON_CANONICAL_PROTOTYPE`)** alongside lossless reference baselines (`BYTE_260` UTF-8 bytes and HuggingFace Rust `BPE_2K` trained on leak-free train splits). Resolving all defects uncovered in Phases 5 and 5B (unscaled $N(0,1)$ tied-weight initialization, MBPP memorization collapse, mismatched model backbones, BPE fallback to raw bytes, `cpython`/site-packages contamination, and buggy `BPB` slice denominators), all **50 confirmatory GPU runs** (`5 arms × 2 datasets × 5 seeds`) completed with zero failures on an identical `3,159,552`-parameter non-embedding transformer backbone. Across held-out splits, lossless `BPE_2K` improves true Bits-Per-Byte (`BPB`) over `BYTE_260` by `1.0189` BPB on `gsm8k_main` ($p = 8.53 \times 10^{-8}$) and `0.9538` BPB on `cpython_stdlib` ($p = 5.47 \times 10^{-10}$). `RTF_FLAT` (`0.2.1`) delivers deterministic `100%` structured `[T,R,V]` round-trip fidelity, strong stream compression on Python code (`0.2598 tok/B`), and high per-atom predictability (`57.39%` / `55.67%` Top-1 accuracy), while incurring non-zero OOV (`0.83%`–`5.26%`), low test vocabulary utilization (`12.1%`–`34.5%`), and unsupported raw source reconstruction (`BPB` strictly `NOT COMPARABLE`). Conversely, `NRTF_CLEANROOM` achieves the shortest token streams (`0.1092`–`0.1845 tok/B`) and fastest non-byte CPU throughput (`11.03`–`47.44 MB/s` at batch `N=500`, `11.9x–17.4x` vs `RTF_FLAT`), at the cost of large vocabulary growth (`47k–142k` tokens), high held-out OOV (`5.95%`–`27.90%`), primarily lossy raw decoding, and steep downstream next-token NLL (`8.24–10.35 BPT`, `21.6%` / `18.1%` Top-1 accuracy). No cross-arm lossless `BPB` superiority claim is made for lossy or non-byte-mapped tokenizers.

---

## Hardware & Environment Specification

| Component | Verified Value |
|---|---|
| **CPU** | `13th Gen Intel(R) Core(TM) i5-13420H` |
| **System RAM** | `15.71 GB` |
| **GPU** | `NVIDIA GeForce RTX 3050 6GB Laptop GPU, 6144 MiB` |
| **OS & Python** | `Windows 11` (`10.0.26300`), Python `3.12` |
| **DL Stack** | PyTorch `2.13.0+cu130` (`torch.use_deterministic_algorithms(True)`, `det_err = null`) |
| **Subword / Sci Stack** | `tokenizers 0.23.3`, `tiktoken 0.14.0`, `scipy 1.18.1` |

---

## 1. Provenance & Defect Remediation Summary

1. **GitHub Source Verification (`results/github_tokenizer_provenance.json`):**
   - Cloned `https://github.com/Done-2005/RTF-NRTF-Tokenizer` (`main` @ `ca240a5f25f851d69341ea839bbc4aeb6b5fadbf`). Both `rtf_published/relational-token-framework/src` (`v0.2.1`) and `experimental/nrtf-aww-cleanroom-prototype/src/nrtf_aww_cleanroom/tokenizer.py` (`0.1.0`) match local Phase 6 imports **100% file-for-file**. *(Note: the legacy `Done-2005/rtf-tokenizer` `v0.2.1` release wheel (`SHA-256 143e77...945`) omitted the optional `filenames` keyword argument added to `fit_texts()` in `RTF-NRTF-Tokenizer`.)*
2. **Fixes Enforced vs. Phase 5 & Phase 5B:**
   - **GPT-2 Weight Initialization (`Fig3`):** Replaced unscaled `N(0,1)` tied weights (`94.7–215.5` nats step-1 loss in Phase 5) with `N(0, 0.02)`, residual projections scaled by `0.02 / sqrt(2 * n_layers)`, LayerNorm `(1.0, 0.0)`, single-init weight tying verified via `data_ptr()` before & after training. All `50/50` runs initialized within narrow tolerance of uniform entropy $\ln(V)$.
   - **Backbone Parity:** Fixed **`3,159,552`** non-embedding transformer parameters (`d_model=256, n_layers=4, n_heads=4, ffn=1024, ctx=256, dropout=0.1`) across **all 5 arms** on **both datasets**.
   - **Leak-Free CPython Stdlib (`PSF-2.0`):** Pure CPython `3.12.10` stdlib (`690` `.py` files, excluding `site-packages`, `test`, `idle_test`, `__pycache__`), `1,653` deduplicated chunks split strictly by source file path (`545` train / `68` val / `64` test, zero path overlap).
   - **Valid Lossless `BPB` Parity:** Evaluated on `100%` of held-out test documents with exact matching UTF-8 byte denominators — `MEASURED` strictly for `BYTE_260` and `BPE_2K`, and marked `NOT COMPARABLE` for `RTF_FLAT`, `RTF_FACTORED`, and `NRTF_CLEANROOM`.

---

## 2. Intrinsic Tokenizer, Information-Theoretic, & Contract Benchmarks (CPU)

Source files: `results/tokenizer_benchmark_results.json`, `results/intrinsic_metrics_and_renyi.json`, **Fig 1**, **Fig 2**, **Fig 6**.

### 2.1 Held-Out Test Split Compression, OOV, Entropy, & Round-Trip Contracts

| Dataset (Test Docs / Bytes) | Arm | Vocab Size | Tok / UTF-8 B | OOV % | Test Util % | Singleton % | Rényi Eff ($\alpha=2.5$) | Raw Source RT (200) | Structured RT (200) |
|---|---|---:|---:|---:|---:|---:|---:|---|---|
| **GSM8K** (`1,319` / `729,560 B`) | `BYTE_260` | 260 | 1.0036 | 0.00% | 41.54% | 6.48% | 0.4842 | `EXACT (200/200)` | `N/A` |
| **GSM8K** (`1,319` / `729,560 B`) | `BPE_2K` | 2,048 | 0.3464 | 0.00% | 90.33% | 1.46% | 0.6167 | `EXACT (200/200)` | `N/A` |
| **GSM8K** (`1,319` / `729,560 B`) | `RTF_FLAT` | 15,108 | 0.5672 | 0.83% | 34.46% | 20.55% | 0.2258 | `NOT SUPPORTED` | `EXACT (200/200)` |
| **GSM8K** (`1,319` / `729,560 B`) | `RTF_FACTORED` | 15,085* | 0.5672 | 0.83% | 34.37% | 20.62% | 0.1199 | `NOT SUPPORTED` | `EXACT (200/200)` |
| **GSM8K** (`1,319` / `729,560 B`) | `NRTF_CLEANROOM` | 47,112 | 0.1845 | 5.95% | 20.26% | 40.91% | 0.3954 | `188 LOSSY / 12 CONTRACT` | `N/A` |
| **CPython Stdlib** (`179` / `1,301,038 B`) | `BYTE_260` | 260 | 1.0003 | 0.00% | 41.54% | 3.70% | 0.3692 | `EXACT (179/179)` | `N/A` |
| **CPython Stdlib** (`179` / `1,301,038 B`) | `BPE_2K` | 2,048 | 0.3300 | 0.00% | 89.50% | 1.36% | 0.6442 | `EXACT (179/179)` | `N/A` |
| **CPython Stdlib** (`179` / `1,301,038 B`) | `RTF_FLAT` | 62,760 | 0.2598 | 3.69% | 12.13% | 31.29% | 0.2049 | `NOT SUPPORTED` | `EXACT (179/179)` |
| **CPython Stdlib** (`179` / `1,301,038 B`) | `RTF_FACTORED` | 62,728* | 0.2598 | 3.69% | 12.10% | 31.41% | 0.1043 | `NOT SUPPORTED` | `EXACT (179/179)` |
| **CPython Stdlib** (`179` / `1,301,038 B`) | `NRTF_CLEANROOM` | 142,042 | 0.1092 | 16.64% | 8.67% | 40.50% | 0.2475 | `171 LOSSY / 8 CONTRACT` | `N/A` |
| **MBPP Stress** (`257` / `119,956 B`) | `BYTE_260` | 260 | 1.0043 | 0.00% | — | — | — | `EXACT (200/200)` | `N/A` |
| **MBPP Stress** (`257` / `119,956 B`) | `BPE_2K` | 1,880 | 0.4118 | 0.00% | — | — | — | `EXACT (200/200)` | `N/A` |
| **MBPP Stress** (`257` / `119,956 B`) | `RTF_FLAT` | 1,304 | 0.5887 | 5.26% | — | — | — | `NOT SUPPORTED` | `EXACT (200/200)` |
| **MBPP Stress** (`257` / `119,956 B`) | `NRTF_CLEANROOM` | 2,433 | 0.1420 | 27.90% | — | — | — | `LOSSY (200/200)` | `N/A` |

*\*`RTF_FACTORED` lists the `value` factor size (`type=8/9, role=26/34`). Contract probes: `rtf_atoms` `V01–V05` PASS, `rtf_atoms` save/load PASS, `nrtf_cleanroom` save/load PASS, `rtf_char` save/load FAIL (`AttributeError` = `RTF-SER-01`).*

### 2.2 BPE Vocabulary Size Pareto Sweep (`Fig 6B`)

| Dataset | `BPE_512` (Tok/B \| Util \| Rényi) | `BPE_2048` (Tok/B \| Util \| Rényi) | `BPE_8192` (Tok/B \| Util \| Rényi) | `BPE_16384` (Tok/B \| Util \| Rényi) |
|---|---|---|---|---|
| **GSM8K** | `0.5055` \| `69.9%` \| `0.765` | `0.3464` \| **`90.3%`** \| `0.617` | `0.3022` \| `67.5%` \| `0.499` | `0.2946` \| `41.6%` \| `0.459` |
| **CPython Stdlib** | `0.4854` \| `69.7%` \| `0.751` | `0.3300` \| **`89.5%`** \| `0.644` | `0.2704` \| `78.0%` \| `0.519` | `0.2575` \| `55.6%` \| `0.475` |

---

## 3. Toyc-Style CPU Encode Scaling, Variance, & Speedup (`Fig 7`)

Evaluated over `N = [1, 5, 10, 25, 50, 100, 250, 500]` test documents with `repeat = 10` timed runs after warmup ([toyc_scaling_benchmark.csv](file:///C:/Users/Done%20m%20s/RTF-V5/TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/results/toyc_scaling_benchmark.csv)):

| Dataset (`N = 500` docs) | Variant / Mode | Mean ± SD (ms) | Throughput (MB/s) | Speedup vs `RTF_FLAT` |
|---|---|---:|---:|---:|
| **GSM8K** | `BYTE_260` (loop) | `18.07 ± 1.68` | `15.09 MB/s` | `23.88x` |
| **GSM8K** | `NRTF_CLEANROOM` (loop) | `24.74 ± 3.44` | `11.03 MB/s` | `17.44x` |
| **GSM8K** | `BPE_2K_BATCH` (Rust batch) | `97.31 ± 3.61` | `2.80 MB/s` | `4.44x` |
| **GSM8K** | `BPE_2K` (single loop) | `351.23 ± 47.44` | `0.78 MB/s` | `1.23x` |
| **GSM8K** | `RTF_FLAT` (baseline) | `431.59 ± 22.99` | `0.63 MB/s` | `1.00x` |
| **GSM8K** | `RTF_FACTORED` (loop) | `543.84 ± 41.10` | `0.50 MB/s` | `0.79x` |
| **CPython Stdlib** | `NRTF_CLEANROOM` (loop) | `76.68 ± 7.15` | `47.44 MB/s` | `11.93x` |
| **CPython Stdlib** | `BYTE_260` (loop) | `263.54 ± 23.30` | `13.80 MB/s` | `3.47x` |
| **CPython Stdlib** | `BPE_2K_BATCH` (Rust batch) | `776.14 ± 540.21` | `4.69 MB/s` | `1.18x` |
| **CPython Stdlib** | `RTF_FLAT` (baseline) | `914.66 ± 137.61` | `3.98 MB/s` | `1.00x` |
| **CPython Stdlib** | `RTF_FACTORED` (loop) | `1042.86 ± 44.44` | `3.49 MB/s` | `0.88x` |
| **CPython Stdlib** | `BPE_2K` (single loop) | `3864.90 ± 204.28` | `0.94 MB/s` | `0.24x` |

---

## 4. Confirmatory Downstream Language Modeling Results (`50 / 50` Runs)

Source files: `results/phase6_aggregate_stats.json`, `results/phase6_statistical_tests.json`, **Fig 4**, **Fig 5**, **Fig 8**.  
Every cell reports `Mean ± SD` (`[95% Bootstrap CI]`) across `n = 5` deterministic seeds (`20261221`–`20261225`) with identical `3,159,552`-parameter non-embedding backbones.

### 4.1 Per-Cell Summary (`n = 5` seeds/cell, 600 optimizer steps)

| Dataset | Arm | Step-0 Val (Exp $\ln V$) | Test Loss (nats/tok) | Test BPT *(stream-dep.)* | Valid Test BPB *(lossless)* | Test Top-1 Acc (%) | Overfit Gap (nats) | Throughput (k tok/s) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| **GSM8K** | `BYTE_260` | `5.59` (`5.56`) | `2.0273 ± 0.0156` | `2.9248 ± 0.0225` | **`2.9213 ± 0.0225`** | `40.26 ± 0.47` | `+0.0025` | `39.32` |
| **GSM8K** | `BPE_2K` | `7.68` (`7.62`) | `3.8304 ± 0.0070` | `5.5261 ± 0.0102` | **`1.9024 ± 0.0035`** | `29.21 ± 0.11` | `+0.0373` | `32.99` |
| **GSM8K** | `RTF_FLAT` | `9.73` (`9.62`) | `2.2882 ± 0.0102` | `3.3011 ± 0.0147` | `NOT COMPARABLE` | **`57.39 ± 0.20`** | `+0.0623` | `23.17` |
| **GSM8K** | `RTF_FACTORED` | `15.02` (`14.96`) | `2.3090 ± 0.0122` | `3.3312 ± 0.0176` | `NOT COMPARABLE` | **`57.30 ± 0.24`** | `+0.0633` | `23.21` |
| **GSM8K** | `NRTF_CLEANROOM`* | `10.80` (`10.76`) | `5.7123 ± 0.0152` | `8.2411 ± 0.0219` | `NOT COMPARABLE` | `21.60 ± 0.16` | `+0.3333` | `10.59` |
| **CPython Stdlib** | `BYTE_260` | `5.44` (`5.56`) | `2.0033 ± 0.0026` | `2.8901 ± 0.0037` | **`2.8794 ± 0.0037`** | `45.90 ± 0.10` | `-0.0351` | `23.49` |
| **CPython Stdlib** | `BPE_2K` | `7.67` (`7.62`) | `4.0607 ± 0.0092` | `5.8584 ± 0.0132` | **`1.9255 ± 0.0043`** | `26.10 ± 0.25` | `-0.3104` | `28.59` |
| **CPython Stdlib** | `RTF_FLAT` | `11.15` (`11.05`) | `2.6238 ± 0.0161` | `3.7853 ± 0.0233` | `NOT COMPARABLE` | **`55.67 ± 0.48`** | `+0.0199` | `9.40` |
| **CPython Stdlib** | `RTF_FACTORED` | `16.81` (`16.77`) | `2.6898 ± 0.0055` | `3.8806 ± 0.0080` | `NOT COMPARABLE` | **`55.65 ± 0.28`** | `+0.0533` | `10.33` |
| **CPython Stdlib** | `NRTF_CLEANROOM`* | `11.89` (`11.86`) | `7.1732 ± 0.0204` | `10.3488 ± 0.0295` | `NOT COMPARABLE` | `18.07 ± 0.23` | `+0.1515` | `5.69` |

### 4.2 Paired Hypothesis Tests (`n = 5` paired seeds)

- **Valid Lossless UTF-8 `BPB` Endpoint (`BPE_2K` vs `BYTE_260` ONLY):**
  - `gsm8k_main`: `diff = -1.0189 BPB`, `t = -91.55`, `p = 8.53e-08`, `Hedges' g = -57.24`.
  - `cpython_stdlib`: `diff = -0.9538 BPB`, `t = -323.61`, `p = 5.47e-10`, `Hedges' g = -214.21`.
- **Stream-Dependent Per-Token `BPT` vs `BPE_2K` (Holm-Bonferroni adjusted; NOT cross-stream byte-equivalent):**
  - `gsm8k_main`: `BYTE_260` (`-2.601 BPT`, `p_holm = 8.62e-09`), `RTF_FLAT` (`-2.225 BPT`, `p_holm = 9.58e-10`), `RTF_FACTORED` (`-2.195 BPT`, `p_holm = 2.10e-09`), `NRTF_CLEANROOM` (`+2.715 BPT`, `p_holm = 1.32e-09`).
  - `cpython_stdlib`: `BYTE_260` (`-2.968 BPT`, `p_holm = 1.07e-09`), `RTF_FLAT` (`-2.073 BPT`, `p_holm = 1.03e-08`), `RTF_FACTORED` (`-1.978 BPT`, `p_holm = 5.31e-09`), `NRTF_CLEANROOM` (`+4.490 BPT`, `p_holm = 4.18e-09`).

---

## 5. Consolidated Historical Evidence (`Phases 3, 4H, 5, 5B`)

Recorded cleanly in `historical_evidence/HISTORICAL_EVIDENCE_CONSOLIDATION.{json,md}` without altering historical logs:
- **Phase 3:** `RTF 0.2.1` passed `22/24` install/functional checks (`2` failures on `RTF-SER-01` for `kind='char'`); original `aww 0.1.0` failed packaging (`AWW-WHL-INST-01`), motivating clean-room isolation.
- **Phase 4H (`12/12`):** `AUDIT_PASSED_WITH_DISCLOSED_LIMITATIONS` (300-doc tiny corpus, stream-dependent `BPT`, `F-001` buffer count note).
- **Phase 5 (`30/30`):** Preserved strictly as historical diagnostic proof of the unscaled `N(0,1)` tied-weight defect (`90.6–216.5` nats step-1 loss) and MBPP memorization collapse (`test = 37.52 ± 1.26` nats).
- **Phase 5B (`12/21` completed, `B013` stopped by user order):** Verified GPT-2 initialization stability on `B001`–`B012` and recomputed exact 1,000-doc `A0` `BPB` (`3.0206–3.0435` GSM8K; `3.0215–3.0563` `python_stdlib` vs reported buggy-denominator `2.27–2.29` / `2.04–2.07`).

---

## 6. Disclosure, Limitations, & Publication Scope

1. **Stream-Dependence & OOV Incomparability:** `RTF` emits structured `[T,R,V]` atoms (where structural tags account for high positional predictability) and `NRTF` emits NFC whitespace words, both dropping OOV elements. Neither may be compared to `BYTE_260` or `BPE_2K` via byte-normalized `BPB`.
2. **Model & Compute Scale:** Results reflect controlled `3.16M`-parameter non-embedding transformers trained for `600` optimizer steps (~`1.5–12 min/run`), establishing algorithmic/tok-stream behavior cleanly without claiming frontier-scale (`1B+`) LLM superiority.
3. **Canonical Rights Boundary:** `RTF 0.2.1` is MIT-licensed (`Done-2005/rtf-tokenizer` & `Done-2005/RTF-NRTF-Tokenizer`); `NRTF_CLEANROOM` (`0.1.0`) remains explicitly `NON_CANONICAL_PROTOTYPE` pending `G4` provenance resolution.

---

## 7. Availability & Staged Figure Catalog

All figures are generated in vector **SVG**, **300 DPI PNG**, and machine-readable **CSV Source Data**:
1. `Fig1_Tokenizer_Compression_and_Vocab`: Compression (`tok/B`) and vocabulary growth across 3 corpora.
2. `Fig2_OOV_and_Roundtrip_Contracts`: Held-out OOV% and raw source round-trip contract fidelity.
3. `Fig3_Init_Defect_vs_Fixed_Phase5_vs_Phase6`: Phase 5 tied-weight defect (`95–216 nats`) vs Phase 6 $\ln(V)$ initialization verification.
4. `Fig4_Phase6_LM_Performance_GSM8K_and_Stdlib`: Per-token `BPT`, Next-Token Top-1 Accuracy, and Valid Lossless `BPB` (`BYTE_260` vs `BPE_2K` only).
5. `Fig5_Generalization_Gap_and_Throughput`: Generalization gap (`Test - Train`) and GPU throughput (`k tok/s`).
6. `Fig6_Renyi_Efficiency_and_BPE_Pareto`: Rényi efficiency ($\alpha=2.5$) trade-off and BPE `512–16384` vocabulary sweep.
7. `Fig7_CPU_Scaling_Variance_and_Speedup`: Multi-point batch scaling (`N=1..500`, `repeat=10`), `std_total` variance, and relative speedup vs `RTF_FLAT`.
8. `Fig8_Validation_Loss_Learning_Curves`: Held-out validation NLL trajectories (`Steps 0–600`, `mean ± SD`).
9. `Fig9_Phase6_Pipeline_and_Architecture`: End-to-end experimental workflow diagram.

---

## Appendix: LaTeX Table Snippet (Confirmatory Results)

```latex
\begin{table}[t]
\centering
\caption{Phase 6 Confirmatory Results ($n=5$ seeds/cell, identical 3.16M non-embedding backbone, 600 steps). BPB is valid and reported only for lossless byte-mapped arms.}
\label{tab:phase6_results}
\begin{tabular}{llrrrr}
\toprule
Dataset & Arm & Vocab & Test BPT ($\downarrow$) & Valid BPB ($\downarrow$) & Top-1 Acc (\%) \\
\midrule
GSM8K & Byte-260 & 260 & $2.925 \pm 0.022$ & $2.921 \pm 0.022$ & $40.26 \pm 0.47$ \\
GSM8K & BPE-2K & 2,048 & $5.526 \pm 0.010$ & $\mathbf{1.902 \pm 0.004}$ & $29.21 \pm 0.11$ \\
GSM8K & RTF Flat (0.2.1) & 15,108 & $3.301 \pm 0.015$ & --- & $57.39 \pm 0.20$ \\
GSM8K & RTF Factored (Exp.) & 15,085 & $3.331 \pm 0.018$ & --- & $57.30 \pm 0.24$ \\
GSM8K & NRTF Proto* & 47,112 & $8.241 \pm 0.022$ & --- & $21.60 \pm 0.16$ \\
\midrule
Stdlib & Byte-260 & 260 & $2.890 \pm 0.004$ & $2.879 \pm 0.004$ & $45.90 \pm 0.10$ \\
Stdlib & BPE-2K & 2,048 & $5.858 \pm 0.013$ & $\mathbf{1.926 \pm 0.004}$ & $26.10 \pm 0.25$ \\
Stdlib & RTF Flat (0.2.1) & 62,760 & $3.785 \pm 0.023$ & --- & $55.67 \pm 0.48$ \\
Stdlib & RTF Factored (Exp.) & 62,728 & $3.881 \pm 0.008$ & --- & $55.65 \pm 0.28$ \\
Stdlib & NRTF Proto* & 142,042 & $10.349 \pm 0.029$ & --- & $18.07 \pm 0.23$ \\
\bottomrule
\end{tabular}
\end{table}
```
