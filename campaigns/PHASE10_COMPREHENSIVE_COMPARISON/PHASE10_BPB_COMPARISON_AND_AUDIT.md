# Phase 10 - BPB Comparison and Audit

**Audit:** Phase 10 Comprehensive RTF/NRTF Research Audit  
**Artifact under audit:** `PHASE10_BPB_COMPARISON.csv` (28 rows) and `Source_Data/Fig02_Master_BPB_Comparison.csv` (18 headline cells)  
**Question:** What do the measured bits-per-byte values show, and what can they not show?  
**Validation (final re-run 2026-12-22; no chart/table data changed since the 2026-12-21 correction run):** `Scripts/validate_phase10_tables.py` -> 36/36 checks passed. `Scripts/validate_phase10.py` -> 10/10 charts, 1,097 total checks (665 evidence/derived checks: 606 value-vs-evidence + 59 derived consistency), 0 failed; Fig02 has 70 evidence-vs-evidence checks, 0 failed.

---

## 1. Definition and validity rule

Bits per byte (BPB) is the negative base-2 log-likelihood assigned to the **raw byte stream**, divided by the number of raw UTF-8 bytes. It is a per-byte likelihood measure, not a per-token measure and not an accuracy measure.

BPB is only meaningful for a tokenizer that reconstructs the exact original byte stream. If a tokenizer drops whitespace, normalizes text, or replaces unseen words with `<unk>`, the model is not assigning likelihood to the same bytes that the baseline sees. A "BPB" computed from such a stream is not comparable to a lossless BPB.

Phase 10 therefore applies this rule:

> **A row is BPB-comparable only if the tokenizer is byte-exact on the evaluated split. Lossy legacy arms are recorded as `NOT_COMPARABLE_LOSSY` with a blank BPB, not assigned a number.**

This is why RTF 0.2.1 and NRTF 0.1.0 have no BPB in the Phase 10 tables even though their language models were trained and evaluated.

### 1.1 Evaluation protocol disclosure (audit correction, R2 M5)

The stored metric in every phase is `overall_nll_bits / test_bytes`, where `test_bytes` is the **raw UTF-8 byte count of the complete test split** (GSM8K 729,560 bytes; CPython Stdlib 1,301,038 bytes). The numerator is **not** a complete raw-stream likelihood:

1. Each document's token sequence is split into **256-token non-overlapping chunks**; chunks shorter than 2 tokens are dropped.
2. Targets are shifted (`inp, tgt = xb[:, :-1], xb[:, 1:]`), so the **first token of every chunk is never scored** and context resets at each chunk boundary.
3. All raw test bytes remain in the denominator; only excluded tokens leave the numerator. The metric is therefore **BPB over scored tokens against raw test bytes**. No rescoring was performed or is permitted in Phase 10.

| Dataset | Row (comparison ID) | Scored test tokens | Encoded / LM-fit test tokens | Excluded tokens | Excluded % | Raw test bytes (denominator) |
|---|---|---:|---:|---:|---:|---:|
| GSM8K | BYTE_260 P6 600 (B01) | 728,686 | 732,198 | 3,512 | 0.4797% | 729,560 |
| GSM8K | BPE_2K P6 600 (B02) | 251,156 | 252,689 | 1,533 | 0.6067% | 729,560 |
| GSM8K | RTF 0.3.0 P7 600 (B03) | 708,120 | 711,560 (LM fit, `split_subwords=False`; exact_ws benchmark 711,514) | 3,440 | 0.4834% | 729,560 |
| GSM8K | NRTF 0.2.0* P7 600 (B05) | 369,852 | 371,920 (LM fit) | 2,068 | 0.5560% | 729,560 |
| GSM8K | BYTE_260 E2 1,104 (B23) | 728,686 | 732,198 | 3,512 | 0.4797% | 729,560 |
| GSM8K | BPE_2K E2 484 (B24) | 251,156 | 252,689 | 1,533 | 0.6067% | 729,560 |
| GSM8K | BPE_2K_CAP_7M E3 600 (B27) | 251,156 | 252,689 | 1,533 | 0.6067% | 729,560 |
| GSM8K | BPE_2K_CAP_7M E3 484 (B28) | 251,156 | 252,689 | 1,533 | 0.6067% | 729,560 |
| CPython | BYTE_260 P6 600 (B07) | 1,296,203 | 1,301,396 | 5,193 | 0.3990% | 1,301,038 |
| CPython | BPE_2K P6 600 (B08) | 427,626 | 429,391 | 1,765 | 0.4110% | 1,301,038 |
| CPython | RTF 0.3.0 P7 600 (B09) | 1,547,892 | 1,554,048 (LM fit, `split_subwords=False`; exact_ws benchmark 1,466,002) | 6,156 | 0.3961% | 1,301,038 |
| CPython | RTF 0.4.0 P8 600 (B10) | 903,790 | 907,422 (benchmark encoding) | 3,632 | 0.4003% | 1,301,038 |
| CPython | NRTF 0.2.0* P7 600 (B11) | 661,829 | 664,512 (benchmark encoding) | 2,683 | 0.4038% | 1,301,038 |
| CPython | NRTF 0.3.0* P8 600 (B12) | 524,342 | 526,495 (benchmark encoding) | 2,153 | 0.4090% | 1,301,038 |

Excluded counts equal the dropped first token per 256-token chunk plus the few document tokens in dropped <2-token chunks (2-5 tokens for P6 BYTE/BPE; 0 for RTF/NRTF and P7/P8 arms). The six lossy rows (B19-B22 and B25-B26, representing four unique dataset x tokenizer streams) have no BPB; their scored token counts are 411,528 (GSM8K RTF_FLAT), 133,264 (GSM8K NRTF_CLEANROOM), 336,608 (CPython RTF_FLAT) and 141,454 (CPython NRTF_CLEANROOM). The full protocol disclosure is given in this section; the Fig02/Fig08 footnotes summarise the core protocol; `PHASE10_BPB_COMPARISON.csv` rows do not each repeat the full protocol text. The `notes` fields carry row-specific provenance/caveats (B03/B09 also state "No rescoring performed in Phase 10"), and `matched_budget_status` carries the matching status.

---

## 2. The 18 headline cells

The headline matrix is 6 arms x 3 datasets. It contains **10 measured cells and 8 not-measured cells**.

| Dataset | Arm | Phase / provenance | BPB | SD | n | Params | Epochs | Status |
|---|---|---|---:|---:|---:|---:|---:|---|
| GSM8K | BYTE_260 | P6 reference, carried forward | 2.921323 | 0.022465 | 5 | 3,291,648 | 1.082795 | MEASURED |
| GSM8K | BPE_2K | P6 reference, carried forward | 1.902400 | 0.003501 | 5 | 3,749,376 | 2.465242 | MEASURED |
| GSM8K | RTF 0.3.0 | P7 measured | 2.091374 | 0.008239 | 3 | 6,296,064 | 1.153130 | MEASURED |
| GSM8K | RTF 0.4.0 | P8 | - | - | - | - | - | NOT_MEASURED |
| GSM8K | NRTF 0.2.0* | P7 measured, non-canonical | 1.967931 | 0.010685 | 3 | 5,322,240 | 1.931425 | MEASURED |
| GSM8K | NRTF 0.3.0* | P8, non-canonical | - | - | - | - | - | NOT_MEASURED |
| CPython | BYTE_260 | P6 reference, carried forward | 2.879387 | 0.003668 | 5 | 3,291,648 | 0.552406 | MEASURED |
| CPython | BPE_2K | P6 reference, carried forward | 1.925544 | 0.004347 | 5 | 3,749,376 | 1.619465 | MEASURED |
| CPython | RTF 0.3.0 | P7 measured | 2.759202 | 0.005075 | 3 | 10,810,112 | 0.566847 | MEASURED |
| CPython | RTF 0.4.0 | P8 measured | 2.019259 | 0.010799 | 3 | 13,080,064 | 0.880405 | MEASURED |
| CPython | NRTF 0.2.0* | P7 measured, non-canonical | 1.989803 | 0.006563 | 3 | 5,322,240 | 1.141558 | MEASURED |
| CPython | NRTF 0.3.0* | P8 measured, non-canonical | 1.801012 | 0.004315 | 3 | 5,322,240 | 1.380747 | MEASURED |
| MBPP | BYTE_260 | P6 reference | - | - | - | - | - | NOT_MEASURED |
| MBPP | BPE_2K | P6 reference | - | - | - | - | - | NOT_MEASURED |
| MBPP | RTF 0.3.0 | P7 | - | - | - | - | - | NOT_MEASURED |
| MBPP | RTF 0.4.0 | P8 | - | - | - | - | - | NOT_MEASURED |
| MBPP | NRTF 0.2.0* | P7 | - | - | - | - | - | NOT_MEASURED |
| MBPP | NRTF 0.3.0* | P8 | - | - | - | - | - | NOT_MEASURED |

**Why MBPP has no BPB:** no Phase 6, 7 or 8 LM run exists for MBPP. The absence is a missing experiment, not a zero or a failure.

**Why P8 GSM8K has no BPB:** Phase 8 ran only CPython Stdlib. The P8 chart labels RTF 0.4.0 and NRTF 0.3.0 on GSM8K as `no LM run` / `NOT_MEASURED`.

---

## 3. Naive within-dataset ranks

The Phase 10 BPB table includes a `naive_within_dataset_rank` column, but it is restricted to the 10 headline measured cells and carries an explicit warning on every row. It is a descriptive ordering, not an inferential result.

### GSM8K (4 measured cells)

| Rank | Arm | BPB | Difference from best |
|---:|---|---:|---:|
| 1 | BPE_2K | 1.902400 | 0 |
| 2 | NRTF 0.2.0* | 1.967931 | +0.065531 |
| 3 | RTF 0.3.0 | 2.091374 | +0.188974 |
| 4 | BYTE_260 | 2.921323 | +1.018923 |

### CPython (6 measured cells)

| Rank | Arm | BPB | Difference from best |
|---:|---|---:|---:|
| 1 | NRTF 0.3.0* | 1.801012 | 0 |
| 2 | BPE_2K | 1.925544 | +0.124532 |
| 3 | NRTF 0.2.0* | 1.989803 | +0.188791 |
| 4 | RTF 0.4.0 | 2.019259 | +0.218247 |
| 5 | RTF 0.3.0 | 2.759202 | +0.958190 |
| 6 | BYTE_260 | 2.879387 | +1.078375 |

**The ranks are not stable across datasets.** BPE_2K is first among the 4 measured GSM8K headline cells and second on CPython; NRTF 0.3.0* is first among the 6 measured CPython headline cells but has no GSM8K measurement. This alone rules out a single cross-dataset BPB winner.

**Scope of "best" / "lowest" (R1 M2 correction).** These naive ranks cover only the 10 headline measured cells (4 GSM8K + 6 CPython). The 28-row table contains **14 measured rows**: the 10 headline cells plus 4 control cells (E2 BYTE_260 2.3964, E2 BPE_2K 1.9658, E3 BPE_2K_CAP_7M 600-step 1.7898, E3 BPE_2K_CAP_7M 484-step 1.8749, all GSM8K). The **lowest observed GSM8K BPB overall is the P6 E3 `BPE_2K_CAP_7M` 600-step control at 1.7898 +/- 0.0060** (7,107,840 total params, 2.463 epochs, n=3; total-parameter-matched only, architecture not matched, GSM8K only) — not the headline `BPE_2K` 1.9024. `BPE_2K` 1.9024 is the lowest among the four headline/non-control GSM8K cells. The **lowest observed CPython BPB remains NRTF 0.3.0* 1.8010** (unmatched conditions); no single arm is measured on both datasets at a matched budget. Text elsewhere in this audit uses these bounded phrasings.

The required warning, present verbatim in the Fig02 chart and in the BPB table's rank-warning column, is:

> "These measurements are not a fully matched-budget, equal-exposure comparison. Numerical ranking does not establish tokenizer superiority."

The chart and table must never be read without that sentence.

---

## 4. The 28-row table

`PHASE10_BPB_COMPARISON.csv` contains the 18 headline cells plus 10 supporting control rows:

| Provenance group | Rows | Status |
|---|---:|---|
| P6 reference baseline (BYTE/BPE) | 6 | 4 measured, 2 not measured |
| P7 measured LM (RTF/NRTF) | 6 | 4 measured, 2 not measured |
| P8 measured LM (RTF/NRTF) | 6 | 2 measured, 4 not measured |
| P6 original lossy baselines (RTF_FLAT/NRTF_CLEANROOM) | 4 | 4 `NOT_COMPARABLE_LOSSY` |
| P6 Track E2 equal-exposure control | 4 | 2 measured, 2 `NOT_COMPARABLE_LOSSY` |
| P6 Track E3 total-parameter-matched control (architecture not matched) | 2 | 2 measured |
| **Total** | **28** | **14 MEASURED, 8 NOT_MEASURED, 6 NOT_COMPARABLE_LOSSY** |

**Missing-cell metadata (R1 M3 correction).** The 8 `NOT_MEASURED` rows (B04, B06, B13-B18) now carry `provenance_type = NOT_MEASURED` and an `lm_condition`/`notes` text that states the expected phase condition and the absence check across P6/P7/P8 LM files, rather than borrowing a measured provenance label. `structural_share_pct` is populated for all 20 non-`NOT_MEASURED` rows and is blank only for the 8 unmeasured rows (it has no meaning without a scored test stream); in particular B25 `RTF_FLAT` E2 = 49.95383060204895% (verified against all three raw E2 `result.json` files) and B26 `NRTF_CLEANROOM` E2 = 0.0% (R2 m2 correction).

The 14 measured rows include 10 headline cells and 4 control cells (E2 BYTE, E2 BPE, E3 600-step BPE_CAP, E3 484-step BPE_CAP). The 6 lossy rows are:

- RTF_FLAT 600-step GSM8K and CPython
- NRTF_CLEANROOM 600-step GSM8K and CPython
- RTF_FLAT E2 701-step GSM8K
- NRTF_CLEANROOM E2 421-step GSM8K

Their BPB cells are blank by design. Their value-known accuracy remains visible because accuracy is defined even for a lossy tokenizer, but it is not a BPB substitute.

---

## 5. Supporting controls

### 5.1 P6 Track E2 - equal exposure (~2.0 epochs, GSM8K, n=3)

| Arm | Steps | BPB | Value-known acc |
|---|---:|---:|---:|
| BYTE_260 | 1,104 | 2.396420 +/- 0.018094 | 50.557028% |
| BPE_2K | 484 | 1.965762 +/- 0.006340 | 27.435182% |
| RTF_FLAT | 701 | NOT_COMPARABLE_LOSSY | 33.677557% |
| NRTF_CLEANROOM | 421 | NOT_COMPARABLE_LOSSY | 20.381218% |

Equal exposure cuts the BPE-vs-BYTE gap from 1.0189 BPB at 600 steps to 0.4307 BPB. It does not create an RTF/NRTF BPB comparison because those arms are lossy.

**E2 schedule confound (R2 m1 disclosure).** E2 equalises epochs/token exposure (~2.0 epochs) only, **not optimizer steps, warmup or LR schedule**: BYTE_260 ran 1,104 steps (warmup 110), BPE_2K 484 (warmup 48), RTF_FLAT 701 (warmup 70), NRTF_CLEANROOM 421 (warmup 42), each with warmup `max(10, int(0.1 x max_steps))` and a cosine horizon equal to its own step count. E2 structural share is 49.953831% for RTF_FLAT and 0% for BYTE_260, BPE_2K and NRTF_CLEANROOM (populated in B23-B26; R2 m2 correction).

### 5.2 P6 Track E3 - total-parameter-matched control (architecture not matched; GSM8K, n=3)

| Arm | Steps | Epochs | BPB | Value-known acc | Params |
|---|---:|---:|---:|---:|---:|
| BPE_2K_CAP_7M | 600 | 2.463125 | 1.789767 +/- 0.005968 | 31.870670% | 7,107,840 |
| BPE_2K_CAP_7M | 484 | 1.987650 | 1.874929 +/- 0.005991 | 29.694219% | 7,107,840 |
| RTF_FLAT (original) | 600 | 1.701995 | NOT_COMPARABLE_LOSSY | 31.914166% | 7,092,736 |

The 600-step contrast matches **steps (600) and total parameters only** (7,107,840 vs 7,092,736, +15,104). **The architecture is NOT matched**: E3 widens the LM backbone to `d_model=320`, `n_layers=5`, `n_heads=8`, `ffn=1344`, giving a shared core of 6,452,480 params (backbone 6,370,560 + positional 81,920) versus RTF_FLAT's 3,225,088, while embedding/untied-head params fall to 655,360 versus 3,867,648. Exposure and sample size also differ (2.463 vs 1.702 epochs; n=3 vs n=5). It is therefore a **total-parameter-matched BPE control, not a capacity-matched or architecture-matched control**. The 600-step contrast is a near tie on value-known accuracy (+0.0435 pp RTF; denominators 249,841 of 251,156 vs 201,226 of 411,528) and has no RTF BPB; it cannot establish BPB or tokenizer-family superiority in either direction. The 484-step row is an equal-epoch context row (~1.988 vs 1.989 epochs) and is not step-matched to the 600-step RTF row (484 vs 701 steps).

**P7 RTF tokenizer-fit mismatch (audit finding).** The P7 RTF LM row (B03/B09) used `RTFTokenizerV3(split_subwords=False)` (vocab 11,996 GSM8K / 29,629 CPython), not the P7 intrinsic / P8 benchmark `RTF_0_3_0_exact_ws` fit (`split_subwords=True`; vocab 12,002 / 21,706). Its scored token stream (708,120 GSM8K; 1,547,892 CPython) therefore differs from the exact_ws benchmark encoding (711,514; 1,466,002); no rescoring was performed. The `tokens_per_byte` column for P7 RTF is the intrinsic exact_ws rate (0.975265 / 1.126794), not the P7 LM-fit rate.

---

## 6. Fairness audit of the BPB numbers

| Fairness dimension | Status | Evidence / issue |
|---|---|---|
| Same dataset and split | Partially controlled | All headline rows use the test split, but P6 BYTE/BPE and P7/P8 RTF/NRTF are different phases |
| Same tokenizer losslessness | Consistently applied | Lossy arms are excluded from BPB |
| Same parameters | **Not matched** | 3.29M to 13.08M across measured cells; E3 is total-parameter-matched only and architecture-unmatched |
| Same corpus exposure | **Not matched** | 0.552 to 2.465 epochs |
| Same optimizer steps | Partly matched | Most LM runs are 600 steps, but E2 controls use 1,104/484/701/421 and E3 has a 484-step row; E2 schedules differ |
| Same seeds / n | **Not matched** | P6 n=5; P7/P8 n=3 |
| Same harness | **Not matched across phases** | P6 reference vs P7/P8 runs; no joint P8 BPE/BYTE run |
| Same architecture | **Not matched** | Typed RTF stream, NRTF span stream, BPE subwords, BYTE tokens; E3 backbone widened |
| Same implementation language | **Not matched** | Pure-Python RTF/NRTF vs Rust BPE batch path |
| BPB numerator coverage | **Not complete raw-stream likelihood** | 256-token non-overlapping chunks; first token of each chunk not scored; 0.396%-0.607% of test tokens excluded across the 14 BPB-measured rows (up to 0.981% including the lossy no-BPB arms); all raw test bytes in denominator (see §1.1) |
| P7 RTF tokenizer fit | **Mismatched fit disclosed** | P7 RTF LM fit `split_subwords=False` (vocab 29,629 CPython) vs intrinsic/P8 `split_subwords=True` (21,706); scored 1,547,892 vs 1,466,002 tokens; no rescoring |
| Cross-architecture accuracy comparison | **Tokenization-dependent** | Value-known accuracy excludes structural T/R and UNK/special positions; denominators and target counts differ across arms (see §2 table and analysis reports); not a fairness anchor or ranking basis |
| Statistical inference | **Not supported** | No paired cross-phase tests, no confidence intervals, n=3 |
| Provenance / governance | Explicitly labelled | P6 reference, P7/P8, NRTF non-canonical all visible |

**Conclusion:** The BPB table is a **descriptive evidence table**, not a controlled tokenizer experiment. It is useful for showing the magnitude and direction of observed differences. It is not sufficient to estimate a causal tokenizer effect.

---

## 7. What the BPB evidence proves

1. Among the 4 headline measured GSM8K cells, `BPE_2K` has the lowest BPB (1.9024). Across all 14 measured rows, the lowest observed GSM8K BPB is the P6 E3 `BPE_2K_CAP_7M` 600-step control at 1.7898 (7,107,840 total params, 2.463 epochs, n=3; total-parameter-matched only, architecture not matched).
2. NRTF 0.3.0* records the lowest observed CPython BPB (1.8010), but it is non-canonical, has 1.42x the P6 BPE_2K parameter count (5,322,240 vs 3,749,376) and fewer epochs (1.381 vs 1.619), and the P6 BPE reference was not jointly re-run in P8 — so it is unmatched.
3. RTF 0.4.0 reduced CPython BPB from 2.7592 (P7) to 2.0193 (P8), a descriptive within-RTF phase change; it mixes a tokenizer-fit change (P7 RTF LM fit `split_subwords=False` vs P8 exact_ws benchmark fit), parameter increase 10.81M -> 13.08M and epoch increase 0.567 -> 0.880, so it is not an isolated architecture effect.
4. NRTF 0.3.0* reduced CPython BPB from 1.9898 (P7) to 1.8010 (P8), a descriptive within-NRTF phase change; tokenizer fit and parameters (5,322,240) are stable, while epochs rose 1.142 -> 1.381.
5. BYTE has the worst BPB despite high content accuracy, because it uses roughly one token per byte.
6. Lossy RTF/NRTF cannot be assigned a BPB, and their old low token counts are not evidence of BPB superiority.

## 8. What the BPB evidence does not prove

1. It does not prove RTF beats BPE. RTF is above the P6 BPE_2K reference on every measured BPB cell.
2. It does not prove NRTF beats BPE in general. NRTF 0.3.0* records a lower CPython BPB than the carried-forward BPE_2K reference under unmatched conditions (1.42x params, fewer epochs, non-canonical status, 600 steps only), while P7 NRTF on GSM8K (1.9679) is above BPE_2K (1.9024).
3. It does not prove a cross-dataset winner.
4. It does not prove a causal effect of tokenizer architecture, because parameters, epochs and harness differ.
5. It does not support MBPP claims, because no MBPP LM exists.
6. It does not support P8 GSM8K claims, because no P8 GSM8K LM exists.
7. It does not support statistical significance claims. The seed SDs are small, but the design confounds are larger than the differences in several cells.

---

## 9. Audit findings

| Finding | Severity | Disposition |
|---|---|---|
| BPE and BYTE are P6 references, not P8 joint runs | Major | Explicitly labelled `P6 reference baseline carried forward` |
| P8 LM covers CPython only | Major | Marked `NOT_MEASURED` for P8 GSM8K and all MBPP |
| NRTF is non-canonical | Major | Every NRTF row carries `NON_CANONICAL_INTERNAL_PROTOTYPE_*` |
| RTF/NRTF params and epochs differ from BPE | Major | Params/epochs columns and warning present |
| Naive ranks could be misread | Major | Ranks restricted to measured cells; warning on every ranked row |
| Lossy arms could contaminate BPB | Critical if unhandled | Blank BPB + `NOT_COMPARABLE_LOSSY` + separate provenance |
| n=3 vs n=5 | Moderate | Disclosed; no significance claims |
| No confidence intervals | Moderate | Disclosed; descriptive only |
| P6 reference throughput is a different harness | Moderate | Kept out of BPB table; separate throughput panels |
| BPB computed over 256-token chunks with first token excluded; denominator all raw test bytes | Major (R2 M5, corrected) | Protocol disclosed in §1.1, all analysis reports, and Fig02/Fig08 footers/reading notes (the chart source CSVs and BPB-comparison CSV rows do not each repeat the full protocol text); relabelled "BPB over scored tokens against raw test bytes", not complete raw-stream likelihood; no rescoring |
| P7 RTF LM fit `split_subwords=False` differs from benchmark `split_subwords=True` | Major (audit finding, corrected) | Disclosed in CSV notes and reports; token-stream mismatch 708,120 vs 711,514 (GSM8K) and 1,547,892 vs 1,466,002 (CPython); no rescoring |
| E3 described as "capacity-matched" despite architecture not matched | Major (R2 M3, corrected) | Relabelled "total-parameter-matched BPE control (architecture not matched)" everywhere; shared-core/embedding details added |
| Value-known accuracy over-described as "fair" cross-architecture anchor | Major (R2 M4, corrected) | Relabelled tokenization-dependent descriptive content-position accuracy; denominators/target counts disclosed; removed as ranking basis |
| E2 optimizer-step/warmup/LR-schedule confound undisclosed | Minor (R2 m1, corrected) | Disclosed in §5.1 and Phase 6 analysis |
| E2 structural share blank in B25/B26 | Minor (R2 m2, corrected) | Populated (RTF_FLAT 49.953831%, others 0%) and verified against raw E2 result files |
| "NOT_MEASURED" rows carried measured provenance labels | Minor (R1 M3, corrected) | `provenance_type = NOT_MEASURED`; expected condition and absence check in `lm_condition`/`source_ref` |
| Exact Fig02 warning claimed in rank-warning column but sentence absent | Minor (R3 m-1, corrected) | Exact sentence appended to `RANK_WARN`; validator-checked in `naive_rank_warning` |
| "Best measured GSM8K BPB" ignored E3 control / 14 measured rows | Minor (R1 M2, corrected) | Bounded wording: 4 headline cells vs 14 measured rows; E3 1.7898 noted as lowest observed GSM8K BPB under unmatched conditions |

No critical defect remains in the corrected BPB table. The table does what an evidence audit can do: it reports measured values with their provenance and refuses to turn them into a ranking.

---

## 10. BPB verdict

**BPB audit status:** `PASS_WITH_DOCUMENTED_LIMITATIONS`.

The measured BPB values are numerically correct, the lossy exclusions are correct, the missing cells are honest, and the required warning is present verbatim in both the Fig02 chart and the BPB table's rank-warning column. The central scientific limitation is not a data error; it is the design: the comparison is not matched for parameters, exposure, harness, architecture or sample size, BPB covers scored tokens rather than a complete raw stream, the P7 RTF LM tokenizer fit differs from the benchmark fit, and LM evidence covers only two of the three datasets (P8 only CPython).

**Defensible one-sentence conclusion:**

> Among headline measured cells, `BPE_2K` has the lowest GSM8K BPB (1.9024), while the E3 total-parameter-matched control is lower at 1.7898 under unmatched architecture/exposure; `NRTF 0.3.0*` records the lowest observed CPython BPB (1.8010) but is non-canonical and unmatched; RTF does not beat the BPE_2K reference on any measured BPB cell; no cross-dataset superiority claim is supported.
