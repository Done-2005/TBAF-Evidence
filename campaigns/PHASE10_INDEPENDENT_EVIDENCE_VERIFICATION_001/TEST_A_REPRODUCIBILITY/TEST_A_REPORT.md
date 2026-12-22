# Test A — Independent Reproducibility Verification Report

**Verdict: `PASS_WITH_LIMITATIONS`**

Test A recalculated the published Phase 10 token-density, BPB and reconstruction-summary numbers from independently re-read raw or aggregate source evidence. All recalculated values agree with the published values within the predeclared tolerances. No numeric discrepancy was found. Limitations are evidentiary (no per-token logits, no decoded streams, aggregate-only reconstruction evidence) and metadata-based (P7 raw `canonical_status` tag, P8 4-dp rounding, P7 LM tokenizer/vocabulary condition), not arithmetic.

## 1. Scope and method

- Governing scope and tolerances were fixed before comparison in `../EXECUTION_SCOPE_AND_SAFETY.md`.
- Sources were opened read-only; no project code was imported or executed; no tokenizer was re-run, refit, encoded or decoded.
- Raw evidence was preferred over derived summaries. Evidence tiers:
  - **RAW**: raw token/byte counts, raw test JSONL bytes, and raw per-run LM NLL-bit records.
  - **DERIVED**: published aggregate count tables.
  - **REPORT-ONLY**: narrative claims without supporting raw records.
- Published statuses were preserved verbatim. No value was imputed for `NOT_MEASURED` or `NOT_COMPARABLE_LOSSY` cells; those absences are by design and are not integrity failures.

### Predeclared comparison rules

| Value class | Rule |
|---|---|
| Full-precision numeric value | Pass if `abs(diff) <= max(1e-12, 1e-12 * max(abs(published), abs(recalculated)))` |
| 4-decimal published token density | Pass if `abs(diff) <= 5e-5` (half-ULP of the 4-dp value), with the full-precision recalculated ratio recorded |
| 2-decimal count-derived percentage | Pass if `abs(diff) <= 5e-3`, with exact integer count equality checked first |
| Group mean / sample SD | Arithmetic mean and sample SD (`n-1`) recomputed only from original per-repetition/per-run values; never from an aggregated mean |
| Missing / non-comparable cells | Preserve original status and blank numeric fields in a separate `verification_status` |

## 2. Raw denominator checks — 9/9 verified

Every prepared JSONL split was re-read independently. For all 9 splits, `n_docs`, summed UTF-8 bytes, raw JSONL SHA-256, and re-derived text SHA-256 (SHA-256 of `"\n".join(texts)`) match the stored manifest; there are no empty documents.

| Dataset | Split | Docs | UTF-8 bytes | Empty docs | Min/max doc bytes | Non-ASCII chars |
|---|---|---:|---:|---:|---:|---:|
| GSM8K (`gsm8k_main`) | train | 6,726 | 3,644,058 | 0 | 144 / 1,711 | 1,222 |
| GSM8K | validation | 747 | 408,816 | 0 | 189 / 1,663 | 128 |
| GSM8K | test | 1,319 | 729,560 | 0 | 180 / 1,638 | 257 |
| CPython Stdlib (`cpython_stdlib`) | train | 1,276 | 8,666,242 | 0 | 82 / 15,714 | 801 |
| CPython Stdlib | validation | 198 | 1,452,388 | 0 | 116 / 15,777 | 0 |
| CPython Stdlib | test | 179 | 1,303,038 | 0 | 88 / 14,340 | 8 |
| MBPP (`mbpp_sanitized`) | train | 120 | 58,551 | 0 | 233 / 1,137 | 2 |
| MBPP | validation | 43 | 18,330 | 0 | 245 / 799 | 0 |
| MBPP | test | 257 | 119,956 | 0 | 213 / 2,928 | 2 |

Raw test-byte denominators used for BPB: GSM8K 729,560; CPython Stdlib 1,303,038; MBPP 119,956.

## 3. Token density (tokens per UTF-8 byte) — 28/28 verified

All 28 master rows pass. Maximum absolute difference across all rows is **4.012829650745786e-05** (M10, 4-dp row, tolerance 5e-5). Full-precision rows have **0.0** absolute difference (19 rows). Nine rows are published at 4 decimal places from P8 raw counts and pass the half-ULP tolerance.

- **13 rows** (`M01–M08`, `M12`, `M15`, `M19`, `M22`, `M26`) were recalculated from raw P6 tokenizer benchmark test-split `total_tokens / total_utf8_bytes` counts; all agree with the published full-precision values.
- **6 rows** (`M09`, `M13`, `M16`, `M20`, `M23`, `M27`) carry full-precision P7 intrinsic published densities; each was independently recalculated from the P8 raw benchmark counts for the same tokenizer version and agrees exactly (0.0 abs diff).
- **9 rows** (`M10`, `M11`, `M14`, `M17`, `M18`, `M21`, `M24`, `M25`, `M28`) are P8 4-dp values; the full-precision ratio from P8 raw token/byte counts is within 5e-5. Detail is in `TOKEN_DENSITY_RECALCULATION.csv`.

No density discrepancy was found.

## 4. BPB recalculation — 28/28 rows accounted for

`BPB_RECALCULATION.csv` preserves all 28 Phase 10 BPB rows. `BPB_PER_RUN_RECALCULATION.csv` covers the full 92-run LM census: 50 `MEASURED*` runs and 42 non-measured/lossy runs.

### 4.1 Measured BPB groups — 14/14 verified from raw evidence

For every measured raw run, stored `test_bpb` equals `test.overall_nll_bits / raw_test_bytes`; the maximum per-run absolute difference is **0.0**. Group means and sample SDs recomputed from the original per-run values match the published means and SDs exactly (max abs diff 0.0). These checks verify NLL-bits-to-BPB arithmetic and run aggregation; they do **not** rerun token-level LM scoring (see limitations).

| ID | Dataset | Arm | Phase / condition | Published mean | Published SD | Raw run count |
|---|---|---|---|---:|---:|---:|
| B01 | GSM8K | BYTE_260 | P6 | 2.9213225631574726 | 0.022464899197997757 | 5 |
| B02 | GSM8K | BPE_2K | P6 | 1.9024004600912847 | 0.003500948917464614 | 5 |
| B03 | GSM8K | RTF_0_3_0_EXACT | P7 | 2.091374238207448 | 0.008239180570933887 | 3 |
| B05 | GSM8K | NRTF_0_2_0_EXACT | P7 | 1.9679313888845371 | 0.010685014192953986 | 3 |
| B07 | CPython | BYTE_260 | P6 | 2.8793872520759654 | 0.003668088669534394 | 5 |
| B08 | CPython | BPE_2K | P6 | 1.9255435879637248 | 0.004347128048661678 | 5 |
| B09 | CPython | RTF_0_3_0_EXACT | P7 | 2.759201680432863 | 0.005075368506713017 | 3 |
| B10 | CPython | RTF_0_4_0_EXACT | P8 | 2.0192585616252337 | 0.010798671156759478 | 3 |
| B11 | CPython | NRTF_0_2_0_EXACT | P7 | 1.9898032868275302 | 0.006562911978604359 | 3 |
| B12 | CPython | NRTF_0_3_0_EXACT | P8 | 1.8010123544278123 | 0.004314885571036968 | 3 |
| B23 | GSM8K | BYTE_260 | P6 Track E2 | 2.396420200848463 | 0.01809370752398825 | 3 |
| B24 | GSM8K | BPE_2K | P6 Track E2 | 1.9657622016750043 | 0.0063401368470689225 | 3 |
| B27 | GSM8K | BPE_2K_CAP_7M | P6 Track E3 (600 steps) | 1.7897667526039909 | 0.005968365783741092 | 3 |
| B28 | GSM8K | BPE_2K_CAP_7M | P6 Track E3 (484 steps) | 1.8749288045692483 | 0.0059913065548453165 | 3 |

All 14 measured groups have `verification_status = VERIFIED_FROM_RAW_EVIDENCE`.

### 4.2 Non-measured and non-comparable rows — preserved

- **8 `NOT_MEASURED` rows** (B04, B06, B13, B14, B15, B16, B17, B18) have no numeric published values and no corresponding raw LM run. They are preserved as `NOT_INDEPENDENTLY_REPRODUCIBLE` with `evidence_tier = MISSING_BY_DESIGN` and are not treated as integrity failures. In particular, MBPP BPB is `NOT MEASURED` for every arm, and NRTF 0.3.0* GSM8K BPB is `NOT MEASURED`.
- **6 `NOT_COMPARABLE_LOSSY` rows** (B19, B20, B21, B22, B25, B26) have raw lossy runs (5 each for P6 original GSM/CPython RTF_FLAT and NRTF_CLEANROOM; 3 each for P6 Track E2 GSM) whose `test_bpb` is `null`. The null values are preserved as `NOT_INDEPENDENTLY_REPRODUCIBLE` with `evidence_tier = RAW_RUNS_PRESERVED_NON_COMPARABLE`; no numeric BPB was imputed and no lossy/lossless success ratio was formed.

### 4.3 Safeguards and provenance notes

- **NRTF 0.3.0* CPython** is non-canonical and its measured BPB is 1.8010123544278123 ± 0.004314885571036968; this is reproduced faithfully, with its non-canonical status retained.
- **NRTF 0.3.0* GSM8K** remains `NOT MEASURED`; the P7 NRTF 0.2.0* GSM8K value 1.9679313888845371 ± 0.010685014192953986 is attributed only to NRTF 0.2.0*, never to NRTF 0.3.0*.
- **P7 raw tag anomaly:** all 12 P7 raw LM run records carry `canonical_status = RTF_V0_3_0_CANDIDATE`, including the NRTF 0.2.0 runs. The corrected Phase 10 annotation was used; the raw tag was noted and not propagated. This does not change any numeric recalculation.
- **P7 RTF LM tokenizer condition:** P7 RTF LM runs used `split_subwords=False` with vocab 11,996 / vocab_sizes 29,629, distinct from the intrinsic/P8 `RTF_0_3_0_exact` condition (`split_subwords=True`, vocab 12,002 / 21,706). P7 RTF BPB was not mixed with P8 raw-count density as if they were the same tokenizer condition; no cross-condition adjustment was performed.
- **Original P6 runs** use `params.total_trainable_params`; P6 Track E2/E3, P7 and P8 runs use `params.total_params`. The BPB recalculation depends only on `test.overall_nll_bits` and raw test bytes, so parameter-count naming does not affect the numeric check.
- P7 authoritative statuses (`MEASURED_BYTE_EXACT_100PCT`) and P8 `MEASURED_BYTE_EXACT_100PCT` were normalized only for selection of measured runs; no value was altered.

## 5. Reconstruction summary arithmetic — 28/28 verified from derived counts

`RECONSTRUCTION_SUMMARY_CHECKS.csv` checks aggregate hits and percentages without claiming byte-level re-execution.

- **7 rows from P6** (`M01–M07`, BYTE and BPE only) were verified against `source_roundtrip_200` counts in the P6 tokenizer benchmark (200/200 for GSM8K and MBPP, 179/179 for CPython, 100%). This is the P6 contract subset, not a full-test reconstruction.
- **21 rows from P8** (`M08–M28`) were verified against P8 reconstruction aggregate counts for the whole held-out test splits (GSM8K 1,319; CPython 179; MBPP 257). All 12 lossless cells report hits = docs = 100%; all 9 lossy cells (RTF 0.2.1 orig, RTF 0.4.0 struct_bf, NRTF 0.1.0 proto, each across 3 datasets) report 0 hits / 0%.
- Count equality is exact and the recomputed count-derived percentage agrees exactly (max abs diff 0.0). Status: `VERIFIED_FROM_DERIVED_EVIDENCE`, evidence tier `AGGREGATE_SUMMARY_COUNTS_NO_RAW_STREAMS`.
- This verifies the published summary arithmetic only. Per-document decoded bytes, hash pairs and first-mismatch logs are not present in the evidence package; direct byte-equality claims are handled as unavailable in Test B, not counted as verified here.

## 6. Limitations

1. **LM scoring itself cannot be rerun.** No per-token logits/probabilities or per-document NLL files exist. Test A verifies stored NLL-bits totals, per-run BPB division, and seed-level aggregation, not the model forward pass or token-level likelihoods.
2. **Reconstruction is aggregate-only.** No raw encoded/decoded streams or per-document hash pairs exist for P8; P6 provides only source-roundtrip counts for a 200/179-doc contract subset. Direct byte equality is `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE` (Test B).
3. **Precision-tiered density comparisons.** Nine P8 density cells are published at 4 decimal places; those are compared at the half-ULP tolerance rather than full precision. The underlying raw ratio is reported in `TOKEN_DENSITY_RECALCULATION.csv`.
4. **Absent-by-design BPB cells.** Fourteen BPB rows are not independently reproducible numerically (8 not measured, 6 lossy non-comparable); statuses and blank values are preserved rather than treated as failures.
5. **Metadata quirks.** The P7 raw canonical-status tag and the P7 RTF LM tokenizer condition differ from their corrected/intrinsic counterparts; both are disclosed and were not used to alter numbers or merge conditions.

## 7. Artifacts

| File | Rows | Purpose |
|---|---:|---|
| `DATASET_DENOMINATOR_CHECKS.csv` | 9 | Raw split docs/bytes/hash/edge-case verification |
| `TOKEN_DENSITY_RECALCULATION.csv` | 28 | Published vs recalculated tokens/byte, precision and tolerance |
| `BPB_PER_RUN_RECALCULATION.csv` | 92 | Full LM run census: per-run NLL-bits/bytes BPB check and status preservation |
| `BPB_RECALCULATION.csv` | 28 | Published vs raw-run mean/SD, status preservation |
| `RECONSTRUCTION_SUMMARY_CHECKS.csv` | 28 | Aggregate reconstruction hit count and percentage arithmetic |
| `REPRODUCED_MEASUREMENTS.csv` | 84 | Consolidated ledger: 28 density + 28 BPB + 28 reconstruction rows |
| `TEST_A_REPORT.md` | — | This report |
| `_test_a_summary.json` | — | Machine-readable roll-up of the checks |

**Test A conclusion:** all available published Phase 10 arithmetic is independently reproduced within the predeclared tolerances, with zero numeric discrepancies; the remaining limits are evidence availability, not calculation error.
