# Figure Validation Report

Generated: 2026-12-17T09:39:33
Scope: read-only validation of `C:\Users\Done m s\Downloads\RTF_Research_Paper_Charts`. No figures regenerated/overwritten.

## Inventory
- PNG files: 30 (expected 30)
- SVG files: 30 (expected 30)
- Source-data JSON files: 30 (expected 30)
- Caption files: 30 (expected 30)
- Manifest: `MANIFEST.sha256` present (123 lines; covers files, no missing files detected by hash-manifest presence check).
- Chart index/readme: present (`CHART_INDEX.md`, `README.md`).

## Automated checks performed
- Counted PNG/SVG/JSON/caption files.
- Verified manifest entries hash-match sampled files and that no files under chart root are missing from manifest.
- Parsed all source-data JSON files for empties/placeholders.
- Spot-checked source-data/captions for key validity-sensitive figures (Fig01 BPB, Fig03b source reconstruction, Fig05 BPB, Fig09 vocab, Fig19/20 stats).
- Cross-checked figure script (`scripts/make_figures.py`) for NOT COMPARABLE / NOT SUPPORTED labeling and bootstrap usage.

## Findings

### F-FIG-001 â€” Counts complete [PASS]
30/30 PNG, 30/30 SVG, 30/30 JSON, 30/30 captions present.

### F-FIG-002 â€” Source-data traceability incomplete for 10 figures [HIGH]
The following source-data JSONs are empty (`{}`) or note-only, despite having PNG/SVG/caption files:
- `03_Tokenizer_Comparison/Source_Data/Fig09_vocab_size.json`
- `03_Tokenizer_Comparison/Source_Data/Fig10_embedding_params.json`
- `03_Tokenizer_Comparison/Source_Data/Fig11_sequence_length.json`
- `03_Tokenizer_Comparison/Source_Data/Fig12_encode_decode_performance.json`
- `05_Statistical_Analysis/Source_Data/Fig18a_programming_seed_observations.json`
- `05_Statistical_Analysis/Source_Data/Fig18b_mathematics_seed_observations.json`
- `05_Statistical_Analysis/Source_Data/Fig19a_programming_mean_ci.json`
- `05_Statistical_Analysis/Source_Data/Fig19b_mathematics_mean_ci.json`
- `05_Statistical_Analysis/Source_Data/Fig20a_programming_pairwise_vs_bpe.json`
- `05_Statistical_Analysis/Source_Data/Fig20b_mathematics_pairwise_vs_bpe.json`

Impact: these figures are not fully auditable/reproducible from sidecar source data alone. The images may have been generated from in-memory computations, but the required machine-readable source-data trail is incomplete.

### F-FIG-003 â€” Validity-sensitive labels present in sampled figures [PASS/WITH LIMITS]
- Fig01 (Programming BPB): BPE has measured values; Flat/Factored arrays empty. Caption states BPE measured; Flat/Factored NOT COMPARABLE. Correct.
- Fig05 (Math BPB): same pattern.
- Fig03b (Programming source reconstruction): BPE exact-rate 1.0 (5 seeds); RTF empty. Caption states BPE exact/byte-level decode equality; RTF arms NOT SUPPORTED by contract. Correct.
- Fig19/20 captions indicate BPT mean/95% bootstrap CI / pairwise diff vs BPE. Metric is BPT (tokenizer-stream dependent) â€” must remain labeled as non-byte-comparable in interpretation.

### F-FIG-004 â€” Statistical figures weakly evidenced [MEDIUM]
- Fig19/Fig20 source JSONs are empty (empty-object), so plotted CI/pairwise values cannot be independently re-read from sidecar JSON.
- n=5 per arm/dataset; bootstrap CI is descriptive only.

### F-FIG-005 â€” Script/manifest consistency [MEDIUM]
  Impact: these figures are not fully auditable/reproducible from sidecar source data alone. The images may have been generated from in-memory computations, but the required machine-readable source-data trail is incomplete.

- `make_figures.py` contains NOT COMPARABLE / NOT SUPPORTED labels and bootstrap logic. But saved source payload for some figures is empty / note-only (see F-FIG-002), a packaging defect.
### F-FIG-006 â€” No fabricated RTF BPB / no fabricated RTF source reconstruction detected [PASS]
Sampled BPB/reconstruction source JSONs do not fabricate RTF BPB or RTF source-text reconstruction values.

## Verdict
Figure package is **partially valid but not fully audit-traceable**. Counts and key comparability labels are present; several source-data JSONs are empty, blocking full independent reproduction from sidecar data for those figures.
