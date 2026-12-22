# Phase 10 - Phase 7 Evidence Analysis

**Audit:** Phase 10 Comprehensive RTF/NRTF Research Audit  
**Phase under review:** Phase 7 RTF/NRTF Improvement Campaign  
**Primary question:** What did Phase 7 prove about the transition from the lossy RTF 0.2.1 / NRTF 0.1.0 baselines to the exact RTF 0.3.0 / NRTF 0.2.0 versions?  
**Evidence status:** Read-only analysis. No Phase 7 package, CSV, JSON, report or figure was modified.

---

## 1. Phase 7 design and versions

Phase 7 tested two independent tracks:

- **Track A - RTF:** `RTF_0_2_1_orig` -> `RTF_0_3_0_exact_ws`, with an intermediate `RTF_0_3_0_struct_bf` diagnostic.
- **Track B - NRTF:** `NRTF_0_1_0_orig_proto` -> `NRTF_0_2_0_exact_proto`.

The exact versions added UTF-8 byte fallback, `min_freq=2` pruning, explicit whitespace preservation, and persistence/integrity fixes. NRTF additionally capped its vocabulary at 8,192 and added a prefix-collision guard. Both exact versions achieved 100% raw round-trip and 0% OOV on the three held-out splits. The cost was a large token-count expansion and a pure-Python decode slowdown.

Phase 7's own verdict for both tracks was:

> `IMPROVED_BUT_PARTIALLY_VALIDATED`

That verdict is important. Phase 7 solved correctness and OOV, but it did not solve throughput or establish tokenizer superiority.

### 1.1 Datasets and evaluation

| Dataset | Test documents | Phase 7 intrinsic evaluation | Phase 7 LM evaluation |
|---|---:|---|---|
| GSM8K main | 1,319 | Yes, full split | Yes, 600 steps, n=3 |
| CPython Stdlib | 179 | Yes, full split | Yes, 600 steps, n=3 |
| MBPP sanitized | 257 | Yes, full split | **No** |

The Phase 7 LM JSON contains 12 runs: 2 architectures x 2 datasets x 3 seeds. It does not contain MBPP LM runs.

### 1.2 The DEF-P7-01 provenance defect

The preserved `TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/results/phase7_lm_runs.json` records all 12 runs with:

```text
canonical_status = RTF_V0_3_0_CANDIDATE
```

including the six NRTF runs. This is the historical defect `DEF-P7-01`, caused by a substring/identity bug in the run writer. Phase 8 fixed the writer and OpenCode independently verified the fix. Phase 7's raw JSON was deliberately **not** edited.

Phase 10 handling:

- The six NRTF runs are identified by `run_id` and `arm = NRTF_0_2_0_EXACT`.
- Phase 10 labels them `NON_CANONICAL_INTERNAL_PROTOTYPE_0_2_0`.
- Phase 10 does not quote the raw `canonical_status` field as evidence of RTF provenance.
- The raw file remains untouched and the defect remains visible in the historical record.

---

## 2. Tokenizer-level results

### 2.1 RTF before/after

Source: `TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/PHASE7_RTF_BASELINE_VS_IMPROVED.csv`.

| Dataset | Variant | Vocab | Tokens/byte | OOV % | Exact raw round-trip | Encode MB/s | Decode MB/s |
|---|---|---:|---:|---:|---:|---:|---:|
| GSM8K | `RTF_0_2_1_orig` | 15,107 | 0.567172 | 0.827239 | 0.0% | 2.079466 | 21.870865 |
| GSM8K | `RTF_0_3_0_struct_bf` | 11,990 | 0.610974 | 0.000000 | 0.0% (ws off) | 2.048749 | 26.295738 |
| GSM8K | `RTF_0_3_0_exact_ws` | 12,002 | 0.975265 | 0.000000 | 100.0% | 1.532445 | 4.187107 |
| CPython Stdlib | `RTF_0_2_1_orig` | 62,759 | 0.259803 | 3.688013 | 0.0% | 4.523847 | 43.664356 |
| CPython Stdlib | `RTF_0_3_0_struct_bf` | 21,566 | 0.986841 | 0.000000 | 0.0% (ws off) | 2.850159 | 17.573549 |
| CPython Stdlib | `RTF_0_3_0_exact_ws` | 21,706 | 1.126794 | 0.000000 | 100.0% | 2.294118 | 3.908042 |
| MBPP | `RTF_0_2_1_orig` | 1,303 | 0.588699 | 5.240873 | 0.0% | 2.362665 | 23.377950 |
| MBPP | `RTF_0_3_0_struct_bf` | 902 | 0.953566 | 0.000000 | 0.0% (ws off) | 1.782804 | 17.411120 |
| MBPP | `RTF_0_3_0_exact_ws` | 935 | 1.258495 | 0.000000 | 100.0% | 1.654090 | 3.678382 |

**Interpretation:**

- The exact RTF version is lossless and zero-OOV, but its token count per byte is **higher** than the lossy baseline (0.9753 vs 0.5672 on GSM8K; 1.1268 vs 0.2598 on CPython; 1.2585 vs 0.5887 on MBPP).
- The token expansion is the direct cost of representing whitespace and fallback bytes explicitly.
- Pure-Python decode collapsed from 21.87 to 4.19 MB/s on GSM8K, from 43.66 to 3.91 MB/s on CPython, and from 23.38 to 3.68 MB/s on MBPP.
- The `struct_bf` diagnostic removes OOV without whitespace preservation, but still does not reconstruct raw source exactly. It is not a lossless comparator.

### 2.2 NRTF before/after

Source: `TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/PHASE7_NRTF_BASELINE_VS_IMPROVED.csv`.

| Dataset | Variant | Vocab | Tokens/byte | OOV % | Exact raw round-trip | Encode MB/s | Decode MB/s |
|---|---|---:|---:|---:|---:|---:|---:|
| GSM8K | `NRTF_0_1_0_orig_proto` | 47,112 | 0.184473 | 5.950930 | 0.0% | 29.545790 | 20.596786 |
| GSM8K | `NRTF_0_2_0_exact_proto` | 8,192 | 0.509787 | 0.000000 | 100.0% | 6.749417 | 5.025144 |
| CPython Stdlib | `NRTF_0_1_0_orig_proto` | 142,042 | 0.109220 | 16.643913 | 0.0% | 36.004926 | 30.315411 |
| CPython Stdlib | `NRTF_0_2_0_exact_proto` | 8,192 | 0.510755 | 0.000000 | 100.0% | 8.156693 | 5.451427 |
| MBPP | `NRTF_0_1_0_orig_proto` | 2,433 | 0.141977 | 27.896189 | 0.0% | 36.125450 | 36.309592 |
| MBPP | `NRTF_0_2_0_exact_proto` | 953 | 0.703233 | 0.000000 | 100.0% | 7.034132 | 4.022615 |

**Interpretation:**

- NRTF 0.2.0 fixed OOV and exactness, but its token count per byte rose sharply because the vocabulary was capped at 8,192 and the tokenizer had to fall back to UTF-8 bytes.
- The uncapped NRTF 0.1.0 baseline had very low token counts only because it had a 47k-142k vocabulary and still lost 5.95%-27.90% of tokens to `<unk>`.
- NRTF 0.2.0's pure-Python decode also regressed to 4.02-5.45 MB/s.

---

## 3. Phase 7 language-model results

All Phase 7 LM runs used 600 optimizer steps and 3 seeds. BPB is defined only because the exact tokenizers reconstruct raw bytes with 100% parity, subject to the chunking protocol below.

**BPB evaluation protocol (audit disclosure, M5).** Stored BPB = `overall_nll_bits / test_bytes`, with all raw UTF-8 test bytes as the denominator (GSM8K 729,560; CPython Stdlib 1,301,038). Token streams are split per document into 256-token non-overlapping chunks; chunks shorter than 2 tokens are dropped; targets are shifted (`inp, tgt = xb[:, :-1], xb[:, 1:]`), so the **first token of every chunk is never scored** and context resets at each chunk boundary. BPB here is therefore **BPB over scored tokens against raw test bytes**, not a complete raw-stream likelihood; no rescoring was performed or is permitted in Phase 10. P7 test token counts: RTF GSM8K scored 708,120 (LM-fit raw stream 711,560; excluded 3,440; 0.4834%); NRTF GSM8K scored 369,852 (LM-fit raw stream 371,920; excluded 2,068; 0.5560%); RTF CPython scored 1,547,892 (LM-fit raw stream 1,554,048; excluded 6,156; 0.3961%); NRTF CPython scored 661,829 (P8 re-benchmark encoded 664,512; excluded 2,683; 0.4038%).

**Token-fit mismatch (audit finding, R2 M5 review).** The P7 RTF LM run fit its tokenizer with `RTFTokenizerV3(..., split_subwords=False)` (vocab 11,996 GSM8K / 29,629 CPython), which is **not** the P7 intrinsic / P8 benchmark `RTF_0_3_0_exact_ws` fit (`split_subwords=True`; vocab 12,002 GSM8K / 21,706 CPython). The `tokens_per_byte` column in the table above is the intrinsic exact_ws rate, not the P7 LM-fit tokenizer's rate. Consequently P7 RTF LM scored tokens (708,120 GSM8K; 1,547,892 CPython) differ from the P8 benchmark encoding of the exact_ws arm (711,514 GSM8K; 1,466,002 CPython; deterministic replay confirms the LM-fit raw test token streams of 711,560 and 1,554,048). This token-stream/vocab mismatch is disclosed; **no rescoring was performed**. P7 -> P8 RTF BPB changes therefore combine tokenizer-fit change, parameter increase and exposure change.

| Dataset | Arm | Vocab | Total params | Corpus epochs | Test BPB | Value-known acc | Overall top-1 |
|---|---|---:|---:|---:|---:|---:|---:|
| GSM8K | `RTF_0_3_0_EXACT` | 11,996 | 6,296,064 | 1.153130 | 2.091374 +/- 0.008239 | 53.009309% | 70.194600% |
| GSM8K | `NRTF_0_2_0_EXACT` | 8,192 | 5,322,240 | 1.931425 | 1.967931 +/- 0.010685 | 50.247825% | 50.419177% |
| CPython Stdlib | `RTF_0_3_0_EXACT` | 29,629 | 10,810,112 | 0.566847 | 2.759202 +/- 0.005075 | 32.870651% | 61.833944% |
| CPython Stdlib | `NRTF_0_2_0_EXACT` | 8,192 | 5,322,240 | 1.141558 | 1.989803 +/- 0.006563 | 43.120028% | 43.108366% |

Sources: `PHASE7_RTF_BASELINE_VS_IMPROVED.csv`, `PHASE7_NRTF_BASELINE_VS_IMPROVED.csv`, `results/phase7_lm_runs.json`, and the Phase 10 Fig02/Fig08 source tables. The table uses the Phase 10 test-split values that were cross-checked against the raw run JSON. The Vocab column shows the vocabulary actually used by each P7 LM run (RTF LM fit: 11,996 GSM8K / 29,629 CPython with `split_subwords=False`), not the P8 benchmark `RTF_0_3_0_exact_ws` vocab (12,002 / 21,706 with `split_subwords=True`).

### 3.1 What the BPB values mean

- **GSM8K:** P6 BPE_2K reference is 1.9024 BPB; P7 NRTF 0.2.0* is 1.9679; P7 RTF 0.3.0 is 2.0914; BYTE_260 is 2.9213. P7 NRTF is 0.0655 BPB above the BPE_2K reference and P7 RTF is 0.1890 above it. (The lowest observed GSM8K BPB in the Phase 10 table is the separate P6 E3 control `BPE_2K_CAP_7M` at 1.7898, 600 steps, n=3, 7.11M total params, 2.463 epochs — a total-parameter-matched/architecture-unmatched control, not a P7 arm.)
- **CPython Stdlib:** P6 BPE_2K reference is 1.9255 BPB; P7 NRTF 0.2.0* is 1.9898; P7 RTF 0.3.0 is 2.7592; BYTE_260 is 2.8794. P7 NRTF is 0.0643 BPB above the BPE_2K reference; P7 RTF is 0.8337 above it. At Phase 7, NRTF is close to BPE_2K but not lower (the lower CPython value 1.8010 appears only in Phase 8 under different exposure and parameters).
- NRTF's P7 CPython result is achieved with 5,322,240 params vs BPE_2K's 3,749,376 (1.42x, +41.95%) and 1.142 epochs vs 1.619 (fewer epochs). The BPB values are therefore descriptive, not a matched-parameter-budget or matched-exposure result.
- RTF's CPython BPB coexists with high token count (intrinsic exact_ws rate 1.1268 tok/B; the P7 LM fit differs, see token-fit mismatch above) and under-training (0.567 epochs). Its GSM8K result is better than BYTE but worse than the BPE_2K reference.
- **Audit note (R2 m4) on the historical Phase 7 report wording.** The Phase 7 report's phrase describing RTF/NRTF as "dramatically outperforming BYTE_260" is a cross-budget, cross-phase descriptive observation, **not** matched-budget superiority: the P7 RTF GSM8K run used 6,296,064 params and 1.153 epochs, P7 NRTF used 5,322,240 params and 1.931 epochs, while BYTE_260 used 3,291,648 params and 1.083 epochs at the same 600 steps, with different token streams (and P7 RTF's LM fit differs from the benchmark fit). Phase 10 does not carry that phrase forward as a superiority claim.

### 3.2 Overall accuracy and structural inflation in Phase 7

Phase 7 RTF still emits structural `T/R` tags, so its overall top-1 is not comparable to BPE/BYTE overall top-1.

| Dataset | RTF overall | RTF structural top-1 | RTF structural share | RTF value-known | NRTF overall | NRTF structural share |
|---|---:|---:|---:|---:|---:|---:|
| GSM8K | 70.194600% | 87.170944% (mean of 3 seeds) | 50.056629% | 53.009309% | 50.419177% | 0% |
| CPython Stdlib | 61.833944% | 90.588642% (mean of 3 seeds) | 50.187287% | 32.870651% | 43.108366% | 0% |

The RTF overall accuracy looks much higher than NRTF, but roughly half of its positions are easy structural tags. `value_known_acc` is a **tokenization-dependent descriptive content-position accuracy** (it excludes structural T/R and UNK/special positions) and its target counts and denominators differ across arms: GSM8K P7 RTF 352,340 of 708,120 scored tokens vs P7 NRTF 368,540 of 369,852; CPython P7 RTF 770,868 of 1,547,892 vs P7 NRTF 661,650 of 661,829 (RTF counts follow the split_subwords=False LM fit; see token-fit mismatch). Descriptively, RTF records 53.01% vs NRTF 50.25% on GSM8K, and RTF 32.87% vs NRTF 43.12% on CPython. It is **not a general fairness anchor or ranking basis**, and neither pattern is a BPB ranking.

---

## 4. What Phase 7 proved

1. **Losslessness is achievable.** RTF 0.3.0 and NRTF 0.2.0 achieved 100% raw round-trip and 0% OOV on all three held-out splits.
2. **The fix has a cost.** Exact whitespace/byte representation increased tokens per byte and slowed pure-Python decode by roughly 5x-11x relative to the lossy baselines.
3. **The old low token counts were not a genuine tokenizer advantage.** RTF 0.2.1 and NRTF 0.1.0 achieved them by dropping formatting and emitting `<unk>`.
4. **Lossless BPB became measurable for the first time.** RTF 0.3.0 reached 2.0914 BPB on GSM8K and 2.7592 on CPython; NRTF 0.2.0 reached 1.9679 and 1.9898 (BPB over scored tokens against raw test bytes; see protocol disclosure).
5. **NRTF's bounded vocabulary fixed its OOV catastrophe.** NRTF 0.2.0 reduced vocabulary from 142,042 to 8,192 on CPython and removed the 16.64% OOV rate, while recording CPython BPB close to the carried-forward P6 BPE_2K reference (1.9898 vs 1.9255) under unmatched parameters and epochs.
6. **RTF remained token-inefficient.** RTF 0.3.0's explicit `[T,R,V]` stream was 2.8x-3.4x BPE's tokens/byte on the three datasets.

## 5. What Phase 7 did not prove

1. It did not prove RTF or NRTF is a better tokenizer than BPE. Both P7 exact versions have BPB above the P6 BPE_2K reference on both LM datasets (the lower E3 `BPE_2K_CAP_7M` value of 1.7898 is a separate total-parameter-matched, architecture-unmatched GSM8K-only control).
2. It did not produce a matched-budget LM comparison. Parameters, epochs, token streams and vocabularies differ.
3. It did not solve throughput. The pure-Python exact decoders were slower than the lossy baselines and far slower than native BPE.
4. It did not produce MBPP LM results.
5. It did not resolve NRTF canonical identity or rights. NRTF 0.2.0 remains `NON_CANONICAL_INTERNAL_PROTOTYPE_0_2_0`.
6. It did not eliminate the historical `DEF-P7-01` mislabel; it only exposed it for Phase 8 to fix in the writer and for Phase 10 to annotate.

---

## 6. Phase 10 treatment of Phase 7

| Phase 10 use | Phase 7 source | Label |
|---|---|---|
| RTF 0.3.0 intrinsic metrics | `PHASE7_RTF_BASELINE_VS_IMPROVED.csv` | `P7 measured exact lossless` |
| NRTF 0.2.0 intrinsic metrics | `PHASE7_NRTF_BASELINE_VS_IMPROVED.csv` | `P7 measured exact prototype; NON_CANONICAL_INTERNAL_PROTOTYPE_0_2_0` |
| RTF/NRTF P7 BPB and value-known accuracy | `results/phase7_lm_runs.json` | `P7 measured LM; 600 steps, n=3; RTF LM fit split_subwords=False (token-stream mismatch disclosed)` |
| P7 -> P8 improvement panels | P7 CSV + P8 CSV | `P8 idle-host benchmark (repeat=5) for both versions` |
| DEF-P7-01 | raw P7 JSON | Annotated only; raw file never edited |

Phase 10 does not use the P7 CPU encode/decode numbers in the same panel as the P8 controlled benchmark without a condition label. It does not treat the P7 `struct_bf` diagnostic as lossless. It does not quote the raw NRTF `canonical_status` field as canonical evidence.

---

## 7. Phase 7 bottom line

Phase 7 is a genuine engineering improvement but a mixed scientific result. It proved that RTF and NRTF can be made byte-exact and zero-OOV on the tested corpora, and it produced the first lossless BPB values for either architecture. It also showed the price: more tokens, slower decode, and BPB that remains above BPE in the two measured datasets.

The defensible Phase 7 conclusion is:

> Exactness and zero OOV were achieved and measured; tokenizer superiority was not achieved or demonstrated.

**Phase 7 verdict carried into Phase 10:** `IMPROVED_BUT_PARTIALLY_VALIDATED`.
