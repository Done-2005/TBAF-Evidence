# Test B — Exact Reconstruction and Boundary Integrity Report

**Verdict: `PARTIAL`**

Test B completed a full census of the available reconstruction evidence and independently verified encoded token-cache integrity, split edge cases, document/hit-count boundaries and aggregate count arithmetic. Direct byte-for-byte reconstruction **could not** be independently verified because no decoded byte streams, encoded stream artifacts, per-document hash pairs, or first-mismatch logs were retained in the evidence package. Every direct length/ordered-byte/first-mismatch/total-mismatch/exact-equality/SHA-256 comparison is therefore reported as `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE`, not as a pass and not as a failure. No discrepancy was found in the evidence that does exist.

## 1. Scope and method

- Read-only inspection only: no encoding/decoding, no tokenizer import or execution, no model loading, no benchmark rerun, no file modification outside this verification directory.
- P6 cache files were opened only through a restricted unpickler that blocks all globals; only sequence structure, lengths, token-ID bounds and metadata were inspected. Cached token streams were never re-encoded or decoded.
- The census is exhaustive over the reconstruction-related evidence in the package:
  1. P8 benchmark reconstruction aggregate cells (21 dataset/arm cells).
  2. P6 confirmatory Fig2 source/structured round-trip contract counts (12 dataset/arm rows).
  3. P6 tokenized-split cache boundary integrity (10 files × 4 splits = 40 split records).
  4. P6 prepared dataset split edge cases (9 split files).
  5. P7 CPU validation `exact_raw_roundtrip_pct` rows (15 dataset/variant rows), treated as a distinct validation harness.
- Evidence tiers are kept separate: raw token-cache fields and prepared-split bytes are `RAW`; aggregate count/percentage summaries are `DERIVED`; any narrative claim without underlying per-document records is report-only. Missing direct artifacts are never replaced with manufactured decoded data.

## 2. Evidence availability census

- The protected inventory contains 812 files. A filename scan found only six `OOV_and_Roundtrip` figure/data hits (Fig2 PNG/SVG/CSV and publication-bundle copies); there are **zero** decoded byte-stream files, encoded stream files, `.u32`/`.bin` dumps, or per-document hash-pair files.
- P6 `cache/` contains exactly **10** `encoded_splits.pkl` files (GSM8K and CPython Stdlib × 5 arms: `BYTE_260`, `BPE_2K`, `RTF_FLAT`, `RTF_FACTORED`, `NRTF_CLEANROOM`). There is **no MBPP cache**. The caches store token-ID sequences, not decoded bytes.
- P8 `phase8_benchmark_full.json` stores aggregate reconstruction fields only: `docs_tested`, `exact_byte_sha256_hits`, `exact_byte_pct`, `exact_str_hits`, `exact_str_pct`, `decode_mode`. Master rows record `p8_snapshot_json_bytes` and `p8_encoded_stream_u32_bytes` as metadata sizes, not the streams themselves.
- P7 CPU JSON stores `exact_raw_roundtrip_pct` only; it has no decoded outputs or per-document records.
- P6 Fig2 stores aggregate `source_roundtrip_200` and `structured_roundtrip_200` count dictionaries only.

## 3. Byte comparison results — 58 rows, direct comparison unavailable for all

`BYTE_COMPARISON_RESULTS.csv` covers all 58 reconstruction-related cases. Direct fields (length comparison, ordered byte comparison, first mismatch offset, total mismatches, exact byte equality, SHA-256 pair comparison) are uniformly `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE`. No merged lossy/lossless success rate was computed.

### 3.1 P8 benchmark aggregate cells — 21 rows

- **12 lossless-mode cells** (`decode_mode = raw_byte_decode`: RTF 0.3.0 exact, RTF 0.4.0 exact, NRTF 0.2.0 exact, NRTF 0.3.0 exact across GSM8K/CPython/MBPP; 7,020 document-cells in total) report aggregate hits = docs = 100% and string exact = docs = 100%. Aggregate count/percentage arithmetic is `VERIFIED_FROM_DERIVED_EVIDENCE`.
- **9 lossy-mode cells** (`decode_mode = legacy_string_or_sym_decode`: RTF 0.2.1 orig, RTF 0.4.0 struct_bf, NRTF 0.1.0 proto across 3 datasets; 5,265 document-cells in total) report 0 hits / 0% and 0 string exact. Their aggregate arithmetic is `VERIFIED_FROM_DERIVED_EVIDENCE`.
- These cells are kept in separate lossless and lossy classes. The aggregate hit counts are report-derived summaries; the 12,285 underlying document comparisons cannot be replayed because no streams or hash pairs exist.

### 3.2 P6 Fig2 contract counts — 12 rows

- 6 BYTE_260/BPE_2K rows: `source_rt_json` = `{"EXACT": 200}` for GSM8K/MBPP and `{"EXACT": 179}` for CPython; `structured_rt_json` = `{"NOT APPLICABLE": ...}`. Counts match the P6 benchmark `source_roundtrip_200`/`structured_roundtrip_200` dictionaries; `aggregate_summary_status = VERIFIED_FROM_DERIVED_EVIDENCE`.
- 3 RTF_FLAT rows: source contract `{"NOT SUPPORTED": 200/179/200}`, structured contract `{"EXACT": 200/179/200}`. The structured result is not source-byte equality.
- 3 NRTF_CLEANROOM rows: source contract `LOSSY` counts 188 (GSM8K), 171 (CPython), 200 (MBPP) plus `CONTRACT_EXACT_WS_NFC` counts 12, 8, 0 respectively; `exact_source_roundtrip_pct = 0.0` for all three. These are contract-normalization counts, not raw byte equality, and are retained as lossy.
- No token streams, decoded bytes or per-document hashes exist for these contract runs; the exact subset membership of the 200/179 documents is not recorded.

### 3.3 P7 CPU round-trip validation — 15 rows

- `exact_raw_roundtrip_pct` is 100.0 for `RTF_0_3_0_exact_ws` and `NRTF_0_2_0_exact_proto` (2 variants × 3 datasets = 6 rows, lossless validation class).
- It is 0.0 for `RTF_0_2_1_orig`, `RTF_0_3_0_struct_bf` and `NRTF_0_1_0_orig_proto` (3 variants × 3 datasets = 9 rows, non-exact/lossy validation class).
- Percentages are derived summary values; hit counts at the 0%/100% boundaries are inferred from prepared test-split document counts (GSM8K 1,319; CPython 179; MBPP 257) and are consistent. This validation harness is distinct from P8; P7 variant `RTF_0_3_0_struct_bf` is not conflated with P8 `RTF_0_4_0_struct_bf`.

### 3.4 P6 token cache test splits — 10 rows

- Tokenized test caches exist for 10 dataset/arm combinations and their doc/byte/token counts match prepared splits and the P6 tokenizer benchmark. They contain token IDs only; no decoded byte output exists, so reconstruction comparison is `NOT_APPLICABLE_NO_RECONSTRUCTION_CLAIM` at the byte level and `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE` for direct byte fields.

## 4. Hash comparison results — 23,376 per-document census rows, all unavailable

`HASH_COMPARISON_RESULTS.csv` enumerates every document covered by a reconstruction claim:

| Phase / source | Cells | Documents per cell | Per-document hash rows |
|---|---:|---|---:|
| P8 aggregate reconstruction cells | 21 | 1,319 / 179 / 257 | 12,285 |
| P6 Fig2 source contract rows | 12 | 200 / 179 / 200 | 2,316 |
| P7 CPU validation rows | 15 | 1,319 / 179 / 257 | 8,775 |
| **Total** | **48** | — | **23,376** |

For every row: no original per-document SHA-256 is recorded in the evidence, no decoded artifact or decoded hash exists, no length record exists, and no hash pair exists. All 23,376 `sha256_comparison_status` values are `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE`.

- P8 per-document `published_doc_hit_claim` entries describe what the aggregate says (all claimed hit when hits = docs; none when hits = 0); they are not independently checked hash results.
- P6 Fig2 NRTF rows with mixed `LOSSY` and `CONTRACT_EXACT_WS_NFC` counts cannot attribute outcomes to individual documents because subset membership is not recorded.
- P7 CPU rows have only a percentage; 0%/100% outcomes are represented at document level without claiming a hash check.

## 5. Boundary and integrity results — 72 checks, all passed

`BOUNDARY_INTEGRITY_RESULTS.csv` contains 72 rows, all with `checks_passed = true`:

### 5.1 P6 token cache splits — 40/40 passed

- 10 files × 4 splits (`train`, `validation`, `test`, `train_eval_subset`) were loaded with the restricted unpickler. All `seqs` are non-empty; `len(seqs) == n_chunks`; chunk lengths lie in **[2, 256]** (minimum 2, maximum 256 observed); empty chunks = 0.
- `sum(retained chunk lengths) = raw_tokens - dropped_tokens` with `0 <= dropped_tokens <= n_docs` in every split. Total dropped tokens across all 40 splits = 82; 16 splits have a positive drop; maximum 29. Drops are consistent with the `chunk_ids(ids, 256)` rule discarding a trailing single-token chunk per affected document (per-document raw lengths are not stored to enumerate which documents).
- Chunk aggregate bounds hold: `2*n_chunks <= sum_retained <= 256*n_chunks`; short chunks (<256) ≤ `n_docs`; `n_chunks >= n_docs - dropped`.
- Token type/range checks: all 32 non-factored splits contain `int` token IDs within `[0, vocab_size-1]`; all 8 `RTF_FACTORED` splits contain 3-tuples of ints within `(type, role, value)` dimensions (`cpython_stdlib`: type 9, role 34, value 62,728, flat_atom 62,760; `gsm8k_main`: type 8, role 26, value 15,085, flat_atom 15,108). No negative IDs, no wrong types, no wrong tuple arity.
- Metadata integrity: for all `train`/`validation`/`test` splits, cache `n_docs` and `utf8_bytes` match the prepared split; `train_eval_subset` matches the first 250 train documents for GSM8K/CPython. For all 10 **test** caches, `raw_tokens`, `n_docs` and `utf8_bytes` match the P6 tokenizer benchmark test rows exactly (e.g., GSM8K BYTE_260 732,198 tokens; GSM8K BPE_2K 252,689; GSM8K RTF_FLAT/RTF_FACTORED 413,786; GSM8K NRTF_CLEANROOM 134,584; CPython 1,301,396 / 429,391 / 338,014 / 338,014 / 142,100).

### 5.2 Prepared split edge cases — 9/9 passed

All 9 prepared JSONL splits (`train`/`validation`/`test` × 3 datasets) match manifest `n_docs`, UTF-8 bytes, raw JSONL SHA-256 and re-derived text SHA-256; zero empty documents. Document-size extremes are recorded in the CSV: smallest 82 bytes (CPython train) and largest 15,777 bytes (CPython validation); non-ASCII character counts range 0–1,222. Test-split denominators are GSM8K 729,560 bytes, CPython 1,303,038 bytes, MBPP 119,956 bytes.

### 5.3 P8 aggregate boundaries — 21/21 passed

For every P8 cell: `docs_tested` equals the prepared test-split document count; `0 <= exact_byte_sha256_hits <= docs`; `exact_byte_pct` equals `round(100*hits/docs, 2)`; all 12 `raw_byte_decode` cells have hits = docs (100%) and all 9 `legacy_string_or_sym_decode` cells have hits = 0 (0%), with no class/mode inconsistency. These are aggregate-boundary checks only; direct byte equality remains unavailable.

### 5.4 Artifact availability census — 2/2 census checks completed

10 cache files present (expected coverage for 2 datasets × 5 arms); 0 MBPP cache files; 0 decoded/stream/hash-pair artifacts found in the 812-file inventory. This explains the `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE` direct statuses and is not a failed integrity check.

## 6. Limitations

1. **No direct byte verification.** Without original encoded streams and decoded byte outputs (or at least per-document length/hash pairs), Test B cannot verify length equality, ordered byte equality, first mismatch offset, total mismatch count, exact equality, or SHA-256 parity for any document.
2. **No per-document hashes.** P8 and P6 report only aggregate hit counts; P7 reports only percentages. Hash-only verification is also unavailable.
3. **P6 contract subset membership is unrecorded.** The `source_roundtrip_200` run covers 200 GSM8K/MBPP and 179 CPython documents, but the identity of those documents is not stored, preventing even prepared-text-to-subset mapping.
4. **No MBPP token cache.** Only GSM8K and CPython were cached in P6; MBPP reconstruction evidence is aggregate-only (P8 cells).
5. **Structured/contract counts are not source-byte equality.** RTF_FLAT structured EXACT and NRTF `CONTRACT_EXACT_WS_NFC` are contract-level outcomes; they do not verify raw source byte reconstruction.
6. **Decode modes differ by design.** P8 lossless arms use `raw_byte_decode`; lossy arms use `legacy_string_or_sym_decode`. Their outcomes are kept separate and no combined success rate is reported.

## 7. Verdict and recommended follow-up

- **Test B verdict: `PARTIAL`.** Boundary integrity of available raw token caches/prepared splits and aggregate reconstruction arithmetic are independently verified; exact reconstruction/direct byte/hash verification cannot be performed with the retained artifacts. This is an evidence-availability limitation, not a detected reconstruction failure.
- To upgrade future verification from report-only aggregate confirmation to direct verification, a subsequent authorized phase should archive, per dataset/arm/split: original and decoded byte streams (or their SHA-256 hashes plus lengths), per-document outcome records (including first mismatch offsets and mismatch counts for failures), and the membership list of any contract subsets such as `source_roundtrip_200`. This recommendation was not executed here.

## 8. Artifacts

| File | Rows | Purpose |
|---|---:|---|
| `BYTE_COMPARISON_RESULTS.csv` | 58 | Full census of byte-comparison claims (21 P8 + 12 P6 Fig2 + 15 P7 CPU + 10 P6 cache) with direct fields marked unavailable |
| `HASH_COMPARISON_RESULTS.csv` | 23,376 | Per-document hash comparison census (P8 12,285 + P6 Fig2 2,316 + P7 CPU 8,775) |
| `BOUNDARY_INTEGRITY_RESULTS.csv` | 72 | 40 cache splits + 9 prepared splits + 21 P8 aggregate boundaries + 2 availability census rows |
| `_test_b_summary.json` | — | Machine-readable roll-up of row counts and statuses |
| `TEST_B_REPORT.md` | — | This report |
