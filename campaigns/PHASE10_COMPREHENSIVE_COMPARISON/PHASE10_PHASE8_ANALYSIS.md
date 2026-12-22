# Phase 10 - Phase 8 Evidence Analysis

**Audit:** Phase 10 Comprehensive RTF/NRTF Research Audit  
**Phase under review:** Phase 8 Final Closure Campaign  
**Primary question:** What did Phase 8 actually prove about RTF 0.4.0 and NRTF 0.3.0, and what did it not prove?  
**Evidence status:** Read-only analysis. No Phase 8 package, CSV, JSON, report or figure was modified.

---

## 1. Phase 8 design and scope

Phase 8 was the final planned engineering and validation phase. It produced:

- **RTF 0.4.0** (`RTF_V0_4_0_CANDIDATE`), with canonical RTF 0.2.1 preserved untouched.
- **NRTF 0.3.0** (`NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`), with NRTF 0.1.0 preserved untouched.
- A controlled CPU benchmark on the full held-out splits: 1,319 GSM8K + 179 CPython Stdlib + 257 MBPP = **1,755 documents**.
- A 6-run bounded CPython Stdlib LM check (2 arms x 3 seeds, 600 steps).
- A 9-test regression suite, independent OpenCode review, publication checks and a 17-gate closure matrix.

Phase 8's final project verdict was:

> `PHASE8_COMPLETE_WITH_DOCUMENTED_LIMITATIONS`

The independent OpenCode review verdict was:

> `PASS_WITH_BOUNDED_LIMITATIONS`

No Phase 9 was authorized. Phase 8 explicitly closed the research and engineering cycle.

### 1.1 Datasets and benchmark conditions

| Dataset | Documents | UTF-8 bytes | P8 LM coverage |
|---|---:|---:|---|
| GSM8K main | 1,319 | 729,560 | **No** |
| CPython Stdlib | 179 | 1,301,038 | Yes, 600 steps, n=3 |
| MBPP sanitized | 257 | 119,956 | **No** |
| Total | 1,755 | 2,150,554 | CPython only |

The CPU benchmark used an idle host (`Windows-11-10.0.26300-SP0`, Python 3.12.10, Intel i5-13420H, 12 logical cores, 15.71 GB RAM), one warm-up pass and **5 full-split timed repetitions** (`repeat=5`). Decode modes were separated:

- `raw_byte_decode` for lossless exact arms.
- `legacy_string_or_sym_decode` for lossy legacy arms.
- `RTF_0_4_0_struct_bf` is a lossy structural-backoff diagnostic, not a release candidate.

This separation is essential: a lossy symbol decode is not a byte-exact decode and cannot be ranked against one.

---

## 2. Engineering changes

### 2.1 RTF 0.4.0

The main fixes were:

1. **Decode lookup tables:** replaced per-token string parsing and hex conversion with precomputed byte/whitespace lookup tables and role disambiguation.
2. **Whitespace/subword chunking:** reduced single-byte fallback on CPython Stdlib from 31.54% to 4.73%.
3. **Byte API and strict validation:** added `encode_bytes()` / `decode_bytes()`, NUL/binary handling, lone-surrogate rejection, strict odd-stream checks and hard `max_vocab` enforcement.
4. **Snapshot cleanup:** removed redundant `stoi` storage; CPython snapshot fell from 796,785 B to 618,806 B.

RTF remains a typed `[T,R,V]` pair stream. It is still pure Python and still expands token count relative to untyped BPE.

### 2.2 NRTF 0.3.0

The main fixes were:

1. **Decode lookup table:** replaced per-token `isinstance`/`startswith`/`fromhex` loops with a precomputed `_id_to_bytes` table.
2. **Span/subchunk improvements:** seeded common indentation/operators and added lossless camel/snake sub-chunk fallback; CPython fallback fell from 29.98% to 17.09%.
3. **Safety and invariants:** removed global `errors="replace"`, added `encode_bytes()` / `decode_bytes()`, enforced 256-byte fallback completeness, and removed duplicate dict serialization.
4. **Provenance fix:** `DEF-P7-01` was fixed in the Phase 8 writer so NRTF runs carry the non-canonical status.

NRTF remains **non-canonical**. Engineering optimization does not resolve AWW/NRTF identity, ownership, rights or canonical acceptance.

---

## 3. Tokenizer-level results

Source: `TBAF_PHASE8_FINAL_CLOSURE_001/PHASE8_BENCHMARK_RESULTS.csv`.

### 3.1 Losslessness, OOV and fallback

| Dataset | Arm | Vocab | Tokens/byte | OOV % | Fallback % | Exact byte SHA-256 | Docs |
|---|---|---:|---:|---:|---:|---:|---:|
| GSM8K | `RTF_0_3_0_exact` | 12,002 | 0.9753 | 0.0000 | 4.03 | 100.0% | 1,319/1,319 |
| GSM8K | `RTF_0_4_0_exact` | 12,050 | 0.9721 | 0.0000 | 3.73 | 100.0% | 1,319/1,319 |
| GSM8K | `NRTF_0_2_0_proto` | 8,192 | 0.5098 | 0.0000 | 8.68 | 100.0% | 1,319/1,319 |
| GSM8K | `NRTF_0_3_0_proto` | 8,192 | 0.5098 | 0.0000 | 8.69 | 100.0% | 1,319/1,319 |
| CPython Stdlib | `RTF_0_3_0_exact` | 21,706 | 1.1268 | 0.0000 | 31.54 | 100.0% | 179/179 |
| CPython Stdlib | `RTF_0_4_0_exact` | 38,496 | 0.6975 | 0.0000 | 4.73 | 100.0% | 179/179 |
| CPython Stdlib | `NRTF_0_2_0_proto` | 8,192 | 0.5108 | 0.0000 | 29.98 | 100.0% | 179/179 |
| CPython Stdlib | `NRTF_0_3_0_proto` | 8,192 | 0.4047 | 0.0000 | 17.09 | 100.0% | 179/179 |
| MBPP | `RTF_0_3_0_exact` | 935 | 1.2585 | 0.0000 | 15.94 | 100.0% | 257/257 |
| MBPP | `RTF_0_4_0_exact` | 1,171 | 1.2227 | 0.0000 | 13.21 | 100.0% | 257/257 |
| MBPP | `NRTF_0_2_0_proto` | 953 | 0.7032 | 0.0000 | 34.49 | 100.0% | 257/257 |
| MBPP | `NRTF_0_3_0_proto` | 1,063 | 0.6260 | 0.0000 | 24.28 | 100.0% | 257/257 |

**What this establishes:** Phase 8's exact arms are genuinely lossless on all 1,755 tested documents. Zero OOV is achieved through deterministic UTF-8 byte fallback, not through complete atomic word coverage. Fallback remains material: 3.73%-13.21% for RTF and 8.69%-24.28% for NRTF across the three datasets. That matters for sequence length and LM cost even though reconstruction is exact.

The legacy arms remain lossy:

| Dataset | `RTF_0_2_1_orig` OOV | Exact | `NRTF_0_1_0_proto` OOV | Exact |
|---|---:|---:|---:|---:|
| GSM8K | 0.8272% | 0.0% | 5.9509% | 0.0% |
| CPython Stdlib | 3.6880% | 0.0% | 16.6439% | 0.0% |
| MBPP | 5.2409% | 0.0% | 27.8962% | 0.0% |

`RTF_0_4_0_struct_bf` is also 0% exact and must not be grouped with exact RTF.

### 3.2 Encode/decode throughput

| Dataset | Arm | Encode MB/s | Encode SD | Decode MB/s | Decode SD | Decode mode |
|---|---|---:|---:|---:|---:|---|
| GSM8K | `RTF_0_3_0_exact` | 1.73 | 0.14 | 4.26 | 0.29 | raw_byte_decode |
| GSM8K | `RTF_0_4_0_exact` | 2.60 | 0.13 | 8.87 | 0.45 | raw_byte_decode |
| GSM8K | `NRTF_0_2_0_proto` | 8.17 | 0.19 | 6.24 | 0.10 | raw_byte_decode |
| GSM8K | `NRTF_0_3_0_proto` | 8.67 | 0.25 | 16.41 | 0.45 | raw_byte_decode |
| CPython Stdlib | `RTF_0_3_0_exact` | 2.66 | 0.18 | 4.18 | 0.37 | raw_byte_decode |
| CPython Stdlib | `RTF_0_4_0_exact` | 5.23 | 0.42 | 12.73 | 0.13 | raw_byte_decode |
| CPython Stdlib | `NRTF_0_2_0_proto` | 9.62 | 0.54 | 5.61 | 0.06 | raw_byte_decode |
| CPython Stdlib | `NRTF_0_3_0_proto` | 12.28 | 0.81 | 22.28 | 0.27 | raw_byte_decode |
| MBPP | `RTF_0_3_0_exact` | 1.76 | 0.01 | 3.87 | 0.07 | raw_byte_decode |
| MBPP | `RTF_0_4_0_exact` | 2.84 | 0.10 | 7.54 | 0.53 | raw_byte_decode |
| MBPP | `NRTF_0_2_0_proto` | 7.37 | 0.20 | 4.22 | 0.06 | raw_byte_decode |
| MBPP | `NRTF_0_3_0_proto` | 9.22 | 0.29 | 14.61 | 0.22 | raw_byte_decode |

Phase 8 recovered the Phase 7 speed regressions while preserving exactness. Under this controlled harness, NRTF 0.3.0 is the fastest lossless exact arm on every dataset for both encode and decode. RTF 0.4.0 improved substantially but remains slower than NRTF.

This does **not** make NRTF faster than native BPE in general. The Phase 6 BPE Rust batch path measured 10.01 MB/s encode and 18.07 MB/s decode on a different 3.64 MB CPython slice. NRTF 0.3.0's 12.28 / 22.28 MB/s on the P8 1.30 MB slice is numerically higher, but the harness, corpus slice, repetition count and implementation conditions differ. Phase 10 reports it as a controlled-harness result, not a universal speed crown.

### 3.3 Storage footprint

| Dataset | Arm | Snapshot JSON bytes | `uint32` stream bytes | `uint16` stream bytes |
|---|---|---:|---:|---:|
| CPython Stdlib | `RTF_0_3_0_exact` | 796,785 | 5,864,008 | 2,932,004 |
| CPython Stdlib | `RTF_0_4_0_exact` | 618,806 | 3,629,688 | 1,814,844 |
| CPython Stdlib | `NRTF_0_2_0_proto` | 137,748 | 2,658,048 | 1,329,024 |
| CPython Stdlib | `NRTF_0_3_0_proto` | 86,314 | 2,105,980 | 1,052,990 |
| GSM8K | `RTF_0_3_0_exact` | 360,641 | 2,846,056 | 1,423,028 |
| GSM8K | `RTF_0_4_0_exact` | 144,766 | 2,836,704 | 1,418,352 |
| GSM8K | `NRTF_0_2_0_proto` | 128,217 | 1,487,680 | 743,840 |
| GSM8K | `NRTF_0_3_0_proto` | 80,248 | 1,487,764 | 743,882 |
| MBPP | `RTF_0_3_0_exact` | 25,604 | 603,856 | 301,928 |
| MBPP | `RTF_0_4_0_exact` | 14,525 | 586,688 | 293,344 |
| MBPP | `NRTF_0_2_0_proto` | 14,588 | 337,428 | 168,714 |
| MBPP | `NRTF_0_3_0_proto` | 11,060 | 300,388 | 150,194 |

Snapshot size is not the same as compression ratio. The raw `uint16` token stream for NRTF 0.3.0 CPython is 1.053 MB for 1.301 MB of source text (about 0.81x); RTF 0.4.0 is 1.815 MB (about 1.39x). Neither is a general-purpose compressor. The snapshot improvement is real and useful for deployment, but it should not be presented as text compression.

---

## 4. Phase 8 language-model results

Phase 8 ran only CPython Stdlib, only 600 steps, only 3 seeds, and only RTF 0.4.0 and NRTF 0.3.0.

| Arm | Vocab | Total params | Corpus epochs | Test BPB | Value-known acc | Overall top-1 | Test BPT |
|---|---:|---:|---:|---:|---:|---:|---:|
| `RTF_0_4_0_EXACT` | 38,496 | 13,080,064 | 0.880405 | 2.019259 +/- 0.010799 | 42.268505% | 61.085503% | 2.9068 +/- 0.0155 |
| `NRTF_0_3_0_EXACT` | 8,192 | 5,322,240 | 1.380747 | 1.801012 +/- 0.004315 | 41.131734% | 41.117693% | 4.4688 +/- 0.0107 |

Sources: `results/phase8_lm_bounded_runs.json`, `PHASE8_RTF_FINAL_REPORT.md`, `PHASE8_NRTF_FINAL_REPORT.md`, and the Phase 10 Fig08 source table.

**BPB evaluation protocol (audit disclosure, M5).** The stored BPB is `overall_nll_bits / test_bytes`, where `test_bytes` is the raw UTF-8 byte count of the test split (CPython Stdlib 1,301,038 bytes). Token sequences are split per document into 256-token non-overlapping chunks; chunks shorter than 2 tokens are dropped; within each chunk the target is shifted (`inp, tgt = xb[:, :-1], xb[:, 1:]`), so the **first token of every chunk is never scored** and context resets at each chunk boundary. The numerator therefore covers only scored tokens. In Phase 10 this metric is relabelled **BPB over scored tokens against raw test bytes**, not a complete raw-stream likelihood. No rescoring was performed or is permitted in Phase 10. For the P8 CPython LM runs: RTF 0.4.0 scored 903,790 tokens (3,632 excluded, 0.4003% of the 907,422 benchmark-encoded tokens); NRTF 0.3.0* scored 524,342 tokens (2,153 excluded, 0.4090% of the 526,495 benchmark-encoded tokens). The same 1,301,038-byte denominator applies to every CPython BPB row. Per-arm excluded counts for all rows are in `PHASE10_BPB_COMPARISON_AND_AUDIT.md`.

### 4.1 What the Phase 8 LM result establishes

- RTF 0.4.0 reduced CPython BPB from 2.7592 (P7) to 2.0193, a -0.7399 BPB change (-26.82%); this mixes a tokenizer-fit change, parameter increase (10.81M -> 13.08M) and exposure change (0.567 -> 0.880 epochs), so it is a descriptive phase-to-phase change, not an isolated architecture effect.
- NRTF 0.3.0 reduced CPython BPB from 1.9898 (P7) to 1.8010, a -0.1888 BPB change (-9.49%); parameters and token fit are identical across P7/P8 NRTF (5,322,240; 8,192 vocab), while epochs rose 1.142 -> 1.381.
- NRTF 0.3.0 records the **lowest observed CPython BPB** in the Phase 10 comparison (1.8010), under unmatched conditions (1.42x the P6 BPE reference's parameter count, 5,322,240 vs 3,749,376; fewer epochs, 1.381 vs 1.619; non-canonical status; carried-forward P6 reference not re-run in P8).
- Descriptively, RTF 0.4.0 has the higher value-known accuracy of the two P8 arms: 42.27% vs 41.13%. Value-known accuracy is a tokenization-dependent descriptive content-position accuracy (excludes structural T/R and UNK/special positions); its target counts and denominators differ across arms (CPython: RTF 0.4.0 450,079 of 903,790 LM-scored tokens; NRTF 0.3.0* 524,163 of 524,342; P6 RTF_FLAT 155,244 of 336,608; BYTE_260 1,296,026 of 1,296,203; BPE_2K 427,448 of 427,626), so it is not a general fairness anchor or ranking basis.
- Both remain byte-exact and zero-OOV.

### 4.2 Why the P8 BPB result is not a superiority claim

1. **Only CPython Stdlib was measured.** There is no P8 GSM8K or MBPP LM result.
2. **The parameters differ.** RTF has 13.08M params; NRTF has 5.32M; the P6 BPE reference has 3.75M. NRTF 0.3.0 therefore has 1.42x the P6 BPE reference's parameters (5,322,240 vs 3,749,376 = +1,572,864, +41.95%), not fewer.
3. **The epochs differ.** RTF trained 0.880 epochs; NRTF 1.381; P6 BPE 1.619 — NRTF has *fewer* epochs than the P6 BPE reference, while having more parameters. All used 600 steps, but step count is not exposure.
4. **The token streams differ and the P7 RTF LM fit is not the same tokenizer fit as the P7/P8 benchmark arm.** RTF's 0.6975 tok/B and NRTF's 0.4047 tok/B mean the same 600 steps see different amounts of text and different sequence structures. In addition, the P7 RTF LM run constructed `RTFTokenizerV3(split_subwords=False)` (vocab 29,629 CPython / 11,996 GSM8K), whereas the P7 intrinsic tables and the P8 benchmark `RTF_0_3_0_exact_ws` use `split_subwords=True` (vocab 21,706 CPython / 12,002 GSM8K). The P7 RTF LM scored 1,547,892 CPython tokens versus 1,466,002 tokens for the P8 re-benchmark of the exact_ws arm; no rescoring was performed in Phase 10, and P7 -> P8 RTF BPB change cannot be attributed solely to version changes.
5. **The BPE reference is a P6 carried-forward result.** Phase 8 did not rerun BPE in the same harness.
6. **NRTF is non-canonical.** Its rights/identity gate remains `NOT_VALIDATED`.
7. **BPT and BPB diverge.** NRTF's lower BPB coexists with a higher per-token BPT (4.4688 vs RTF's 2.9068) because NRTF packs more bytes per token. Per-token and per-byte metrics answer different questions.
8. **BPB is computed over 256-token non-overlapping chunks with the first token of each chunk excluded and raw test bytes as the denominator** (see protocol disclosure above); it is not a complete raw-stream likelihood.

The correct statement is descriptive:

> On the single bounded CPython Stdlib 600-step check, NRTF 0.3.0* recorded 1.8010 BPB (the lowest observed CPython value under unmatched conditions), RTF 0.4.0 recorded 2.0193 BPB, and the carried-forward P6 BPE reference recorded 1.9255 BPB. These are not equal-exposure or matched-parameter/architecture measurements (NRTF has 1.42x the BPE reference's parameters and fewer epochs), and they do not establish a tokenizer ranking.

---

## 5. Engineering validation and governance

### 5.1 Tests and reconstruction

- P8 regression suite: **9 passed** in the Phase 8 report; OpenCode independently ran it and also observed 9 passed.
- P7 suite: 10 passed. Combined historical test count sometimes cited as 19.
- Exact byte reconstruction: 1,755 / 1,755 documents, SHA-256 parity.
- Adversarial validation: 13 / 13 cases in the separate `TBAF_FINAL_TECHNICAL_AUDIT_001` report, covering NUL, binary bytes, lone surrogates, marker collisions and malformed streams.
- Zero cross-imports between RTF and NRTF, independently verified.
- Historical protected inventory: 33,775 files; zero alterations.

### 5.2 Closure gates

Phase 8's G1-G17 matrix is **16 PASS + 1 PARTIAL**. The partial gate is G14, publication safety and rights review, because NRTF canonical rights remain unresolved. No gate failed. G14 is not an engineering failure; it is an external governance blocker.

The claim matrix is equally important:

| Claim | Classification |
|---|---|
| Historical evidence preservation | VALIDATED |
| Architectural independence | VALIDATED |
| Exact byte reconstruction | VALIDATED |
| Zero OOV on defined corpora | VALIDATED |
| CPU encode/decode recovery | VALIDATED |
| Tokenization/storage efficiency | VALIDATED |
| Bounded CPython LM check | PARTIALLY_VALIDATED |
| NRTF canonical identity/rights | **NOT_VALIDATED** |
| Independent OpenCode review | VALIDATED |

Phase 10 treats the NRTF claim as a hard publication boundary, not a footnote.

---

## 6. What Phase 8 proved

1. RTF 0.4.0 and NRTF 0.3.0 are byte-exact on all 1,755 tested documents.
2. Both achieve 0% OOV on the defined corpora via deterministic byte fallback.
3. Phase 8 materially recovered the Phase 7 pure-Python speed regressions while preserving exactness.
4. NRTF 0.3.0 is the fastest lossless arm in the controlled P8 harness and records the lowest observed CPython BPB (1.8010) under unmatched conditions (different parameters, epochs and n; P6 BPE carried forward; non-canonical status).
5. RTF 0.4.0 substantially improved CPython BPB (2.7592 -> 2.0193) and value-known accuracy (32.87% -> 42.27%).
6. Snapshot sizes and encoded stream sizes fell materially.
7. RTF and NRTF remain architecturally separate.
8. The NRTF provenance defect was fixed in the Phase 8 writer without editing the historical P7 JSON.
9. The closure is reproducible and independently reviewed, with documented limitations.

## 7. What Phase 8 did not prove

1. It did not prove RTF or NRTF beats BPE on token efficiency or BPB.
2. It did not produce a matched-budget, equal-exposure, equal-parameter-budget (let alone architecture-matched) LM comparison.
3. It did not produce P8 GSM8K or MBPP LM results.
4. It did not produce a BPE or BYTE run in the P8 harness.
5. It did not resolve NRTF canonical rights or identity.
6. It did not eliminate byte fallback; RTF still uses 3.73%-13.21% fallback and NRTF 8.69%-24.28%.
7. It did not make RTF competitive with BPE on tokens/byte; CPython is 0.6975 vs 0.3300, roughly 2.1x.
8. It did not establish that the fastest pure-Python tokenizer is faster than optimized native BPE under matched conditions.

---

## 8. Phase 10 treatment of Phase 8

| Phase 10 use | Phase 8 source | Label |
|---|---|---|
| RTF 0.4.0 / NRTF 0.3.0 intrinsic metrics | `PHASE8_BENCHMARK_RESULTS.csv` | `P8 measured exact lossless` |
| Losslessness/OOV | `PHASE8_RECONSTRUCTION_RESULTS.csv`, `PHASE8_OOV_RESULTS.csv` | `P8 benchmark; 100% SHA-256 / 0% OOV` |
| RTF/NRTF P8 BPB | `results/phase8_lm_bounded_runs.json` | `P8 bounded CPython LM; 600 steps, n=3` |
| P7 -> P8 improvement panels | P7 and P8 CSVs | `P8 idle-host benchmark (repeat=5) for both versions` |
| NRTF governance | Phase 8 claim matrix / final decision | `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0; canonical rights NOT_VALIDATED` |
| Historical lossy decode | P8 legacy re-benchmark | Separate panel, never ranked with lossless |

Phase 10 does not treat P8's CPython-only LM result as multi-corpus evidence. It does not mix P8 NRTF with canonical NRTF. It does not compare P8 pure-Python throughput with P6 Rust BPE without a condition label.

---

## 9. Phase 8 bottom line

Phase 8 is the strongest engineering phase in the programme. It fixed the correctness and speed regressions, proved byte-exactness at scale, and produced the first broad controlled lossless benchmark across all three datasets. It also produced a striking but bounded CPython result: NRTF 0.3.0 at 1.8010 BPB (the lowest observed CPython BPB under unmatched conditions), below the carried-forward P6 BPE reference's 1.9255, but with **1.42x the BPE reference's parameters** (5,322,240 vs 3,749,376; +41.95%) and **fewer epochs** (1.381 vs 1.619), with non-canonical status and no P8 BPE re-run. That is not a controlled tokenizer-family win.

The defensible Phase 8 conclusion is:

> Engineering closure is validated; scientific tokenizer superiority is not.

**Phase 8 verdict carried into Phase 10:** `PHASE8_COMPLETE_WITH_DOCUMENTED_LIMITATIONS`.
