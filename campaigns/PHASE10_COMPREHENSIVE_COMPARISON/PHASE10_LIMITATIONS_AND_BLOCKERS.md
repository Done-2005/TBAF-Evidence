# Phase 10 - Limitations and Blockers

**Audit:** Phase 10 Comprehensive RTF/NRTF Research Audit  
**Purpose:** Consolidated, explicit register of what limits the Phase 6/7/8 evidence, which limits are hard publication blockers, and what Phase 10 did about each. No limitation here was removed by re-labelling or re-plotting.

---

## 1. Severity definitions

| Level | Meaning |
|---|---|
| **BLOCKER** | The evidence cannot support a class of claim until a new, separately authorized experiment or governance decision occurs. No amount of Phase 10 formatting can fix it. |
| **MAJOR LIMITATION** | The evidence is usable for bounded descriptive claims, but any strong/publication claim must carry this caveat in the abstract, figure or table. |
| **MODERATE LIMITATION** | Affects precision or generalizability; disclosed in methods/limitations. |
| **MINOR / BOOKKEEPING** | Does not change conclusions; documented to preserve provenance. |

---

## 2. Hard blockers

### B-01 - No matched-parameter-budget, equal-exposure, architecture-matched multi-corpus LM comparison

**Level: BLOCKER for tokenizer-superiority claims.**

The headline comparisons combine:

- parameters from 3.29M to 13.08M (3.98x range among measured BPB cells);
- corpus exposure from 0.552 to 2.465 epochs (4.46x range);
- different harness generations (P6 BYTE/BPE vs P7/P8 RTF/NRTF);
- different seed counts (P6 n=5; P7/P8 n=3);
- different token streams and architectures.

Phase 6 E2 equalised epochs/token exposure only for GSM8K and only for P6 arms, two of which were lossy; optimizer steps (1,104/484/701/421), warmup (110/48/70/42) and cosine schedules still differed. Phase 6 E3 matched **total parameters only** (7,107,840 vs 7,092,736; +15,104) for GSM8K BPE_2K_CAP_7M vs RTF_FLAT; the architecture was NOT matched (widened BPE backbone: shared core 6,452,480 vs RTF_FLAT 3,225,088; embedding/untied head 655,360 vs 3,867,648), RTF_FLAT was lossy with no BPB, exposure differed (2.463 vs 1.702 epochs), and n differed (3 vs 5). Neither control creates a matched-budget/architecture multi-corpus lossless tokenizer tournament.

**Why it matters:** The observed CPython BPB ordering (NRTF 0.3.0* 1.8010 < BPE_2K 1.9255 < RTF 0.4.0 2.0193) cannot be attributed to tokenizer architecture because parameter count (NRTF has 1.42x BPE_2K's parameters), exposure (NRTF 1.381 vs BPE 1.619 epochs), phase/harness and architecture differ; the BPB numerator also excludes each 256-token chunk's first token while keeping all raw test bytes in the denominator.

**Current handling:** Every BPB table and chart carries the exact warning:

> "These measurements are not a fully matched-budget, equal-exposure comparison. Numerical ranking does not establish tokenizer superiority."

**What would remove it:** A single pre-registered, jointly run campaign with fixed dataset/split, matched parameter budget (or multiple budgets), matched byte/token exposure, matched optimizer/token budget, multiple seeds, all four tokenizer families, and BPE/BYTE rerun in the same harness. Not authorized in Phase 10.

### B-02 - Incomplete LM coverage: P8 CPython only; no MBPP LM anywhere

**Level: BLOCKER for any all-dataset or P8 GSM8K/MBPP LM claim.**

- Phase 6 LM: GSM8K + CPython only.
- Phase 7 LM: GSM8K + CPython only.
- Phase 8 LM: CPython only (RTF 0.4.0 + NRTF 0.3.0, 3 seeds, 600 steps).
- MBPP LM: **NOT MEASURED** in any phase.
- P8 GSM8K RTF/NRTF: **NOT MEASURED**.

The intrinsic tokenizer results cover all three datasets, but LM performance does not.

**Current handling:** `NOT_MEASURED` cells in `PHASE10_MASTER_COMPARISON.csv`, `PHASE10_BPB_COMPARISON.csv`, Fig02 and Fig08. No interpolation, proxy or carry-over is used.

**What would remove it:** New LM runs on MBPP (all relevant lossless arms) and on GSM8K for RTF 0.4.0 and NRTF 0.3.0. Not authorized.

### B-03 - NRTF canonical identity and rights unresolved (G14 PARTIAL)

**Level: BLOCKER for any canonical NRTF claim or production recommendation.**

NRTF 0.1.0, 0.2.0 and 0.3.0 are `NON_CANONICAL_INTERNAL_PROTOTYPE_*`. Phase 8 claim `P8-CLM-08` (NRTF canonical identity/rights) is `NOT_VALIDATED`. Closure gate G14 is `PARTIAL`; all other gates G1-G13, G15-G17 are PASS. The AWW span/prototype lineage raises unresolved identity, ownership and rights questions.

Engineering validation does not resolve governance. The NRTF numbers are research evidence only.

**Current handling:** Every NRTF chart label, row, table and report uses the non-canonical status or `*` with explicit prototype identifier. Fig10 governance column marks `canonical rights NOT_VALIDATED (G14 PARTIAL)`. No canonical NRTF claims are made.

**What would remove it:** A governance/legal/identity decision clearing NRTF for the intended use, plus explicit canonical designation if any. Not an experimental task and not authorized.

### B-04 - Lossy legacy arms cannot produce comparable BPB or lossless throughput

**Level: BLOCKER for comparing RTF 0.2.1 / NRTF 0.1.0 / RTF struct_bf on BPB or lossless decode.**

- RTF 0.2.1 is 0% byte-exact and emits 0.83%-5.24% `<unk>`.
- NRTF 0.1.0 is 0% byte-exact and emits 5.95%-27.90% `<unk>`.
- RTF 0.4.0 `struct_bf` is a lossy structural-backoff diagnostic, 0% exact.
- Therefore their low token counts and fast symbol decode cannot be compared with BPE/BYTE/exact RTF/exact NRTF on lossless BPB or byte-exact throughput.

**Current handling:** `NOT_COMPARABLE_LOSSY` in BPB/Fig06; lossy legacy decode isolated in Panel C of Fig04; Fig05 shows exactness 0% separately; Fig01 includes lossless arms only.

**What would remove it:** Not a defect to fix; lossy baselines remain historical context only. No lossless BPB exists or should be fabricated for them.

### B-05 - No same-harness P8 BYTE/BPE rerun; P6 reference is carried forward

**Level: BLOCKER for cross-harness speed ranking and a strict all-arm BPB experiment.**

P6 BYTE/BPE reference results come from a different phase/harness and a different CPU corpus slice (3.64 MB CPython N=500 batch, repeat=10) than P8 (1.30 MB whole CPython test split, repeat=5). P6 BYTE/BPE are lossless and are legitimate reference baselines for their phase, but not joint P8 controls.

**Current handling:** P6 reference rows are flagged in master/BPB tables, hatched in Fig02, placed in separate Fig03/04 panels, and never ranked against P8 in a shared axis. Fig10 uses separate `encode_p6_ref_mb_s` and `encode_p8_controlled_mb_s` columns.

**What would remove it:** Joint P8-harness BYTE/BPE runs and same-harness BPE/BYTE LM runs. Not authorized.

---

## 3. Major limitations

### L-01 - Descriptive, not causal, BPB and accuracy comparisons

Measured BPB cells are useful for describing observed values but cannot identify a causal tokenizer effect. Parameters, epochs, harness, n and architecture covary with tokenizer family. This is the core methodological limitation and is disclosed in the BPB audit, fairness audit and Fig02 warning. In addition, stored BPB is `overall_nll_bits / test_bytes` with per-document 256-token non-overlapping chunks, chunks <2 tokens dropped, `inp, tgt = xb[:, :-1], xb[:, 1:]`, and context resets: the first token of every chunk is never scored and 0.396%-0.607% of test tokens are excluded across the 14 BPB-measured rows (up to 0.981% including the lossy no-BPB arms), while all raw UTF-8 test bytes (GSM8K 729,560; CPython 1,301,038) remain in the denominator. It is **BPB over scored tokens against raw test bytes**, not a complete raw-stream likelihood; no rescoring was performed or permitted. The P7 RTF LM runs also used a different tokenizer fit (`split_subwords=False`, vocab 11,996/29,629) from the P7 intrinsic/P8 benchmark exact_ws fit (`split_subwords=True`, vocab 12,002/21,706), changing the token stream (P7 RTF scored 708,120 GSM8K / 1,547,892 CPython vs P8 benchmark encoding 711,514 / 1,466,002); this mismatch is disclosed and not rescored.

### L-02 - Statistical support is thin

- P6 original n=5; P6 remediation/P7/P8 n=3.
- Reported spreads are seed SDs on a single fixed test split, not confidence intervals over corpora.
- No paired cross-phase tests, no equivalence test for the RTF_FLAT vs BPE_CAP_7M near tie, no multiple-comparison correction, no power analysis.
- Phase 10 does not label any cross-arm difference "significant".

**Consequence:** The E3 near tie (31.9142% vs 31.8707% value-known accuracy, +0.0435 pp; denominators 201,226/411,528 vs 249,841/251,156) is explicitly a near tie, not a win; E3 matches total parameters only and not architecture. The NRTF 0.3.0* CPython BPB difference (-0.1245 BPB vs the carried-forward P6 BPE_2K reference) is described as observed under unmatched conditions (NRTF 1.42x BPE parameters, fewer epochs, non-canonical, different phase/harness, scored-token protocol), not proven general.

### L-03 - Architectural/token-semantics non-comparability

RTF's typed `[T,R,V]` stream uses about 50% structural positions. BPE/BYTE/NRTF have 0% structural tags. Overall top-1 therefore compares different mixtures; `value_known_acc` is a **tokenization-dependent descriptive content-position accuracy** (excludes structural T/R and UNK/special positions) whose target counts and denominators differ across arms (e.g. P6 GSM8K BYTE_260 727,372/728,686 vs BPE_2K 249,841/251,156 vs RTF_FLAT 201,226/411,528 vs NRTF_CLEANROOM 123,936/133,264), so it is not a fairness anchor or ranking basis and is not BPB. Token-level metrics (BPT, per-token loss) and per-byte metrics (BPB over scored tokens against raw bytes) diverge: NRTF 0.3.0* has lower BPB than RTF 0.4.0 on CPython but a higher BPT (4.4688 vs 2.9068).

### L-04 - Material byte fallback remains in exact tokenizers

Zero OOV is achieved by UTF-8 byte fallback. Fallback rates:

- RTF 0.4.0: 3.73% GSM8K, 4.73% CPython, 13.21% MBPP.
- NRTF 0.3.0*: 8.69% GSM8K, 17.09% CPython, 24.28% MBPP.

Fallback is lossless but expands sequences and contributes to token density and LM cost. The LM impact of fallback is not separately ablated. Zero OOV does not mean complete atomic word coverage.

### L-05 - Single-host, single-platform throughput evidence

All CPU benchmarks were run on one Windows 11 host (13th Gen Intel i5-13420H, 12 logical cores, 15.71 GB RAM), Python 3.12.10, with background CPU recorded. No Linux, ARM, macOS or external laboratory replication exists. CPU results are not guaranteed to generalize. GPU LM runs were on a single RTX 3050 6GB laptop GPU. No new benchmark campaign was run in Phase 10.

### L-06 - Implementation-language confound in throughput

BPE has a Rust batch path (P6 batch encode 10.01 MB/s CPython) while RTF/NRTF are pure Python. The comparison measures current implementations, not algorithmic upper bounds. RTF/NRTF have no optimized native implementation. Cross-language/cross-harness ranking is not a tokenizer-algorithm claim.

### L-07 - Snapshot size is not compression

Snapshot JSON size (RTF 0.4.0 618,806 B CPython; NRTF 0.3.0* 86,314 B) and token-stream sizes are storage/deployment metrics, not compression ratios. Raw `uint16` streams can exceed source bytes (RTF CPython ~1.39x; NRTF ~0.81x). No claim of general-purpose compression is made.

### L-08 - RTF 0.4.0 has no P8 GSM8K LM, only CPython

Its BPB improvement 2.7592 -> 2.0193 is CPython-only. RTF 0.4.0's token density also improved mainly on CPython (1.1268 -> 0.6975); GSM8K (0.9753 -> 0.9721) and MBPP (1.2585 -> 1.2227) changed little. Generalization of the CPython gains is unverified.

### L-09 - NRTF 0.3.0 CPython BPB advantage is confounded

NRTF 0.3.0* CPython 1.8010 BPB vs BPE_2K P6 reference 1.9255:

- NRTF uses 5.32M params vs BPE 3.75M (1.42x);
- NRTF ran 1.381 epochs vs BPE 1.619;
- different phases/harnesses;
- non-canonical prototype;
- no NRTF GSM8K P8 result.

It is the lowest *observed* CPython BPB in this evidence set, not a general superiority result.

### L-10 - Two phase-specific legacy discrepancies documented, not harmonized

1. **P6/P8 legacy RTF vocabulary:** P6 Fig1 records 15,108 / 62,760 / 1,304; P8 benchmark records 15,107 / 62,759 / 1,303. One-entry bookkeeping offset; phase-appropriate values kept.
2. **P6/P8 legacy OOV:** P6 Fig2 RTF 0.2.1 OOV 0.829885 / 3.689967 / 5.260016% and NRTF 0.1.0 5.950930 / 16.643913 / 27.896189% vs P8 benchmark 0.8272 / 3.6880 / 5.2409% and 5.9509 / 16.6439 / 27.8962%. Each is reported for its own phase and never mixed. The differences are small and do not change conclusions.

### L-11 - DEF-P7-01 preserved in raw evidence

The raw `phase7_lm_runs.json` labels six NRTF runs with `canonical_status = RTF_V0_3_0_CANDIDATE`. Historical evidence is immutable, so Phase 10 annotates and excludes this field rather than editing the file. Any downstream consumer reading the raw field without Phase 10 guidance could mislabel NRTF as RTF canonical. Phase 8 fixed the writer; the historical record remains defective by design of preservation.

---

## 4. Moderate and minor limitations

| ID | Limitation | Severity | Handling |
|---|---|---|---|
| L-12 | P6 reconstruction uses 200/179/200 docs vs P8 1,755 docs | Moderate | Doc counts labelled in source/data; P8 is primary lossless evidence |
| L-13 | P6 original/remediation overall accuracy structural share; accuracy not comparable across arms | Moderate | Fig09; `value_known_acc` reported only as descriptive tokenization-dependent content-position accuracy with denominators, not a fairness anchor |
| L-14 | Different test-split sizes across datasets (1,319 vs 179 vs 257 docs) | Moderate | Per-dataset reporting; no cross-dataset averaging |
| L-15 | Only two tokenizer families (RTF/NRTF) vs two baselines; no other structural-tokenizer baselines | Moderate | Scope limit; report as case study not universal ranking |
| L-16 | Peak VRAM not consistently recorded in P7/P8 JSON; P8 report-level ~1193.5 MB RTF / ~336.6 MB NRTF | Moderate | Report-level notes only; no matched memory benchmark |
| L-17 | LM train time is single-run/harness-specific (P8 RTF 388.22s, NRTF 176.32s) | Moderate | Context only; not normalized by tokens/bytes |
| L-18 | NRTF vocabulary cap 8,192 is a design constraint; BPE 2,048; RTF CPython 38,496 | Moderate | Reported; explanation of parameter/fallback trade-off |
| L-19 | No pre-registration of cross-phase ranking hypotheses | Moderate | Treated as exploratory descriptive audit |
| L-20 | Seed values restricted to 20261221-20261225; unknown sensitivity to other seeds | Minor | Standardize seeds; report SD |
| L-21 | Chart footers compact; full conditions in source CSV | Minor | Source CSV and catalog provide full metadata |
| L-22 | P8 legacy benchmark values differ slightly from P6 Fig1/Fig2 for legacy arms | Minor | Phase-appropriate provenance documented |
| L-23 | No external replication or peer review of Phase 10 audit | Minor-moderate | Reviewer passes internal; state independence level honestly |
| L-24 | Historical reports may use older labels (e.g., `NRTF 0.2*`, `NRTF_CLEANROOM`) without full taxonomy | Minor | Phase 10 adds canonical labels; historical files untouched |
| L-25 | Dataset quality/representativeness: GSM8K, CPython Stdlib, MBPP are code/math text; not general natural language | Moderate | External validity bounded to these corpora |
| L-26 | No downstream task evaluation beyond next-token LM metrics; no fine-tuning or generation quality evaluation | Moderate | Accuracy/BPB only; not a utility benchmark |
| L-27 | Phase 6 BYTE/BPE P6-reference corpus slice different (3.64 MB vs 1.30 MB) | Moderate | Separate panels, no cross-harness speed rank |
| L-28 | Phase 6 E2 equal-epoch context still differs in optimizer steps, warmup and cosine horizons | Moderate | Steps 1,104 (BYTE)/484 (BPE)/701 (RTF_FLAT)/421 (NRTF); warmup 110/48/70/42; structural share 49.953831% for RTF_FLAT, 0.0% for the other three; two arms lossy with no BPB; disclosed wherever E2 appears |
| L-29 | Phase 6 E3 matches total parameters only, NOT architecture | Moderate | BPE_2K_CAP_7M widened backbone (d_model=320, n_layers=5, n_heads=8, ffn=1344): shared core 6,452,480 vs RTF_FLAT 3,225,088; embedding/untied head 655,360 vs 3,867,648; exposure 2.463 vs 1.702 epochs; n=3 vs n=5; no RTF BPB; near tie on descriptive value-known accuracy only |

---

## 5. What is not a blocker

For clarity, these are validated and not blockers:

- **Byte-exactness of exact arms:** 1,755/1,755 docs SHA-256 parity for RTF 0.3.0/0.4.0 exact and NRTF 0.2.0*/0.3.0* exact; plus 13/13 adversarial cases in the separate technical audit. Validated.
- **Zero OOV on defined corpora:** validated, with fallback caveat L-04.
- **Engineering speed recovery P7 -> P8:** validated within the P8 controlled harness; RTF decode 2.08x-3.05x, NRTF 2.63x-3.97x; exactness preserved.
- **NRTF as fastest exact P8-controlled arm:** validated in that harness only; not a universal speed claim.
- **Architectural independence:** zero cross-imports, validated.
- **Historical preservation:** protected inventory 33,775 files unchanged; Phase 10 made no edits outside its own directory.
- **Chart/table data integrity:** 10/10 charts pass 1,097 checks (665 evidence/derived = 606 value-vs-evidence + 59 derived; 659 numeric records + 6 boolean records); 36/36 table checks pass; 376/376 plotted values match source CSVs.
- **Engineering/negative-result publication:** conditionally ready subject to these limitations being stated.
- **Superiority claim:** not ready, because of B-01 to B-05.

---

## 6. Ranked list of missing evidence (what would change conclusions)

| Priority | Missing evidence | Blocks | Feasibility / authorization |
|---:|---|---|---|
| 1 | Joint matched-budget, equal-exposure, multi-seed LM campaign across BYTE, BPE, RTF exact, NRTF exact on all three datasets, same harness | **B-01, B-02**; the single most important missing experiment | Requires new training/benchmark authorization; not Phase 10 |
| 2 | NRTF canonical identity/rights decision (G14) | B-03; any NRTF publication claim | Governance/legal, not experimental; external to research team |
| 3 | Joint P8-harness BYTE/BPE runs and LM runs | B-05; removes carry-forward and harness confounds | New benchmark/training; not authorized |
| 4 | NRTF 0.3.0 / RTF 0.4.0 GSM8K LM runs (and MBPP) | B-02; fills P8/ MBPP gaps | New training; not authorized |
| 5 | Same-harness head-to-head pure-Python/optimized implementation comparison | L-05, L-06; speed generalization | New benchmark/engineering; not authorized |
| 6 | Statistical analysis plan with CIs, paired tests where valid, equivalence bounds | L-02; inferential claims | Could be done on existing runs only where design permits; cross-phase tests remain invalid |
| 7 | External replication on Linux/other hardware | L-05 | Out of scope |
| 8 | Downstream utility evaluation (generation/fine-tuning) | L-26 | Out of scope |

---

## 7. Phase 10 constraints honored

- No model training.
- No new LM benchmarks.
- No new inference experiments.
- No GPU/CPU benchmark campaigns.
- No package installs or venv changes.
- No changes to tokenizer code, packages, datasets, raw results, historical reports, historical charts or source CSVs.
- No frozen-spec changes, no Git commits/pushes, no publishing, no Phase 9 authorization.

Every new file lives under `RTF_Comparison_Charts_and_Research_Validation\PHASE10_COMPREHENSIVE_COMPARISON\`.

---

## 8. Bottom line

The evidence is sufficient to support:

1. an engineering and negative-result paper about making RTF/NRTF lossless, fixing speed, and showing why structural tags and unmatched budgets can mislead tokenizer comparisons;
2. bounded descriptive statements about observed BPB, token density, exactness and throughput in each phase.

The evidence is **not** sufficient to support:

1. a general RTF-over-BPE or NRTF-over-BPE superiority claim;
2. any canonical or production NRTF claim;
3. any MBPP or P8-GSM8K LM claim;
4. any matched-budget causal tokenizer claim.

Those limits are hard blockers for a superiority paper and are the main reason the final Phase 10 verdict is `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS`.
