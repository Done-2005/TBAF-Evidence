# Final Independent Verification Report

**Verification package:** `PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001`  
**Workspace:** `<workspace>`  
**Overall independent verification verdict:** `INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`  
**Governing Phase 10 verdict:** `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS` (unchanged)  
**Material integrity defect found:** no  
**Numeric discrepancies found:** no

## Executive summary

Tests A, B and C independently examined the completed Phase 10 RTF/NRTF/BYTE/BPE evidence package within the read-only scope declared in `EXECUTION_SCOPE_AND_SAFETY.md`. All recalculable published numbers agree with their sources within the predeclared tolerances, token-cache/prepared-split integrity checks pass, and protected evidence is byte-for-byte unchanged. The remaining limitations are missing underlying artifacts (no decoded byte streams, per-document hash pairs, per-token LM logits, or raw repetition timings), aggregate-only reporting, mixed throughput unit conventions across harnesses, and non-canonical NRTF status. No scientific claim is upgraded beyond what the retained records support, and no RTF/NRTF-over-BPE or general superiority claim is made.

| Test | Verdict | Evidence scope | Core verified result |
|---|---|---|---|
| A - Reproducibility | `PASS_WITH_LIMITATIONS` | 84-row ledger (28 density + 28 BPB + 28 reconstruction); 9 denominator checks; 92-run BPB census | 9/9 raw split denominators verified; 28/28 densities from raw counts (19 full precision at 0.0 diff; 9 four-dp within 5e-5, max diff 4.012829650745786e-05); 50 measured runs and 14/14 measured BPB groups at 0.0 diff; 28/28 aggregate reconstruction summaries exact; 8 `NOT_MEASURED` + 6 `NOT_COMPARABLE_LOSSY` preserved |
| B - Exact reconstruction | `PARTIAL` | 72 boundary checks; 58 byte cases; 23,376 per-document hash rows | 72/72 boundary checks passed (40 cache splits, 9 prepared splits, 21 P8 aggregate boundaries, 2 availability census rows); aggregate arithmetic verified for 48 reconstruction claims; direct byte/hash comparisons `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE` for all 58 byte rows and all 23,376 hash rows |
| C - Throughput | `PASS_WITH_LIMITATIONS` | 264 throughput rows (192 P6 scaling + 42 P8 + 30 P7); 10 harness rows; master reconciliation | 192/192 P6 remediation rate formulas exact (max abs diff 0.0) plus 192/192 token-rate/speedup auxiliary checks; 26/26 populated master rows match sources (5 P6 decimal MB/s + 21 P8 binary MiB/s); 2 blank preserved; 42 P8 + 30 P7 aggregate-only rows `NOT_INDEPENDENTLY_REPRODUCIBLE`; no cross-harness winner |

## 1. Answers to the 12 required verification questions

### Q1. What did Test A independently verify?

Test A (`TEST_A_REPRODUCIBILITY/TEST_A_REPORT.md`) verified:

1. **Raw dataset denominators (9/9 splits, raw evidence).** Every prepared JSONL split was re-read; document count, summed UTF-8 bytes, raw JSONL SHA-256 and re-derived text SHA-256 (`"\n".join(texts)`) all match the stored manifest; there are zero empty documents. Test denominators are GSM8K 1,319 docs / 729,560 bytes; CPython Stdlib 179 docs / 1,303,038 bytes; MBPP 257 docs / 119,956 bytes.
2. **Token density (28/28 master rows, raw counts).** Recalculated `total_tokens / total_utf8_bytes` from raw P6/P8 tokenizer benchmark counts. All 19 full-precision rows match with absolute difference 0.0 (13 from P6 raw counts, 6 P7 full-precision values independently recalculated from matching P8 raw counts). The nine P8 four-decimal rows pass the half-ULP tolerance `5e-5`, with maximum absolute difference **4.012829650745786e-05** (M10 GSM8K RTF 0.4.0 exact: published 0.9721 vs recalculated 0.9720598717034925).
3. **BPB arithmetic and aggregation (14 measured groups, 50 measured raw runs).** For every measured raw run, stored `test_bpb` equals `test.overall_nll_bits / raw_test_bytes` (maximum per-run difference 0.0). Group means and sample standard deviations (`n-1`) were recomputed only from original per-run values and match published mean/SD with maximum absolute difference 0.0. The 42 non-measured runs are preserved: 8 `NOT_MEASURED` rows (B04, B06, B13-B18) and 6 `NOT_COMPARABLE_LOSSY` rows (B19-B22, B25, B26) carrying 42 raw lossy runs whose `test_bpb` is `null`. MBPP BPB is `NOT MEASURED` for every arm; NRTF 0.3.0* GSM8K BPB is `NOT MEASURED`; P7 NRTF 0.2.0* GSM8K BPB 1.9679313888845371 is attributed only to NRTF 0.2.0*.
4. **Reconstruction summary arithmetic (28/28 rows, derived counts).** Seven P6 Fig2 rows (M01-M07 BYTE/BPE) match `source_roundtrip_200` counts 200/200 (GSM8K), 179/179 (CPython), 200/200 (MBPP). All 21 P8 rows (M08-M28) match P8 aggregate reconstruction counts for whole test splits: 12 lossless-mode cells at hits = docs = 100%; 9 lossy-mode cells at 0 hits / 0%. Recomputed percentages agree with 0.0 difference.
5. **Explicitly not verified by Test A:** model scoring itself (no per-token logits/probabilities), and direct byte-level reconstruction (aggregate counts only).

### Q2. What did Test B independently verify?

Test B (`TEST_B_EXACT_RECONSTRUCTION/TEST_B_REPORT.md`) performed a full census of every reconstruction-related artifact and verified:

1. **Boundary and integrity checks — 72/72 passed.** Forty P6 token-cache split records (10 `encoded_splits.pkl` files: GSM8K and CPython × 5 arms, each with `train`, `validation`, `test`, `train_eval_subset`): all sequences non-empty; `len(seqs) == n_chunks`; chunk lengths within [2, 256]; empty chunks 0; `sum(retained) = raw_tokens - dropped_tokens` with `0 <= dropped_tokens <= n_docs` (82 dropped tokens total, 16 splits positive, maximum 29, consistent with singleton-tail chunk drops); all token IDs within vocabulary bounds; all 8 `RTF_FACTORED` splits contain valid 3-tuples of ints within `(type, role, value)` bounds (GSM8K type 8/role 26/value 15,085; CPython type 9/role 34/value 62,728); cache metadata matches prepared splits; all 10 test caches match P6 benchmark test doc/byte/token counts; `train_eval_subset` matches the first 250 training documents. Nine prepared JSONL split edge cases match manifest counts/bytes/hashes with zero empty documents. Twenty-one P8 aggregate reconstruction boundaries hold (`docs_tested` equals test-split document count; hits in [0, docs]; percentage = `round(100*hits/docs, 2)`; 12 `raw_byte_decode` cells hits = docs; 9 `legacy_string_or_sym_decode` cells hits = 0; no mode/class inconsistency). Two availability census rows record 10 expected cache files, 0 MBPP caches and 0 decoded/stream/hash-pair artifacts.
2. **Aggregate reconstruction arithmetic.** 48 byte-comparison rows have aggregate summaries verified from derived evidence (21 P8 + 12 P6 Fig2 + 15 P7 CPU validation); 10 P6 cache rows are `NOT_APPLICABLE_NO_RECONSTRUCTION_CLAIM` at byte level (token cache only).
3. **Direct byte comparison status.** All 58 byte-comparison rows have direct length comparison, ordered-byte comparison, first-mismatch offset, total byte mismatches, exact byte equality and SHA-256 pair comparison marked `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE`.
4. **Per-document hash census.** All 23,376 rows (12,285 P8 + 2,316 P6 Fig2 + 8,775 P7 CPU) have `hash_pair_available = no` and `sha256_comparison_status = NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE`. No per-document original or decoded SHA-256 was recorded, and no decoded artifact exists.
5. **Lossy/lossless separation.** P8 lossless-mode cells (12) and lossy-mode cells (9); P6 BYTE/BPE lossless-source contract vs RTF_FLAT lossy-source structured contract vs NRTF_CLEANROOM lossy-source contract-normalization counts; P7 CPU validation lossless-class variants (2 of 5) vs non-exact/lossy variants (3 of 5). No merged success rate was formed.

### Q3. What did Test C independently verify?

Test C (`TEST_C_THROUGHPUT/TEST_C_REPORT.md`) inspected all stored throughput evidence and verified:

1. **P6 remediation CPU scaling — 192/192 rate formulas verified from derived evidence.** For all 96 rows × encode/decode, `(batch_utf8_bytes / 1e6) / (mean_ms / 1000)` equals stored `encode_mb_s`/`decode_mb_s` with maximum absolute difference **0.0** (decimal MB/s). All 96 encode `tokens_emitted / secs` checks and all 192 speedup-vs-RTF_FLAT checks pass within tolerance. Rows are `PARTIALLY_VERIFIED` because stored mean/SD/median/IQR milliseconds are themselves aggregates over 10 repetitions and raw repetition arrays are absent; repetition statistics cannot be recomputed from original repetitions and were not inferred from aggregated means.
2. **P8 controlled benchmark — 42 operation rows aggregate-only.** Stored 2-dp mean/SD/median MiB/s and 4-dp p95 seconds only; no per-repeat rates or elapsed mean exist, so rates cannot be recalculated and are `NOT_INDEPENDENTLY_REPRODUCIBLE`. Fields named `*_mb_s` are binary MiB/s (`bytes/(1024*1024)/dt`).
3. **P7 CPU validation — 30 operation rows aggregate-only.** Stored full-precision `encode_mb_s`/`decode_mb_s` only; raw repetition/elapsed data absent; all 30 rows `NOT_INDEPENDENTLY_REPRODUCIBLE`.
4. **Phase 10 master throughput reconciliation — 26/26 populated rows match sources exactly.** Five P6-derived rows (M01, M02, M04, M05, M07) are decimal MB/s from P6 remediation batch size 500; 21 P8-derived rows (M08-M28) are binary MiB/s from P8 benchmark 2-dp mean fields. M03 and M06 are blank (`NOT MEASURED`) and preserved. M07 reuses BPE_2K tokenizer throughput because E3 varied model capacity, not tokenizer.
5. **Harness comparability — 10 rows, all `cross_harness_winner_allowed = no`.** Four self-harness pairs are `DIRECTLY_COMPARABLE`; P6 reference vs P6 remediation is `SAME_PHASE_HARNESS_ONLY`; P6 remediation vs P7, P6 remediation vs P8 and P7 vs P8 are `DESCRIPTIVE_ONLY`; P6 reference vs P7 and P6 reference vs P8 are `NOT_COMPARABLE`. No universal or cross-harness throughput winner is declared.

### Q4. Which claims remain report-only, aggregate-only or otherwise not directly verified?

| Claim class | Actual evidence available | Verification credit |
|---|---|---|
| Direct byte-for-byte reconstruction (lengths, ordered bytes, first mismatch offset, total mismatch count, exact equality, per-document SHA-256) | P8/P6/P7 store only aggregate hit counts/percentages; no decoded bytes, encoded streams, hash pairs or mismatch logs exist | Report-only / `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE` (all 58 byte rows, all 23,376 hash rows) |
| Aggregate reconstruction summaries (P8 12 lossless at 100%, 9 lossy at 0%; P6 Fig2 contract counts; P7 CPU 100%/0% percentages) | Aggregate count dictionaries/percentages in result JSON and Fig2 source data; no per-document records | Arithmetic confirmed as `VERIFIED_FROM_DERIVED_EVIDENCE`; not a direct replay |
| LM token-level likelihood/scoring | Only stored per-run aggregate `overall_nll_bits` and derived `test_bpb`; no per-token logits/probabilities | BPB division and group statistics verified from stored run totals (`VERIFIED_FROM_RAW_EVIDENCE`); token-level model scoring itself not rerun/report-only |
| P6 remediation repetition variance/median/IQR | Stored aggregate mean/SD/median/IQR ms over 10 repeats; raw timing arrays absent | Rate formula only `VERIFIED_FROM_DERIVED_EVIDENCE`; repetition statistics `NOT_INDEPENDENTLY_REPRODUCIBLE` |
| P8 and P7 throughput rates | Aggregate rates only (P8 2-dp mean/SD/median; P7 full-precision rate); no raw repetitions or elapsed means | `NOT_INDEPENDENTLY_REPRODUCIBLE`; transcription to master verified where applicable (P8 rows 26/26 overall) |
| P6 reference benchmark throughput | Single-pass aggregate `encode_docs_per_sec` and `decode_docs_per_sec_sample100`; no elapsed/repetitions | Inspected directly; not recalculable; within-harness observation only, not master source |
| Missing/absent cells | 8 `NOT_MEASURED` BPB rows; 6 `NOT_COMPARABLE_LOSSY` BPB rows; M03/M06 blank master throughput; no MBPP P6 cache | Preserved verbatim; `NOT_INDEPENDENTLY_REPRODUCIBLE` (no numeric value exists to reproduce) |

### Q5. Were any discrepancies or mismatches found?

**No.** Zero numeric discrepancies and zero material integrity defects were found.

- **Test A:** 84 ledger rows: 42 `VERIFIED_FROM_RAW_EVIDENCE` (28 density + 14 measured BPB groups), 28 `VERIFIED_FROM_DERIVED_EVIDENCE` (reconstruction arithmetic), 14 `NOT_INDEPENDENTLY_REPRODUCIBLE` (8 `NOT_MEASURED` + 6 `NOT_COMPARABLE_LOSSY` preserved absent cells), 0 `DISCREPANCY_FOUND`. All 9 split denominators passed; 50/50 measured raw runs at per-run diff 0.0; group mean/SD diff 0.0; reconstruction count equality exact.
- **Test B:** 72/72 boundary checks `checks_passed = true`; 58/58 byte rows have aggregate status verified (48) or N/A (10) with no discrepancy; all direct fields unavailable rather than failed; 23,376/23,376 hash rows unavailable; no discrepancy in available evidence.
- **Test C:** 192/192 P6 rate rows verified at max abs diff 0.0; 192/192 auxiliary checks pass; 26/26 populated master throughput rows match sources exactly; 0 mismatches; 72 rows aggregate-only; 2 blank rows preserved; 0 throughput discrepancy.
- **Protected evidence:** 812/812 protected files `UNCHANGED` between pre and post scans; 0 modified, 0 added, 0 deleted, 0 mtime changes; total bytes 6,615,855,864 before and after.
- **Non-numeric findings:** `CROSS_TEST_CONSISTENCY/DISCREPANCY_REGISTER.csv` has 20 rows (one summary DR-000 + 19 finding/disclosure rows DR-001 to DR-019; all `numeric_discrepancy_found = no`, `material_integrity_defect = no`). They record unit-label/mixing disclosures, M07 measurement reuse, P7 raw status mis-tag (DEF-P7-01), P7 RTF tokenizer-condition difference, P8 telemetry/idle-threshold asymmetry, P6 reference sample100 protocol, contract-vs-byte distinctions, missing direct/logit/repetition artifacts, 4-dp precision tier, preserved absent cells, claim qualifications, and governance preservation. None is a calculation error or evidence-integrity failure.

### Q6. Are the published throughput calculations correct?

- **Yes where independent recalculation is possible from retained records.** All 192 P6 remediation encode/decode MB/s values exactly satisfy `(batch_utf8_bytes / 1e6) / (mean_ms / 1000)`; all 96 encode token-rate and all 192 speedup-vs-RTF_FLAT auxiliary checks also pass. P6 scaling stores both required inputs (`batch_utf8_bytes`, mean ms) and is the only throughput harness for which rate formulas can be independently recalculated. The 26 populated Phase 10 master throughput cells copy their sources exactly (0.0 difference): five P6 decimal MB/s rows and 21 P8 binary MiB/s rows.
- **P8 and P7 cannot be independently recalculated at the rate level** because only aggregate outputs are stored (P8 2-dp mean/SD/median MiB/s; P7 full-precision MB/s); elapsed means and raw repetition arrays are absent. Their stored aggregates are faithfully transcribed where used, but "calculation correctness" at repetition level remains unverified.
- **P6 repetition-level dispersion (SD/median/IQR) is not independently verified** because raw timing arrays are absent; only the rate-from-stored-aggregate formula is verified.
- **Unit caveat:** P8 rates are binary MiB/s (`1024*1024`) despite `*_mb_s` field names; P6 remediation and P7 use decimal MB/s (`1e6`); the master table mixes 5 decimal-MB/s rows with 21 binary-MiB/s rows in the same columns without per-row unit annotation. Raw numeric comparisons across those row blocks are not like-for-like. P8 values are rounded to 2 decimal places.

### Q7. What harness and unit disclosures affect interpretation?

| Harness | Phase | Protocols and coverage | Stored unit (actual) | Repetitions / raw retention | Idle-CPU check | Role in master |
|---|---|---|---|---|---|---|
| P6 reference tokenizer benchmark | P6 confirmatory | 30 rows (15 validation + 15 test; 5 arms × 3 datasets); single timing pass; encode over whole split; decode over `sample100` (up to 100 docs) | docs/sec (`encode_docs_per_sec`, `decode_docs_per_sec_sample100`) | single pass; no repetitions/raw elapsed stored | not recorded | not used |
| P6 remediation CPU scaling | P6 scientific remediation | 96 rows = 2 datasets (GSM8K, CPython; **no MBPP**) × 6 arms (BYTE_260, BPE_2K, BPE_2K_BATCH/rust_batch, RTF_FLAT, RTF_FACTORED, NRTF_CLEANROOM) × 8 batch sizes (1, 5, 10, 25, 50, 100, 250, 500 docs) | **decimal MB/s** (`1e6`) plus `encode_tok_s`, speedup | 2 warmups + 10 repeats; only aggregate mean/SD/median/IQR ms stored; raw arrays absent | yes (idle-host check; hardware telemetry in JSON) | M01, M02, M04, M05, M07 (batch 500) |
| P7 CPU validation | P7 RTF/NRTF improvement | 15 rows = 3 datasets × 5 variants; whole test split | **decimal MB/s** (`1e6`) | warmup + 5 timed repeats; aggregate rates only; no raw elapsed/repetitions; host telemetry only in P7 report, not result JSON | not in result JSON | not used |
| P8 controlled benchmark | P8 final closure | 21 cells = 3 datasets × 7 arms (3 lossy-mode arms, 4 lossless-mode arms); whole test split | **binary MiB/s** (`1024*1024`) despite field names `*_mb_s`; 2-dp mean/SD/median, 4-dp p95 seconds | 1 warmup + 5 repeats; aggregate summaries only; raw rates/elapsed absent | host telemetry logged (`host_start`/`host_end`) but script enforces no idle-CPU threshold | M08-M28 |

Key interpretive consequences:

- **P6 reference docs/sec vs P6 remediation decimal MB/s** are different protocols and units in the same phase: `SAME_PHASE_HARNESS_ONLY`, never directly ranked.
- **P6 reference vs P7 and P8:** `NOT_COMPARABLE` (different phase, harness, protocol, unit).
- **P6 remediation vs P7, P6 remediation vs P8, P7 vs P8:** `DESCRIPTIVE_ONLY` only; shared unit labels (P6/P7) or overlapping tokenizer versions (P7/P8) do not make protocols directly comparable. P8 uses different units (binary MiB/s), different repetitions (5 vs 7/10), different telemetry and missing idle enforcement.
- **P7 variant naming:** P7 `RTF_0_3_0_struct_bf` must not be conflated with P8 `RTF_0_4_0_struct_bf`.
- **P8 lossless vs lossy decode modes:** lossless arms use `raw_byte_decode`; lossy arms use `legacy_string_or_sym_decode`, with 0% byte-exact reconstruction. Lossy arm throughput is not a lossless comparator.
- **Master mixing and reuse:** M01, M02, M04, M05, M07 are decimal MB/s from P6 remediation batch 500 (M07 reuses BPE_2K because E3 varies model capacity, not tokenizer); M08-M28 are binary MiB/s from P8. M03 and M06 are blank (`NOT MEASURED`). No unqualified cross-harness Phase 6/8 throughput ranking is valid.

### Q8. What is the scientific impact?

1. **Integrity is confirmed within available evidence.** Phase 10's numeric tables are faithful to retained sources: 28 density rows, 14 measured BPB groups, 28 reconstruction summary rows, and 26 populated master throughput rows reproduce with zero numeric discrepancy, and all 72 boundary checks pass. The governing Phase 10 scientific verdict therefore remains `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS`.
2. **Direct reconstruction remains unproven by independent replay.** The evidence consistently reports 100% aggregate byte parity for P8 lossless-mode arms and 0% for lossy arms, and lossless token-cache boundaries are intact, but no decoded streams, encoded streams, per-document hashes or mismatch logs exist. Scientific statements about "100% byte-exact reconstruction" must be labeled aggregate/report-derived, not directly verified.
3. **No LM superiority for RTF or NRTF over BPE is established.** Every measured RTF arm has higher BPB than BPE_2K on every measured dataset; NRTF 0.2.0* is worse than BPE on both GSM8K and CPython. NRTF 0.3.0* CPython BPB 1.8010123544278123 is lower than BPE_2K 1.9255435879637248, but NRTF 0.3.0* is non-canonical and its GSM8K/MBPP BPB are `NOT_MEASURED`; it is a single-dataset non-canonical result, not general superiority. The lowest measured GSM8K BPB is the P6 E3 BPE 600-step control (1.7897667526039909, 3 seeds). MBPP BPB is `NOT_MEASURED` for all arms.
4. **Density results are class-dependent.** Among lossless/byte-exact arms, BPE_2K has the lowest tokens/byte on all three datasets, and lossless RTF arms cost about 2.11x-3.41x more tokens per byte than BPE. Lossy `NRTF_0_1_0_PROTO` has lower raw tokens/byte on all datasets (and lossy `RTF_0_2_1_ORIG` on CPython is lower than BPE), but these arms are 0% byte-exact and cannot be pooled with lossless arms.
5. **Throughput conclusions are strictly within-harness.** Within P8 lossless-design arms, NRTF 0.3.0* has the highest stored mean encode and decode MiB/s on all three datasets, but it is non-canonical, aggregate-only, and P8 lacks idle-CPU threshold enforcement; lossy arms report higher raw rates and are excluded from the lossless comparison. Within the P6 reference harness, BYTE_260 shows strong lossless encode throughput (highest lossless encode docs/sec on all datasets; highest lossless decode sample100 on CPython/MBPP, with BPE_2K higher on GSM8K decode sample100). Within P6 remediation lossless arms, BYTE_260 leads encode and decode decimal MB/s on both datasets (GSM8K, CPython; no MBPP). No cross-harness Phase 6/8 ranking is supported.
6. **Governance is unchanged.** All 9 NRTF master rows remain non-canonical internal prototypes (canonical rights `NOT_VALIDATED`); RTF 0.2.1 remains the preserved canonical baseline; RTF 0.4.1 is at most a bounded engineering patch and is not promoted; Phase 9 remains unauthorized; no architecture restructuring occurred and no general superiority claim is made.

### Q9. What can be presented confidently?

The following scoped statements have direct support in this verification package:

1. **Phase 10 arithmetic and reporting integrity** within available evidence: all 28 density rows, all 14 measured BPB group means/SDs from 50 raw runs, all 28 aggregate reconstruction summaries, all 9 raw split denominators, and all 26 populated master throughput rows reproduce with zero numeric discrepancies under the predeclared tolerances.
2. **Token-cache and prepared-split boundary integrity:** 72/72 boundary checks pass, including all 40 P6 cache splits, all 10 test-cache benchmark count matches, all 9 prepared splits, and all 21 P8 aggregate reconstruction boundaries.
3. **Lossless-class density ordering:** BPE_2K has the lowest tokens/byte among lossless/byte-exact arms on GSM8K, CPython and MBPP; RTF lossless arms carry 2.11x-3.41x BPE's token-per-byte cost; BYTE_260 carries 2.44x-3.03x BPE's tokens/byte.
4. **Measured BPB comparisons:** RTF and NRTF measured results do not establish superiority over BPE; all measured RTF arms are worse than BPE_2K; NRTF 0.2.0* is worse on both measured datasets; NRTF 0.3.0* CPython is lower than BPE_2K but non-canonical and single-dataset; MBPP BPB is not measured.
5. **Within-harness throughput observations:** P8 lossless-design NRTF 0.3.0* leads stored mean encode/decode MiB/s on all three datasets; P6 reference BYTE_260 leads lossless encode docs/sec on all datasets (lossless decode sample100 lead on CPython/MBPP, BPE higher on GSM8K); P6 remediation BYTE_260 leads lossless decimal MB/s on GSM8K and CPython; P6 remediation rate formulas reproduce exactly.
6. **Preserved evidence statuses:** 8 `NOT_MEASURED` + 6 `NOT_COMPARABLE_LOSSY` BPB cells, blank M03/M06 throughput, MBPP BPB absence, and NRTF 0.3.0* GSM8K BPB absence are reported accurately as absent, not as zero or failed values.
7. **Governance preservation:** NRTF non-canonical status, canonical RTF 0.2.1 baseline, bounded-patch status of RTF 0.4.1, Phase 9 unauthorized, and no architecture restructuring.

Every statement must carry its scope: lossless vs lossy class; harness/phase/unit; aggregate-derived vs direct; measured dataset vs `NOT_MEASURED`.

### Q10. What remains unverified?

1. **Direct byte-for-byte reconstruction** for every P8, P6 Fig2 and P7 CPU claim: no lengths, ordered-byte comparison, first-mismatch offsets, total mismatch counts, exact equality or per-document SHA-256 could be checked because no decoded byte artifacts, encoded stream artifacts, per-document hash pairs or mismatch logs exist. This applies to all 58 byte rows and 23,376 hash rows.
2. **LM token-level scoring:** no per-token logits/probabilities or per-document NLL files exist, so the model forward pass and token likelihoods cannot be independently rerun. Only stored run totals and BPB arithmetic/aggregation were verified.
3. **Repetition-level throughput and variance:** P8 (42 operation rows) and P7 (30 rows) rates cannot be recalculated; P6 scaling rate formulas were verified only from stored bytes and stored mean ms, and P6 mean/SD/median/IQR across 10 repetitions cannot be recomputed from original repetitions. P8/P7 lack raw per-repeat times; P6 reference lacks raw elapsed times.
4. **P6 Fig2 contract subset membership** (200 GSM8K/MBPP or 179 CPython documents) is not recorded, so those contract results cannot be tied to specific prepared documents; there is no MBPP P6 token cache (caches cover only GSM8K and CPython); P6 cache files contain token IDs only, with no decoded byte output.
5. **P8 encoded stream/snapshot files** are absent (only byte-size metadata appears in P8 JSON/master); P7 host/environment telemetry is absent from its result JSON (report-only).
6. **All `NOT_MEASURED`/`NOT_COMPARABLE_LOSSY`/blank evidence:** MBPP BPB for all arms; NRTF 0.3.0* GSM8K BPB; RTF 0.4.0 exact GSM8K/MBPP BPB; master M03/M06 throughput; any cross-harness Phase 6/8 throughput ranking (structurally unsupported, not merely unmeasured).
7. **Execution behavior:** no tokenizer fit/encode/decode, training, inference or benchmark was executed or verified at runtime; verification is limited to retained records and derived arithmetic.

### Q11. Is further testing necessary?

Within this verification's read-only evidentiary scope, **no further test is required** to complete this package: all available relevant artifacts were exhaustively checked, all recalculable values matched, all boundary checks passed, and no material integrity defect or numeric discrepancy was found. The existing Phase 10 verdict `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS` is sustained, and the overall verdict is `INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`.

Further testing would be necessary **only if stakeholders want to upgrade any claim beyond its current evidence tier** - specifically: (a) direct byte-level reconstruction verification requires archiving encoded/decoded streams or per-document hash/length/outcome records; (b) token-level LM scoring verification requires retaining per-token logits/probabilities or per-document NLL records; (c) trustworthy repetition-level throughput/variance and cross-harness comparisons require archiving raw repetition timings under a common protocol and unit convention; (d) filling `NOT_MEASURED` cells (e.g., MBPP BPB) requires new authorized experiments. None of these is authorized or performed here; Phase 9 remains unauthorized. Until such artifacts or authorized experiments exist, the limitations must be retained and the affected statements must remain scoped or labeled aggregate/report-derived.

### Q12. What is the distinction between independent verification and report-based confirmation?

| Tier | Definition | Examples in this package | Permitted characterization |
|---|---|---|---|
| Independent verification from raw evidence | The verifier re-reads underlying raw records and recalculates the quantity without reusing the published summary as input | Split doc/byte/hash counts from prepared JSONL; token densities from raw P6/P8 tokenizer counts; per-run BPB from stored `overall_nll_bits` divided by raw test bytes; group mean/SD from 50 raw run values; P6 cache chunk/token-ID/metadata integrity from restricted unpickling | Independently verified within the stated evidentiary scope (`VERIFIED_FROM_RAW_EVIDENCE`; boundary checks) |
| Derived aggregate confirmation | The published summary is checked arithmetically against stored aggregate counts/aggregates, without per-document/per-token/per-repetition raw data | Reconstruction hit counts/percentages from P8 aggregate counts, P6 Fig2 count dictionaries, P7 percentages; P6 scaling MB/s from stored bytes and stored mean ms; master cell transcription from source aggregates | Confirmed as consistent aggregate arithmetic (`VERIFIED_FROM_DERIVED_EVIDENCE` / `PARTIALLY_VERIFIED`); not a direct replay |
| Report-based / aggregate-only confirmation | The claim rests on a narrative, aggregate JSON field or percentage with no retained underlying records; the verifier can only read and record it | Direct byte equality, per-document SHA-256 parity, first-mismatch/mismatch counts; LM token-level scoring; P8/P7 repetition rates; P6 repetition-level SD/median/IQR | Recorded and marked `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE` or `NOT_INDEPENDENTLY_REPRODUCIBLE`; no direct verification credit |

"Independent verification" in this package means independent recalculation and integrity checking of the evidence that exists; it is not a rerun of model training/inference, tokenizer execution, or benchmarks, and it does not convert report-based claims into directly verified facts. Report-based confirmation is weaker: it confirms that stored summaries are internally consistent and faithfully transcribed, but cannot detect errors in the unretained underlying data. The distinction drives the verdict `INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`: Tests A and C achieved substantial independent arithmetic verification (within their stated aggregate limits), Test B verified token-cache/prepared-split boundaries at raw level but could only confirm aggregate reconstruction summaries, and direct reconstruction, LM token scoring and repetition-level variance remain unverified.

## 2. Safety, scope and protected-evidence compliance

- Only files under `PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001\` were created or modified; temporary generator scripts and summaries were written to the approved temp directory outside the workspace evidence roots.
- No training, inference, tokenizer fit/encode/decode execution, new LM/tokenizer/throughput benchmark, dataset creation, package rebuild/install, environment change, Git commit/push, publication, or Phase 9 activity occurred. No project script or tokenizer package was imported or executed. Pickle caches were opened only with a restricted unpickler blocking all global lookups; cached token streams were never decoded or re-encoded.
- Protected evidence: 812/812 files across `TBAF_PHASE6_CONFIRMATORY_VALIDATION_001` (357), `TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001` (115), `TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001` (54), `TBAF_PHASE8_FINAL_CLOSURE_001` (116), `TBAF_FINAL_TECHNICAL_AUDIT_001` (12), and `RTF_Comparison_Charts_and_Research_Validation` (158) are **UNCHANGED** between pre and post scans (pre count 812, post scan 812, unchanged 812, modified 0, added 0, deleted 0, mtime changes 0, total bytes 6,615,855,864 both scans). See `PROTECTED_HASHES_PRE.csv` and `PROTECTED_HASHES_POST.csv`.
- No misleading placeholder files were created. All required artifacts exist with content and row counts summarized below.

## 3. Completion checklist and artifact inventory

| Required item | Status |
|---|---|
| `README.md`, `FINAL_VERIFICATION_REPORT.md`, `EXECUTION_SCOPE_AND_SAFETY.md`, `INPUT_INVENTORY.csv`, `PROTECTED_HASHES_PRE.csv`, `PROTECTED_HASHES_POST.csv`, `FINAL_DECISION.md`, `MANIFEST.sha256` | Present |
| `TEST_A_REPRODUCIBILITY/`: `TEST_A_REPORT.md`, `REPRODUCED_MEASUREMENTS.csv`, `BPB_RECALCULATION.csv`, `TOKEN_DENSITY_RECALCULATION.csv`, `RECONSTRUCTION_SUMMARY_CHECKS.csv` (+ `DATASET_DENOMINATOR_CHECKS.csv`, `BPB_PER_RUN_RECALCULATION.csv`, `_test_a_summary.json`) | Present |
| `TEST_B_EXACT_RECONSTRUCTION/`: `TEST_B_REPORT.md`, `BYTE_COMPARISON_RESULTS.csv`, `HASH_COMPARISON_RESULTS.csv`, `BOUNDARY_INTEGRITY_RESULTS.csv` (+ `_test_b_summary.json`) | Present |
| `TEST_C_THROUGHPUT/`: `TEST_C_REPORT.md`, `THROUGHPUT_RECALCULATION.csv`, `HARNESS_COMPARABILITY.csv` (+ `_test_c_summary.json`) | Present |
| `CROSS_TEST_CONSISTENCY/`: `CROSS_TEST_REPORT.md`, `DISCREPANCY_REGISTER.csv` | Present |
| All PASS/verified rows have identifiable source | Yes - source file/row and evidence tier columns in every CSV; see test reports |
| Missing artifacts recorded | Yes - `EXECUTION_SCOPE_AND_SAFETY.md` Section 8, Test A/B/C limitations, `DISCREPANCY_REGISTER.csv` |
| Protected hashes unchanged | Yes - 812/812 `UNCHANGED` in `PROTECTED_HASHES_POST.csv` |
| No historical/frozen modification; no prohibited operation | Yes |
| Output manifest verifies | `MANIFEST.sha256` covers every verification artifact except itself; verified by independent SHA-256 check |

Row-count inventory:

| File | Rows (excl. header) |
|---|---:|
| `INPUT_INVENTORY.csv` | 812 |
| `PROTECTED_HASHES_PRE.csv` / `PROTECTED_HASHES_POST.csv` | 812 / 812 |
| `TEST_A_REPRODUCIBILITY/DATASET_DENOMINATOR_CHECKS.csv` | 9 |
| `TEST_A_REPRODUCIBILITY/TOKEN_DENSITY_RECALCULATION.csv` | 28 |
| `TEST_A_REPRODUCIBILITY/BPB_PER_RUN_RECALCULATION.csv` | 92 |
| `TEST_A_REPRODUCIBILITY/BPB_RECALCULATION.csv` | 28 |
| `TEST_A_REPRODUCIBILITY/RECONSTRUCTION_SUMMARY_CHECKS.csv` | 28 |
| `TEST_A_REPRODUCIBILITY/REPRODUCED_MEASUREMENTS.csv` | 84 |
| `TEST_B_EXACT_RECONSTRUCTION/BOUNDARY_INTEGRITY_RESULTS.csv` | 72 |
| `TEST_B_EXACT_RECONSTRUCTION/BYTE_COMPARISON_RESULTS.csv` | 58 |
| `TEST_B_EXACT_RECONSTRUCTION/HASH_COMPARISON_RESULTS.csv` | 23,376 |
| `TEST_C_THROUGHPUT/THROUGHPUT_RECALCULATION.csv` | 264 |
| `TEST_C_THROUGHPUT/HARNESS_COMPARABILITY.csv` | 10 |
| `CROSS_TEST_CONSISTENCY/DISCREPANCY_REGISTER.csv` | 20 |

## 4. Final verdict

**Overall independent verification verdict: `INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`.**

All available evidence was exhaustively inspected across Tests A, B and C; recalculable arithmetic verifies with zero numeric discrepancies; token-cache and prepared-split boundaries pass 72/72; protected evidence is unchanged 812/812; no material integrity defect exists. The limitations are evidence-availability and comparability constraints (aggregate-only reconstruction, no logits, aggregate-only P7/P8 throughput and no raw repetitions, mixed units/harnesses, preserved absent cells, non-canonical NRTF status), so the governing Phase 10 verdict **`RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS` remains unchanged**, Phase 9 remains unauthorized, and no RTF/NRTF-over-BPE or general superiority claim is made. See `FINAL_DECISION.md` for the concise decision record.
