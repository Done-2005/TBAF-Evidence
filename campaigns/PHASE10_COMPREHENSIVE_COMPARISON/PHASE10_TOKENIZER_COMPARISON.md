# Phase 10 - Tokenizer Comparison

**Audit:** Phase 10 Comprehensive RTF/NRTF Research Audit  
**Comparison question:** How do RTF and NRTF compare with BYTE and BPE on lossless tokenization, token density, language-model performance, encoding/decoding throughput, computational efficiency and reproducibility?  
**Scope:** Synthesis of preserved Phase 6, Phase 7 and Phase 8 evidence plus Phase 10 chart validation. No new training or benchmark campaign was run.

---

## 1. Executive comparison

There is no single overall winner across all dimensions. The evidence supports a narrower set of conclusions:

| Dimension | Strongest measured result | Main caveat |
|---|---|---|
| Lossless reconstruction | BYTE, BPE, exact RTF and exact NRTF all reach 100% on tested lossless configurations | RTF 0.2.1 and NRTF 0.1.0 are lossy; RTF struct_bf is a lossy diagnostic |
| Zero OOV on defined corpora | BYTE, BPE, exact RTF and exact NRTF all reach 0% | Exact RTF/NRTF use byte fallback; fallback is 3.73%-24.28% depending on arm and dataset |
| Token density | BPE is lowest: 0.3300-0.4118 tokens/byte | NRTF is closest (0.4047-0.6260); RTF is 0.6975-1.2227 in P8 |
| BPB on GSM8K | BPE_2K 1.9024 among the 4 headline measured cells | Lowest observed overall is P6 E3 control BPE_2K_CAP_7M 1.7898 (GSM8K only; 7,107,840 total params; total-parameter-matched only, architecture NOT matched; 2.463 epochs; n=3). RTF/NRTF headline cells are higher; no P8 GSM8K LM |
| BPB on CPython | NRTF 0.3.0* 1.8010 (lowest observed) | Non-canonical; 1.42x BPE_2K params (5,322,240 vs 3,749,376), fewer epochs (1.381 vs 1.619), P8-only, P6 BPE reference carried forward, different phase/harness; BPB over scored tokens against raw test bytes; not a controlled/matched tokenizer win |
| Encode throughput (P8 controlled) | NRTF 0.3.0: 8.67-12.28 MB/s | RTF 0.4.0: 2.60-5.23 MB/s; BYTE/BPE are from a different P6 harness |
| Decode throughput (P8 controlled) | NRTF 0.3.0: 14.61-22.28 MB/s | Legacy lossy decode is faster but not comparable |
| Reproducibility | Strong: seeds, manifests, tests, 1,755-doc reconstruction | Single host, no external replication, no matched multi-corpus LM |
| Governance | RTF 0.4.0 is an engineering candidate; NRTF 0.3.0 is non-canonical | NRTF rights/identity is `NOT_VALIDATED` |

**Bottom line:** BPE_2K is the strongest headline lossless token-density baseline and has the lowest BPB among the 4 headline GSM8K measured cells (1.9024), while the separate P6 E3 control BPE_2K_CAP_7M records the lowest observed GSM8K BPB (1.7898) under total-parameter-matched-only, architecture-unmatched conditions. NRTF 0.3.0* records the lowest observed CPython BPB (1.8010) and is fastest within the P8 controlled lossless harness, but it is non-canonical and its BPB result is not a controlled or matched-budget result (1.42x BPE_2K parameters, fewer epochs, different phase/harness, P6 BPE reference carried forward, BPB over scored tokens against raw test bytes). RTF 0.4.0 is a validated lossless engineering candidate but does not beat the BPE_2K reference on token density or any measured BPB cell. BYTE is a fast, simple, lossless reference with high descriptive value-known accuracy but poor BPB.

---

## 2. Evidence boundaries

This comparison deliberately separates four kinds of evidence:

1. **P6 reference baselines:** BYTE_260 and BPE_2K were trained and benchmarked in Phase 6. They are carried forward, not rerun in Phase 8. Their throughput is from a different harness and corpus slice.
2. **P7 measured exact arms:** RTF 0.3.0 and NRTF 0.2.0 have full intrinsic metrics and 600-step LM runs on GSM8K and CPython.
3. **P8 measured exact arms:** RTF 0.4.0 and NRTF 0.3.0 have full intrinsic metrics on all three datasets, controlled repeat=5 CPU benchmarks, and a CPython-only 600-step LM run.
4. **Legacy lossy arms:** RTF 0.2.1 and NRTF 0.1.0 are historically important but cannot enter lossless token-density, lossless throughput or BPB rankings.

A number is not "comparable" merely because it appears in the same table. Phase 10's master CSV records the condition, phase, split, provenance and governance status for every row.

---

## 3. Token density and vocabulary

### 3.1 Tokens per UTF-8 byte

| Dataset | BYTE_260 | BPE_2K | RTF 0.3.0 | RTF 0.4.0 | NRTF 0.2.0* | NRTF 0.3.0* |
|---|---:|---:|---:|---:|---:|---:|
| GSM8K | 1.003616 | **0.346358** | 0.975265 | 0.972100 | 0.509787 | 0.509800 |
| CPython Stdlib | 1.000275 | **0.330037** | 1.126794 | 0.697500 | 0.510755 | 0.404700 |
| MBPP | 1.004285 | **0.411834** | 1.258495 | 1.222700 | 0.703233 | 0.626000 |

Lower is better for sequence length, but only when the representation is lossless and the token semantics are comparable. All values in this table are from lossless configurations except the historical RTF/NRTF baselines, which are excluded.

**Ratios versus BPE:**

| Dataset | RTF 0.4.0 / BPE | NRTF 0.3.0 / BPE |
|---|---:|---:|
| GSM8K | 2.81x | 1.47x |
| CPython Stdlib | 2.11x | 1.23x |
| MBPP | 2.97x | 1.52x |

BPE is the clear density leader. NRTF 0.3.0 is the closest competitor and is within 23% of BPE on CPython, but it still uses more tokens. RTF 0.4.0 remains 2.1x-3.0x BPE's token count on the three datasets because its typed `[T,R,V]` stream spends positions on structural roles and fallback bytes.

### 3.2 Vocabulary

| Dataset | BYTE | BPE | RTF 0.4.0 | NRTF 0.3.0* |
|---|---:|---:|---:|---:|
| GSM8K | 260 | 2,048 | 12,050 | 8,192 |
| CPython Stdlib | 260 | 2,048 | 38,496 | 8,192 |
| MBPP | 260 | 1,880 | 1,171 | 1,063 |

RTF's CPython vocabulary is 38,496 because its subword/role entries expand with the corpus. That contributes to its 13.08M-parameter LM. NRTF enforces an 8,192 cap, which keeps its LM at 5.32M params but forces more byte fallback. BPE's 2,048 vocabulary is the most compact of the subword tokenizers and contributes to its 3.75M-parameter LM.

Vocabulary size is not a quality score by itself. A small vocabulary can increase sequence length; a large vocabulary can increase embedding parameters and overfitting risk. The correct comparison is the joint effect on tokens/byte, parameters, BPB and accuracy.

### 3.3 What token density does not tell you

- RTF 0.2.1's 0.2598 tokens/byte on CPython is **not** better than BPE's 0.3300. RTF 0.2.1 is lossy and has 3.69% OOV.
- NRTF 0.1.0's 0.1092 tokens/byte on CPython is **not** better. It is lossy, has 16.64% OOV and a 142,042-token vocabulary.
- A lower token count with a lossy representation shifts information loss into `<unk>` and formatting collapse. It is not compression in the lossless sense.

---

## 4. Losslessness and OOV

### 4.1 Exact reconstruction

| Arm | Losslessness class | P8 exact byte SHA-256 | OOV | Notes |
|---|---|---:|---:|---|
| BYTE_260 | Lossless | 100% (P6 reference) | 0% | P6 source round-trip 100% |
| BPE_2K | Lossless | 100% (P6 reference) | 0% | P6 source round-trip 100% |
| RTF 0.3.0 exact | Lossless | 100% (1,755/1,755) | 0% | P8 re-benchmark of P7 version |
| RTF 0.4.0 exact | Lossless | 100% (1,755/1,755) | 0% | P8 current exact candidate |
| NRTF 0.2.0* exact | Lossless | 100% (1,755/1,755) | 0% | Non-canonical prototype |
| NRTF 0.3.0* exact | Lossless | 100% (1,755/1,755) | 0% | Non-canonical prototype |
| RTF 0.2.1 | Lossy legacy | 0% | 0.83%-5.24% | Not comparable |
| RTF 0.4.0 struct_bf | Lossy diagnostic | 0% | 0% | Not a release candidate |
| NRTF 0.1.0* | Lossy legacy | 0% | 5.95%-27.90% | Not comparable |

The exact arms are genuinely lossless on the tested corpora. The separate technical audit adds 13/13 adversarial cases, including NUL, binary bytes, lone-surrogate rejection and marker collisions. This is strong evidence for the tested UTF-8/bytes contracts, not a universal proof for all possible inputs.

### 4.2 Byte fallback

Zero OOV is achieved through deterministic byte fallback, not through complete vocabulary coverage.

| Dataset | RTF 0.4.0 fallback | NRTF 0.3.0* fallback |
|---|---:|---:|
| GSM8K | 3.73% | 8.69% |
| CPython Stdlib | 4.73% | 17.09% |
| MBPP | 13.21% | 24.28% |

RTF 0.4.0 substantially reduced its fallback relative to RTF 0.3.0 (31.54% -> 4.73% on CPython). NRTF 0.3.0 also reduced fallback (29.98% -> 17.09%), but remains more fallback-heavy because of its 8,192 vocabulary cap. Fallback is lossless but costly in sequence length.

---

## 5. Language-model performance

### 5.1 Measured BPB cells

BPB is only meaningful for byte-exact tokenizers, and the stored values are **BPB over scored tokens against raw test bytes**: per-document 256-token non-overlapping chunks (chunks <2 tokens dropped), targets shifted as `inp, tgt = xb[:, :-1], xb[:, 1:]` so the first token of every chunk is never scored, context reset at chunk boundaries, all raw UTF-8 test bytes in the denominator (GSM8K 729,560; CPython 1,301,038). Across the 14 BPB-measured rows 0.396%-0.607% of test tokens are excluded (up to 0.981% including the lossy no-BPB arms); this is not a complete raw-stream likelihood. No rescoring was performed or is permitted. In addition, P7 RTF LM runs used `split_subwords=False` (vocab 11,996 GSM8K / 29,629 CPython; scored 708,120 / 1,547,892) whereas P7 intrinsic and P8 benchmark `RTF_0_3_0_exact_ws` use `split_subwords=True` (12,002 / 21,706; benchmark-encoded 711,514 / 1,466,002), so the P7 RTF LM token stream differs from the benchmark exact_ws stream; this is disclosed and not rescored. `Value-known acc` is a tokenization-dependent descriptive content-position accuracy with different target counts/denominators across arms (e.g. P8 CPython RTF 0.4.0 450,079/903,790 vs NRTF 0.3.0* 524,163/524,342; P6 GSM8K BYTE 727,372/728,686 vs BPE 249,841/251,156 vs RTF_FLAT 201,226/411,528), not a fairness anchor or ranking basis.

The measured cells are:

| Dataset | Arm | Phase | BPB | Params | Epochs | n | Value-known acc (descriptive) |
|---|---|---|---:|---:|---:|---:|---:|
| GSM8K | BYTE_260 | P6 ref | 2.921323 | 3.29M | 1.083 | 5 | 40.16% |
| GSM8K | BPE_2K | P6 ref | **1.902400** | 3.75M | 2.465 | 5 | 28.84% |
| GSM8K | RTF 0.3.0 | P7 | 2.091374 | 6.30M | 1.153 | 3 | 53.01% |
| GSM8K | NRTF 0.2.0* | P7 | 1.967931 | 5.32M | 1.931 | 3 | 50.25% |
| CPython | BYTE_260 | P6 ref | 2.879387 | 3.29M | 0.552 | 5 | 45.91% |
| CPython | BPE_2K | P6 ref | 1.925544 | 3.75M | 1.619 | 5 | 26.11% |
| CPython | RTF 0.3.0 | P7 | 2.759202 | 10.81M | 0.567 | 3 | 32.87% |
| CPython | RTF 0.4.0 | P8 | 2.019259 | 13.08M | 0.880 | 3 | 42.27% |
| CPython | NRTF 0.2.0* | P7 | 1.989803 | 5.32M | 1.142 | 3 | 43.12% |
| CPython | NRTF 0.3.0* | P8 | **1.801012** | 5.32M | 1.381 | 3 | 41.13% |

Not measured: P8 GSM8K RTF/NRTF, all MBPP LM cells, and P8 BYTE/BPE.

### 5.2 What the BPB pattern shows

- **GSM8K:** Among the 4 headline measured cells, `BPE_2K` is lowest at 1.9024; P7 NRTF 0.2.0* is 0.0655 BPB above it and P7 RTF 0.3.0 is 0.1890 above. Across all 14 measured rows, the separate P6 E3 `BPE_2K_CAP_7M` 600-step control records the lowest observed GSM8K BPB at 1.7898 (total-parameter-matched only, architecture not matched, 2.463 epochs, n=3), so it is not a headline arm. Neither RTF nor NRTF beats the BPE_2K reference on any headline GSM8K cell.
- **CPython:** NRTF 0.3.0* records the lowest observed CPython BPB at 1.8010, which is 0.1245 BPB below the carried-forward P6 BPE_2K reference (1.9255). RTF 0.4.0 is 0.0937 above BPE_2K; P7 NRTF 0.2.0* is 0.0643 above. This is the one measured cell where an NRTF version is below the BPE_2K reference.
- The CPython NRTF result uses 5,322,240 params vs the BPE_2K reference's 3,749,376 (1.42x; +41.95%) and fewer epochs (1.381 vs 1.619). It is not a parameter-budget-matched, exposure-matched or controlled tokenizer win; P6 BPE was not jointly re-run in P8 and NRTF is non-canonical.
- The CPython RTF result uses 13,080,064 params and 0.880 epochs. Its improvement over P7 (2.7592 -> 2.0193) is descriptive and mixes a tokenizer-fit change (P7 RTF LM `split_subwords=False` vs P8 exact_ws `split_subwords=True`), a parameter increase (10.81M -> 13.08M) and an exposure increase (0.567 -> 0.880 epochs).
- NRTF's lower BPB coexists with a higher per-token BPT (4.4688 vs RTF's 2.9068). BPB over scored tokens against raw bytes rewards bytes per token; BPT measures per-token prediction difficulty. They answer different questions, and neither is a complete raw-stream likelihood.

### 5.3 Accuracy versus BPB

BPB and value-known accuracy do not rank the arms the same way, and value-known accuracy is not a fairness anchor: it excludes structural T/R and UNK/special positions, and its target counts/denominators differ by arm (e.g. CPython P6 BYTE_260 1,296,026/1,296,203 vs BPE_2K 427,448/427,626 vs RTF_FLAT 155,244/336,608 vs NRTF_CLEANROOM 117,726/141,454; P8 RTF 0.4.0 450,079/903,790 vs NRTF 0.3.0* 524,163/524,342).

- BYTE has the highest descriptive value-known accuracy on GSM8K (40.16%) and CPython (45.91%) among P6 arms, but the worst BPB.
- BPE_2K has the lowest headline P6 BPB but the lowest descriptive value-known accuracy among the lossless P6 arms.
- NRTF 0.3.0* records the lowest observed CPython BPB but lower descriptive value-known accuracy than RTF 0.4.0 (41.13% vs 42.27%).
- RTF 0.4.0 has higher descriptive value-known accuracy than NRTF 0.3.0* on CPython but worse BPB.

There is no single "best LM tokenizer" without specifying the objective. Phase 10 does not invent a combined score.

---

## 6. Throughput and computational efficiency

### 6.1 Controlled P8 lossless panel

| Dataset | Arm | Encode MB/s | Decode MB/s | Lossless |
|---|---|---:|---:|---|
| GSM8K | RTF 0.4.0 | 2.60 | 8.87 | Yes |
| GSM8K | NRTF 0.3.0* | **8.67** | **16.41** | Yes |
| CPython | RTF 0.4.0 | 5.23 | 12.73 | Yes |
| CPython | NRTF 0.3.0* | **12.28** | **22.28** | Yes |
| MBPP | RTF 0.4.0 | 2.84 | 7.54 | Yes |
| MBPP | NRTF 0.3.0* | **9.22** | **14.61** | Yes |

NRTF 0.3.0 is the fastest lossless arm in the P8 controlled harness on every dataset. RTF 0.4.0 is 1.7x-3.3x slower on encode and 1.7x-2.0x slower on decode. Both are pure Python; the absolute numbers are not a statement about optimized native implementations.

### 6.2 P6 reference panel

| Dataset (N=500) | Arm | Encode MB/s | Decode MB/s | Lossless |
|---|---|---:|---:|---|
| CPython | BYTE_260 | **46.50** | 21.68 | Yes |
| CPython | BPE_2K single | 3.24 | 15.54 | Yes |
| CPython | BPE_2K Rust batch | 10.01 | 18.07 | Yes |
| GSM8K | BYTE_260 | **52.26** | 20.14 | Yes |
| GSM8K | BPE_2K single | 2.99 | 14.06 | Yes |
| GSM8K | BPE_2K Rust batch | 8.49 | 15.81 | Yes |

The P6 panel uses a different corpus slice (3,637,924 bytes for CPython vs P8's 1,301,038), `repeat=10` vs `repeat=5`, and a different harness. It cannot be ranked directly against P8. It does show that BYTE is extremely fast, that BPE's Rust batch path is much faster than its pure single loop, and that RTF's pure-Python exact path is not competitive with native BPE on encode.

### 6.3 Best encode and decode

- **Best encode in the P8 controlled lossless panel:** NRTF 0.3.0 (8.67 / 12.28 / 9.22 MB/s).
- **Best encode in the P6 reference panel:** BYTE_260 (52.26 / 46.50 MB/s), with BPE Rust batch second (8.49 / 10.01 MB/s).
- **Best decode in the P8 controlled lossless panel:** NRTF 0.3.0 (16.41 / 22.28 / 14.61 MB/s).
- **Best decode in the P6 reference panel:** BYTE_260 (20.14 / 21.68 MB/s), with BPE Rust batch close (15.81 / 18.07 MB/s).

There is no defensible single cross-harness throughput winner. The correct answer depends on the panel and condition. The legacy RTF 0.2.1 lossy decode (54.71 MB/s CPython) and NRTF 0.1.0 lossy decode (41.57 MB/s) are faster than the exact arms but are not byte-exact and are excluded from the lossless ranking.

### 6.4 Computational limits

| Arm | LM params (CPython) | CPython epochs | Snapshot | Fallback | Main cost |
|---|---:|---:|---:|---:|---|
| BYTE_260 | 3.29M | 0.552 | Not recorded in Phase 10 master | 0% | Long sequences, high BPB |
| BPE_2K | 3.75M | 1.619 | Not recorded in Phase 10 master | 0% | Native-tokenizer dependency; not pure Python |
| RTF 0.3.0 | 10.81M | 0.567 | 796,785 B | 31.54% | Token expansion, large vocab, slow decode |
| RTF 0.4.0 | 13.08M | 0.880 | 618,806 B | 4.73% | Largest LM, structural overhead |
| NRTF 0.2.0* | 5.32M | 1.142 | 137,748 B | 29.98% | Fallback, slower decode |
| NRTF 0.3.0* | 5.32M | 1.381 | 86,314 B | 17.09% | Fallback, non-canonical |

RTF's CPython LM has the largest parameter count (13.08M) because of its 38,496-token vocabulary. NRTF 0.3.0* keeps 5.32M params and records 1.381 CPython epochs, fewer than the P6 BPE_2K reference (1.619) but more than RTF 0.4.0 (0.880); its CPython BPB (1.8010) is lower than both under unmatched, non-canonical conditions (1.42x BPE params, non-canonical prototype, 600 steps only), while its GSM8K BPB is NOT MEASURED (P8 CPython-only); the separate P7 NRTF 0.2.0* GSM8K BPB (1.9679) is above BPE_2K (1.9024). BPE is the most parameter-efficient LM reference at 3.75M. BYTE is the smallest at 3.29M but pays in sequence length.

Peak VRAM is not consistently recorded across P7/P8 JSON. Phase 10 does not invent it. Where the P8 report provides values (RTF ~1,193.5 MB, NRTF ~336.6 MB), they are labelled as report-level notes, not as a matched memory benchmark.

---

## 7. Structural-tag inflation

RTF's overall top-1 accuracy is not comparable to BPE/BYTE overall accuracy because roughly half of RTF's scored positions are structural `T/R` tags.

| Dataset | RTF arm | Structural share | Structural top-1 | Overall top-1 | Value-known acc |
|---|---|---:|---:|---:|---:|
| GSM8K | RTF_FLAT P6 | 49.95% | 83.00% | 57.39% | 31.91% |
| CPython | RTF_FLAT P6 | 50.16% | 74.13% | 55.67% | 40.10% |
| GSM8K | RTF 0.3.0 P7 | 50.06% | 87.17% | 70.19% | 53.01% |
| CPython | RTF 0.3.0 P7 | 50.19% | 90.59% | 61.83% | 32.87% |
| CPython | RTF 0.4.0 P8 | 50.18% | 79.78% (mean) | 61.09% | 42.27% |

NRTF has no structural tags (share 0%). This does not automatically make NRTF "better"; it means its overall accuracy is a content-only measure and is not inflated by structural positions.

**Interpretation rule used throughout Phase 10:** RTF overall top-1 may be reported for completeness, but it may not be used to claim RTF predicts content better than BPE/BYTE. `value_known_acc` is a tokenization-dependent descriptive content-position accuracy with differing target counts and denominators, not a "fair" or "only defensible" cross-architecture accuracy metric and not a ranking basis. BPB on lossless arms is a per-byte likelihood metric over scored tokens against raw test bytes (256-token chunks, first token of each chunk unscored, all raw bytes in denominator; no rescoring), confounded by parameters, exposure, phase/harness and architecture. Neither is a substitute for the other.

---

## 8. Reproducibility and governance

### 8.1 Reproducibility strengths

- Fixed seeds: Phase 6 original `{20261221..20261225}`, remediation `{20261221..20261223}`; Phase 7/8 `{20261221, 20261222, 20261223}`.
- `CUBLAS_WORKSPACE_CONFIG=:4096:8`, `PYTHONUNBUFFERED=1`.
- Idle-host CPU benchmarks with warm-up and repeated timings.
- SHA-256 dataset hashes and protected-file inventories.
- Byte-exact reconstruction and adversarial tests.
- Manifests for Phase 6, Phase 7 and Phase 8 artifacts.
- Phase 10 independent validation: 1,097 checks, 0 failed; 665 evidence/derived checks (606 value-vs-evidence + 59 derived consistency; 659 numeric + 6 boolean records), 0 failed; 376 plotted entries, all matching source CSVs; comparison tables 36/36 checks passed.

### 8.2 Governance

- RTF 0.2.1 is canonical and preserved untouched.
- RTF 0.4.0 is an engineering candidate, not a new canonical release.
- NRTF 0.1.0, 0.2.0 and 0.3.0 are all **non-canonical internal prototypes**. The Phase 8 claim matrix marks NRTF canonical identity/rights as `NOT_VALIDATED`.
- Phase 8 G14 is `PARTIAL` solely because of NRTF rights.
- No Phase 9 is authorized.

Any publication that presents NRTF as a canonical or production tokenizer would exceed the evidence and the governance record.

---

## 9. Head-to-head answers

### 9.1 RTF versus BPE on token efficiency

BPE wins on token density on every dataset. RTF 0.4.0 uses 2.11x BPE's tokens on CPython, 2.81x on GSM8K and 2.97x on MBPP. RTF's typed `[T,R,V]` structure and fallback bytes explain much of the gap. RTF 0.4.0 is much better than RTF 0.3.0 on CPython (1.1268 -> 0.6975), but it does not close the gap.

### 9.2 NRTF versus BPE on token efficiency

BPE also wins, but NRTF is closer. NRTF 0.3.0 uses 1.23x BPE's tokens on CPython, 1.47x on GSM8K and 1.52x on MBPP. NRTF's 8,192 vocabulary cap and fallback explain the residual gap. NRTF is not more token-efficient than BPE in any measured lossless cell.

### 9.3 RTF versus BPE on BPB

BPE wins on both measured datasets. RTF 0.3.0 is 0.1890 BPB above BPE on GSM8K and 0.8337 above on CPython. RTF 0.4.0 is 0.0937 above BPE on CPython. There is no P8 GSM8K RTF result. RTF does not beat BPE on any measured BPB cell.

### 9.4 NRTF versus BPE on BPB

Among headline cells, BPE_2K has the lower GSM8K BPB (1.9024 vs P7 NRTF 0.2.0* 1.9679); the separate P6 E3 control BPE_2K_CAP_7M records the lowest observed GSM8K BPB overall (1.7898, total-parameter-matched only, architecture not matched). NRTF 0.3.0* records the lowest observed CPython BPB (1.8010 vs BPE_2K reference 1.9255), but the comparison is not matched for parameters (NRTF 1.42x BPE parameters), exposure (fewer epochs), phase/harness or tokenizer fit, the P6 BPE reference was not jointly re-run, and NRTF is non-canonical. The honest statement is: NRTF 0.3.0* has the lowest **observed** CPython BPB in this evidence set, not a proven general advantage over BPE. Both datasets' BPB values are over scored tokens against raw test bytes (256-token chunks, first token of each chunk unscored, all raw bytes in denominator).

### 9.5 Best encode and decode

Within the P8 controlled lossless panel, NRTF 0.3.0 is best on both. Within the P6 reference panel, BYTE_260 is best on both, with BPE's Rust batch path second. Cross-harness ranking is not valid. The fastest numbers in the entire evidence set (legacy RTF 0.2.1 / NRTF 0.1.0 lossy decode) are not lossless and are excluded.

### 9.6 Lowest BPB

- GSM8K: BPE_2K, 1.9024, lowest among the 4 headline measured cells. Across all 14 measured rows, P6 E3 `BPE_2K_CAP_7M` 600-step control is lower at 1.7898 (7,107,840 total params, 2.463 epochs, n=3, GSM8K only; total-parameter-matched only, architecture not matched).
- CPython: NRTF 0.3.0*, 1.8010 lowest observed (unmatched: 1.42x BPE_2K params, fewer epochs, non-canonical, P6 reference carried forward; scored-token BPB protocol).
- MBPP: **not measured**.
- Across both measured datasets: no single arm is lowest on both under any common budget. Among headline cells BPE_2K is lowest on GSM8K and NRTF 0.3.0* lowest observed on CPython; that is not a basis for an overall winner.

---

## 10. Trade-off matrix

| Arm | Token density | Lossless | OOV | Encode (P8) | Decode (P8) | BPB | Content acc | Params | Governance |
|---|---|---|---|---|---|---|---|---|---|
| BYTE_260 | Worst (~1.0) | Yes | 0% | Not P8 | Not P8 | High | High | 3.29M | Reference |
| BPE_2K | **Best (0.33-0.41)** | Yes | 0% | Not P8 | Not P8 | **Lowest headline GSM8K (1.9024)**; E3 control 1.7898 lower | Low | 3.75M | Reference |
| RTF 0.3.0 | Poor (0.98-1.26) | Yes | 0% | 1.73-2.66 | 4.18-4.26 | 2.09-2.76 | Medium | 6.30-10.81M | P7 candidate |
| RTF 0.4.0 | Medium (0.70-1.22) | Yes | 0% | 2.60-5.23 | 7.54-12.73 | 2.019 CPython | Medium-high | 13.08M | P8 engineering candidate |
| NRTF 0.2.0* | Good (0.51-0.70) | Yes | 0% | 7.37-9.62 | 4.22-6.24 | 1.968-1.990 | Medium | 5.32M | Non-canonical |
| NRTF 0.3.0* | **Good (0.40-0.63)** | Yes | 0% | **8.67-12.28** | **14.61-22.28** | **1.801 CPython (lowest observed; unmatched)** | Medium | 5.32M | Non-canonical |

No combined score is calculated. A weighted score would encode arbitrary preferences (density vs accuracy vs speed vs governance) and would create a false precision that the evidence does not support. "Low" / "Medium" / "High" content-accuracy labels summarize the descriptive, tokenization-dependent `value_known_acc` with differing denominators and are not a fairness ranking.

---

## 11. Final comparison verdict

**RTF versus BPE:** BPE_2K is better on token density and on every measured BPB cell in which RTF is compared with it. RTF 0.4.0 is a credible lossless engineering candidate with improved speed and descriptive content accuracy, but it does not beat the BPE_2K reference on the core tokenizer metrics. RTF's overall accuracy advantage is structurally inflated and cannot be used as a counter-argument; `value_known_acc` is descriptive only.

**NRTF versus BPE:** NRTF 0.3.0* is the closest lossless competitor. It is within 23% of BPE_2K's token density on CPython and records the lowest observed CPython BPB (1.8010), but it is non-canonical, has higher fallback, uses 1.42x BPE_2K's parameters, trained fewer epochs, was measured in a different phase/harness against a carried-forward P6 BPE reference, and uses the scored-token BPB protocol. It has not demonstrated general or matched-budget superiority.

**BYTE versus the others:** BYTE is the simplest and fastest lossless reference in the P6 harness, with strong descriptive value-known accuracy (differing denominators; not a fairness anchor), but its BPB is poor and its sequences are long. It is a reference point, not a practical compression tokenizer.

**Overall:** No tokenizer wins on every dimension. The evidence supports a **bounded, multidimensional comparison**, not a superiority claim. Phase 10's verdict is `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS`.
