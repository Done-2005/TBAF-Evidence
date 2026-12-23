# STAGE_D_REPORT
- Status: **PHASE9_STAGE_D_PARTIAL**
- Generated: 2026-12-04T06:13:15.445860+05:30
- Evidence: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d`

## Scope and boundary
Stage D integrated actual installed tokenizer wheels into independent Goose training pipelines. Python handled isolated envs, wheel probing, tokenization, deterministic interchange, harnessing, parsing, metrics, and reports. Goose executed model forward/loss/backward/SGD/training/eval/checkpoint emission and fresh-process reload inference. No Python ML framework was used for model training.

## D1 - Tokenizer conformance
- NRTF: `nrtf-aww-cleanroom-prototype==0.1.0` (`nrtf_aww_cleanroom`) in isolated venv, wheel SHA-256 `ce475cd3...`. Conformance 15/15 pass (`logs/d1_nrtf_conformance.json`).
- RTF: `relational_token_framework==0.2.2rc1` in isolated venv, wheel SHA-256 `e1ffdb9b...`. `rtf.__version__` reports `0.1.7` while dist metadata is 0.2.2rc1 (provenance caveat recorded). `RTFTokenizer` structured `encode_text` unsupported for free text; `CanonicalTokenizer.fit_texts/encode_text/decode` used as actual free-text adapter. Semantics differ from NRTF and are documented.

## D2 - Interchange/corpus
- Corpus: `stage_d_synth_research_corpus_v1`, deterministic seed 20261203, 360 docs, 251/54/55 split, no leakage. SHA-256 in `interchange/INTERCHANGE_MANIFEST.json`.
- Interchange: `interchange/nrtf_encoded.json`, `interchange/rtf_encoded.json`, manifest with hashes, vocab/special IDs, OOV scan, provenance.
- OOV full-scan: NRTF 0/3301 (0.000000); RTF 0/9646 (unk_id=1).

## D3 - Goose training
- Stage C-family Transformer: d_model16, heads2, d_ff32, seq48, 1 block, pre-LN, ReLU FFN, final LN, f64, SGD+momentum, lr0.03, mom0.9, clip1.0, 300 steps, 1-seq deterministic cycling, seed42. 4245 params per pipeline (same vocab size 37 in this synthetic corpus).
- NRTF: train/val/test loss 1.141368/1.155830/1.149041, acc 0.473606/0.476293/0.469083, runtime 4.22s.
- RTF:  train/val/test loss 0.607227/0.638529/0.628089, acc 0.763895/0.745833/0.744345, runtime 15.68s.
- Fresh-process reload inference: NRTF ['ok=true', 'pred=3', 'gen.0=3', 'gen.1=14', 'gen.2=24', 'gen.3=3', 'GEN_DONE']; RTF ['ok=true', 'pred=13', 'gen.0=13', 'gen.1=12', 'gen.2=22', 'gen.3=12', 'GEN_DONE'].

## D4 - Benchmarking
- Tokenizer metrics in `benchmarks/tokenizer_metrics.json` (single-run throughput/length/fertility). Token-level NLL/acc **not** cross-tokenizer comparable. bpb/bpc unavailable/invalid for this pass.

## D5 - Artifacts
- Reports: `reports/*`, results/config/summary/methodology/defects/limitations/reproduction/verdict.
- Charts (stdlib PNG): `plots/*.png`.
- Manifest: `manifests/STAGE_D_MANIFEST.sha256`.
- Protected hashes post: `machine/protected_hashes_post.json` all_ok=True.

## Verdict
**PHASE9_STAGE_D_PARTIAL**. Core pipeline is real and protected hashes are preserved, but fair/complete D4-D5 benchmarking rigor is incomplete (semantic mismatch, bpb/bpc unavailable, single-run, no Stage C regression rerun, harness-mediated I/O boundary).
