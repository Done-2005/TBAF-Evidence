# Figure Traceability Repair Plan (Phase 5B Planning)

Generated: 2026-12-17 (planning pass)  
Status: **PLANNING ONLY. No figures regenerated.**

## 1. Audit finding (verified)

Source: `TBAF_PHASE5_EXECUTION_001/evidence/final_scientific_audit/FIGURE_VALIDATION_REPORT.md`.

10 source-data JSON sidecars are empty/note-only (PNG/SVG/captions exist):

- `03_Tokenizer_Comparison/Source_Data/Fig09_vocab_size.json` (note only)
- `03_Tokenizer_Comparison/Source_Data/Fig10_embedding_params.json` (empty)
- `03_Tokenizer_Comparison/Source_Data/Fig11_sequence_length.json` (empty)
- `03_Tokenizer_Comparison/Source_Data/Fig12_encode_decode_performance.json` (empty)
- `05_Statistical_Analysis/Source_Data/Fig18a_programming_seed_observations.json` (empty)
- `05_Statistical_Analysis/Source_Data/Fig18b_mathematics_seed_observations.json` (empty)
- `05_Statistical_Analysis/Source_Data/Fig19a_programming_mean_ci.json` (empty)
- `05_Statistical_Analysis/Source_Data/Fig19b_mathematics_mean_ci.json` (empty)
- `05_Statistical_Analysis/Source_Data/Fig20a_programming_pairwise_vs_bpe.json` (empty)
- `05_Statistical_Analysis/Source_Data/Fig20b_mathematics_pairwise_vs_bpe.json` (empty)

Counts were complete (30/30 PNG/SVG/JSON/captions). No fabricated RTF BPB/source-text reconstruction was detected in sampled figures.

## 2. Repair rules

1. **Preserve originals:** do not overwrite any existing file in `%USERPROFILE%\Downloads\RTF_Research_Paper_Charts\` or `TBAF_PHASE5_EXECUTION_001\figures\`.
2. **Versioned output only:** write repaired sidecars under `TBAF_PHASE5_EXECUTION_001\evidence\phase5b_planning\figure_traceability_repair_v2\` (or owner-approved path). If figures are regenerated later, use a new versioned chart folder.
3. **Source of truth:** rebuild from verified artifacts only (`results/all_runs_raw.json`, per-run `result.json`, `aggregate_stats.json`, `pairwise_vs_bpe.json`, dataset manifests).
4. **No new measurements:** if unavailable, mark `NOT AVAILABLE` with reason; do not estimate.
5. **Hash linkage:** each repaired JSON includes `source_files` with SHA-256 of inputs used.
6. **Validation:** regenerated values must match existing aggregates/figure intent; any mismatch logged as discrepancy.

## 3. Per-figure repair plan

| Figure | Missing data | Reconstruct from |
|---|---|---|
| Fig09 vocab size | per-arm/dataset vocab/factor totals | `result.json -> tokenizer.vocab_size` or sum of `tokenizer.vocab_sizes` |
| Fig10 embedding params | per-arm/dataset embedding params | `result.json -> params.embedding_params` |
| Fig11 sequence length | avg/max seq lengths | `result.json -> efficiency.avg_seq_len_tokens` / `max_seq_len_tokens` |
| Fig12 encode/decode performance | encode/decode docs/sec | `result.json -> efficiency.encode_docs_per_sec`, `decode_docs_per_sec` |
| Fig18a/b seed observations | per-seed BPT values | `all_runs_raw.json` test_metrics.bpt by dataset/arm/seed |
| Fig19a/b mean+CI | mean/sd/CI | `aggregate_stats.json` (and recompute) |
| Fig20a/b pairwise vs BPE | mean diff + CI/effect | `pairwise_vs_bpe.json` (+ recompute from raw) |

## 4. Acceptance criteria

- Every repaired figure has machine-readable source JSON with values, units, n, seeds, metric definition, validity notes, and source hashes.
- `make_figures.py` v2 (future, not now) writes non-empty source JSON for all figures.
- Original figures/sidecars remain untouched.

## 5. Not authorized now

No figure regeneration, no overwrite, no publication.
