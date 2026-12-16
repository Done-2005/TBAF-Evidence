# Phase 5 Chart Plan (DRAFT)

**Training status:** TRAINING NOT AUTHORIZED. TRAINING NOT STARTED. NO EXPERIMENTAL RESULTS GENERATED.

## Permanent chart workspace (created)
`%USERPROFILE%\\Downloads\\RTF_Research_Paper_Charts\\`

Structure created (empty of charts; planning only):
- `01_Programming/{SVG,PNG_300DPI,Source_Data}`
- `02_Mathematics/{SVG,PNG_300DPI,Source_Data}`
- `03_Tokenizer_Comparison/{SVG,PNG_300DPI,Source_Data}`
- `04_Model_Performance/{SVG,PNG_300DPI,Source_Data}`
- `05_Statistical_Analysis/{SVG,PNG_300DPI,Source_Data}`
- `README.md`, `CHART_INDEX.md`, `MANIFEST.sha256` (placeholder)

## Chart rules
- Individual files only (one SVG + one 300-DPI PNG per chart). Never combine into one image.
- No fake charts/example results.
- Each chart: figure number, descriptive filename, title, publication-ready caption, units, source-data reference, verification record.
- Generated only from verified machine-readable source data after approved campaign.

## Planned chart inventory (see Downloads CHART_INDEX.md for full table)
- Programming: BPB, OOV, reconstruction, token efficiency.
- Mathematics: BPB, OOV, reconstruction, token efficiency.
- Tokenizer comparison: vocab size, embedding parameters, sequence length, encode/decode performance.
- Model performance: training loss, validation/test results, training time, GPU memory, throughput.
- Statistical analysis: individual seed observations, mean+95% CI, pairwise comparisons vs BPE.

All three arms (BPE, Flat RTF, Factored RTF experimental model-side) must appear where applicable; programming/math separate.
