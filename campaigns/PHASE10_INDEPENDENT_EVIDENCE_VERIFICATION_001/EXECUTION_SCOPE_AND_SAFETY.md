# Execution Scope and Safety Declaration

**Verification package:** `PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001`  
**Declared:** `2026-12-22T09:47:45+05:30` (before any Test A/B/C comparison CSV or report was emitted)  
**Workspace:** `<workspace>`  
**Governing Phase 10 verdict:** `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS`

## 1. Objective and governing constraints

This package independently checks the completed Phase 10 RTF/NRTF/BYTE/BPE evidence package within a read-only evidentiary scope. It does not extend, rerun, or replace the Phase 10 scientific campaign.

The following boundaries are fixed for this verification:

- The Phase 10 verdict remains `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS` unless a material integrity defect is established. No such defect is assumed or sought.
- Phase 9 remains unauthorized.
- RTF 0.2.1 remains the preserved published canonical baseline.
- RTF 0.4.1 is at most a bounded engineering patch and is not promoted here.
- NRTF 0.1.0*, 0.2.0*, and 0.3.0* remain non-canonical internal prototypes with unresolved ownership, rights, and governance; their canonical rights are `NOT_VALIDATED`.
- Lossy arms are never mixed with lossless arms in BPB comparisons or in a pooled reconstruction success rate.
- No RTF/NRTF-over-BPE superiority claim is made, and no architecture restructuring is authorized.
- Only files under `PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001\` are created or modified by this verification.

## 2. Prohibited operations

No training, inference experiment, new LM/tokenizer/throughput benchmark, tokenizer fit/encode/decode execution, or new dataset creation was performed. Project tokenizer packages and scripts were not imported, executed, rebuilt, installed, or changed. No project test or benchmark script was run. No environment or dependency installation was changed. No Git commit, push, publication, or Phase 9 action was taken. No historical Phase 6/7/8 evidence, audit file, or frozen Phase 10 artifact was edited, deleted, moved, or regenerated.

All calculations were performed by temporary stdlib-only Python code stored outside the protected evidence directories. Project scripts and tokenizer packages were read only as methodology/source evidence. Pickle caches were opened only with a restricted unpickler that blocks every global class/function lookup; only built-in containers, integers, strings, and metadata were read. No cached token sequence was decoded or re-encoded.

## 3. Protected evidence and hash guard

The protected scope is the complete file census of these six directories:

| Protected root | Files |
|---|---:|
| `TBAF_PHASE6_CONFIRMATORY_VALIDATION_001` | 357 |
| `TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001` | 115 |
| `TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001` | 54 |
| `TBAF_PHASE8_FINAL_CLOSURE_001` | 116 |
| `TBAF_FINAL_TECHNICAL_AUDIT_001` | 12 |
| `RTF_Comparison_Charts_and_Research_Validation` | 158 |
| **Total** | **812** |

Pre-verification SHA-256, size, relative path, category, and timestamp were captured in `PROTECTED_HASHES_PRE.csv` at `2026-12-22T09:21:10+05:30` (6,615,855,864 bytes total). After report generation, the same 812 paths are re-hashed into `PROTECTED_HASHES_POST.csv` and compared for path-set, size, SHA-256, and last-write-time changes. Any unexpected change requires stopping the affected verification claim and reporting it without repair.

`INPUT_INVENTORY.csv` records the read-only discovery census as 812 files (654 historical evidence files, 95 Phase 10 context-derived files, and 63 Phase 10 derived outputs), with absolute path, relative path, filename, size, SHA-256, evidence phase, category, origin type, and Phase 10 output flag.

## 4. Evidence hierarchy and verdict vocabulary

Evidence is ranked strictly as follows:

1. **Raw evidence** — original per-run/source JSON or cache records with countable quantities (for example, per-run `test.overall_nll_bits`, raw test byte counts recomputed from prepared JSONL `text`, raw token counts, or cached token IDs).
2. **Derived/summary evidence** — tables or JSON summaries that aggregate raw evidence (for example, P8 reconstruction hit counts or P6 Fig1/Fig2 source tables).
3. **Report-only evidence** — prose or tables whose underlying raw records are not retained.
4. **Unavailable evidence** — required artifacts absent from the archive.

Test A row statuses use only: `VERIFIED_FROM_RAW_EVIDENCE`, `VERIFIED_FROM_DERIVED_EVIDENCE`, `PARTIALLY_VERIFIED`, `NOT_INDEPENDENTLY_REPRODUCIBLE`, `DISCREPANCY_FOUND`.

Test-level verdicts use only: `PASS`, `PASS_WITH_LIMITATIONS`, `PARTIAL`, `NOT_INDEPENDENTLY_REPRODUCIBLE`, `FAIL`, `NOT_RUN`.

Overall verdicts use only: `INDEPENDENT_VERIFICATION_COMPLETE_WITHIN_SCOPE`, `INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`, `INDEPENDENT_VERIFICATION_PARTIAL`, `MATERIAL_DISCREPANCY_REQUIRES_REVIEW`, `VERIFICATION_BLOCKED`.

For deliberately missing or non-comparable Test A cells, `NOT_INDEPENDENTLY_REPRODUCIBLE` means no numeric value exists to reproduce; the original `NOT_MEASURED` or `NOT_COMPARABLE_LOSSY` status is preserved in a separate published-status column and is not treated as a numeric discrepancy.

## 5. Predeclared Test A precision and tolerance rules

These rules were fixed before any comparison CSV was written:

1. **Full-precision floating-point values** (P6/P7 densities, per-run/group BPB, summary percentages derived from counts): match when
   `abs(recalculated - published) <= max(1e-12, 1e-12 * max(abs(recalculated), abs(published)))`.
2. **Published 4-decimal token densities** (P8 benchmark `tokens_per_byte` values in Phase 10 master): match when
   `abs(recalculated - published) <= 5e-5` (half a unit in the last published decimal place), with the full-precision value reported alongside.
3. **Published count-derived percentages**: percentages are recalculated as `100 * hits / docs_tested`; a published percentage rounded to 2 decimals uses tolerance `0.005`, otherwise the full-precision rule applies. Integer count differences must be exactly zero.
4. **Published 2-decimal throughput summaries**: not used for Test A; see Section 7 for Test C.
5. **Group statistics**: recomputed only from original per-run values as arithmetic mean and sample standard deviation (`n - 1` denominator). An aggregated mean is never used as an input to reconstruct repetition-level variance.
6. **Absolute and relative differences**: every row records absolute difference and, where the published value is non-zero, relative difference `abs(diff) / abs(published)`. Missing published values remain missing; zero is not substituted.
7. **Status precedence**: any failed count/identity, raw-byte-denominator, or tolerance check is `DISCREPANCY_FOUND`; a value verified only from aggregate summary arithmetic without raw stream evidence is `VERIFIED_FROM_DERIVED_EVIDENCE`; raw-arithmetic verification is `VERIFIED_FROM_RAW_EVIDENCE`.

The documented BPB protocol is not altered: per-document 256-token non-overlapping chunks, chunks shorter than 2 tokens dropped, first token of each chunk never scored, context reset per chunk, all raw test bytes in the denominator, reported as BPB over scored tokens against raw test bytes. Where per-token logits/probabilities are absent but a raw run-equivalent total NLL-bits numerator is present, BPB arithmetic and group statistics are verified from that numerator; token-level model scoring is explicitly recorded as not independently rerun.

## 6. Predeclared Test B census and sample-selection rule

Test B uses a **full census**, not a selected sample, of every available reconstruction/tokenization artifact in the protected scope:

- all 21 P8 benchmark/reconstruction cells (`3` datasets × `7` arms: 12 lossless-design cells and 9 lossy-design cells), including all zero-hit lossy cells;
- all 10 P6 confirmatory `encoded_splits.pkl` cache files (`2` datasets × `5` arms) and all 40 stored split entries (`train`, `validation`, `test`, `train_eval_subset`), not only test rows;
- all 9 prepared source splits (`3` datasets × `train`, `validation`, `test`) for edge-case and denominator checks;
- all P8 aggregate reconstruction rows, including failures/zero percentages, with no success-only filtering.

If original encoded and decoded byte artifacts existed, the rule would compare document order, lengths, every byte in order, first mismatch offset, total mismatched bytes, exact equality, and per-document SHA-256 for every document in the census. If decoded artifacts or per-document hashes are absent, the affected row is marked `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE`; no tokenizer decoder may be invoked to manufacture missing decoded bytes. Boundary/dtype/truncation metadata that is actually present in the token caches is recorded separately from byte-equality results. Lossy and lossless arms are tabulated separately and never combined into one pooled success rate.

## 7. Predeclared Test C throughput and harness rules

- No benchmark is executed. Only existing throughput records are inspected and, where sufficient recorded byte/time quantities exist, recalculated.
- Source unit convention is determined from the source script: P6 remediation CPU scaling uses decimal MB (`1e6` bytes) per second: `batch_utf8_bytes / 1e6 / (mean_ms / 1000)`. P7 CPU validation also uses decimal MB (`1e6`) per second. P8 controlled benchmark computes `MiB = bytes / 1024^2` and divides by per-repeat elapsed seconds despite field names `*_mb_s`; it is therefore recorded as a binary-MiB convention.
- For P6 scaling rows, both encode and decode MB/s are recalculated from recorded `batch_utf8_bytes` and recorded mean milliseconds; encode token/s is cross-checked from `tokens_emitted`. Repetition-level means/SDs are not reconstructed because original repetition arrays are absent.
- For P8 and P7 rows, throughput is not recalculated unless raw elapsed time/repetition values are present; aggregate-only records are `NOT_INDEPENDENTLY_REPRODUCIBLE`.
- Harness comparisons are classified only as `DIRECTLY_COMPARABLE` (same harness, phase, dataset, operation, and protocol), `SAME_PHASE_HARNESS_ONLY`, `DESCRIPTIVE_ONLY`, or `NOT_COMPARABLE`. The P6 reference harness, P7 validation harness, and P8 controlled harness are never treated as a single benchmark; no universal or cross-harness throughput winner is declared.

## 8. Recorded missing/unavailable dependencies

The discovery review records these evidence gaps (not evidence of fabrication or data loss by this verification):

- Per-token or per-token-position LM logits/probabilities for any LM run, so model scoring itself cannot be rerun; only stored aggregate NLL-bits totals and BPB/group arithmetic are available.
- Per-document original-vs-decoded byte streams, first-mismatch offsets, mismatch counts, and per-document hash manifests for P8 reconstruction (21 cells) and for P6 contract checks; only aggregate hit counts/percentages remain.
- P6 cached token streams for `mbpp_sanitized`, and decoded byte streams for all P6 cache arms.
- P8/P7 encoded stream files and snapshot files (only byte-size metadata is present in P8 summary JSON).
- Per-repetition raw timing arrays and raw elapsed-time records for P8 benchmark (21 cells), P7 CPU validation (15 rows), and P6 remediation CPU scaling (96 rows); P8/P7 also lack stored per-repetition means needed to recompute variance. P6 records means/SDs/medians/IQR but not the original timing arrays.
- Raw hardware-enforcement telemetry in the P7 CPU result JSON; P7 environment is stated only in its reproducibility report. P8 logs host telemetry but the benchmark script does not enforce an idle-CPU threshold; P6 remediation performs an idle check.

These gaps limit independent verification scope and are disclosed in the per-test reports; no missing artifact is recreated and no prohibited rerun is performed.
