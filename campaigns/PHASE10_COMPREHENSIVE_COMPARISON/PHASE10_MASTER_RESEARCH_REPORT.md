# Phase 10 - Master Research Report

**Comprehensive RTF/NRTF Research Evidence Audit, Chart Validation and Comparison**

**Central question:** How do RTF and NRTF compare with BYTE and BPE in lossless tokenization, token density, language-model performance, encoding/decoding throughput, computational efficiency and reproducibility, based on the existing Phase 6, Phase 7 and Phase 8 evidence?

| Field | Value |
|---|---|
| Audit date | 2026-12-20 (audit corrections and R2 re-review 2026-12-21; R1/R3 re-reviews and final governance 2026-12-22) |
| Output root | `<workspace>\RTF_Comparison_Charts_and_Research_Validation\PHASE10_COMPREHENSIVE_COMPARISON\` |
| Evidence phases | Phase 6 Confirmatory Validation + Scientific Remediation; Phase 7 RTF/NRTF Improvement; Phase 8 Final Closure; separate Final Technical Audit |
| Audit verdict | **`RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS`** |
| New charts | 10 (300 DPI PNG + SVG + source CSV each) |
| Chart validation | **10/10 PASS**, 1,097 checks, 0 failed (665 evidence/derived checks: 606 value-vs-evidence + 59 derived consistency; 659 numeric records + 6 boolean records), 376/376 plotted values match CSV |
| Comparison tables | Master 28 rows / 10 arms; BPB 28 rows; **36/36 table checks PASS** |
| Publication readiness | Engineering/negative-result: conditionally ready; superiority claim: not ready; canonical NRTF: blocked |
| Authorization | Offline audit only; no training, no new benchmarks, no installs, no historical edits, no Git commits/pushes, no publishing, no Phase 9 |

---

## 1. Executive summary

### 1.1 What the evidence shows

1. **Losslessness and zero OOV are achieved by the exact versions.** RTF 0.3.0, RTF 0.4.0, NRTF 0.2.0* and NRTF 0.3.0* reconstruct 100% of tested documents byte-exactly with SHA-256 parity on the full 1,755-document Phase 8 split (1,319 GSM8K + 179 CPython Stdlib + 257 MBPP), with 0% OOV. The separate technical audit adds 13/13 adversarial cases. However, zero OOV relies on deterministic UTF-8 byte fallback: RTF 0.4.0 fallback is 3.73% / 4.73% / 13.21% and NRTF 0.3.0* is 8.69% / 17.09% / 24.28% (GSM8K / CPython / MBPP).
2. **BPE is the clear lossless token-density leader.** BPE uses 0.3464 / 0.3300 / 0.4118 tokens per byte. RTF 0.4.0 uses 2.81x / 2.11x / 2.97x BPE's tokens. NRTF 0.3.0* is the closest competitor at 1.47x / 1.23x / 1.52x BPE. No RTF or NRTF version beats BPE on any measured lossless token-density cell.
3. **RTF does not beat BPE on any measured BPB cell.** GSM8K: BPE 1.9024 vs RTF 0.3.0 2.0914 (P8 RTF not measured). CPython: BPE 1.9255 vs RTF 0.4.0 2.0193 (P7 RTF 0.3.0 2.7592). MBPP: no LM measurement.
4. **NRTF has one lowest-observed BPB cell under unmatched conditions.** NRTF 0.3.0* recorded CPython BPB 1.8010, lower than the carried-forward P6 BPE reference 1.9255. But NRTF is non-canonical, has 1.42x the BPE reference's parameters (5,322,240 vs 3,749,376; +41.95%), trained fewer epochs (1.381 vs 1.619), was measured in a different phase/harness, and has no P8 GSM8K or MBPP result. This is not a proven general advantage.
5. **Structural-tag inflation is real and large.** About 50% of RTF_FLAT's scored positions are structural `T/R` tags (49.95% GSM8K; 50.16% CPython), predicted at 83.00% / 74.13%. Its headline overall top-1 accuracy (57.39% / 55.67%) is therefore not comparable to BPE/BYTE. `value_known_acc` (31.91% / 40.10%, below BYTE 40.16% / 45.91%) is a tokenization-dependent descriptive content-position accuracy; target counts and denominators differ across arms (GSM8K RTF_FLAT 201,226/411,528 vs BYTE_260 727,372/728,686), so it is not a fairness anchor or ranking basis.
6. **Phase 6 equal-exposure and total-parameter-matched controls changed conclusions.** Equal exposure (~2.0 epochs) cut the BPE-vs-BYTE BPB gap from 1.0189 to 0.4307, though optimizer steps, warmup and schedules still differed (1,104/484/701/421 steps). Matching RTF_FLAT's ~7.09M total parameter count with BPE_2K_CAP_7M (architecture NOT matched) produced a near tie on GSM8K value-known accuracy (31.87% vs 31.91%, +0.0435 pp RTF, n=3 vs n=5, denominators 249,841/251,156 vs 201,226/411,528), with RTF BPB not comparable because RTF_FLAT is lossy.
7. **Phase 8 engineering closure is strong.** RTF 0.4.0 and NRTF 0.3.0* recovered P7 speed regressions while preserving exactness. In the P8 controlled lossless harness, NRTF 0.3.0* is fastest on all three datasets for encode (8.67 / 12.28 / 9.22 MB/s) and decode (16.41 / 22.28 / 14.61 MB/s). RTF 0.4.0 reached 2.60 / 5.23 / 2.84 MB/s encode and 8.87 / 12.73 / 7.54 MB/s decode.
8. **No cross-harness speed winner.** P6 BYTE_260 is fastest in its own reference panel (46.50 MB/s encode / 21.68 MB/s decode CPython; 52.26 / 20.14 GSM8K) on a different 3.64 MB N=500 batch/repeat=10 harness. P6 and P8 throughput must never be ranked against each other. Legacy lossy RTF 0.2.1 / NRTF 0.1.0* decode faster but are 0% byte-exact and excluded from lossless rankings.
9. **NRTF is non-canonical.** NRTF 0.1.0, 0.2.0 and 0.3.0 are `NON_CANONICAL_INTERNAL_PROTOTYPE_*`. Phase 8 claim `P8-CLM-08` is `NOT_VALIDATED`; gate G14 is `PARTIAL` for rights/identity. No canonical or production NRTF claim is supported.
10. **There is no overall winner.** Density, fallback, speed, BPB, content accuracy, parameter budget, exposure and governance trade off differently. Phase 10 computes **no combined score**.

### 1.2 Bottom line

> The existing evidence supports a strong **engineering and negative/methodological result**: exact RTF/NRTF tokenizers were built, validated and accelerated, and the programme showed that structural tags and unmatched parameter budgets/architectures and exposure can make a tokenizer look better than it is. The evidence does **not** support RTF or NRTF tokenizer superiority over BPE, a canonical NRTF claim, matched-budget causal conclusions, MBPP LM claims or P8 GSM8K LM claims.

**Verdict:** `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS`.

---

## 2. Scope, authorization and method

### 2.1 Authorized

- Inspect existing Phase 6, 7 and 8 evidence and historical charts.
- Perform offline calculations.
- Generate new source CSVs, charts, scripts, reports, comparison tables, validation artifacts, chart catalog and manifest under the Phase 10 output directory.
- Independently validate all new artifacts.

### 2.2 Not authorized and not performed

- Model training, new LM benchmarks, inference experiments, GPU/CPU benchmark campaigns.
- Package installs or venv changes.
- Modification of tokenizer code, packages, datasets, raw results, historical reports, historical charts or source CSVs.
- Frozen-spec changes, Git commits/pushes, publishing, authorizing Phase 9.

All new files are confined to `PHASE10_COMPREHENSIVE_COMPARISON\`; historical evidence remains untouched.

### 2.3 Method

1. Read Phase 6 confirmatory/remediation records, Phase 7 intrinsic/LM records, Phase 8 benchmark/reconstruction/OOV/LM/closure records, and the separate technical audit summary.
2. Build two audited tables and 10 chart source CSVs directly from raw evidence JSON/CSV.
3. Render 10 publication-style charts with a plot logger.
4. Write independent validators (`validate_phase10.py`, `validate_phase10_tables.py`) that re-read raw evidence, recompute derived values, verify every plotted value against its source CSV, check labels/provenance/missing-value handling/PNG DPI/SVG existence and the exact Fig02 warning.
5. Review four existing headline charts plus related Phase 6/7/8 charts; never edit them.
6. Conduct a fairness audit and three critical reviewer passes (recorded in `PHASE10_METHODOLOGICAL_FAIRNESS_AUDIT.md`), fix material issues, rerun validators.
7. Produce reports, chart catalog and SHA-256 manifest.

### 2.4 Evidence bases

| Artifact | Role |
|---|---|
| `TBAF_PHASE6_CONFIRMATORY_VALIDATION_001\figures\Source_Data\Fig1_Tokenizer_Compression_and_Vocab.csv`, `Fig2_OOV_and_Roundtrip_Contracts.csv` | P6 BYTE/BPE/lossy RTF/NRTF tokenizer and OOV reference |
| `TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001\PHASE6_REMEDIATION_RESULTS.json`, `results\remediated_50run_eval.json`, `results\remediated_cpu_scaling.csv` | P6 50-run re-evaluation, E1/E2/E3 controls, idle CPU scaling |
| `TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001\PHASE7_RTF_BASELINE_VS_IMPROVED.csv`, `PHASE7_NRTF_BASELINE_VS_IMPROVED.csv`, `results\phase7_lm_runs.json` | P7 intrinsic and LM evidence |
| `TBAF_PHASE8_FINAL_CLOSURE_001\PHASE8_BENCHMARK_RESULTS.csv`, `PHASE8_RECONSTRUCTION_RESULTS.csv`, `PHASE8_OOV_RESULTS.csv`, `results\phase8_lm_bounded_runs.json` | P8 benchmark, exactness, OOV, bounded LM |
| `TBAF_FINAL_TECHNICAL_AUDIT_001` | Separate adversarial validation (13/13) and integrity record |
| `RTF_Comparison_Charts_and_Research_Validation\01..04_*` | Existing charts reviewed, never modified |

### 2.5 Dataset coverage

| Dataset | Test docs | UTF-8 bytes | P6 LM | P7 LM | P8 LM |
|---|---:|---:|---|---|---|
| GSM8K main | 1,319 | 729,560 | Yes | Yes | **No** |
| CPython Stdlib | 179 | 1,301,038 | Yes | Yes | Yes |
| MBPP sanitized | 257 | 119,956 | **No** | **No** | **No** |

Intrinsic tokenizer metrics (tokens/byte, OOV, reconstruction) cover all three datasets; LM metrics do not. This asymmetry is a central limitation.

---

## 3. Phase-by-phase findings

### 3.1 Phase 6

Phase 6 is the first controlled tokenizer comparison with a common LM harness, five seeds for original arms, and an independent audit that triggered remediation.

**What it established:**

- Lossless arms BYTE_260 and BPE_2K: 100% source round-trip, 0% OOV; BYTE ≈ 1.0036 / 1.0003 / 1.0043 tokens/byte; BPE 0.3464 / 0.3300 / 0.4118.
- RTF_FLAT and NRTF_CLEANROOM are lossy: 0% exact raw round-trip; OOV 0.83% / 3.69% / 5.26% (RTF) and 5.95% / 16.64% / 27.90% (NRTF).
- Original 600-step reference BPB: BYTE 2.9213 GSM8K / 2.8794 CPython; BPE 1.9024 / 1.9255; RTF/NRTF no comparable BPB (lossy).
- Structural inflation: RTF_FLAT overall top-1 57.39% / 55.67% is built on ~50% structural positions with 83.00% / 74.13% structural accuracy; value-known accuracy 31.91% / 40.10%.
- Track E2 (~2.0 epochs, GSM8K, n=3): BYTE BPB 2.3964, BPE 1.9658, RTF/NRTF lossy; equal exposure cuts the BPE-BYTE BPB gap to 0.4307.
- Track E3 total-parameter-matched control (GSM8K, n=3; architecture NOT matched): BPE_2K_CAP_7M (7,107,840 total params, 600 steps, 2.463 epochs) BPB 1.7898, value-known 31.8707%; RTF_FLAT (7,092,736 total params, 600 steps, 1.702 epochs) value-known 31.9142%, BPB not comparable. E3 widens the BPE backbone (`d_model=320`, `n_layers=5`, `n_heads=8`, `ffn=1344`): shared core 6,452,480 vs RTF_FLAT 3,225,088; embedding/untied head 655,360 vs 3,867,648.
- Remediation verdict: `SCIENTIFICALLY_VALIDATED_REMEDIATION_WITH_BOUNDED_CLAIMS`.

**Interpretation:** Phase 6 is chiefly a methodological and negative result. Once structural tags are removed, RTF_FLAT's tokenization-dependent value-known content accuracy is essentially tied with the total-parameter-matched BPE control on GSM8K (architecture not matched; n=3 vs n=5; no equivalence test) and below BYTE; its low token count is lossy. The original 600-step BPB table is not a matched-budget comparison.

### 3.2 Phase 7

Phase 7 made RTF and NRTF exact and zero-OOV, at a cost.

| Arm | Version | GSM8K tok/B | CPython tok/B | MBPP tok/B | OOV | Exact | Encode CPython | Decode CPython |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| RTF 0.2.1 orig | lossy | 0.5672 | 0.2598 | 0.5887 | 0.83-5.26% | 0% | 4.52 | 43.66 |
| RTF 0.3.0 exact | lossless | 0.9753 | 1.1268 | 1.2585 | 0% | 100% | 2.29 | 3.91 |
| NRTF 0.1.0* orig | lossy | 0.1845 | 0.1092 | 0.1420 | 5.95-27.90% | 0% | 36.00 | 30.32 |
| NRTF 0.2.0* exact | lossless | 0.5098 | 0.5108 | 0.7032 | 0% | 100% | 8.16 | 5.45 |

(P7 original CPU condition is different from P8; values above are P7 evidence as reported, not mixed into P8 charts.)

**Phase 7 LM (600 steps, n=3, test split):**

| Dataset | Arm | BPB +/- SD | Value-known acc | Params | Epochs |
|---|---|---:|---:|---:|---:|
| GSM8K | RTF 0.3.0 | 2.091374 +/- 0.008239 | 53.01% | 6.30M | 1.153 |
| GSM8K | NRTF 0.2.0* | 1.967931 +/- 0.010685 | 50.25% | 5.32M | 1.931 |
| CPython | RTF 0.3.0 | 2.759202 +/- 0.005075 | 32.87% | 10.81M | 0.567 |
| CPython | NRTF 0.2.0* | 1.989803 +/- 0.006563 | 43.12% | 5.32M | 1.142 |

**P7 RTF tokenizer-fit mismatch (audit correction).** The P7 RTF LM runs constructed `RTFTokenizerV3(split_subwords=False)` (vocab 11,996 GSM8K / 29,629 CPython), whereas the P7 intrinsic tables and P8 benchmark `RTF_0_3_0_exact_ws` use `split_subwords=True` (vocab 12,002 GSM8K / 21,706 CPython). P7 RTF scored 708,120 GSM8K / 1,547,892 CPython tokens (LM-fit raw streams 711,560 / 1,554,048) versus P8 exact_ws benchmark encodings of 711,514 / 1,466,002. The token-stream/vocab mismatch is disclosed; no rescoring was performed. The value-known target counts also follow the LM fit (P7 RTF GSM8K 352,340/708,120; CPython 770,868/1,547,892; P7 NRTF GSM8K 368,540/369,852; CPython 661,650/661,829), so value-known accuracy is a tokenization-dependent descriptive metric, not a fairness anchor.

**BPB evaluation protocol (audit correction, R2 M5).** Stored BPB is `overall_nll_bits / test_bytes`: each document's token stream is split into 256-token non-overlapping chunks (chunks <2 tokens dropped); the shifted target (`inp, tgt = xb[:, :-1], xb[:, 1:]`) never scores the first token of each chunk and context resets at chunk boundaries; all raw UTF-8 test bytes remain in the denominator (GSM8K 729,560; CPython 1,301,038). It is **BPB over scored tokens against raw test bytes**, not a complete raw-stream likelihood. Across the 14 BPB-measured rows 0.396%-0.607% of test tokens are excluded (up to 0.981% including the lossy no-BPB arms; per-row counts in `PHASE10_BPB_COMPARISON_AND_AUDIT.md` §1.1 and the Phase 6/7/8 reports); no rescoring was performed or permitted.

**What it established:** byte-exactness + zero OOV are achievable; NRTF's 8,192 vocab cap fixed its OOV catastrophe; first lossless BPB values exist; both exact versions still exceed the P6 BPE_2K reference BPB; pure-Python decode slowed ~5x-11x; RTF remained token-inefficient. P7 verdict: `IMPROVED_BUT_PARTIALLY_VALIDATED`.

**DEF-P7-01:** Raw P7 JSON labels six NRTF runs as `canonical_status = RTF_V0_3_0_CANDIDATE`. Phase 10 uses run IDs and arm names and annotates these runs `NON_CANONICAL_INTERNAL_PROTOTYPE_0_2_0`; raw JSON remains untouched.

### 3.3 Phase 8

Phase 8 is the strongest engineering phase.

- RTF 0.4.0 and NRTF 0.3.0* exact; full 1,755-doc reconstruction, SHA-256 parity, 0% OOV; 13/13 adversarial cases in the separate audit.
- P8 controlled benchmark (whole test split, repeat=5, idle host, raw encode/raw_byte_decode):

| Dataset | Arm | Tok/B | Encode MB/s | Decode MB/s | Fallback % | Exact % |
|---|---|---:|---:|---:|---:|---:|
| GSM8K | RTF 0.4.0 | 0.9721 | 2.60 | 8.87 | 3.73 | 100 |
| GSM8K | NRTF 0.3.0* | 0.5098 | 8.67 | 16.41 | 8.69 | 100 |
| CPython | RTF 0.4.0 | 0.6975 | 5.23 | 12.73 | 4.73 | 100 |
| CPython | NRTF 0.3.0* | 0.4047 | 12.28 | 22.28 | 17.09 | 100 |
| MBPP | RTF 0.4.0 | 1.2227 | 2.84 | 7.54 | 13.21 | 100 |
| MBPP | NRTF 0.3.0* | 0.6260 | 9.22 | 14.61 | 24.28 | 100 |

- Bounded CPython LM (600 steps, n=3): RTF 0.4.0 BPB 2.019259 +/- 0.010799, value-known 42.27%, 13,080,064 params, 0.880 epochs, 388.22s train, ~1,193.5 MB peak VRAM (report-level); NRTF 0.3.0* BPB 1.801012 +/- 0.004315, value-known 41.13%, 5,322,240 params, 1.381 epochs, 176.32s train, ~336.6 MB peak VRAM (report-level). Value-known accuracies are tokenization-dependent descriptive content-position accuracies: CPython target counts are RTF 0.4.0 450,079/903,790 LM-scored tokens and NRTF 0.3.0* 524,163/524,342; they are not a fairness anchor or ranking basis. The stored BPB values use the scored-token/raw-byte protocol disclosed in §3.2 (CPython scored 903,790 of 907,422 benchmark-encoded tokens for RTF 0.4.0; 524,342 of 526,495 for NRTF 0.3.0*).
- P7 -> P8 improvements (P8 harness for both versions): RTF encode +50.3% / +96.6% / +61.4%, decode +108.2% / +204.5% / +94.8%, tokens/byte -0.3% / -38.1% / -2.8%; NRTF encode +6.1% / +27.7% / +25.1%, decode +163.0% / +297.1% / +246.2%, tokens/byte 0% / -20.8% / -11.0% (GSM8K/CPython/MBPP).
- Snapshot sizes fell: CPython RTF 796,785 -> 618,806 B; NRTF 137,748 -> 86,314 B (storage metric, not compression).
- Closure: 16 gates PASS, G14 PARTIAL (NRTF rights); `P8-CLM-08` NRTF canonical rights `NOT_VALIDATED`; Phase 8 verdict `PHASE8_COMPLETE_WITH_DOCUMENTED_LIMITATIONS`; independent review `PASS_WITH_BOUNDED_LIMITATIONS`; no Phase 9 authorized.

**What it did not establish:** RTF or NRTF superiority over BPE; matched-budget causal effects; P8 GSM8K/MBPP LM; canonical NRTF; general speed superiority over native BPE.

---

## 4. Cross-phase comparison

### 4.1 Lossless token density (tokens per UTF-8 byte, lower better)

| Dataset | BYTE_260 (P6 ref) | BPE_2K (P6 ref) | RTF 0.3.0 (P7) | RTF 0.4.0 (P8) | NRTF 0.2.0* (P7) | NRTF 0.3.0* (P8) |
|---|---:|---:|---:|---:|---:|---:|
| GSM8K | 1.003616 | **0.346358** | 0.975265 | 0.972100 | 0.509787 | 0.509800 |
| CPython Stdlib | 1.000275 | **0.330037** | 1.126794 | 0.697500 | 0.510755 | 0.404700 |
| MBPP | 1.004285 | **0.411834** | 1.258495 | 1.222700 | 0.703233 | 0.626000 |

Ratios vs BPE: RTF 0.4.0 2.81x / 2.11x / 2.97x; NRTF 0.3.0* 1.47x / 1.23x / 1.52x. Lossy RTF 0.2.1 (0.2598 CPython) and NRTF 0.1.0* (0.1092) are excluded from lossless density conclusions.

### 4.2 Losslessness and OOV

- Exact arms (RTF 0.3.0/0.4.0; NRTF 0.2.0*/0.3.0*): 100% SHA-256 parity on 1,755/1,755 docs; 0% OOV.
- Legacy lossy arms: 0% exact; RTF 0.2.1 OOV 0.8272 / 3.6880 / 5.2409; NRTF 0.1.0* OOV 5.9509 / 16.6439 / 27.8962 (P8 benchmark values).
- RTF 0.4.0 struct_bf: 0% exact, 0% OOV (lossy structural-backoff diagnostic), excluded.
- Exactness is fallback-based: fallback % RTF 0.4.0 3.73/4.73/13.21; NRTF 0.3.0* 8.69/17.09/24.28. RTF 0.3.0 CPython fallback was 31.54%; NRTF 0.2.0* CPython 29.98%.

### 4.3 Throughput (two non-combinable panels)

**P8 controlled lossless `repeat=5` (whole test split, exact arms only):**

| Dataset | RTF 0.3.0 enc/dec | RTF 0.4.0 enc/dec | NRTF 0.2.0* enc/dec | NRTF 0.3.0* enc/dec |
|---|---|---|---|---|
| GSM8K | 1.73 / 4.26 | 2.60 / 8.87 | 8.17 / 6.24 | **8.67 / 16.41** |
| CPython | 2.66 / 4.18 | 5.23 / 12.73 | 9.62 / 5.61 | **12.28 / 22.28** |
| MBPP | 1.76 / 3.87 | 2.84 / 7.54 | 7.37 / 4.22 | **9.22 / 14.61** |

(MB/s; P7-version rows are P8 re-benchmarks.)

**P6 lossless reference (CPython, N=500 batch, 3,637,924 bytes, repeat=10; different harness/corpus slice):** BYTE_260 46.5008 enc / 21.6769 dec; BPE_2K single 3.2415 / 15.5436; BPE_2K Rust batch 10.0053 / 18.0695 MB/s. GSM8K N=500: BYTE 52.2597 / 20.1423; BPE single 2.9925 / 14.0646; BPE batch 8.4916 / 15.8136.

**P8 historical lossy legacy decode (legacy_string_or_sym_decode; 0% exact; not comparable):** RTF 0.2.1 22.32 / 54.71 / 25.66 MB/s; NRTF 0.1.0* 26.67 / 41.57 / 37.07 MB/s (GSM8K/CPython/MBPP).

**Answer:** Within P8 controlled lossless panel NRTF 0.3.0* is fastest encode and decode on all datasets. Within P6 reference panel BYTE_260 is fastest. There is no valid cross-panel ranking. No conclusion about optimized native RTF/NRTF is possible because RTF/NRTF are pure Python while BPE has a Rust batch path.

### 4.4 BPB comparison (test split)

**BPB protocol (R2 M5):** stored BPB is `overall_nll_bits / test_bytes` over per-document 256-token non-overlapping chunks (chunks <2 tokens dropped) with `inp, tgt = xb[:, :-1], xb[:, 1:]`; the first token of every chunk is never scored, context resets at chunk boundaries, and all raw test bytes remain in the denominator. It is **BPB over scored tokens against raw test bytes**, not complete raw-stream likelihood; 0.396%-0.607% of test tokens are excluded across the 14 BPB-measured rows (up to 0.981% including the lossy no-BPB arms); no rescoring. See `PHASE10_BPB_COMPARISON_AND_AUDIT.md` §1.1.

| Dataset | Arm | Phase | BPB +/- SD | n | Params | Epochs | Status |
|---|---|---|---:|---:|---:|---:|---|
| GSM8K | BYTE_260 | P6 ref | 2.921323 +/- 0.022465 | 5 | 3,291,648 | 1.082795 | MEASURED |
| GSM8K | BPE_2K | P6 ref | **1.902400 +/- 0.003501** | 5 | 3,749,376 | 2.465242 | MEASURED |
| GSM8K | RTF 0.3.0 | P7 | 2.091374 +/- 0.008239 | 3 | 6,296,064 | 1.153130 | MEASURED |
| GSM8K | RTF 0.4.0 | P8 | - | - | - | - | NOT MEASURED |
| GSM8K | NRTF 0.2.0* | P7 | 1.967931 +/- 0.010685 | 3 | 5,322,240 | 1.931425 | MEASURED |
| GSM8K | NRTF 0.3.0* | P8 | - | - | - | - | NOT MEASURED |
| CPython | BYTE_260 | P6 ref | 2.879387 +/- 0.003668 | 5 | 3,291,648 | 0.552406 | MEASURED |
| CPython | BPE_2K | P6 ref | 1.925544 +/- 0.004347 | 5 | 3,749,376 | 1.619465 | MEASURED |
| CPython | RTF 0.3.0 | P7 | 2.759202 +/- 0.005075 | 3 | 10,810,112 | 0.566847 | MEASURED |
| CPython | RTF 0.4.0 | P8 | 2.019259 +/- 0.010799 | 3 | 13,080,064 | 0.880405 | MEASURED |
| CPython | NRTF 0.2.0* | P7 | 1.989803 +/- 0.006563 | 3 | 5,322,240 | 1.141558 | MEASURED |
| CPython | NRTF 0.3.0* | P8 | **1.801012 +/- 0.004315** | 3 | 5,322,240 | 1.380747 | MEASURED |
| MBPP | all arms | - | - | - | - | - | NOT MEASURED |

**Table annotations:** P7 RTF 0.3.0 LM runs use `split_subwords=False` (vocab 11,996 GSM8K / 29,629 CPython; scored 708,120 / 1,547,892) and are not the same tokenizer fit as the P7 intrinsic / P8 benchmark `RTF_0_3_0_exact_ws` (`split_subwords=True`; vocab 12,002 / 21,706; benchmark-encoded 711,514 / 1,466,002). No rescoring was performed. GSM8K `BPE_2K` 1.9024 is the lowest of the 4 headline GSM8K measured cells; the lowest observed GSM8K BPB across all 14 measured rows is the separate P6 E3 `BPE_2K_CAP_7M` 600-step control at 1.7898 (7,107,840 total params, 2.463 epochs, n=3; total-parameter-matched only, architecture not matched). `NRTF 0.3.0*` 1.8010 is the lowest observed CPython BPB but is unmatched (1.42x BPE_2K params, 1.381 vs 1.619 epochs, non-canonical, P6 BPE reference not jointly re-run).

**Supporting Phase 6 controls (GSM8K):**

- E2 ~2.0 epochs (equal epochs/token exposure only; steps/warmup/schedules differ): BYTE 2.396420 +/- 0.018094 (1,104 steps, warmup 110), BPE 1.965762 +/- 0.006340 (484 steps, warmup 48), RTF_FLAT lossy/not comparable (701 steps, warmup 70), NRTF_CLEANROOM lossy/not comparable (421 steps, warmup 42); structural share 49.953831% for RTF_FLAT and 0% for the others.
- E3 total-parameter-matched control (architecture NOT matched; shared core 6,452,480 vs RTF_FLAT 3,225,088): BPE_2K_CAP_7M 600 steps 1.789767 +/- 0.005968, value-known 31.870670%; 484 steps 1.874929 +/- 0.005991, 29.694219%; RTF_FLAT 600 steps value-known 31.914166%, BPB not comparable (lossy). The 600-step contrast is a near tie, not a win.

**Exact required warning on Fig02:**

> "These measurements are not a fully matched-budget, equal-exposure comparison. Numerical ranking does not establish tokenizer superiority."

**Fairness verdict:** `PARTIALLY_FAIR_BUT_HONESTLY_BOUNDED` (honestly bounded, only partly controlled; not a controlled tournament). The table is descriptive and provenance-correct; it is not a causal tokenizer experiment. The measured BPB cells span 3.29M-13.08M params (3.98x), 0.552-2.465 epochs (4.46x), n=5 vs n=3 and different phases/harnesses. BPB covers scored tokens against raw test bytes rather than complete raw-stream likelihood; P7 RTF uses a different tokenizer fit from the exact_ws benchmark; E3 matches total parameters only and not architecture; value-known accuracy is tokenization-dependent and has different denominators across arms. No cross-dataset BPB winner exists.

### 4.5 Structural-tag inflation

| Arm / dataset | Structural share | Structural top-1 | Overall top-1 | Value-known acc |
|---|---:|---:|---:|---:|
| RTF_FLAT P6 GSM8K | 49.953831% | 83.003590% | 57.385743% | 31.914166% |
| RTF_FLAT P6 CPython | 50.155671% | 74.132845% | 55.673781% | 40.095205% |
| RTF 0.3.0 P7 GSM8K | 50.056629% | 87.170944% (mean) | 70.194600% | 53.009309% |
| RTF 0.3.0 P7 CPython | 50.187287% | 90.588642% (mean) | 61.833944% | 32.870651% |
| RTF 0.4.0 P8 CPython | 50.181126% | 79.783345% (mean) | 61.085503% | 42.268505% |

BYTE, BPE and NRTF have 0% structural positions. RTF overall accuracy cannot be compared with their overall accuracy. `value_known_acc` is a **tokenization-dependent descriptive content-position accuracy** (excludes structural T/R and UNK/special positions; target counts/denominators differ by arm; e.g. P8 CPython RTF 0.4.0 450,079/903,790 vs NRTF 0.3.0* 524,163/524,342 vs P6 BYTE_260 1,296,026/1,296,203), not a fairness anchor or ranking basis. Lossless BPB is a per-byte likelihood measure over scored tokens against raw test bytes, not complete raw-stream likelihood, and is confounded by parameters/exposure/harness; neither metric substitutes for the other (NRTF 0.3.0* has lower CPython BPB than RTF 0.4.0 but higher BPT 4.4688 vs 2.9068).

### 4.6 Computational efficiency and reproducibility

- **LM parameter efficiency:** BYTE smallest (3.29M), BPE 3.75M, NRTF 5.32M, RTF P7 6.30M-10.81M, RTF P8 13.08M (CPython vocab 38,496 drives embeddings/head). The 600-step P6/P7/P8 headline arms share a 3,225,088-param core (differences driven by vocabulary/embeddings), but **E3 is the exception**: it matches total parameters only (7,107,840 vs 7,092,736) and is not architecture-matched — its widened backbone gives shared core 6,452,480 (backbone 6,370,560 + positional 81,920) and embedding/untied head 655,360 versus 3,867,648 for RTF_FLAT. NRTF 0.3.0* uses 1.42x the P6 BPE_2K reference's parameters (5,322,240 vs 3,749,376).
- **Training exposure:** 600 steps did not equalise epochs (CPython 0.552-1.619; GSM8K 1.083-2.465 across headline cells; RTF P8 0.880 epochs; NRTF P8 1.381 epochs).
- **Report-level P8 train time / peak VRAM:** RTF 0.4.0 CPython 388.22s / ~1,193.5 MB; NRTF 0.3.0* 176.32s / ~336.6 MB. Peak VRAM is not consistently recorded across P7/P8 JSON; no matched memory benchmark.
- **Reproducibility strengths:** fixed seeds (P6 original 20261221-20261225; remediation and P7/P8 20261221-20261223), deterministic settings, idle-host benchmark protocol, SHA-256 dataset hashes, protected inventory of 33,775 files, manifests, tests (9 Phase 8 + 10 Phase 7 = 19 historical; P8 suite passed independently), byte-exact reconstruction, adversarial tests.
- **Reproducibility limits:** single Windows host, no Linux/ARM/external replication, no container lock, no re-run of training/tokenizers in Phase 10 (prohibited).
- **Storage snapshots:** CPython snapshot JSON RTF 0.4.0 618,806 B (RTF 0.3.0 796,785 B); NRTF 0.3.0* 86,314 B (NRTF 0.2.0* 137,748 B). This is deployment storage, not text compression.

---

## 5. Tokenizer verdicts by question

| Question | Answer |
|---|---|
| Does RTF beat BPE on token density? | **No.** RTF 0.4.0 is 2.11x-2.97x BPE tokens/byte. |
| Does NRTF beat BPE on token density? | **No.** NRTF 0.3.0* is 1.23x-1.52x BPE tokens/byte; closest competitor. |
| Does RTF beat BPE on BPB? | **No measured cell.** RTF 0.3.0 higher on GSM8K and CPython; RTF 0.4.0 higher on CPython; no P8 GSM8K/MBPP. |
| Does NRTF beat BPE on BPB? | P7 NRTF 0.2.0* loses GSM8K (1.9679 vs 1.9024); NRTF 0.3.0* records the lowest observed CPython BPB 1.8010 vs 1.9255 but is unmatched (1.42x BPE params, fewer epochs, non-canonical, P6 reference carried forward, scored-token protocol). Not a general win or a matched-budget result. |
| Best encode? | Within P8 controlled lossless panel: NRTF 0.3.0* (8.67/12.28/9.22 MB/s). Within separate P6 reference panel: BYTE_260 (52.26/46.50 MB/s). No cross-harness winner. |
| Best decode? | Within P8 controlled lossless panel: NRTF 0.3.0* (16.41/22.28/14.61 MB/s). Within separate P6 reference panel: BYTE_260 (21.68 CPython / 20.14 GSM8K MB/s). No cross-harness winner. |
| Lowest BPB? | GSM8K: BPE_2K 1.9024 among the 4 headline measured cells; lowest observed overall is P6 E3 BPE_2K_CAP_7M 1.7898 (total-parameter-matched only, architecture not matched). CPython: NRTF 0.3.0* 1.8010 (lowest observed; unmatched). MBPP: NOT MEASURED. No single overall winner. |
| Structural inflation? | ~50% of RTF positions are structural tags; overall accuracy inflated; `value_known_acc` is a descriptive, tokenization-dependent content-position metric with differing denominators, not a fairness anchor. |
| Overall winner? | None. No combined score. |

---

## 6. Audited artifacts

### 6.1 New charts (10/10 PASS)

| ID | Stem | Source rows | What it shows | Validation |
|---|---|---:|---|---|
| Fig01 | `Fig01_Master_Tokens_Per_Byte` | 18 | Lossless tokens/byte, 6 arms x 3 datasets | PASS, 36 evidence+derived checks (36+0), 18 plotted |
| Fig02 | `Fig02_Master_BPB_Comparison` | 18 | Master BPB 6 arms x 3 datasets; exact warning; hatched P6 refs; NOT MEASURED | PASS, 70 checks (70+0), 20 plotted, exact warning true |
| Fig03 | `Fig03_Encode_Throughput_Comparison` | 15 | P8 controlled lossless encode + separate P6 reference | PASS, 27 checks (27+0), 27 plotted |
| Fig04 | `Fig04_Decode_Throughput_Comparison` | 21 | P8 controlled lossless decode + P6 ref + separated lossy legacy panel | PASS, 39 checks (39+0), 33 plotted |
| Fig05 | `Fig05_Losslessness_And_OOV_Comparison` | 21 | Exact SHA-256, OOV, fallback, adversarial context | PASS, 152 checks (151 value + 1 derived), 105 plotted |
| Fig06 | `Fig06_Phase6_Matched_Budget_Comparison` | 4 | P6 E3 600-step total-parameter-matched-only (architecture NOT matched) near tie + E2 context + BPB not comparable; legacy stem retained with qualifier | PASS, 24 checks (23+1), 10 plotted |
| Fig07 | `Fig07_Phase7_To_Phase8_Improvements` | 30 | Paired P7->P8 improvements for RTF/NRTF across 3 datasets | PASS, 138 checks (84+54), 60 plotted |
| Fig08 | `Fig08_LM_BPB_And_Parameter_Budget` | 13 | BPB alongside params/epochs; explicit NOT MEASURED | PASS, 88 checks (88+0), 33 plotted |
| Fig09 | `Fig09_Structural_Tag_Inflation` | 22 | RTF_FLAT structural composition/decomposition + E1 V2 annotation | PASS, 24 checks (22+2), 22 plotted |
| Fig10 | `Fig10_Tokenizer_Tradeoff_Dashboard` | 6 | Multidimensional trade-off, governance, no combined score | PASS, 67 checks (66+1), 48 plotted |

Each chart has `PNG_300DPI/<stem>.png`, `SVG/<stem>.svg`, and a source CSV; the stems above are the PNG/SVG stems. Three source CSV stems differ by legacy capitalization/wording (Fig05 omits `_And`; Fig07 uses `to`; Fig08 uses `and`) and are mapped explicitly in `PHASE10_CHART_CATALOG.md` §1.1. PNG dimensions and 300 DPI verified from `pHYs` (299.9994). Full catalog in `PHASE10_CHART_CATALOG.md`.

### 6.2 Validation result

```text
charts_total 10 | charts_pass 10 | charts_fail 0
total_checks 1097 | failed_checks 0
evidence_and_derived_checks 665 = 606 value_vs_evidence + 59 derived_consistency
  (659 numeric evidence records + 6 boolean consistency records)
plotted_log_entries 376 | matching 376 | mismatching 0
exact_warning_fig02_present true
table checks 36/36 PASS (master 28 rows; BPB 28 rows; 14 MEASURED / 8 NOT_MEASURED / 6 NOT_COMPARABLE_LOSSY)
```

### 6.3 Comparison tables

- `PHASE10_MASTER_COMPARISON.csv` — 28 rows, 43 columns, 10 arms: BYTE_260 (3 datasets), BPE_2K (3), BPE_2K_CAP_7M (GSM8K only with tokenizer metrics copied from BPE_2K and E3 600-step LM), RTF_0_2_1_ORIG (3), RTF_0_3_0_EXACT (3), RTF_0_4_0_EXACT (3), RTF_0_4_0_STRUCT_BF (3, lossy diagnostic, no LM), NRTF_0_1_0_PROTO (3), NRTF_0_2_0_EXACT (3), NRTF_0_3_0_EXACT (3).
- `PHASE10_BPB_COMPARISON.csv` — 28 rows: 18 headline Fig02 cells (10 measured + 8 not measured) + 4 P6 lossy 600-step rows + 4 E2 rows + 2 E3 rows; 14 MEASURED, 8 NOT_MEASURED, 6 NOT_COMPARABLE_LOSSY; naive ranks restricted to 10 headline measured cells with explicit warning on each ranked row.
- `PHASE10_CHART_VALIDATION.csv` — 10 rows, all validation groups PASS.
- Validation artifacts: `Validation/validation_summary.json`, `all_checks.csv` (1,097), `evidence_value_checks.csv` (665 rows = 659 numeric + 6 boolean records with `numeric_record` flag), `plotted_values_check.csv` (376), `png_integrity.csv` (10), `plotted_values.json` (376), `table_validation_summary.json`, `table_validation_checks.csv` (36).

---

## 7. Existing chart review

Reviewed in depth (no edits, no deletions):

1. `ToycStyle_Fig09_ResearchValidation_LM_BPB_And_TokensPerByte` — BPB and tokens/byte values correct; flags unmatched budgets/descriptive-only; weaknesses: undefined `*`, no NRTF non-canonical footnote, no P6 carried-forward statement, no epochs/n, lossy arms mixed in right panel. Phase 10 Fig01/Fig02 improve.
2. `ToycStyle_Fig10_RTF_vs_NRTF_Architecture_Flowchart` — callouts correct (0.6975 tok/B, 12.73 MB/s; 0.4047 tok/B, 22.28 MB/s; 100% SHA-256; 1,755 docs; 0% OOV; 19 pytest checks); footer labels NRTF non-canonical; suitable as schematic, complementary to Phase 10 quantitative charts.
3. `RemFig4_Matched_Exposure_and_Param_Budget` — E2/E3 values correct; RTF BPB blank; minor provenance gaps (original P6 BPE row grouped in E3 without carried-forward marker; generic `metric1/val1` headers; host footer on a GPU LM chart). Phase 10 Fig06 refines the primary 600-step total-parameter-matched-only (architecture NOT matched) contrast and separates the E2 equal-epoch context with its schedule confound.
4. `CompFig12_Improvement_and_Regression_Summary` — all 12 percentage deltas arithmetically correct; weaknesses: `*` undefined, NRTF non-canonical absent, mixed metric conditions, lossy-vs-exact regression bars. Phase 10 Fig07/Fig10 improve by paired like-for-like P7->P8 improvements and a no-score dashboard.

Related P6/P7/P8 charts (`RemFig1-3`, `RemFig5-6`, `P8Fig1-3`, `CompFig01-11`) sampled and found numerically consistent with older provenance conventions. Full detail in `PHASE10_EXISTING_CHART_REVIEW.md`. Verdict on existing charts: `ACCURATE_BUT_PROVENANCE_INCONSISTENT`.

---

## 8. Methodological fairness and critical review

Full audit in `PHASE10_METHODOLOGICAL_FAIRNESS_AUDIT.md`. Summary:

- **Datasets/splits:** identity strong across phases; coverage asymmetric (MBPP no LM; P8 CPython only).
- **Losslessness:** exactness criterion applied consistently; lossy arms excluded from BPB/lossless throughput.
- **BPB:** descriptive only; parameter/exposure/harness/n/architecture confounded; stored BPB is over 256-token chunks with the first token of each chunk unscored while all raw test bytes remain in the denominator (0.396%-0.607% of tokens excluded across the 14 BPB-measured rows, up to 0.981% including the lossy no-BPB arms), so it is not a complete raw-stream likelihood; no rescoring. P7 RTF LM fit (`split_subwords=False`) differs from the exact_ws benchmark fit (`split_subwords=True`).
- **Throughput:** P8 internally controlled lossless panel; P6 internally controlled reference panel; cross-panel not comparable; pure-Python vs Rust implementation confound.
- **Statistics:** n=3 vs n=5; no CIs, no paired cross-phase tests, no equivalence test, no power analysis; seed SD only.
- **Architecture:** different token semantics; RTF structural tags make overall accuracy incomparable; E3 matches total parameters only and NOT architecture (shared core 6,452,480 vs RTF_FLAT 3,225,088); `value_known_acc` is a tokenization-dependent descriptive content-position accuracy with different target counts/denominators, not a fairness anchor or ranking basis.
- **Provenance/governance:** labelling strong; DEF-P7-01 annotated only; NRTF non-canonical everywhere; NOT_MEASURED rows carry absence provenance; exact Fig02 warning present in chart and rank-warning column; no history modified.

**Three critical reviewer passes** (R1 evidence/numbers/provenance/charts; R2 BPB math/params/exposure/statistics/architecture; R3 publication/reproducibility/limitations/NRTF governance/presentation), their post-correction re-reviews, disagreements and resolutions are recorded with actual results in `PHASE10_METHODOLOGICAL_FAIRNESS_AUDIT.md` Section 10. R1 initial `PASS_WITH_MINOR_ISSUES` -> re-review `PASS`; R2 initial `FAIL — MAJOR CORRECTIONS REQUIRED` -> re-review `CONDITIONAL PASS` with follow-up verification of new defects N1-N5; R3 initial conditional `PASS_WITH_BOUNDED_LIMITATIONS` -> re-review confirmed minor corrections and new documentation defect N-1 was fixed and verified. All 28 findings/items are final `Corrected and verified`; final governance steps (Section 10, `PHASE10_FINAL_DECISION.md` Section 6 and manifest) closed R2 M1 and R3 M-1/M-2. Material review corrections: BPB chunking/first-token-exclusion protocol disclosed and metric relabelled; P7 RTF tokenizer-fit mismatch disclosed; E3 relabelled total-parameter-matched only/architecture not matched; `value_known_acc` relabelled tokenization-dependent descriptive metric with denominators and removed as fairness anchor; E2 optimizer-step/warmup/schedule confound disclosed; E2 structural share populated; NOT_MEASURED provenance metadata corrected; exact Fig02 warning appended to BPB-table rank warning; lowest-GSM8K-BPB wording bounded to the E3 control; report validation counts, warning-location statements and chart-catalog stem exceptions corrected. Final manifest: 62 entries, independently verified 2026-12-22 with 0 missing/extra/hash mismatches (Final Decision Section 6.4).

**Fairness verdict:** `PARTIALLY_FAIR_BUT_HONESTLY_BOUNDED`.

---

## 9. Limitations and blockers

Full register in `PHASE10_LIMITATIONS_AND_BLOCKERS.md`. Hard blockers:

| ID | Blocker | Consequence |
|---|---|---|
| B-01 | No joint matched-parameter-budget/equal-exposure/matched-architecture multi-corpus LM comparison | No causal/superiority claim |
| B-02 | Incomplete LM coverage (P8 CPython only; no MBPP LM; no P8 GSM8K) | No all-dataset/P8-GSM8K/MBPP LM claim |
| B-03 | NRTF canonical identity/rights unresolved (G14 PARTIAL; P8-CLM-08 NOT_VALIDATED) | No canonical/production NRTF claim |
| B-04 | Lossy arms cannot produce BPB or lossless decode | Exclude RTF 0.2.1, NRTF 0.1.0*, RTF struct_bf from lossless/BPB claims |
| B-05 | No same-harness P8 BYTE/BPE rerun | No cross-harness speed rank; P6 refs carried forward |

Major limitations: descriptive not causal BPB; BPB is computed over 256-token non-overlapping chunks with the first token of each chunk unscored while all raw test bytes remain in the denominator (0.396%-0.607% of test tokens excluded across the 14 BPB-measured rows, up to 0.981% including the lossy no-BPB arms), hence BPB over scored tokens against raw test bytes rather than complete raw-stream likelihood; P7 RTF LM tokenizer-fit mismatch (`split_subwords=False` vs `True`) disclosed; thin statistics; architectural token-semantics mismatch and E3 architecture unmatched; value-known accuracy tokenization-dependent with differing denominators; material fallback; single host; pure-Python vs Rust; snapshot≠compression; RTF 0.4.0 P8 CPython only; NRTF CPython BPB confounded (1.42x BPE params, fewer epochs, non-canonical); two small legacy phase discrepancies; DEF-P7-01 preserved; 200/179/200 vs 1,755 doc reconstruction count differences; no external replication; linear 0-54 MB/s axis only in Fig03 Panel B (not truncated).

**Single most important missing experiment:** a joint, pre-registered, matched-budget, equal-exposure, multi-seed LM comparison of BYTE, BPE, RTF exact and (governance permitting) NRTF exact on all three datasets in one harness, with matched parameter budgets and matched byte exposure. Not authorized.

---

## 10. Publication readiness

Full assessment in `PHASE10_PUBLICATION_READINESS.md`.

- **Engineering + negative-result paper:** `CONDITIONALLY_READY` with mandatory disclosures (unmatched-budget warning, P6 carry-forward, lossy separation, NRTF non-canonical/G14, missing LM coverage, structural inflation, n/epochs/params, fallback, single host, pure-Python-vs-Rust, DEF-P7-01).
- **Tokenizer superiority paper:** `NOT_READY` (B-01/B-02/B-05).
- **Canonical NRTF paper:** `BLOCKED` (B-03).
- **Comprehensive benchmark paper:** `NOT_READY` (coverage/harness/confounds).
- **Phase 10 audit + chart/table artifact:** `READY_AS_RESEARCH_AUDIT`.

No publishing, submission, Git push or Phase 9 authorization occurred.

---

## 11. Final decision

**Verdict:** `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS`.

The 16-question decision record is in `PHASE10_FINAL_DECISION.md`. Concise answers:

1. **P6 proved** that BPE is a strong lossless baseline, RTF/NRTF baselines are lossy, structural tags inflate RTF overall accuracy, and equal-exposure/total-parameter-matched controls change conclusions; E3 matches total parameters only (architecture NOT matched) and is a near tie with no RTF BPB.
2. **P7 proved** RTF 0.3.0 and NRTF 0.2.0* can be byte-exact and zero-OOV on all three datasets, with first lossless BPB values (over scored tokens against raw test bytes), at the cost of token expansion and slow decode; neither beats the P6 BPE_2K reference BPB. P7 RTF LM runs used a different tokenizer fit (`split_subwords=False`) from the exact_ws benchmark (`split_subwords=True`), disclosed without rescoring.
3. **P8 proved** byte-exactness at 1,755 docs, engineering speed recovery, NRTF 0.3.0* fastest in the P8 controlled lossless harness, and the lowest observed CPython BPB 1.8010 under unmatched conditions (1.42x BPE_2K parameters, fewer epochs, non-canonical); CPython-only LM, no superiority.
4. **RTF vs BPE token efficiency:** BPE wins on all datasets; RTF 0.4.0 2.11x-2.97x BPE tokens.
5. **NRTF vs BPE token efficiency:** BPE wins on all datasets; NRTF 0.3.0* closest at 1.23x-1.52x BPE.
6. **Best encode:** within P8 controlled lossless panel NRTF 0.3.0* (8.67/12.28/9.22 MB/s); within separate P6 reference panel BYTE_260; no cross-harness winner.
7. **Best decode:** within P8 controlled lossless panel NRTF 0.3.0* (16.41/22.28/14.61 MB/s); within separate P6 reference panel BYTE_260; lossy legacy faster but excluded.
8. **Lowest BPB:** GSM8K lowest observed overall is P6 E3 BPE_2K_CAP_7M 1.7898 (total-parameter-matched only, architecture not matched); lowest headline BPE_2K 1.9024. CPython lowest observed NRTF 0.3.0* 1.8010 (unmatched, non-canonical). MBPP not measured; no single overall winner.
9. **BPB fairness:** not a matched-budget or architecture-controlled causal comparison; valid only as a provenance-labelled descriptive table with exact warning and disclosure that BPB covers scored tokens against raw test bytes (256-token chunks, first token excluded, all raw bytes in denominator; no rescoring).
10. **Structural inflation:** ~50% structural positions in RTF; overall accuracy not comparable; `value_known_acc` is a tokenization-dependent descriptive content-position accuracy with differing denominators, not a fairness anchor.
11. **Existing charts:** numerically accurate but provenance-inconsistent; weaknesses documented; untouched.
12. **New charts:** 10/10 PASS, 1,097 checks, 0 failed (665 evidence/derived = 606 value + 59 derived; 659 numeric + 6 boolean records), 376/376 plotted values match CSV; exact Fig02 warning verified; tables 36/36 PASS.
13. **Engineering/negative-result paper:** conditionally ready with mandatory disclosures.
14. **Superiority claim:** not ready; not supported.
15. **Single most important missing experiment:** joint matched-budget, equal-exposure, multi-seed, multi-corpus lossless LM comparison in one harness.
16. **Next steps without architecture change:** resolve NRTF governance; pre-register analysis; separately authorize the matched-budget experiment; compute valid within-phase CIs; rerun BYTE/BPE in one harness; package using Phase 10 validated charts; preserve history; no Phase 9.

---

## 12. Deliverables and file paths

All under `<workspace>\RTF_Comparison_Charts_and_Research_Validation\PHASE10_COMPREHENSIVE_COMPARISON\`:

**Root reports and data:**

- `PHASE10_MASTER_RESEARCH_REPORT.md` (this file)
- `PHASE10_PHASE6_ANALYSIS.md`
- `PHASE10_PHASE7_ANALYSIS.md`
- `PHASE10_PHASE8_ANALYSIS.md`
- `PHASE10_TOKENIZER_COMPARISON.md`
- `PHASE10_BPB_COMPARISON_AND_AUDIT.md`
- `PHASE10_METHODOLOGICAL_FAIRNESS_AUDIT.md`
- `PHASE10_EXISTING_CHART_REVIEW.md`
- `PHASE10_CHART_VALIDATION_REPORT.md`
- `PHASE10_PUBLICATION_READINESS.md`
- `PHASE10_LIMITATIONS_AND_BLOCKERS.md`
- `PHASE10_FINAL_DECISION.md`
- `PHASE10_MASTER_COMPARISON.csv`
- `PHASE10_BPB_COMPARISON.csv`
- `PHASE10_CHART_VALIDATION.csv`
- `PHASE10_CHART_CATALOG.md`
- `PHASE10_MANIFEST.sha256`

**Charts:** `PNG_300DPI\`, `SVG\` (10 files each: Fig01-Fig10 stems listed in Section 6.1).  
**Source data:** `Source_Data\` (10 CSVs).  
**Scripts:** `Scripts\generate_phase10_charts_and_data.py`, `phase10_plot_common.py`, `render_fig01_05.py`, `render_fig06_10.py`, `run_phase10_charts.py`, `build_phase10_comparison_tables.py`, `validate_phase10.py`, `validate_phase10_tables.py`.  
**Validation artifacts:** `Validation\all_checks.csv`, `evidence_value_checks.csv`, `plotted_values_check.csv`, `plotted_values.json`, `png_integrity.csv`, `validation_summary.json`, `table_validation_checks.csv`, `table_validation_summary.json`.

### Regeneration and validation

From the output root:

```powershell
python Scripts\run_phase10_charts.py
python Scripts\validate_phase10.py
python Scripts\validate_phase10_tables.py
```

Expected: 10 charts / 376 plot-log entries; 10/10 PASS, 1,097 checks, 0 failed; 36/36 table checks.

---

## 13. Compliance statement

- **No model training** was performed.
- **No new LM benchmarks, inference experiments, GPU or CPU benchmark campaigns** were run.
- **No packages were installed** and no venv was changed (only preinstalled Python 3.12.10, matplotlib 3.11.2, numpy 2.5.3, pandas 3.1.2 used).
- **No historical evidence was modified**: no tokenizer code, package, dataset, raw result, historical report, historical chart or source CSV outside the Phase 10 directory was edited, moved, overwritten or deleted.
- **No Git commits or pushes** were made; no repository publishing or external submission occurred.
- **No Phase 9 was authorized.**
- **No invented values:** missing measurements are `NOT MEASURED`; lossy BPB is `NOT_COMPARABLE_LOSSY`; every measured value is traceable to raw evidence.
- **No combined score** is computed.

---

## 14. Closing statement

Phase 10 answers the central question with a bounded, validated comparison: **BPE_2K is the strongest headline lossless token-density baseline and has the lowest BPB among the four headline GSM8K cells (1.9024), while the separate P6 E3 control BPE_2K_CAP_7M records the lowest observed GSM8K BPB (1.7898) under total-parameter-matched-only, architecture-unmatched conditions; RTF does not beat the BPE_2K reference on density or any measured BPB cell; NRTF 0.3.0* is the closest density competitor and records the lowest observed CPython BPB (1.8010), but is non-canonical and measured under unmatched conditions (1.42x BPE_2K parameters, fewer epochs, different phase/harness, scored-token BPB protocol); exact RTF/NRTF are lossless and zero-OOV through fallback; NRTF 0.3.0* is fastest in the P8 controlled lossless harness; BYTE is fastest in the separate P6 reference panel; and no overall winner or superiority claim is justified.**

The audit is complete, reproducible and validated. The remaining gaps are experimental and governance blockers, not reporting defects. The correct next step for any superiority claim is a separately authorized, jointly run, matched-budget multi-corpus experiment; until then the honest contribution is the engineering and negative/methodological result.
