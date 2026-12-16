# SCIENTIFIC_INTERPRETATION_REVIEW

Date (UTC): 2026-12-15
Scope: Read-only review of campaign descriptive analysis/claims boundaries. No new metrics or post-hoc experiments.

## Checklist

1. **n=3 per arm reported** — PASS. All aggregates show n_runs=3 and 3 seeds listed.
2. **Per-run vs aggregate distinguished** — PASS. RUN_RESULTS.json preserves per-run values; AGGREGATED_DESCRIPTIVE_RESULTS.json reports mean/min/max/pop std with per-seed values.
3. **Population std used (ddof=0)** — PASS. Independent recomputation with population std matches recorded values exactly (0 mismatches).
4. **No unsupported statistical significance claims** — PASS. No p-values/confidence intervals/hypothesis tests reported.
5. **No tokenizer winner declared** — PASS. `claims_prohibited` includes `tokenizer_winner`; report states descriptive only.
6. **No unsupported model-superiority claims** — PASS. Prohibited and not made.
7. **No source-text compression claims** — PASS. Prohibited and not made.
8. **No source-text likelihood-equivalence claims** — PASS. Prohibited and not made.
9. **Bits/token token-stream caveat** — PARTIAL/PASS WITH CAVEAT. The report marks results as descriptive and prohibits compression/likelihood-equivalence claims, but the aggregate table itself does not inline the explicit caveat that bits-per-token is measured per tokenizer token stream and is not source-text-normalized across different vocabularies/tokenizations. This is important because raw bpt means differ greatly by arm. (Finding F-004)
10. **Determinism test scope disclosed** — PASS in prereg/history (Phase 4E narrow: char_reference, seed 20261213, 2 fresh-process runs, 100 steps). Campaign report should restate this limitation when used in paper.
11. **Single-domain corpus limitation** — PASS as a known prereg limitation context; paper/report must restate explicitly.
12. **Deviations/unresolved limitations disclosed** — PARTIAL. D4H-01 (Option A alignment) is disclosed. The n_params trainable-vs-state-dict-buffer ambiguity (F-001) and Phase 4H packaging traceability note (F-002) are not yet disclosed in the campaign report.

## Interpretation risk (main)
The largest interpretive risk is cross-arm comparison of raw bits-per-token without source-text normalization. The campaign artifacts prohibit the wrong claims, but any paper table must add an explicit "different token streams / not source-text comparable" note next to bpt metrics.

## Conclusion
Scientifically interpretable as a bounded descriptive campaign record, provided disclosed limitations/caveats are carried into the paper/report. No unsupported winner/superiority/compression/likelihood-equivalence claim is present in the campaign evidence package.
