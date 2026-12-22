# Phase 10 - Methodological Fairness Audit

**Audit:** Phase 10 Comprehensive RTF/NRTF Research Audit  
**Question:** Are the Phase 6/7/8 comparisons fair, and where are they not?  
**Mode:** Read-only evidence audit. No model training, benchmark campaign, package installation or historical-file modification was performed.

---

## 1. Fairness standard used in this audit

A tokenizer comparison is treated as **fair for a specific claim** only when the following are aligned or explicitly controlled:

1. Same dataset, split and preprocessing.
2. Same evaluation unit (documents, bytes, tokens) and same metric definition.
3. Lossless tokenizers only for BPB and lossless reconstruction claims.
4. Comparable total-parameter budgets, or an explicit total-parameter-matched control with architecture differences disclosed (matching total parameters alone does not match architecture or layer-wise capacity).
5. Comparable corpus exposure, or an explicit equal-exposure control (exposure matching does not equalise optimizer steps, warmup or LR schedule unless those are also controlled).
6. Comparable optimizer steps and seeds, or an explicit statement that they differ.
7. Comparable harness, hardware and repetition protocol for throughput.
8. Same architecture family for architecture-specific claims; cross-architecture LM comparisons are descriptive unless architecture is controlled.
9. Correct provenance and governance labels.
10. No causal or superiority claim beyond what the design can identify.

Phase 10 does not use a single global "fair/unfair" label. It grades each comparison separately and states the specific claim each comparison can and cannot support.

---

## 2. Dataset and split fairness

| Check | Status | Evidence |
|---|---|---|
| Same GSM8K test split across phases | PASS | 1,319 documents; P8 dataset SHA-256 recorded in `PHASE8_EXPERIMENT_REGISTER.csv` |
| Same CPython Stdlib test split | PASS | 179 documents; P8 SHA-256 recorded |
| Same MBPP test split | PASS | 257 documents; P8 SHA-256 recorded |
| Tokenizer fit/eval separation | PASS | P6/P8 scripts fit on train docs and evaluate test docs; P7 CPU script fits train and evaluates test |
| Same document count for reconstruction | PARTIAL | P6 used 200/179/200 docs; P8 used 1,319/179/257. P8 is the stronger evidence; P6 counts are labelled |
| Same preprocessing | PARTIAL | P6 RTF/NRTF are lossy representations; P7/P8 exact versions add whitespace/byte fallback. The representation changed by design |
| MBPP LM coverage | FAIL | No P6/P7/P8 MBPP LM run exists |

**Conclusion:** Dataset identity is strong, but coverage is asymmetric. Any claim that spans all three datasets must distinguish intrinsic tokenizer metrics from LM metrics.

---

## 3. Losslessness fairness

| Comparison | Status | Reason |
|---|---|---|
| BYTE vs BPE | FAIR for lossless claims | Both 100% source round-trip in P6 |
| RTF 0.3.0 vs RTF 0.4.0 | FAIR for exactness claims | Both 100% SHA-256 in P8 |
| NRTF 0.2.0* vs NRTF 0.3.0* | FAIR for exactness claims | Both 100% SHA-256 in P8 |
| RTF/NRTF exact vs legacy lossy | **NOT COMPARABLE for BPB** | Legacy arms are 0% byte-exact and emit `<unk>` |
| RTF struct_bf vs exact RTF | **NOT COMPARABLE** | struct_bf is a lossy diagnostic, 0% exact |
| Token density of lossy vs lossless arms | **NOT COMPARABLE** | Lossy arms achieve low token counts by dropping information |

Phase 10 excludes lossy arms from the lossless throughput panels and blanks their BPB. It still reports their accuracy and OOV because those are defined, but labels them as lossy.

---

## 4. BPB fairness

| Dimension | Status | Detail |
|---|---|---|
| BPB denominator and lossless requirement | DEFINED / APPLIED | Bits per raw UTF-8 test byte as denominator; only byte-exact arms receive BPB; lossy arms are `NOT_COMPARABLE_LOSSY` |
| BPB numerator coverage | **NOT COMPLETE RAW-STREAM LIKELIHOOD** | Token streams are split per document into 256-token non-overlapping chunks; chunks shorter than 2 tokens are dropped; the shifted target (`inp, tgt = xb[:, :-1], xb[:, 1:]`) never scores the first token of each chunk and context resets at chunk boundaries. All raw test bytes remain in the denominator; excluded summed test tokens are 0.396%-0.607% across the 14 BPB-measured rows (up to 0.981% including the lossy no-BPB rows; see §4.1). The metric is therefore **BPB over scored tokens against raw test bytes**; no rescoring was performed or is permitted in Phase 10 |
| Same dataset | CONTROLLED | GSM8K and CPython separately; MBPP LM not measured |
| Same phase/harness | **NOT CONTROLLED across phases** | P6 BYTE/BPE references vs P7/P8 RTF/NRTF |
| P7 RTF tokenizer fit | **MISMATCH DISCLOSED** | P7 RTF LM fit uses `split_subwords=False` (vocab 11,996 GSM8K / 29,629 CPython); P7 intrinsic and P8 benchmark `RTF_0_3_0_exact_ws` use `split_subwords=True` (12,002 / 21,706). Scored tokens 708,120 vs 711,514 (GSM8K) and 1,547,892 vs 1,466,002 (CPython); token-stream/vocab mismatch is disclosed, no rescoring |
| Same parameters | **NOT MATCHED** | 3.29M-13.08M across measured cells; P6 E3 is total-parameter-matched only and architecture-unmatched |
| Same exposure | **NOT MATCHED** | 0.552-2.465 epochs |
| Same steps and schedules | PARTIAL / CONFOUNDED | Most headline runs use 600 steps; P6 E2 uses 1,104/484/701/421 steps for BYTE/BPE/RTF/NRTF with warmup 110/48/70/42 and different cosine horizons, so E2 matches epochs only; E3 has a 484-step equal-epoch context row in addition to the 600-step row |
| Same n | **NOT MATCHED** | P6 n=5; P7/P8 n=3 |
| Same architecture | **NOT MATCHED** | Typed RTF, NRTF span, BPE subword, BYTE token; E3 backbone widened (shared core 6,452,480 vs RTF_FLAT 3,225,088) while embeddings/head shrink |
| Cross-architecture accuracy | **TOKENIZATION-DEPENDENT** | `value_known_acc` excludes structural T/R and UNK/special positions and has different target counts/denominators across arms; it is a descriptive content-position accuracy, not a fairness anchor or ranking basis |
| Statistical inference | **NOT SUPPORTED** | No paired cross-phase tests or confidence intervals |
| Required warning visible | PASS | Exact warning in Fig02 chart/SVG (chart validator) and BPB table rank-warning column for all 10 ranked rows (table validator); Fig02 source CSV carries plotted values, not warning prose |

### 4.1 Evaluation-protocol correction (R2 M5)

The source code in `TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/scripts/run_phase7_lm_check.py` and `TBAF_PHASE8_FINAL_CLOSURE_001/scripts/run_phase8_lm_bounded.py` builds chunks with `[ids[i:i+ctx] for i in range(0, max(1, len(ids)-1), ctx) if len(ids[i:i+ctx]) >= 2]` (ctx = 256, per document) and evaluates with `inp, tgt = xb[:, :-1], xb[:, 1:]`; stored BPB is `overall_nll_bits / test_bytes`, where `test_bytes` is the full raw UTF-8 test-split byte count. The first token of every chunk is never scored and chunks shorter than 2 tokens are dropped; therefore the numerator covers scored tokens only while the denominator covers all raw test bytes. Across the 14 BPB-measured rows the excluded token share is 0.396%-0.607%; the lossy no-BPB P6 NRTF_CLEANROOM GSM8K arm is higher at 1,320/134,584 = 0.9808%. Examples (CPython unless noted): BYTE_260 5,193/1,301,396 = 0.3990%; BPE_2K 1,765/429,391 = 0.4110%; P7 RTF 6,156/1,554,048 LM-fit raw tokens = 0.3961%; P8 RTF 3,632/907,422 benchmark-encoded tokens = 0.4003%; P8 NRTF 2,153/526,495 = 0.4090%; P6 RTF_FLAT 1,406/338,014 = 0.4160%; P6 NRTF_CLEANROOM 646/142,100 = 0.4546%; GSM8K P6 NRTF_CLEANROOM 1,320/134,584 = 0.9808%. Full per-row counts are tabulated in `PHASE10_BPB_COMPARISON_AND_AUDIT.md` §1.1. This audit labels the metric "BPB over scored tokens against raw test bytes" and does not describe it as a complete raw-stream likelihood. Rescoring was not performed because Phase 10 is an audit of preserved evidence only.

**Conclusion:** The BPB table is acceptable only as a **descriptive, provenance-labelled evidence table over scored tokens against raw test bytes**. It is not a controlled causal experiment, and it is not a complete raw-stream likelihood. The phrase "not a fully matched-budget, equal-exposure comparison" is not boilerplate; it is the correct interpretation.

---

## 5. Parameter and exposure fairness

### 5.1 Parameters

| Arm | GSM8K params | CPython params | Note |
|---|---:|---:|---|
| BYTE_260 | 3,291,648 | 3,291,648 | Smallest |
| BPE_2K | 3,749,376 | 3,749,376 | Compact |
| BPE_2K_CAP_7M | 7,107,840 | - | Total-parameter-matched control only; architecture NOT matched (shared core 6,452,480 vs RTF_FLAT 3,225,088; embedding/head 655,360 vs 3,867,648) |
| RTF_FLAT 0.2.1 | 7,092,736 | 19,291,648 | Lossy |
| RTF 0.3.0 | 6,296,064 | 10,810,112 | P7 |
| RTF 0.4.0 | - | 13,080,064 | P8 CPython only |
| NRTF 0.2.0* | 5,322,240 | 5,322,240 | Non-canonical |
| NRTF 0.3.0* | - | 5,322,240 | Non-canonical |

The measured BPB cells span a **3.98x parameter range** (3.29M to 13.08M). The RTF 0.4.0 CPython result has 3.98x BYTE's parameters and 3.49x BPE's. The NRTF 0.3.0* CPython result has 1.42x the carried-forward P6 BPE_2K reference's parameters (5,322,240 vs 3,749,376; +1,572,864, +41.95%), not fewer. None of the headline measured cells is a parameter-matched comparison. P6 E3 is the only total-parameter-matched control (7,107,840 vs 7,092,736; +15,104); it is **not architecture-matched**: the backbone is widened to `d_model=320`, `n_layers=5`, `n_heads=8`, `ffn=1344`, raising the shared core to 6,452,480 versus RTF_FLAT's 3,225,088 while embedding/untied-head parameters fall to 655,360 versus 3,867,648.

### 5.2 Exposure

| Arm | GSM8K epochs | CPython epochs |
|---|---:|---:|
| BYTE_260 | 1.082795 | 0.552406 |
| BPE_2K | 2.465242 | 1.619465 |
| RTF 0.3.0 | 1.153130 | 0.566847 |
| RTF 0.4.0 | - | 0.880405 |
| NRTF 0.2.0* | 1.931425 | 1.141558 |
| NRTF 0.3.0* | - | 1.380747 |

The measured BPB cells span **0.552 to 2.465 epochs**, a 4.46x range. The P6 E2 control is the only equal-exposure comparison, and it covers only GSM8K and only the P6 arms. It does not rescue the P7/P8 cross-tokenizer comparison. In particular, P8 CPython NRTF 0.3.0* has 1.42x the P6 BPE_2K reference's parameters but **fewer** epochs (1.381 vs 1.619).

**E2 schedule confound (R2 m1).** E2 equalises epochs/token exposure only, not optimizer updates or learning-rate schedules. Its step counts are BYTE_260 1,104, BPE_2K 484, RTF_FLAT 701 and NRTF_CLEANROOM 421; warmup is `max(10, int(0.1 x max_steps))` = 110/48/70/42 steps respectively, and each arm's cosine-decay horizon equals its own step count. E2 is therefore an equal-epoch/token-exposure control with different optimizer steps, warmup and schedules.

### 5.3 What the P6 controls do establish

- **E2:** Equalising to ~2.0 epochs reduces the BPE-vs-BYTE BPB gap from 1.0189 to 0.4307 BPB. Exposure is a real confound, while optimizer-step/schedule differences remain confounded.
- **E3:** Matching total parameters to RTF_FLAT's ~7.09M (architecture NOT matched) produces a near tie on GSM8K value-known accuracy (BPE_2K_CAP_7M 31.8707% [targets 249,841/251,156] vs RTF_FLAT 31.9142% [201,226/411,528], n=3 vs n=5, no equivalence test) and a lossless BPE BPB of 1.7898. RTF has no BPB because RTF_FLAT is lossy.
- **E1:** RTF_FACTORED_V2 improves RTF's own content accuracy, but remains lossy and cannot produce BPB.

These controls improve the Phase 6 analysis, but they do not create a matched-budget, matched-architecture multi-corpus comparison for Phase 7/8.

---

## 6. Throughput fairness

| Comparison | Status | Reason |
|---|---|---|
| P8 RTF 0.3.0 vs 0.4.0 | FAIR | Same P8 harness, same test split, repeat=5, exact only |
| P8 NRTF 0.2.0* vs 0.3.0* | FAIR | Same P8 harness, same test split, repeat=5, exact only |
| P8 RTF vs NRTF | PARTIAL | Same harness, different architectures and token streams |
| P6 BYTE/BPE vs P8 RTF/NRTF | **NOT COMPARABLE** | Different corpus slice, harness, repeat count |
| Legacy lossy decode vs exact decode | **NOT COMPARABLE** | Different decode semantics (symbol/string vs raw byte) |
| P7 original CPU numbers vs P8 re-benchmarks | PARTIAL | Different harness; Fig07 uses P8 re-benchmarks for both versions |
| Pure Python vs Rust batch | **NOT COMPARABLE as an implementation ranking** | Different languages/runtimes |

The P8 controlled lossless panel is internally controlled (same harness, split and repeat=5). The P6 BYTE/BPE reference panel is internally controlled but uses a different harness, corpus slice and protocol. Cross-panel ranking is not valid.

---

## 7. Statistical fairness

### 7.1 Sample sizes

- P6 original reference: n=5 seeds.
- P6 remediation: n=3 seeds for E1/E2/E3.
- P7: n=3 seeds.
- P8: n=3 seeds.

A difference between an n=5 cell and an n=3 cell has no paired test and no pooled variance estimate. The seed SDs are reported, but they describe optimization-seed jitter on a fixed split, not population generalization.

### 7.2 What is missing

- No confidence intervals for BPB or accuracy.
- No paired cross-phase tests.
- No equivalence test for the RTF_FLAT vs BPE_CAP near tie.
- No multiple-comparison correction for the Phase 10 descriptive ranks.
- No power analysis for the n=3 cells.

### 7.3 Consequence

Phase 10 reports means and seed SDs as descriptive statistics. It does **not** label any difference "significant", "robust" or "proven" unless the source phase performed an appropriate test and the test is within-phase. The P6 remediation's paired analytical tests are within Phase 6 and are not reused as cross-phase evidence.

---

## 8. Architectural fairness

| Pair | Architectural comparability | Assessment |
|---|---|---|
| BYTE vs BPE | Both lossless, different token units | Reasonable for compression/BPB; not identical |
| BPE vs RTF | BPE subwords vs typed `[T,R,V]` pairs | **Different token semantics**; BPB still defined if both lossless, but token-level accuracy is not directly comparable |
| BPE vs NRTF | BPE subwords vs AWW spans + byte fallback | Different token semantics; NRTF non-canonical |
| RTF vs NRTF | Independent architectures | Zero cross-imports; same LM harness in P7/P8 but different streams |
| RTF overall acc vs BPE overall acc | **Invalid** | RTF has ~50% structural positions; BPE has none |
| RTF value-known acc vs BPE value-known acc | Descriptive only | Content-position accuracy excluding structural T/R and UNK/special positions, but target counts/denominators, token units, model parameters, exposure and LM architecture differ; not a fairness anchor or ranking basis |

The only per-byte likelihood metric defined across lossless arms is BPB, and even that is confounded by parameters, exposure, phase/harness, architecture, n, and the 256-token chunking/first-token-exclusion protocol (§4.1). `value_known_acc` is **not** a "fair" or "only defensible" cross-architecture accuracy metric: it is a tokenization-dependent descriptive content-position accuracy with different target counts and denominators across arms (e.g. P6 GSM8K BYTE_260 727,372/728,686 vs BPE_2K 249,841/251,156 vs RTF_FLAT 201,226/411,528 vs NRTF_CLEANROOM 123,936/133,264), and it cannot serve as a fairness anchor or basis for ranking. Both metrics answer bounded descriptive questions only.

---

## 9. Provenance and governance fairness

| Check | Status | Evidence |
|---|---|---|
| P6 BYTE/BPE labelled carried forward | PASS | `P6 reference baseline carried forward`; Fig02 hatched |
| P7/P8 measured labelled by phase | PASS | `P7 measured` / `P8 measured` |
| NRTF labelled non-canonical | PASS | `NON_CANONICAL_INTERNAL_PROTOTYPE_0_1_0/0_2_0/0_3_0` |
| DEF-P7-01 annotated, raw file untouched | PASS | Raw JSON preserved; Phase 10 uses run_id/arm |
| Lossy arms separated | PASS | `NOT_COMPARABLE_LOSSY`, separate panels |
| P6/P8 throughput harness difference labelled | PASS | Condition strings in Fig03/04 source CSVs |
| BPB evaluation protocol disclosed | PASS | 256-token non-overlapping chunks, first token of each chunk not scored, chunks <2 dropped, all raw test bytes in denominator, context resets; excluded token counts tabulated; relabelled "BPB over scored tokens against raw test bytes"; no rescoring |
| P7 RTF LM tokenizer-fit mismatch disclosed | PASS | `split_subwords=False` LM fit (11,996/29,629 vocab) vs `split_subwords=True` exact_ws (12,002/21,706); scored-token mismatch disclosed in CSV notes, reports, Fig10; raw JSON untouched |
| Exact Fig02 warning present in chart/SVG and BPB-table `naive_rank_warning` field | PASS | `validate_phase10.py` asserts the exact sentence in the Fig02 SVG; `validate_phase10_tables.py` asserts the same sentence in all 10 ranked `PHASE10_BPB_COMPARISON.csv` rows; Fig02 source CSV contains plotted values and numeric fields, not warning prose |
| NOT_MEASURED rows carry absence provenance | PASS | `provenance_type=NOT_MEASURED`, expected condition and absence check stated, no borrowed measured provenance label |
| Phase 9 authorization | PASS | None; Phase 8 closed, Phase 10 is an audit only |
| Historical files modified | PASS | None |

The governance record is unusually strong for a research programme of this size. The main weakness is not honesty of labels; it is the absence of the experiments needed to fill the labelled gaps.

---

## 10. Three-reviewer critical review (actual record)

Three read-only critical reviewer passes were conducted for Phase 10:

- **Reviewer 1 (R1):** P6/P7/P8 evidence fidelity, numerical accuracy, provenance, chart correctness.
- **Reviewer 2 (R2):** BPB mathematics, parameter/exposure matching, statistical validity, architecture comparability.
- **Reviewer 3 (R3):** publication readiness, reproducibility, limitations, NRTF governance, presentation.

Initial reviews were returned on 2026-12-20. Post-correction re-reviews were returned by R2 on 2026-12-21 and by R1 and R3 on 2026-12-22. Each reviewer worked read-only against the preserved evidence and Phase 10 artifacts. The findings, disagreements, resolutions and checks below summarize actual reviewer responses; no participation or verdict is imputed. Final classification of every initial and newly introduced finding is **Corrected and verified**; none remains **Partially corrected**, **Unresolved** or **Not independently verified**. The two governance items still pending at the R3 re-review (the manifest and this record/Final Decision Section 6) were completed during finalization on 2026-12-22 and independently checked as recorded in `PHASE10_FINAL_DECISION.md` Section 6.

### 10.1 Reviewer 1 — evidence, numerical accuracy, provenance, charts

**Initial verdict:** `PASS_WITH_MINOR_ISSUES` (0 critical, 0 major, 5 minor). R1 found the numerical content of the 28-row master table, 28-row BPB table, 10 source CSVs and 10 charts accurate against P6/P7/P8 evidence and confirmed that raw DEF-P7-01 labels were untouched and correctly annotated in Phase 10.

| ID | Initial finding | Final status | Resolution verified in re-review |
|---|---|---|---|
| R1 M1 | Fig08/Master overgeneralized "shared LM core = 3,225,088" to E3 `BPE_2K_CAP_7M` and omitted the E3 7.11M arm | **Corrected and verified** | E3 shared core 6,452,480 (backbone 6,370,560 + positional 81,920), embedding/untied head 655,360, total 7,107,840, architecture not matched; baseline core 3,225,088 retained only for non-E3 arms. Verified against raw E3 config/runs and current Fig08 SVG/PNG. |
| R1 M2 | "Lowest BPB" summaries omitted measured E3/E2 control cells without a scope qualifier | **Corrected and verified** | Headline claims limited to the four headline GSM8K cells / 14 measured rows; E3 600-step control 1.7898 and 484-step control 1.8749 surfaced as observed values with unmatched-architecture caveats. |
| R1 M3 | Eight `NOT_MEASURED` BPB rows carried measured-style provenance/condition text and incomplete absence-check references | **Corrected and verified** | Rows B04, B06 and B13-B18 now use `provenance_type=NOT_MEASURED`, expected-condition plus "no run exists" text, blank numeric BPB, and P6/P7/P8 absence-check references including P8 CPython-only scope. Raw absence checks confirmed. |
| R1 M4 | Validation accounting omitted six boolean checks from `evidence_value_checks.csv` | **Corrected and verified** | `evidence_value_checks.csv` now has 665 rows: 606 value-vs-evidence + 59 derived consistency, of which 659 are numeric and 6 boolean; total 1,097 chart checks, 0 failed; table checks 36/36. |
| R1 M5 | Fig02 MBPP callout occluded rotated `NOT MEASURED` labels (cosmetic) | **Corrected and verified** | Callout moved to the top of the MBPP panel and visually confirmed clear of all rotated annotations. |

**Disagreements and resolution:** R1 disagreed with the unqualified shared-core/vocab-only parameter statement, unscoped lowest-BPB summaries, measured-style provenance on unmeasured rows, incomplete validation export, and the Fig02 callout position. All five were corrected and confirmed in the re-review. R1 found no disagreement on measured values, status counts, exact warning, lossy exclusions or governance labels.

**Post-correction re-review verdict:** `PASS` — all five minor findings **Corrected and verified**; no new defects. R1 independently recomputed tables/source CSVs/plot log, rechecked raw evidence absence and E3 architecture, reconciled validation counts, parsed PNG headers/DPI, inspected all 10 current PNGs and SVG text, and confirmed only administrative finalization remained.

### 10.2 Reviewer 2 — BPB math, matching, statistics, architecture

**Initial verdict:** `FAIL — MAJOR CORRECTIONS REQUIRED` (0 critical, 5 major, 4 minor). R2 found no fabricated values and agreed the central no-superiority conclusion was supported, but identified major methodological/disclosure and governance defects.

| ID | Initial finding | Final status | Resolution and verification |
|---|---|---|---|
| R2 M1 | Claimed completed three-reviewer passes with recorded findings while Section 10 was a placeholder | **Corrected and verified** | Present-tense claims now match the actual record. At the 2026-12-21 re-review this was **Partially corrected** pending Section 10, Final Decision Section 6 and the manifest; all three were completed on 2026-12-22 and verified (this section; Section 6; 62-entry manifest, 0 mismatches). |
| R2 M2 | Phase 8 analysis reversed NRTF 0.3.0 parameter/epoch comparison ("fewer parameters, more epochs") | **Corrected and verified** | Corrected to 5,322,240 vs 3,749,376 params (1.42x, +41.95%) and fewer epochs (1.380747 vs 1.619465); "lowest observed CPython BPB" wording bounded. |
| R2 M3 | E3 called "capacity-matched"; `n_layers=8`; shared-core claim wrong for E3 | **Corrected and verified** | E3 relabelled total-parameter-matched only / architecture NOT matched; `n_layers=5`; shared core 6,452,480 vs 3,225,088; embeddings/head 655,360 vs 3,867,648; +15,104 total params. Verified from raw E3 config/runs. |
| R2 M4 | `value_known_acc` overstated as a "fair" cross-tokenizer accuracy metric | **Corrected and verified** | Relabelled tokenization-dependent descriptive content-position accuracy with target counts/denominators; removed as fairness anchor or ranking basis; E3 near tie not presented as fair parity. |
| R2 M5 | Stored BPB omits the first token of every 256-token chunk; protocol undisclosed | **Corrected and verified** | Uniform disclosure of per-document 256-token non-overlapping chunks, chunks <2 dropped, first token per chunk unscored, context resets, all raw UTF-8 bytes in denominator (GSM8K 729,560; CPython 1,301,038); metric relabelled **BPB over scored tokens against raw test bytes**, not complete raw-stream likelihood; no rescoring. |
| R2 m1 | E2 optimizer-step/warmup/LR-schedule confound undisclosed | **Corrected and verified** | Disclosed steps 1,104/484/701/421, warmup 110/48/70/42, differing cosine horizons; E2 matches epochs/exposure only. |
| R2 m2 | E2 `structural_share_pct` blank for B25/B26 | **Corrected and verified** | Populated from raw runs: B25 49.953830602048946%, B26 0.0%; master/BPB tables validated. |
| R2 m3 | Fig06 "Matched-Budget" filename/title overstated the comparison | **Corrected and verified** | Fig06 title/qualifier now state steps-matched / total-parameter-matched only, architecture NOT matched, exposure differs, no equivalence test; legacy stem retained with explicit traceability note. |
| R2 m4 | Historical P7 "dramatically outperforming BYTE_260" overclaim not explicitly flagged | **Corrected and verified** | P7 analysis and BPB audit now flag it as cross-budget/cross-phase descriptive, not matched-budget superiority; P7 RTF LM tokenizer-fit mismatch disclosed. |

**New defects found by R2 during re-review and follow-ups:**

| ID | New defect | Final status | Resolution |
|---|---|---|---|
| R2 N1 | "four lossy rows" listed six comparison IDs | **Corrected and verified** | Corrected to six lossy rows representing four unique dataset x tokenizer streams; independently confirmed. |
| R2 N2 | Claimed every BPB CSV row repeats the protocol; residual "CSV notes" wording in audit/catalog | **Corrected and verified** | Corrected to state §1.1/footnotes/reading notes carry the full or core protocol; CSV rows carry row-specific caveats only (B03/B09 note no rescoring). Both residual passages verified by R2 follow-up. |
| R2 N3 | Aggregate exclusion range conflated lossy no-BPB arms with BPB-measured rows | **Corrected and verified** | Now consistently 0.396%-0.607% across the 14 BPB-measured rows, up to 0.981% including lossy no-BPB arms; recomputed min 0.3961%, max 0.6067% measured, 0.9808% lossy. |
| R2 N4 | NRTF epoch comparator ambiguous in Tokenizer Comparison | **Corrected and verified** | Comparator now named explicitly: NRTF 1.381 epochs is fewer than P6 BPE_2K 1.619, more than RTF 0.4.0 0.880. |
| R2 N5 | N4 edit misattributed P7 NRTF 0.2.0* GSM8K BPB 1.9679 to NRTF 0.3.0* | **Corrected and verified** | NRTF 0.3.0* GSM8K is now stated `NOT MEASURED` (P8 CPython-only); P7 NRTF 0.2.0* 1.9679 is attributed separately. Independently confirmed by R2. |

**Post-correction re-review verdict:** `CONDITIONAL PASS — substantive corrections verified; minor defects and governance finalization required.` R2 independently verified M2-M5, m1-m4, N1-N5 and residual wording; only M1's governance finalization remained. That finalization was completed on 2026-12-22 and verified as described above. R2's checks included raw recomputation of means/SDs/params/epochs/n/BPB, status/rank checks, raw token-count and protocol checks, E2 schedule and E3 config inspection, Fig06/08/09 verification, and reconciliation of table/source/validation counts.

### 10.3 Reviewer 3 — publication readiness, reproducibility, limitations, NRTF governance

**Initial verdict:** `PASS_WITH_BOUNDED_LIMITATIONS` (conditional; 0 critical, 2 major, 5 minor). R3 confirmed the bounded scientific audit, NRTF non-canonical governance, limitations and numeric fidelity held up, while withholding final publication/reproducibility certification until the manifest and reviewer record existed.

| ID | Initial finding | Final status | Resolution and verification |
|---|---|---|---|
| R3 M-1 | `PHASE10_MANIFEST.sha256` claimed but absent | **Corrected and verified** | Pending at R3 re-review; manifest generated on 2026-12-22 after final edits and independently verified: 62 entries, 0 missing, 0 extra, 0 SHA-256 mismatches. |
| R3 M-2 | Reviewer record absent while reports claimed it existed | **Corrected and verified** | Pending at R3 re-review; this actual Section 10 and Final Decision Section 6 are populated from reviewer outputs and final checks; no pre-filled participation. |
| R3 m-1 | Exact Fig02 warning absent from BPB CSV rank-warning field | **Corrected and verified** | Exact sentence appended to all 10 ranked BPB rows' `naive_rank_warning`; table validator checks it; chart validator checks the Fig02 SVG. |
| R3 m-2 | Validation accounting inconsistencies; source-row total stated as 158 | **Corrected and verified** | Reconciled to 168 source rows; 1,097 checks; 665 evidence/derived = 606 value + 59 derived (659 numeric + 6 boolean); 376/376 plotted; 36/36 table checks. |
| R3 m-3 | Validation timestamp hardcoded and stale | **Corrected and verified** | Validator emits `datetime.now().astimezone().isoformat(...)`; final timestamp is recorded in `Validation/validation_summary.json`. |
| R3 m-4 | Catalog claimed identical CSV/PNG/SVG stems although three CSV stems differ | **Corrected and verified** | Catalog Section 1.1 documents the three source-CSV stem exceptions (Fig05, Fig07, Fig08); per-chart tables and validator mappings match actual files. |
| R3 m-5 | "NRTF wins CPython" shorthand | **Corrected and verified** | Replaced with "lowest observed CPython BPB under unmatched conditions" wording throughout; no forbidden winner phrasing found. |

**New defects found by R3 during re-review:**

| ID | New defect | Final status | Resolution |
|---|---|---|---|
| R3 N-1 | Nine statements falsely claimed the exact Fig02 warning appears in Fig02 source-CSV metadata (and one catalog parenthetical repeated it) | **Corrected and verified** | All statements corrected to locate the warning only in Fig02 chart/SVG and BPB-table `naive_rank_warning`; Fig02 source CSV documented as carrying plotted values/numeric fields. R3 follow-up confirmed **Corrected and verified**, no residual defect. |
| R3 N-2 | False claims that BPB protocol disclosure appears in CSV notes/metadata | **Corrected and verified** | Audit/catalog wording corrected to §1.1, footnotes and reading notes; CSVs carry row-specific caveats/values only. Confirmed by R3 re-review. |

**Post-correction re-review verdict:** `PASS_WITH_BOUNDED_LIMITATIONS` remains supportable: all initial minor findings m-1 to m-5 and new defects N-1/N-2 **Corrected and verified**; no critical or numerical/scientific-data defects. R3's re-review left only the two intentionally pending governance items M-1/M-2, both completed and verified at finalization. R3's checks included artifact inventory, report inspection, validation-artifact reconciliation, raw evidence spot checks, NRTF governance scans, source/table CSV warning/protocol scans, and targeted visual inspection; it did not rerun validators or OCR every chart label.

### 10.4 Disagreements, resolution and scope limits

- **Severity disagreement (R1 vs R2/R3):** R1 initially returned `PASS_WITH_MINOR_ISSUES` while R2 returned `FAIL — MAJOR CORRECTIONS REQUIRED` and R3 withheld final publication certification. There was no disagreement on measured values. The substantive R2 majors (BPB protocol, E3 architecture/matching, `value_known_acc`, P7 fit mismatch, and review-record claims) and R3 governance items were corrected; R2's re-review verified the substantive corrections, R1's re-review passed all findings, and finalization closed R2 M1 and R3 M-1/M-2.
- **Warning-location disagreement (R3):** R3 first found the exact warning missing from the BPB rank-warning field, then later found residual false statements placing it in Fig02 CSV metadata (N-1). The table warning was added and all metadata claims were corrected and verified by R3 follow-up.
- **Governance certification condition (R3):** The record and manifest were intentionally finalized last; both now exist and were independently verified. No reviewer disagreement remains open.
- **Review scope:** all three reviews were read-only inspections with independent in-memory recomputation where performed; none reran tokenizers, training, inference, benchmarks, package installs, validators or Git commands. Their scope confirms reporting fidelity and methodological honesty, not adequacy of the underlying unmatched experiment design.

### 10.5 Review bottom line

All critical, major and minor findings from R1, R2 and R3 are closed as **Corrected and verified**; no finding is left **Partially corrected**, **Unresolved** or **Not independently verified**. The reviewers agree that the evidence supports a bounded engineering/negative-result account with **no overall winner and no RTF/NRTF tokenizer-superiority claim**. Remaining limitations are scientific/design/governance limits of the underlying P6/P7/P8 evidence, not reporting defects.

## 11. Fairness verdict by claim

| Claim | Fairness verdict | Allowed wording |
|---|---|---|
| RTF 0.4.0 is byte-exact on 1,755 docs | **FAIR** | "Validated on the tested corpora" |
| NRTF 0.3.0 is byte-exact on 1,755 docs | **FAIR** | "Validated as a non-canonical prototype" |
| RTF 0.4.0 improved P7 -> P8 within RTF | **FAIR** | "Within-version improvement under the P8 harness" |
| NRTF 0.3.0 improved P7 -> P8 within NRTF | **FAIR** | "Within-prototype improvement under the P8 harness" |
| NRTF 0.3.0* records the lowest observed CPython BPB | **BOUNDED DESCRIPTION ONLY** | Add 1.42x BPE parameters, fewer epochs (1.381 vs 1.619), non-canonical, P6 reference not jointly re-run, n=3 vs n=5, BPB-over-scored-tokens protocol, no superiority claim |
| BPE_2K has the lowest BPB among the 4 headline GSM8K cells | **BOUNDED DESCRIPTION ONLY** | Add P6-reference/n=5 caveat; disclose E3 `BPE_2K_CAP_7M` 600-step control at 1.7898 (total-parameter-matched only, architecture not matched, 2.463 epochs) as the lowest observed GSM8K BPB overall |
| RTF_FLAT vs E3 BPE_2K_CAP_7M is a near tie | **BOUNDED DESCRIPTION ONLY** | Total-parameter-matched (7.1078M vs 7.0927M), architecture NOT matched; value-known denominators 249,841/251,156 vs 201,226/411,528; n=3 vs n=5; no lossless RTF BPB; no equivalence test |
| RTF beats BPE on token efficiency | **NOT SUPPORTED** | Do not claim |
| NRTF beats BPE in general | **NOT SUPPORTED** | Do not claim |
| RTF overall accuracy beats BPE | **INVALID** | Structural inflation (~50% structural positions); use descriptive `value_known_acc` with denominator caveat, not a fairness anchor |
| Any arm is the overall winner | **NOT SUPPORTED** | Use multidimensional trade-off language |
| MBPP LM performance | **NOT MEASURED** | Do not claim |
| P8 GSM8K LM performance | **NOT MEASURED** | Do not claim |
| NRTF is canonical | **NOT VALIDATED** | Do not claim |

---

## 12. Methodological bottom line

The Phase 6/7/8 programme is methodologically stronger than a typical tokenizer comparison because it:

- preserves historical evidence;
- separates lossy and lossless arms;
- decomposes structural from content accuracy;
- adds equal-exposure and total-parameter-matched controls (with architecture differences disclosed);
- uses fixed seeds and byte-exact reconstruction;
- validates charts against source CSVs;
- documents provenance and governance.

It is still not a fully controlled tokenizer tournament because it lacks:

- a matched multi-corpus LM campaign;
- equal parameters, architecture and exposure across all arms;
- a complete raw-stream BPB likelihood (the stored metric excludes each chunk's first token while keeping all raw bytes in the denominator);
- P8 BPE/BYTE reruns;
- MBPP LM;
- external replication;
- NRTF canonical clearance.

**Fairness verdict:** `PARTIALLY_FAIR_BUT_HONESTLY_BOUNDED` (meaning the evidence is honestly bounded and only partly controlled; it is not a controlled tokenizer tournament). The evidence is sufficient for an engineering/negative-result paper and insufficient for a superiority claim.
