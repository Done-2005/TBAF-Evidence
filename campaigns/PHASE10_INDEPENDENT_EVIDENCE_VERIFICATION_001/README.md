# Phase 10 Independent Evidence Verification 001

**Package:** `PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001`  
**Workspace:** `<workspace>`  
**Governing Phase 10 verdict:** `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS` (unchanged)  
**Overall verification verdict:** `INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`  
**Material integrity defect:** none found  
**Numeric discrepancies:** none found

This package independently verifies the completed Phase 10 RTF/NRTF/BYTE/BPE evidence package within a strictly read-only evidentiary scope. No training, inference, tokenizer run, benchmark, dataset creation, package change, environment change, Git operation, publication, or Phase 9 action occurred. No historical Phase 6/7/8 or frozen Phase 10 artifact was modified.

## Test verdicts

| Test | Verdict | Headline result |
|---|---|---|
| A - Reproducibility | `PASS_WITH_LIMITATIONS` | 84-row ledger (28 density + 28 BPB + 28 reconstruction); all 9 raw split denominators, all 28 densities, 14/14 measured BPB groups (50 raw runs), and 28/28 reconstruction aggregate summaries verified; 0 numeric discrepancies; LM scoring itself and direct reconstruction are not independently replayable |
| B - Exact reconstruction | `PARTIAL` | 72/72 boundary integrity checks passed (40 token-cache splits, 9 prepared splits, 21 P8 aggregate boundaries, 2 availability census rows); 58 byte cases and 23,376 per-document hash rows cannot be directly compared because no encoded/decoded streams, per-document hash pairs or mismatch logs exist; all direct comparisons `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE` |
| C - Throughput | `PASS_WITH_LIMITATIONS` | 264 throughput rows inspected; 192/192 P6 remediation encode/decode MB/s rates recalculated exactly (max abs diff 0.0) plus 192/192 token-rate/speedup checks pass; 26/26 populated master throughput rows match sources; P8 (42 rows) and P7 (30 rows) are aggregate-only `NOT_INDEPENDENTLY_REPRODUCIBLE`; no cross-harness ranking |

## Directory map

| Path | Purpose |
|---|---|
| `EXECUTION_SCOPE_AND_SAFETY.md` | Predeclared scope, prohibited operations, tolerances, census/sample rules, missing-dependency record |
| `INPUT_INVENTORY.csv` | 812-file read-only discovery inventory of protected evidence |
| `PROTECTED_HASHES_PRE.csv` | Pre-verification SHA-256/size/mtime baseline for 812 protected files |
| `PROTECTED_HASHES_POST.csv` | Post-verification re-hash comparison: 812/812 UNCHANGED, 0 modified, 0 added, 0 deleted |
| `FINAL_VERIFICATION_REPORT.md` | Main report answering the 12 required verification questions |
| `FINAL_DECISION.md` | Concise decision record and preserved governing constraints |
| `MANIFEST.sha256` | SHA-256 manifest covering every verification artifact in this directory except itself |
| `TEST_A_REPRODUCIBILITY/TEST_A_REPORT.md` | Test A report and full artifact set (see below) |
| `TEST_B_EXACT_RECONSTRUCTION/TEST_B_REPORT.md` | Test B report and full artifact set |
| `TEST_C_THROUGHPUT/TEST_C_REPORT.md` | Test C report and full artifact set |
| `CROSS_TEST_CONSISTENCY/CROSS_TEST_REPORT.md` | Cross-test claim assessment and `DISCREPANCY_REGISTER.csv` |

### Test A artifacts (`TEST_A_REPRODUCIBILITY/`)

`TEST_A_REPORT.md`; `DATASET_DENOMINATOR_CHECKS.csv` (9 rows); `TOKEN_DENSITY_RECALCULATION.csv` (28 rows); `BPB_PER_RUN_RECALCULATION.csv` (92 rows); `BPB_RECALCULATION.csv` (28 rows); `RECONSTRUCTION_SUMMARY_CHECKS.csv` (28 rows); `REPRODUCED_MEASUREMENTS.csv` (84 rows); `_test_a_summary.json`.

### Test B artifacts (`TEST_B_EXACT_RECONSTRUCTION/`)

`TEST_B_REPORT.md`; `BOUNDARY_INTEGRITY_RESULTS.csv` (72 rows); `BYTE_COMPARISON_RESULTS.csv` (58 rows); `HASH_COMPARISON_RESULTS.csv` (23,376 rows); `_test_b_summary.json`.

### Test C artifacts (`TEST_C_THROUGHPUT/`)

`TEST_C_REPORT.md`; `THROUGHPUT_RECALCULATION.csv` (264 rows); `HARNESS_COMPARABILITY.csv` (10 rows); `_test_c_summary.json`.

### Cross-test artifacts (`CROSS_TEST_CONSISTENCY/`)

`CROSS_TEST_REPORT.md`; `DISCREPANCY_REGISTER.csv` (20 rows: 1 census summary + 19 finding/disclosure rows, zero numeric discrepancies, zero material defects).

## Key safeguards preserved

- Governing Phase 10 verdict remains `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS`; Phase 9 remains unauthorized.
- RTF 0.2.1 remains the preserved published canonical baseline; RTF 0.4.1 is at most a bounded engineering patch and is not promoted.
- NRTF 0.1.0*, 0.2.0* and 0.3.0* remain non-canonical internal prototypes with unresolved ownership/rights/governance; canonical rights `NOT_VALIDATED`.
- Lossy and lossless arms are never pooled in BPB, density or reconstruction success rates.
- No RTF/NRTF-over-BPE superiority claim and no general tokenizer/architecture superiority claim is made.
- NRTF 0.3.0* CPython BPB 1.8010123544278123 is non-canonical; NRTF 0.3.0* GSM8K BPB is `NOT MEASURED`; P7 NRTF 0.2.0* GSM8K BPB 1.9679313888845371 is attributed only to NRTF 0.2.0*.
- MBPP BPB remains `NOT MEASURED`.
- P8 rates are binary MiB/s despite `*_mb_s` names; P6 remediation and P7 rates are decimal MB/s; the Phase 10 master throughput columns mix these conventions without per-row unit annotation.
- No unqualified cross-harness Phase 6/8 throughput ranking.

## Verification of this package

`MANIFEST.sha256` uses standard `sha256sum` format (`<64-hex>  <relative-posix-path>`) covering every file in this directory except `MANIFEST.sha256` itself. Verify from the package directory with `sha256sum -c MANIFEST.sha256` (or a SHA-256 checker honoring the same format). Protected evidence itself is guarded separately by `PROTECTED_HASHES_PRE.csv` vs `PROTECTED_HASHES_POST.csv`.
