# DATASET_LEAKAGE_CONTROL_V1
Generated: 2026-12-04T08:17:27.989574+05:30
Status: DESIGN_ONLY_NOT_AUTHORIZED

## 1. Frozen dataset
- Corpus: `stage_d_synth_research_corpus_v1`, path `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d/datasets/corpus.json`, SHA256 `869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc`.
- Splits: train 251 / val 54 / test 55; split hashes train `91619bc0...`, val `614bed1d...`, test `81acaabb...`; split manifest `datasets/split_manifest.json`. Leakage counts recorded as 0/0/0 in provenance.
- Interchanges: NRTF `c5b197e4...`, RTF `2a6d30a7...` (RTF historical interchange is preserved original; cycle2 revalidated RTF interchange is separately provenance-verified - campaign must specify which RTF interchange is authoritative and record hash).

## 2. Controls
- Verify corpus/split/interchange hashes before every run.
- No test-set training. No val/test evaluation during training except predeclared eval cadence; test split used only for final evaluation as specified.
- Tokenizer fitting/vocab construction must use only approved training data (or predeclared fit source) and be documented; no fitting on val/test.
- Deterministic data ordering by split manifest/doc IDs.
- Duplicate/near-duplicate detection: record exact doc-id overlap and hash overlap across splits; near-duplicate policy UNRESOLVED for synthetic corpus - must be run as static check before campaign.

## 3. Prohibited
- No new external natural-language or domain-shift datasets without approval and protocol version bump.
- No silent corpus replacement. No split regeneration without new manifest/hashes/review.

## 4. Claims boundary
Dataset is synthetic research corpus, not representative natural-language/domain-shift benchmark. All NL/domain-shift claims remain **NOT SUPPORTED**.
