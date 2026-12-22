# Final Decision Record

**Package:** `PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001`  
**Decision date:** 2026-12-22  
**Decision:** `INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`  
**Governing Phase 10 verdict:** `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS` (unchanged)  
**Material integrity defect:** none found  
**Numeric discrepancies:** none found

## 1. Test decisions

| Test | Verdict | Basis |
|---|---|---|
| Test A - Reproducibility | `PASS_WITH_LIMITATIONS` | 84-row ledger; 9/9 raw split denominators, 28/28 densities, 14/14 measured BPB groups from 50 raw runs, 28/28 aggregate reconstruction summaries verified; 0 numeric discrepancies; 8 `NOT_MEASURED` + 6 `NOT_COMPARABLE_LOSSY` rows preserved; LM scoring itself and direct reconstruction not replayable |
| Test B - Exact reconstruction | `PARTIAL` | 72/72 boundary checks passed; 58 byte cases and 23,376 per-document hash rows lack direct artifacts (all `NOT_VERIFIABLE_FROM_AVAILABLE_EVIDENCE`); 48 aggregate reconstruction summaries verified only as derived arithmetic |
| Test C - Throughput | `PASS_WITH_LIMITATIONS` | 192/192 P6 remediation rate formulas exact (max abs diff 0.0) plus auxiliary checks; 26/26 populated master throughput rows match sources; 42 P8 + 30 P7 aggregate-only rows `NOT_INDEPENDENTLY_REPRODUCIBLE`; 2 blank rows preserved; no cross-harness winner |

**Overall decision:** `INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`.

## 2. Basis of decision

- All recalculable Phase 10 values reproduce within the predeclared tolerances; no numeric discrepancy or boundary failure was found.
- Protected evidence is unchanged: 812/812 files `UNCHANGED` between pre and post scans; 0 modified, 0 added, 0 deleted, 0 mtime changes; total bytes 6,615,855,864 before and after.
- No prohibited operation occurred: no training, inference, tokenizer run, new benchmark, dataset creation, package/environment change, Git operation, publication, or Phase 9 action; no historical/frozen evidence was edited.
- Limitations are evidence-availability and comparability constraints: no decoded byte streams, encoded stream files, per-document hash pairs or mismatch logs; no per-token LM logits; no raw repetition timings; P8/P7 throughput aggregate-only; P6 repetition variance not recomputable; mixed decimal-MB/s and binary-MiB/s conventions; P6 reference docs/sec single-pass and decode `sample100`; no MBPP P6 cache or MBPP BPB; non-canonical NRTF status.

## 3. Preserved governing constraints

- Phase 10 verdict remains `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS`; no material integrity defect was established to change it.
- Phase 9 remains unauthorized.
- RTF 0.2.1 remains the preserved published canonical baseline; RTF 0.4.1 is at most a bounded engineering patch and is not promoted.
- NRTF 0.1.0*, 0.2.0* and 0.3.0* remain non-canonical internal prototypes with unresolved ownership/rights/governance; canonical rights `NOT_VALIDATED`.
- Lossy and lossless arms remain separate in BPB, density and reconstruction evidence; no pooled success rate.
- No RTF/NRTF-over-BPE superiority claim and no general tokenizer/architecture superiority claim is made.
- NRTF 0.3.0* CPython BPB 1.8010123544278123 is non-canonical; NRTF 0.3.0* GSM8K BPB is `NOT MEASURED`; P7 NRTF 0.2.0* GSM8K BPB 1.9679313888845371 is not attributed to NRTF 0.3.0*.
- MBPP BPB remains `NOT MEASURED`.
- No unqualified cross-harness Phase 6/8 throughput ranking is made; P8 rates are binary MiB/s despite `*_mb_s` field names, P6 remediation/P7 rates are decimal MB/s, and the master throughput columns mix conventions.
- P7 variant `RTF_0_3_0_struct_bf` is distinct from P8 `RTF_0_4_0_struct_bf`; P7 RTF LM tokenizer condition (`split_subwords=False`, vocab 11,996 / 29,629) is distinct from intrinsic/P8 `RTF_0_3_0_exact` (`split_subwords=True`, vocab 12,002 / 21,706).

## 4. Decision on claims

- **May be presented confidently (scoped):** Phase 10 arithmetic/reporting integrity within retained evidence; token-cache/prepared-split boundary integrity (72/72); lossless-class density ordering (BPE_2K lowest tokens/byte; RTF lossless 2.11x-3.41x BPE cost; BYTE_260 2.44x-3.03x BPE cost); measured BPB does not establish RTF/NRTF superiority over BPE; within-P8-lossless-arm NRTF 0.3.0* best stored mean throughput; within-P6-reference BYTE_260 strong lossless encode throughput; preserved missing/lossy statuses; preserved governance statuses.
- **Must not be presented as directly verified:** byte-for-byte reconstruction parity; LM token-level scoring; P8/P7 repetition-level rates or variance; P6 repetition-level SD/median/IQR; any universal/cross-harness throughput ranking; master decimal-MB/s vs binary-MiB/s values compared as identical units; BPE lowest density across lossy arms; NRTF 0.3.0* GSM8K BPB.
- **Further testing:** not required within this read-only verification scope. Any direct replay, new experiment, artifact archiving requirement, or claim upgrade requires separate authorization and lies outside this package; Phase 9 remains unauthorized.

## 5. Sign-off

The independent verification is complete within its declared scope with limitations. The Phase 10 evidence package's internal arithmetic and retained-evidence integrity are confirmed; direct reconstruction, token-level LM scoring and repetition-level throughput claims remain unverified and must be described as aggregate/report-derived. No modification, repair, promotion or publication was performed.

**Final status: `INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`; Phase 10 verdict unchanged at `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS`.**
