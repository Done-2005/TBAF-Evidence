# Phase 10 - Phase 6 Evidence Analysis

**Audit:** Phase 10 Comprehensive RTF/NRTF Research Audit  
**Phase under review:** Phase 6 Confirmatory Validation + Phase 6 Scientific Remediation  
**Primary question:** What did Phase 6 actually establish about BYTE, BPE, RTF and NRTF, and what remains confounded?  
**Evidence status:** Read-only analysis of preserved Phase 6 artifacts. No Phase 6 file, checkpoint, figure, CSV or report was modified.

---

## 1. Evidence base and phase design

Phase 6 is the first phase in this programme that contains a controlled tokenizer comparison with a common GPT-small language-model harness and five seeds per original arm-dataset cell. The preserved confirmatory campaign is `TBAF_PHASE6_CONFIRMATORY_VALIDATION_001`. Its independent audit verdict was `PARTIALLY_VALIDATED_REQUIRES_REMEDIATION`. The remediation campaign `TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001` re-evaluated all 50 original checkpoints, added 24 controlled GPU runs, and produced the remediated verdict:

> `SCIENTIFICALLY_VALIDATED_REMEDIATION_WITH_BOUNDED_CLAIMS`

The remediation did **not** replace or overwrite the original Phase 6 evidence. It added corrected evaluation logic, equal-exposure controls, a total-parameter-matched BPE control (architecture not matched) and an idle-host CPU benchmark.

### 1.1 Datasets

| Dataset | Test documents | UTF-8 bytes (P8 benchmark record) | Phase 6 LM coverage |
|---|---:|---:|---|
| GSM8K main (`gsm8k_main`) | 1,319 | 729,560 | Yes |
| CPython Stdlib (`cpython_stdlib`) | 179 | 1,301,038 | Yes |
| MBPP sanitized (`mbpp_sanitized`) | 257 | 119,956 | **No** |

The Phase 6 LM work covered GSM8K and CPython Stdlib. The tokenizer/OOV/round-trip figures also covered MBPP. This distinction matters: Phase 10 never invents an MBPP LM result.

### 1.2 Original arms and remediation tracks

| Arm / track | Tokenizer | Losslessness in Phase 6 | Purpose |
|---|---|---|---|
| `BYTE_260` | Byte tokenizer | Lossless, 100% source round-trip | Lossless reference |
| `BPE_2K` | BPE, vocabulary up to 2,048 | Lossless, 100% source round-trip | Lossless subword reference |
| `RTF_FLAT` | RTF 0.2.1 canonical, flat `[T,R,V]` stream | **Lossy**, 0% raw-byte round-trip | Canonical RTF baseline |
| `RTF_FACTORED` / `RTF_FACTORED_V2` | RTF factored heads | **Lossy** | Architecture ablation / remediation |
| `NRTF_CLEANROOM` | NRTF 0.1.0 clean-room prototype | **Lossy**, 0% raw-byte round-trip | Non-canonical NRTF baseline |
| Track E1 | `RTF_FACTORED_V2` | Lossy | Chain-rule masking fix |
| Track E2 | BYTE, BPE, RTF_FLAT, NRTF | BYTE/BPE lossless; RTF/NRTF lossy | Equal corpus exposure at ~2.0 epochs |
| Track E3 | `BPE_2K_CAP_7M` | Lossless | Total-parameter-matched BPE control at ~7.11M total params (architecture not matched) |

`NRTF_CLEANROOM` is designated **`NON_CANONICAL_INTERNAL_PROTOTYPE_0_1_0`** throughout this audit. It is not a canonical NRTF release and must not be presented as one.

---

## 2. Tokenizer-level results

### 2.1 Tokens per UTF-8 byte and vocabulary

Source: `TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/figures/Source_Data/Fig1_Tokenizer_Compression_and_Vocab.csv`.

| Dataset | Arm | Vocabulary | Tokens / UTF-8 byte | Interpretation |
|---|---|---:|---:|---|
| GSM8K | `BYTE_260` | 260 | 1.003616 | One token per byte, as expected |
| GSM8K | `BPE_2K` | 2,048 | 0.346358 | Strong compression |
| GSM8K | `RTF_FLAT` | 15,108 | 0.567172 | Lossy; not directly comparable to exact RTF |
| GSM8K | `NRTF_CLEANROOM` | 47,112 | 0.184473 | Lossy, large vocabulary, high OOV |
| CPython Stdlib | `BYTE_260` | 260 | 1.000275 | One token per byte, as expected |
| CPython Stdlib | `BPE_2K` | 2,048 | 0.330037 | Strong compression |
| CPython Stdlib | `RTF_FLAT` | 62,760 | 0.259803 | Lossy; large vocabulary |
| CPython Stdlib | `NRTF_CLEANROOM` | 142,042 | 0.109220 | Lossy; vocabulary explosion |
| MBPP | `BYTE_260` | 260 | 1.004285 | One token per byte, as expected |
| MBPP | `BPE_2K` | 1,880 | 0.411834 | Strong compression |
| MBPP | `RTF_FLAT` | 1,304 | 0.588699 | Lossy |
| MBPP | `NRTF_CLEANROOM` | 2,433 | 0.141977 | Lossy |

The P6 Phase 6 figure records `RTF_FLAT` vocabulary as 15,108 / 62,760 / 1,304 and the P8 benchmark records the same legacy arm as 15,107 / 62,759 / 1,303. This is a **one-entry bookkeeping offset between phase artifacts**, not a different model. Phase 10 uses the phase-appropriate value in each table and does not silently harmonise the two.

**What this establishes:** BPE has the lowest token count per raw byte among the P6 lossless arms. The very low RTF/NRTF token counts in P6 are achieved by a lossy representation that drops whitespace/formatting and emits `<unk>`; they are not evidence of a superior lossless tokenizer.

### 2.2 OOV and reconstruction

Source: `TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/figures/Source_Data/Fig2_OOV_and_Roundtrip_Contracts.csv`.

| Dataset | Arm | OOV `<unk>` % | Exact source round-trip | Structured round-trip |
|---|---|---:|---:|---|
| GSM8K | `BYTE_260` | 0.000000 | 100.0% (200 docs) | Not applicable |
| GSM8K | `BPE_2K` | 0.000000 | 100.0% (200 docs) | Not applicable |
| GSM8K | `RTF_FLAT` | 0.829885 | 0.0% | 100.0% (200 docs) |
| GSM8K | `NRTF_CLEANROOM` | 5.950930 | 0.0% | Not applicable |
| CPython Stdlib | `BYTE_260` | 0.000000 | 100.0% (179 docs) | Not applicable |
| CPython Stdlib | `BPE_2K` | 0.000000 | 100.0% (179 docs) | Not applicable |
| CPython Stdlib | `RTF_FLAT` | 3.689967 | 0.0% | 100.0% (179 docs) |
| CPython Stdlib | `NRTF_CLEANROOM` | 16.643913 | 0.0% | Not applicable |
| MBPP | `BYTE_260` | 0.000000 | 100.0% (200 docs) | Not applicable |
| MBPP | `BPE_2K` | 0.000000 | 100.0% (200 docs) | Not applicable |
| MBPP | `RTF_FLAT` | 5.260016 | 0.0% | 100.0% (200 docs) |
| MBPP | `NRTF_CLEANROOM` | 27.896189 | 0.0% | Not applicable |

The P6 round-trip evaluation used 200 GSM8K docs, 179 CPython docs and 200 MBPP docs. Phase 8 later used the full 1,319 / 179 / 257 split and achieved 100% exact bytes for the exact arms. The different document counts are a phase-design difference and are labelled as such in Phase 10.

**What this establishes:** Phase 6's RTF and NRTF baselines are lossy. Their token-density and BPB values cannot be used as lossless tokenizer evidence. `RTF_FLAT` does preserve a structured representation, but that is not byte-exact source reconstruction.

---

## 3. Language-model results

### 3.1 Original 600-step reference cells (n=5)

The remediated re-evaluation of the original 50 checkpoints gives the following test-split results.

**BPB evaluation protocol (audit disclosure, M5).** Stored BPB = `overall_nll_bits / test_bytes`, with all raw UTF-8 test bytes as the denominator (GSM8K 729,560; CPython Stdlib 1,301,038). Token streams are split per document into 256-token non-overlapping chunks; chunks shorter than 2 tokens are dropped; the model target is shifted (`inp, tgt = xb[:, :-1], xb[:, 1:]`), so the **first token of every chunk is never scored** and context resets at each chunk boundary. BPB in this audit is therefore **BPB over scored tokens against raw test bytes**, not a complete raw-stream likelihood; no rescoring was performed or is permitted in Phase 10. P6 excluded test tokens (scored vs encoded): GSM8K BYTE_260 728,686 of 732,198 (3,512; 0.4797%), BPE_2K 251,156 of 252,689 (1,533; 0.6067%), RTF_FLAT 411,528 of 413,786 (2,258; 0.5457%), NRTF_CLEANROOM 133,264 of 134,584 (1,320; 0.9808%); CPython BYTE_260 1,296,203 of 1,301,396 (5,193; 0.3990%), BPE_2K 427,626 of 429,391 (1,765; 0.4110%), RTF_FLAT 336,608 of 338,014 (1,406; 0.4160%), NRTF_CLEANROOM 141,454 of 142,100 (646; 0.4546%). Excluded counts combine the first-token drop per chunk with 2-5 doc tokens falling in dropped <2-token chunks per arm.

`value_known_acc` is a **tokenization-dependent descriptive content-position accuracy**: it excludes structural `T/R` positions and UNK/special positions, and its target counts and denominators differ across arms. On GSM8K the value-known target counts are BYTE_260 727,372 of 728,686 scored tokens, BPE_2K 249,841 of 251,156, RTF_FLAT 201,226 of 411,528, and NRTF_CLEANROOM 123,936 of 133,264. On CPython Stdlib they are BYTE_260 1,296,026 of 1,296,203, BPE_2K 427,448 of 427,626, RTF_FLAT 155,244 of 336,608, and NRTF_CLEANROOM 117,726 of 141,454. It is not a general fairness anchor and is not used as a basis for cross-architecture ranking.

| Dataset | Arm | Total params | Corpus epochs | Test BPB | BPB status | Value-known acc |
|---|---|---:|---:|---:|---|---:|
| GSM8K | `BYTE_260` | 3,291,648 | 1.082795 | 2.921323 +/- 0.022465 | Measured, lossless | 40.158516% |
| GSM8K | `BPE_2K` | 3,749,376 | 2.465242 | 1.902400 +/- 0.003501 | Measured, lossless | 28.842504% |
| GSM8K | `RTF_FLAT` | 7,092,736 | 1.701995 | Not comparable | Lossy RTF 0.2.1 | 31.914166% |
| GSM8K | `NRTF_CLEANROOM` | 15,285,760 | 2.820355 | Not comparable | Lossy NRTF 0.1.0 | 22.164988% |
| CPython Stdlib | `BYTE_260` | 3,291,648 | 0.552406 | 2.879387 +/- 0.003668 | Measured, lossless | 45.909881% |
| CPython Stdlib | `BPE_2K` | 3,749,376 | 1.619465 | 1.925544 +/- 0.004347 | Measured, lossless | 26.113726% |
| CPython Stdlib | `RTF_FLAT` | 19,291,648 | 1.855613 | Not comparable | Lossy RTF 0.2.1 | 40.095205% |
| CPython Stdlib | `NRTF_CLEANROOM` | 39,587,840 | 4.414345 | Not comparable | Lossy NRTF 0.1.0 | 21.690366% |

**Key observations:**

1. BPE has the lowest measured lossless BPB on both datasets (1.9024 GSM8K; 1.9255 CPython).
2. BYTE has the highest content accuracy on both datasets (40.16% GSM8K; 45.91% CPython) despite its poor BPB. Accuracy and likelihood are not the same metric.
3. RTF_FLAT's apparent overall accuracy was inflated by structural tags; its value-known content accuracy (tokenization-dependent descriptive metric; see denominator caveat above) is 31.91% / 40.10%.
4. NRTF_CLEANROOM's lossy baseline is weak on both accuracy and OOV; its low token count is not a quality advantage.
5. Parameter counts differ by up to 12x and epochs differ from 0.55 to 4.41. The 600-step table is a fixed-step comparison, not a matched-budget comparison.

### 3.2 Track E1 - RTF_FACTORED_V2 chain-rule remediation

Track E1 corrected the factored RTF loss so structural positions use only the type/role heads and content positions use only the value head. It used 6 runs (2 datasets x 3 seeds) and remained lossy.

| Dataset | Arm | Total params | Overall top-1 | Structural top-1 | Value-known acc | Structural share |
|---|---|---:|---:|---:|---:|---:|
| GSM8K | `RTF_FACTORED_V2` | 7,105,284 | 58.480994% | 83.743729% | 33.397937% | 49.953831% |
| CPython Stdlib | `RTF_FACTORED_V2` | 19,306,500 | 57.334347% | 75.769620% | 41.915737% | 50.155671% |

E1 improved RTF's content accuracy relative to RTF_FLAT (+1.48 pp GSM8K, +1.82 pp CPython), but it did not make the representation lossless and it did not produce a BPB value. It is an architecture ablation, not a lossless tokenizer result.

### 3.3 Track E2 - equal corpus exposure at ~2.0 epochs (GSM8K, n=3)

| Arm | Steps | Total params | Corpus epochs | Test BPB | Value-known acc |
|---|---:|---:|---:|---:|---:|
| `BYTE_260` | 1,104 | 3,291,648 | 1.991199 | 2.396420 +/- 0.018094 | 50.557028% |
| `BPE_2K` | 484 | 3,749,376 | 1.987650 | 1.965762 +/- 0.006340 | 27.435182% |
| `RTF_FLAT` | 701 | 7,092,736 | 1.989123 | Not comparable (lossy) | 33.677557% |
| `NRTF_CLEANROOM` | 421 | 15,285,760 | 1.978572 | Not comparable (lossy) | 20.381218% |

**What E2 establishes:** Equalising corpus exposure cuts the BPE-vs-BYTE BPB gap from 1.0189 BPB at fixed 600 steps to 0.4307 BPB at ~2.0 epochs. BPE's density advantage survives, but a large part of the original gap was exposure. E2 does not create a lossless RTF/NRTF BPB comparison because those tokenizers remained lossy.

**Schedule confound (audit disclosure, R2 m1).** E2 equalises epochs/token exposure only, not optimizer updates or schedules. The step counts differ across arms: BYTE_260 1,104; BPE_2K 484; RTF_FLAT 701; NRTF_CLEANROOM 421. Warmup is `max(10, int(0.1 x max_steps))` = 110 / 48 / 70 / 42 steps respectively, and the cosine-decay horizons differ accordingly. E2 matches epochs/token exposure, **not** optimizer steps, warmup or LR schedule. E2 structural share is 49.953831% for RTF_FLAT (identical across all seeds) and 0% for BYTE_260, BPE_2K and NRTF_CLEANROOM; these values are populated for the E2 rows (B25/B26) of `PHASE10_BPB_COMPARISON.csv` (R2 m2 remediation).

### 3.4 Track E3 - total-parameter-matched BPE control (GSM8K, n=3)

`BPE_2K_CAP_7M` uses a widened transformer (`d_model=320`, `n_layers=5`, `n_heads=8`, `ffn=1344`; verified from the locked E3 config) to reach 7,107,840 total params, close to RTF_FLAT's 7,092,736 (0.21% difference). **Total parameters are matched, but the architecture is NOT matched:** the shared LM core rises to 6,452,480 (backbone 6,370,560 + positional embeddings 81,920) versus RTF_FLAT's 3,225,088, while embedding/untied-head parameters fall to 655,360 versus 3,867,648. E3 is therefore a total-parameter-matched BPE control, not a capacity-matched or architecture-matched control. (Correction: an earlier draft of this report wrote `n_layer=8`; the raw E3 config records `n_layers=5`.)

| Arm | Steps | Corpus epochs | Test BPB | Value-known acc | Overall top-1 |
|---|---:|---:|---:|---:|---:|
| `BPE_2K_CAP_7M` | 600 | 2.463125 | 1.789767 +/- 0.005968 | 31.870670% | 32.226982% |
| `BPE_2K_CAP_7M` | 484 | 1.987650 | 1.874929 +/- 0.005991 | 29.694219% | 30.060998% |
| `RTF_FLAT` (original 600-step) | 600 | 1.701995 | Not comparable (lossy) | 31.914166% | 57.385743% |

At 600 steps, `BPE_2K_CAP_7M` and `RTF_FLAT` are total-parameter-matched only (architecture not matched) and nearly tied on **value-known content accuracy**: 31.870670% vs 31.914166%, a difference of +0.043496 pp in RTF's favour. With n=5 vs n=3, no paired test, different token streams, different value-known denominators (249,841 of 251,156 vs 201,226 of 411,528) and unmatched architectures, this is a near tie, not a win and cannot be attributed to tokenizer family. RTF_FLAT has no lossless BPB, so the comparison cannot establish which tokenizer gives better language modelling per raw byte.

The E3 484-step row is an equal-exposure context row, not the primary total-parameter-matched contrast. It should not be substituted for the 600-step row.

---

## 4. Structural-tag inflation

The remediation's most important scientific correction is the decomposition of RTF accuracy into structural and content positions.

| Dataset | Arm | Structural share | Structural top-1 | Overall top-1 | Value-known acc |
|---|---|---:|---:|---:|---:|
| GSM8K | `RTF_FLAT` | 49.953831% | 83.003590% | 57.385743% | 31.914166% |
| GSM8K | `BYTE_260` | 0% | N/A | 40.264064% | 40.158516% |
| GSM8K | `BPE_2K` | 0% | N/A | 29.213716% | 28.842504% |
| CPython Stdlib | `RTF_FLAT` | 50.155671% | 74.132845% | 55.673781% | 40.095205% |
| CPython Stdlib | `BYTE_260` | 0% | N/A | 45.903612% | 45.909881% |
| CPython Stdlib | `BPE_2K` | 0% | N/A | 26.102856% | 26.113726% |

Roughly half of RTF's scored positions are structural `T/R` tags. The overall top-1 figure therefore measures a mixture of easy structural prediction and harder content prediction. It cannot be compared directly with BPE or BYTE overall top-1. A more interpretable content-position view is `value_known_acc`, which excludes structural `T/R` and UNK/special positions; however, it is a tokenization-dependent descriptive metric whose target counts and denominators differ across arms (see §3.1), so it is **not a general fairness anchor**, and it remains an accuracy metric, not a likelihood or BPB metric.

**Effect on interpretation:** RTF_FLAT's apparent +28.17 pp overall advantage over BPE_2K on GSM8K collapses to +3.07 pp on value-known accuracy, and BYTE_260 still leads RTF on content accuracy. On CPython, RTF_FLAT's +29.57 pp overall advantage over BPE collapses to +13.98 pp content advantage, while BYTE remains higher at 45.91%. This is exactly why Phase 10 treats structural inflation as a first-class limitation, not a footnote.

---

## 5. CPU throughput in Phase 6

Phase 6 remediation ran an idle-host CPU benchmark with `repeat=10`, `N=500` docs per batch and separate encode/decode timing. The CPython Stdlib batch is 3,637,924 UTF-8 bytes; the GSM8K batch is 272,781 bytes. This is a **different corpus slice and harness** from the Phase 8 whole-test-split `repeat=5` benchmark.

| Dataset (N=500) | Arm | Encode MB/s | Decode MB/s | Losslessness |
|---|---|---:|---:|---|
| CPython Stdlib | `BYTE_260` | 46.500781 | 21.676878 | Lossless |
| CPython Stdlib | `BPE_2K` single loop | 3.241493 | 15.543638 | Lossless |
| CPython Stdlib | `BPE_2K_BATCH` (Rust batch) | 10.005277 | 18.069497 | Lossless |
| CPython Stdlib | `RTF_FLAT` | 4.511552 | 41.305443 | Lossy |
| CPython Stdlib | `NRTF_CLEANROOM` | 50.903593 | 47.416836 | Lossy |
| GSM8K | `BYTE_260` | 52.259700 | 20.142276 | Lossless |
| GSM8K | `BPE_2K` single loop | 2.992455 | 14.064603 | Lossless |
| GSM8K | `BPE_2K_BATCH` | 8.491607 | 15.813584 | Lossless |
| GSM8K | `RTF_FLAT` | 1.937647 | 19.362965 | Lossy |
| GSM8K | `NRTF_CLEANROOM` | 37.958054 | 28.634397 | Lossy |

**What this establishes:** BYTE is very fast and BPE's Rust batch path is much faster than its pure single-loop path. RTF_FLAT and NRTF_CLEANROOM can appear fast on decode because they are performing a lossy symbol/string decode, not byte-exact reconstruction. Those numbers are not comparable to lossless byte decode and are excluded from Phase 10's lossless throughput panels.

---

## 6. What Phase 6 proved, and what it did not prove

### Proved within the Phase 6 design

1. BPE is a strong lossless compression baseline: 0.330-0.412 tokens/byte and BPB 1.9024-1.9255 across the two LM datasets.
2. BYTE is lossless and has high content accuracy, but its BPB is poor because it spends roughly one token per byte.
3. RTF_FLAT's raw overall accuracy was structurally inflated by about 50% structural positions.
4. Once structural positions are removed, RTF_FLAT's value-known content accuracy (tokenization-dependent; different denominators) is close to the total-parameter-matched E3 BPE control on GSM8K (architecture not matched) and lower than BYTE on both LM datasets.
5. RTF_FLAT and NRTF_CLEANROOM are lossy and cannot support lossless BPB claims.
6. Equalising epochs and matching total parameter count (E3; architecture not matched) materially changes the apparent BPE-vs-BYTE and BPE-vs-RTF conclusions.
7. NRTF_CLEANROOM's large vocabulary and OOV rates are a serious quality problem, not a density advantage.

### Not proved / not supported

1. RTF 0.2.1 is not a better lossless tokenizer than BPE. It has no lossless BPB and its content accuracy is not a BPB result.
2. NRTF 0.1.0 is not a competitive canonical tokenizer. It is non-canonical, lossy, and has 5.95%-27.90% OOV.
3. The 600-step reference table is not a matched-budget comparison. Parameters differ by up to 12x and epochs by up to 8x.
4. The near tie between RTF_FLAT and `BPE_2K_CAP_7M` on value-known accuracy does not establish RTF superiority; RTF's BPB is not measurable.
5. No Phase 6 result establishes an overall tokenizer winner across density, accuracy, BPB, speed and losslessness.

---

## 7. Phase 10 treatment of Phase 6

Phase 10 carries Phase 6 forward in four explicitly labelled ways:

| Phase 10 use | Phase 6 source | Label |
|---|---|---|
| BYTE/BPE tokens-per-byte and OOV/reconstruction | P6 Fig1/Fig2 | `P6 lossless reference baseline carried forward` |
| BYTE/BPE 600-step BPB and value-known accuracy | P6 remediated 50-run re-evaluation | `P6 reference baseline` / hatched in Fig02 |
| RTF_FLAT vs BPE_2K_CAP_7M total-parameter-matched contrast (architecture not matched) | P6 E3 + original RTF_FLAT | `P6 Track E3 total-parameter-matched control (architecture not matched)`; RTF BPB `NOT COMPARABLE` |
| Equal-exposure context | P6 E2 | `P6 Track E2 equal-exposure control` |

Phase 10 does **not** rerun BYTE or BPE in the Phase 8 harness. It does not claim that the P6 BYTE/BPE throughput numbers are matched to the P8 RTF/NRTF numbers. It does not turn RTF_FLAT's lossy 600-step result into a BPB value.

---

## 8. Phase 6 bottom line

Phase 6 is scientifically valuable mainly as a **negative and methodological result**: it shows how structural tags, unequal exposure and unmatched parameter budgets/architectures can make an architecture look better than it is. After remediation, the defensible conclusions are:

- BPE is the strongest lossless compression/BPB baseline in Phase 6.
- BYTE is lossless and content-accurate but token-inefficient.
- RTF_FLAT is lossy and structurally inflated; its value-known content accuracy (tokenization-dependent; different denominators) is near the total-parameter-matched E3 BPE control on GSM8K (architecture not matched) but not superior overall.
- NRTF_CLEANROOM is non-canonical, lossy and OOV-heavy.
- No Phase 6 evidence supports a general RTF or NRTF superiority claim.

**Phase 6 verdict carried into Phase 10:** `SCIENTIFICALLY_VALIDATED_REMEDIATION_WITH_BOUNDED_CLAIMS`, with the bounds above treated as active limitations.
