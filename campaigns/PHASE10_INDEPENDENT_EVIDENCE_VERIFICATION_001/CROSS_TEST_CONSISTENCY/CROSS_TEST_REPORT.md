# Cross-Test Consistency and Scientific Claim Review

**Overall verification verdict: `INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`**  
**Governing Phase 10 verdict: `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS` (unchanged)**  
**Material integrity defect: none found**  
**Numeric discrepancies: none found**

## 1. Purpose and inputs

This report reconciles Tests A, B and C against the ten required cross-test review points and the governing safeguards. It is a synthesis of already generated verification artifacts plus read-only inspection of the frozen Phase 10 master/BPB tables and the Test A/B/C outputs. No new benchmark, training, inference, tokenizer run or protected-file write occurred.

Inputs:

- `../TEST_A_REPRODUCIBILITY/TEST_A_REPORT.md` and its CSVs (`TOKEN_DENSITY_RECALCULATION.csv`, `BPB_RECALCULATION.csv`, `BPB_PER_RUN_RECALCULATION.csv`, `RECONSTRUCTION_SUMMARY_CHECKS.csv`, `REPRODUCED_MEASUREMENTS.csv`, `DATASET_DENOMINATOR_CHECKS.csv`).
- `../TEST_B_EXACT_RECONSTRUCTION/TEST_B_REPORT.md` and its CSVs (`BYTE_COMPARISON_RESULTS.csv`, `HASH_COMPARISON_RESULTS.csv`, `BOUNDARY_INTEGRITY_RESULTS.csv`).
- `../TEST_C_THROUGHPUT/TEST_C_REPORT.md` and its CSVs (`THROUGHPUT_RECALCULATION.csv`, `HARNESS_COMPARABILITY.csv`).
- Frozen sources: `PHASE10_MASTER_COMPARISON.csv`, `PHASE10_BPB_COMPARISON.csv`, P6/P7/P8 results JSON, P6 Fig2 source data, and source scripts read only as methodology evidence.

## 2. Test-level results at a glance

| Test | Verdict | Evidence volume | Independently verified | Not independently reproducible / unavailable |
|---|---|---|---|---|
| A - Reproducibility | `PASS_WITH_LIMITATIONS` | 84-row consolidated ledger (28 density + 28 BPB + 28 reconstruction); 9 raw split denominator checks; 92-run BPB census | 9/9 split denominators raw; 28/28 densities from raw token/byte counts (19 full precision, 9 four-dp within half-ULP); 50 measured raw runs and 14/14 measured BPB group means/SDs with 0.0 abs diff; 28/28 aggregate reconstruction summaries arithmetic exact | 14 BPB rows preserved absent (8 `NOT_MEASURED`, 6 `NOT_COMPARABLE_LOSSY`); LM scoring itself not rerun (no logits); reconstruction only derived aggregate counts, no raw streams/hash pairs |
| B - Exact reconstruction | `PARTIAL` | 72 boundary checks; 58 byte-comparison rows; 23,376 per-document hash-comparison rows | 72/72 boundary checks passed (40 P6 token-cache splits, 9 prepared-split edge cases, 21 P8 aggregate boundaries, 2 availability census rows); aggregate count/percentage arithmetic verified for 48 claims (21 P8 + 12 P6 Fig2 + 15 P7) as derived evidence | Direct length/ordered-byte/first-mismatch/mismatch-count/exact-equality/SHA-256 comparisons: 58/58 byte rows and 23,376/23,376 hash rows `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE`; no encoded streams, decoded bytes, per-document hash pairs, first-mismatch logs; no MBPP P6 cache |
| C - Throughput | `PASS_WITH_LIMITATIONS` | 264 throughput rows (192 P6 scaling + 42 P8 + 30 P7); 10 harness-comparability rows; master throughput reconciliation | 192/192 P6 remediation encode/decode MB/s recalculated from stored bytes and stored mean ms with max abs diff 0.0; 192/192 encode token-rate and speedup auxiliary checks pass; 26/26 populated master throughput rows match sources exactly (5 P6 decimal MB/s rows + 21 P8 binary MiB/s rows); 2 blank rows preserved | P8 42/42 and P7 30/30 aggregate-only rows `NOT_INDEPENDENTLY_REPRODUCIBLE`; P6 repetition-level mean/SD/median/IQR cannot be recomputed from original repetitions (raw arrays absent); no cross-harness throughput winner supported |

## 3. Required cross-test claim assessment

| # | Review point | Cross-test finding | Status |
|---|---|---|---|
| 1 | Exact RTF/NRTF/BYTE/BPE reconstruction on tested corpora | Aggregate-level results verified as derived counts; direct byte/hash equality unavailable for all 23,376 per-document rows and 58 byte cases; boundary integrity 72/72 passed | `PARTIALLY_VERIFIED` (aggregate-only; direct `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE`) |
| 2 | BPE leads density | BPE_2K has the lowest tokens/byte among all lossless-class rows on every dataset; lossy `NRTF_0_1_0_PROTO` and lossy `RTF_0_2_1_ORIG` (CPython) have lower raw numbers but are lossy and excluded from lossless comparison | `VERIFIED_WITH_QUALIFICATION` (lossless class only) |
| 3 | RTF has higher token-per-byte cost than BPE | All 6 lossless RTF rows are ~2.11x-3.41x BPE tokens/byte; 8/9 RTF rows higher; sole exception is lossy RTF_0_2_1_ORIG CPython (0.259803 < BPE 0.330037) | `VERIFIED_WITH_QUALIFICATION` (lossless RTF; 8/9 all RTF rows) |
| 4 | RTF/NRTF LM results do not establish superiority | BPE_2K BPB is lower than every measured RTF arm on GSM8K and CPython; NRTF_0_2_0 is worse than BPE on both; NRTF_0_3_0* CPython 1.801012 is lower than BPE 1.925544 but non-canonical and GSM8K/MBPP are `NOT_MEASURED`; MBPP BPB all `NOT_MEASURED` | `VERIFIED` (no RTF/NRTF-over-BPE superiority established) |
| 5 | BYTE P6 reference throughput is strong | P6 reference test split: BYTE_260 highest lossless encode docs/sec on all datasets; highest lossless decode sample100 docs/sec on CPython and MBPP, but BPE_2K higher on GSM8K decode sample100; lossy NRTF_CLEANROOM raw rates higher | `VERIFIED_WITH_QUALIFICATION` (within P6 reference harness, lossless arms; not universal) |
| 6 | NRTF has best P8-controlled lossless throughput | NRTF_0_3_0_proto highest stored mean encode and decode MiB/s among P8 lossless-design arms on all 3 datasets; lossy arms have higher raw rates but 0% byte-exact and are excluded | `VERIFIED_WITH_QUALIFICATION` (P8 lossless-design arms only) |
| 7 | No unqualified cross-harness Phase 6/8 throughput ranking | Four distinct harnesses, mixed units and protocols; comparability matrix: 4 direct self-comparisons, 1 same-phase-harness-only, 3 descriptive-only, 2 not comparable; all cross-harness winner flags `no` | `VERIFIED_AS_SAFEGUARD` (ranking unsupported) |
| 8 | NRTF remains non-canonical | All 9 NRTF master rows retain `NON_CANONICAL_INTERNAL_PROTOTYPE_0_1_0/0_2_0/0_3_0` and `canonical rights NOT_VALIDATED`; no promotion or governance change | `VERIFIED` (governance preserved) |
| 9 | No general superiority claim | Evidence supports only scoped statements: lossless-class density ordering, within-harness throughput, and measured BPB on specific datasets/conditions; no universal tokenizer/architecture winner | `VERIFIED_AS_SAFEGUARD` |
| 10 | Phase 10 verdict remains `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS` unless material integrity defect | No numeric discrepancy, no boundary failure, no protected evidence change, no material integrity defect; Phase 10 verdict unchanged | `VERIFIED` |

### 3.1 Exact reconstruction assessment

- **P8 whole-test reconstruction (21 dataset/arm cells).** The 12 lossless-design cells (`decode_mode = raw_byte_decode`: RTF 0.3.0 exact, RTF 0.4.0 exact, NRTF 0.2.0* exact, NRTF 0.3.0* exact across GSM8K/CPython/MBPP) report `exact_byte_sha256_hits = docs_tested` = 100% (1,319 GSM8K; 179 CPython; 257 MBPP; 7,020 cell-document outcomes aggregated over 12 cells). The 9 lossy-design cells (`legacy_string_or_sym_decode`: RTF 0.2.1 orig, RTF 0.4.0 struct_bf, NRTF 0.1.0* proto) report 0 hits / 0% across the same splits (5,265 cell-document outcomes). The two classes are kept separate; no merged success rate exists.
- **P6 Fig2 contract checks (12 dataset/arm rows).** BYTE_260 and BPE_2K show `{"EXACT": 200}` for GSM8K, `{"EXACT": 179}` for CPython and `{"EXACT": 200}` for MBPP on `source_roundtrip_200`, with structured-roundtrip `NOT APPLICABLE`; that is a 200/179/200-document contract subset whose membership is not recorded, not full-test reconstruction. RTF_FLAT has source contract `NOT SUPPORTED` and structured contract `EXACT` (not source-byte equality). NRTF_CLEANROOM has source contract `LOSSY` 188/171/200 plus `CONTRACT_EXACT_WS_NFC` 12/8/0 and `exact_source_roundtrip_pct = 0.0` (contract normalization, not raw byte equality). These remain lossy/non-source-exact classes.
- **P7 CPU round-trip validation (15 dataset/variant rows).** `exact_raw_roundtrip_pct = 100.0` for `RTF_0_3_0_exact_ws` and `NRTF_0_2_0_exact_proto`; `0.0` for `RTF_0_2_1_orig`, `RTF_0_3_0_struct_bf` (P7 variant, distinct from P8 `RTF_0_4_0_struct_bf`) and `NRTF_0_1_0_orig_proto`. Percentages are aggregate-only; 0%/100% hit counts were inferred at boundaries from prepared test-split doc counts (1,319/179/257).
- **P6 token-cache boundary integrity.** All 10 cache files (2 datasets x 5 arms; no MBPP cache) and 40 splits passed: chunk lengths in [2, 256], `len(seqs) == n_chunks`, `sum(retained) = raw_tokens - dropped_tokens` (82 dropped tokens across 40 splits, 16 splits affected, max 29, consistent with singleton-tail chunk drops), token IDs in vocabulary bounds, RTF_FACTORED 3-tuples valid (type/role/value ranges), test split counts match P6 benchmark. Prepared-split edge cases: all 9 splits match manifests, 0 empty documents.
- **Direct comparison status.** There are zero decoded byte streams, zero encoded stream artifacts, zero per-document hash pairs, zero first-mismatch logs and zero per-document mismatch counts in the 812 protected files. Therefore all direct byte fields in `BYTE_COMPARISON_RESULTS.csv` (58 rows) and all `sha256_comparison_status` values in `HASH_COMPARISON_RESULTS.csv` (23,376 rows) are `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE`. The aggregate summaries are verified only as derived arithmetic, not as re-executed reconstruction.

### 3.2 Token-density assessment

- All 28 density rows verified from raw tokenizer benchmark counts (Test A): 19 full-precision rows have 0.0 abs diff; 9 P8-derived four-decimal rows pass the half-ULP tolerance with maximum abs diff 4.012829650745786e-05 (M10 GSM8K RTF 0.4.0 exact 0.9721 vs recalculated 0.9720598717034925).
- Among the 19 `lossless_byte_exact` master rows, BPE_2K (and same-tokenizer BPE_2K_CAP_7M) has the lowest tokens/byte on every dataset:
  - GSM8K: BPE 0.3463580788420418; NRTF lossless 0.5098-0.5097867207631998; RTF lossless 0.9721-0.9752645430122265; BYTE_260 1.0036158780634903.
  - CPython: BPE 0.33003724718263416; NRTF lossless 0.4047-0.5107552584936028; RTF lossless 0.6975-1.1267941443678047; BYTE_260 1.0002751649067898.
  - MBPP: BPE 0.41183433925772783; NRTF lossless 0.626-0.7032328520457501; RTF lossless 1.2227-1.258494781419854; BYTE_260 1.0042849044649704.
- **Qualification:** Among all 28 rows, the lossy `NRTF_0_1_0_PROTO` has lower raw tokens/byte (0.18447283294040243 / 0.10922048395204445 / 0.1419770582546934), and lossy `RTF_0_2_1_ORIG` on CPython (0.2598033262671805) is also below BPE. Both are `lossy_legacy_0pct_byte_exact` arms with 0% byte-exact reconstruction. Therefore the verified claim is: **BPE leads token density among lossless/byte-exact arms on all three datasets.** An unqualified global density ranking across lossy arms would be false.
- RTF token-per-byte cost is higher than BPE for all lossless RTF arms: ratios of RTF lossless density to BPE density span 2.1134x (CPython RTF 0.4.0 exact) to 3.4141x (CPython RTF 0.3.0 exact). Including lossy RTF rows, 8 of 9 RTF rows are higher than BPE; the only exception is lossy `RTF_0_2_1_ORIG` on CPython (0.259803 vs 0.330037), which is legacy lossy and excluded from lossless comparison.

### 3.3 LM BPB and superiority assessment

All 14 measured BPB groups were verified from raw runs (50 measured runs; per-run, mean and sample SD abs diff 0.0). Key measured values:

| Dataset | BYTE_260 | BPE_2K | RTF 0.3.0 exact | RTF 0.4.0 exact | NRTF 0.2.0* exact | NRTF 0.3.0* exact |
|---|---:|---:|---:|---:|---:|---:|
| GSM8K (P6/P7/P8) | 2.921323 (P6); 2.396420 (P6 E2) | 1.902400 (P6); 1.965762 (P6 E2); 1.789767 (E3 600-step CAP_7M); 1.874929 (E3 484-step CAP_7M) | 2.091374 (P7) | `NOT_MEASURED` | 1.967931 (P7) | `NOT_MEASURED` |
| CPython | 2.879387 | 1.925544 | 2.759202 (P7) | 2.019259 (P8) | 1.989803 (P7) | 1.801012 (P8) |
| MBPP | `NOT_MEASURED` | `NOT_MEASURED` | `NOT_MEASURED` | `NOT_MEASURED` | `NOT_MEASURED` | `NOT_MEASURED` |

- Every measured RTF arm has **higher (worse) BPB** than BPE_2K on every dataset where both are measured: GSM8K 2.091374 vs 1.902400; CPython 2.759202 vs 1.925544 (RTF 0.3.0) and 2.019259 vs 1.925544 (RTF 0.4.0). RTF 0.4.0 exact has no GSM8K/MBPP LM measurement.
- NRTF 0.2.0* has higher BPB than BPE_2K on GSM8K (1.967931 vs 1.902400) and CPython (1.989803 vs 1.925544).
- NRTF 0.3.0* CPython BPB 1.801012 is lower than BPE_2K 1.925544 in one P8 CPython measurement, but NRTF 0.3.0* is non-canonical with unresolved rights/governance, its GSM8K and MBPP BPB are `NOT_MEASURED`, and no multi-dataset RTF/NRTF superiority is established. The lowest measured GSM8K BPB is the BPE 600-step E3 control (1.789767; 3 seeds), not an RTF/NRTF arm.
- **Safeguard conclusion:** The evidence supports the statement that **RTF/NRTF LM results do not establish superiority over BPE**. It also does not support a converse universal "BPE is superior" claim across all models/datasets: conclusions are limited to these measured conditions, MBPP BPB is entirely `NOT_MEASURED`, and NRTF 0.3.0* CPython is a non-canonical single-dataset result. P7 RTF LM used a distinct tokenizer condition (`split_subwords=False`, vocab 11,996 / vocab_sizes 29,629) from the intrinsic/P8 `RTF_0_3_0_exact` condition (`split_subwords=True`, vocab 12,002 / 21,706); its BPB was not conflated with P8 density as if identical.

### 3.4 Throughput assessment

- **P6 reference harness (single-pass docs/sec; not master source).** Test-split rows:
  - Encode docs/sec: BYTE_260 61,643.87 (GSM8K), 8,651.61 (CPython), 112,236.88 (MBPP); BPE_2K 5,960.03 / 453.10 / 5,894.68; RTF_FLAT 3,642.58 / 669.72 / 5,374.92; RTF_FACTORED 3,428.14 / 515.52 / 4,375.35; lossy NRTF_CLEANROOM highest raw at 73,279.00 / 7,024.87 / 137,117.86.
  - Decode `sample100` docs/sec (up to 100 docs): BYTE_260 21,098.38 / 3,081.34 / 46,386.49; BPE_2K 30,053.50 / 2,248.64 / 23,193.25; RTF_FLAT 35,512.62 / 6,120.18 / 44,937.76; RTF_FACTORED 1,821.22 / 138.39 / 10,079.22; lossy NRTF_CLEANROOM 45,097.86 / 6,220.38 / 91,107.87.
  - Verified statement: **BYTE_260 P6 reference throughput is strong among lossless reference arms** - highest encode docs/sec on all three datasets; highest decode sample100 docs/sec on CPython and MBPP, though BPE_2K is higher on GSM8K decode sample100. Lossy NRTF_CLEANROOM and RTF_FLAT have higher raw rates on several cells but are lossy and not pooled.
- **P6 remediation scaling (decimal MB/s; 96 rows x 2 ops verified exactly from stored bytes + mean ms).** Batch-500 enc/dec MB/s: BYTE_260 52.2597/20.1423 (GSM8K), 46.5008/21.6769 (CPython); BPE_2K 2.9925/14.0646, 3.2415/15.5436; RTF_FLAT 1.9376/19.3630, 4.5116/41.3054 (lossy legacy); RTF_FACTORED 1.6710/0.9874, 3.5432/1.5812 (lossy); lossy NRTF_CLEANROOM 37.9581/28.6344, 50.9036/47.4168. BYTE_260 is highest among lossless arms on both datasets; no MBPP rows exist.
- **P8 controlled benchmark (binary MiB/s; 21 cells aggregate).** Among the 4 lossless-design arms, NRTF_0_3_0_proto has the highest stored mean encode and decode rates on all 3 datasets: GSM8K 8.67 ± 0.25 / 16.41 ± 0.45; CPython 12.28 ± 0.81 / 22.28 ± 0.27; MBPP 9.22 ± 0.29 / 14.61 ± 0.22 MiB/s. Next best lossless values are lower (e.g. GSM8K 8.17/8.87; CPython 9.62/12.73; MBPP 7.37/7.54). Lossy arms report higher raw rates on average (NRTF_0_1_0_proto 34.50/26.67 GSM8K, 41.48/41.57 CPython, 53.32/37.07 MBPP; RTF_0_2_1_orig decode 22.32/54.71/25.66) but are 0% byte-exact and excluded from lossless throughput ranking. Caveats: stored rates are 2-dp aggregate means with no raw repetitions; fields named `*_mb_s` are actually binary MiB/s; P8 logs host telemetry but enforces no idle-CPU threshold; NRTF is non-canonical.
- **P7 CPU validation (decimal MB/s; 30 op rows aggregate-only).** Values exist in full precision but lack raw elapsed mean/repetition arrays and host telemetry in the result JSON; 30/30 rows `NOT_INDEPENDENTLY_REPRODUCIBLE`. P7 is a separate validation harness, not part of master throughput and not directly rankable against P8.
- **Master throughput reconciliation.** 26 populated rows match sources exactly: M01, M02, M04, M05, M07 from P6 remediation batch 500 (decimal MB/s; M07 inherits BPE_2K); M08-M28 from P8 benchmark aggregate means (binary MiB/s). M03 and M06 are blank (`NOT MEASURED`, MBPP absent from both sources). The master columns mix decimal and binary conventions with no per-row unit annotation, so raw numeric comparison across those row blocks is invalid without conversion and protocol caveats.
- **No cross-harness ranking.** `HARNESS_COMPARABILITY.csv` (10 rows) classifies every pair; all `cross_harness_winner_allowed = no`. P6 reference (docs/sec single pass) vs P6 remediation (decimal MB/s batch scaling) is `SAME_PHASE_HARNESS_ONLY`; P6 reference vs P7/P8 is `NOT_COMPARABLE`; P6 remediation vs P7, P6 remediation vs P8, and P7 vs P8 are `DESCRIPTIVE_ONLY`. **No unqualified cross-harness Phase 6/8 throughput ranking is supported.**

### 3.5 Harness and disclosure summary

| Harness | Phase | Unit actually stored | Repetition protocol | Raw repetition/elapsed retained | Idle-CPU enforcement | Master role |
|---|---|---|---|---|---|---|
| P6 reference tokenizer benchmark | P6 confirmatory | docs/sec (`encode_docs_per_sec`; decode `sample100`) | single timing pass; decode over up to 100 docs | no | not recorded | not used in master throughput |
| P6 remediation CPU scaling | P6 remediation | decimal MB/s (`1e6`) | 2 warmups + 10 repeats; batches 1-500 docs; GSM8K + CPython only | no (stored mean/SD/median/IQR only) | yes (idle-host check) | M01, M02, M04, M05, M07 (batch 500) |
| P7 CPU validation | P7 improvement | decimal MB/s (`1e6`) | warmup + 5 timed repeats; whole test split | no | not in result JSON (report only) | not used |
| P8 controlled benchmark | P8 closure | binary MiB/s (`1024*1024`) despite `*_mb_s` names | 1 warmup + 5 repeats; whole test split; 2-dp stored summaries | no | no threshold check (host telemetry logged) | M08-M28 |

## 4. Discrepancy register summary

`DISCREPANCY_REGISTER.csv` has 20 rows: one census summary row (DR-000) and 19 finding/disclosure rows (DR-001 to DR-019). **No row records a numeric discrepancy or a material integrity defect.** Findings by category:

- **Unit/field-label disclosure (DR-001):** P8 binary MiB/s under `*_mb_s` names; master mixes 5 decimal-MB/s P6-derived rows with 21 binary-MiB/s P8-derived rows; 0 numeric diff against mapped sources.
- **Provenance attribution caveats (DR-002, DR-004):** M07 reuses BPE_2K tokenizer density/throughput (E3 varied model capacity, not tokenizer); P7 RTF LM tokenizer condition (`split_subwords=False`, vocab 11,996 / 29,629) differs from intrinsic/P8 `RTF_0_3_0_exact` (`split_subwords=True`, vocab 12,002 / 21,706).
- **Metadata anomaly (DR-003):** P7 raw `canonical_status = RTF_V0_3_0_CANDIDATE` uniformly on all 12 runs including NRTF 0.2.0; Phase 10 corrected annotation used; no numeric impact.
- **Harness design caveats (DR-005, DR-006):** P8 host telemetry logged without idle-CPU threshold enforcement; P7 result JSON lacks host telemetry; P6 reference is single-pass docs/sec with decode `sample100` sample coverage.
- **Contract-vs-byte qualifications (DR-007, DR-008):** RTF_FLAT structured `EXACT` is not source-byte equality; NRTF_CLEANROOM `CONTRACT_EXACT_WS_NFC` 12/8/0 is contract normalization, not raw equality (`exact_source_roundtrip_pct = 0.0`).
- **Evidence-gap limitations (DR-009, DR-010, DR-011):** no direct reconstruction streams/hashes/mismatch logs; no per-token LM logits; no raw repetition timing arrays for P6 scaling/P8/P7.
- **Precision/missingness disclosures (DR-012, DR-013):** 9 P8 density rows compared at 4-dp half-ULP tolerance (max diff 4.012829650745786e-05); 8 `NOT_MEASURED` + 6 `NOT_COMPARABLE_LOSSY` BPB rows and blank master M03/M06 preserved by design.
- **Claim qualifications (DR-014 to DR-018):** density lead is lossless-class only; RTF higher token cost holds for lossless RTF (8/9 all RTF rows, lossy CPython exception); LM superiority not established; NRTF P8 throughput lead is lossless-design-only; BYTE P6 reference strength is within-harness, lossless-arm, with BPE GSM8K decode sample100 advantage.
- **Governance preservation (DR-019):** NRTF non-canonical (all 9 NRTF rows, rights `NOT_VALIDATED`); RTF 0.2.1 preserved canonical baseline; RTF 0.4.1 not promoted; Phase 9 unauthorized; no restructuring.

No protected file was edited, deleted, moved or regenerated during Tests A/B/C; protected-tree pre/post hash verification is reported in `PROTECTED_HASHES_POST.csv` and `../FINAL_VERIFICATION_REPORT.md`.

## 5. Distinction between independent verification and report-based confirmation

| Evidence class | What was actually done | Examples | Verification credit |
|---|---|---|---|
| Independent raw-evidence recalculation | Re-read raw files and recomputed quantities from underlying counts/totals | Split doc/byte/hash counts from prepared JSONL (9/9); token densities from P6/P8 raw token/byte counts (28/28); per-run BPB from stored `overall_nll_bits`/raw test bytes and group mean/SD from 50 measured runs (14/14 groups); P6 token-cache chunk/token-ID boundary integrity (40 splits); P6 remediation MB/s from stored bytes and mean ms (192 rows) and auxiliary token-rate/speedup checks | `VERIFIED_FROM_RAW_EVIDENCE` (Test A densities, denominators, per-run BPB/group stats) and `VERIFIED_FROM_DERIVED_EVIDENCE` (rate formula from stored aggregates; boundary/pickled token IDs raw) |
| Derived aggregate confirmation | Confirmed arithmetic of published summaries over aggregate counts without raw per-document records | Reconstruction percentages/hits from P8 aggregate counts and P6 Fig2 count dictionaries; P7 0%/100% boundary percentages; master throughput value transcription from P6/P8 stored aggregates (26 rows) | `VERIFIED_FROM_DERIVED_EVIDENCE` / `PARTIALLY_VERIFIED`; not direct replay |
| Report-only / unavailable confirmation | Claim exists only in aggregate text/JSON with no underlying artifacts to check | Direct byte equality (lengths, ordered bytes, first mismatch, mismatch count, per-document SHA-256) for all 48 reconstruction claim sets; LM token-level scoring; repetition-level P8/P7 rates and all repetition-level variance/median/IQR; P6 contract subset membership; P6 reference elapsed timings | `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE` / `NOT_INDEPENDENTLY_REPRODUCIBLE`; no direct verification credit |

Thus Tests A and C provide substantial independent arithmetic verification where raw counts or stored byte/time aggregates exist, and Test B provides raw boundary verification of token caches; however, direct byte-exact reconstruction, LM token-level scoring, and repetition-level throughput variance remain report-only/aggregate-confirmed, not independently reproduced. This is why the overall verdict is **`INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`**, not `INDEPENDENT_VERIFICATION_COMPLETE_WITHIN_SCOPE`.

## 6. Scientific impact and limitations

1. **Integrity:** No numeric error, boundary failure, or protected-evidence modification was found; the existing Phase 10 tables are faithful to their sources (including unit conventions as coded in source scripts). The Phase 10 verdict `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS` is preserved.
2. **Scientific limits that remain:** aggregate-only reconstruction evidence (no direct byte/hash verification), aggregate-only LM totals (no logits), aggregate-only P7/P8 throughput and no raw repetitions anywhere, non-comparable harnesses with mixed units, missing MBPP LM and P6 MBPP cache/throughput, non-canonical NRTF prototypes, and P7 RTF tokenizer-condition difference.
3. **Claims that can be presented confidently (scoped):**
   - Phase 10 arithmetic (28 densities, 14 measured BPB groups, 28 reconstruction summary percentages) reproduces within tolerance with zero discrepancies.
   - Lossless-class density ordering: BPE_2K lowest tokens/byte; RTF lossless arms 2.11x-3.41x higher token cost than BPE.
   - Measured BPB does not show RTF or NRTF superiority over BPE; RTF measured arms are worse than BPE_2K; NRTF 0.2.0* is worse on both measured datasets; NRTF 0.3.0* CPython 1.801012 is lower than BPE_2K but non-canonical and single-dataset with GSM8K/MBPP unmeasured.
   - Within P8 lossless-design arms, NRTF 0.3.0* has the best stored mean encode and decode throughput on all three test splits; within the P6 reference harness, BYTE_260 has strong (lossless-arm-best encode) throughput; these are within-harness observations only.
   - All 9 NRTF rows remain non-canonical; lossy/lossless classes are kept separate; no general superiority claim is made.
4. **Claims that must not be presented:** direct byte-for-byte reconstruction verified by this independent package; LM scoring/logits independently rerun; P8/P7 repetition-level variance reproduced; unqualified cross-harness Phase 6/8 throughput ranking; master decimal-MB/s vs binary-MiB/s values compared as identical units; BPE lowest density across lossy arms; NRTF 0.3.0* GSM8K BPB (it is `NOT_MEASURED`).
5. **Further testing:** within this verification scope no further action is taken; any future direct-replay verification or new experiments are outside this package and would require separate authorization. The appropriate action now is to record the limitations and retain the existing verdict.

## 7. Overall verdict and sign-off

All ten cross-test review points are assessed. Tests A/B/C/tests are mutually consistent; the discrepancy register contains zero numeric discrepancies and zero material integrity defects; the required safeguards and governing decisions are preserved. **Cross-test review result: consistent. Overall independent verification verdict: `INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`. Phase 10 verdict remains `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS`.**

## 8. Artifacts

| File | Rows | Purpose |
|---|---:|---|
| `CROSS_TEST_REPORT.md` | - | This synthesis report |
| `DISCREPANCY_REGISTER.csv` | 20 | Census summary + 19 finding/disclosure/qualification rows; zero numeric discrepancies, zero material defects |
