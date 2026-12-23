# STAGE_D_SUMMARY
- Status: **PHASE9_STAGE_D_PARTIAL**
- Generated: 2026-12-04T06:13:15.445860+05:30

## Executed
- D1: actual NRTF clean-room wheel installed in isolated venv; conformance 15/15 pass. Actual RTF 0.2.2rc1 wheel installed in isolated venv; CanonicalTokenizer selected as free-text adapter (RTFTokenizer structured encode_text unsupported for free text). Semantic differences documented.
- D2: deterministic synthetic corpus `stage_d_synth_research_corpus_v1` (360 docs, 251/54/55 split, no leakage). Actual-wheel tokenization produced interchange JSON with hashes/manifest.
- D3: Goose Stage C-family Transformer trained independently per pipeline (vocab 37, seq 48, d_model16, heads2, d_ff32, 4245 params). Goose executed forward/loss/backward/SGD/eval/checkpoint emission. Fresh-process reload inference ran for both.
- D4/D5: tokenizer metrics, training/runtime charts (stdlib PNG), reports/manifests/verdict generated.

## Key results (single-run exploratory; not cross-tokenizer comparable by token NLL alone)
- NRTF: train/val/test loss 1.141368/1.155830/1.149041, acc 0.473606/0.476293/0.469083, train 4.22s.
- RTF:  train/val/test loss 0.607227/0.638529/0.628089, acc 0.763895/0.745833/0.744345, train 15.68s.
- Fresh reload inference: NRTF ['ok=true', 'pred=3', 'gen.0=3', 'gen.1=14', 'gen.2=24', 'gen.3=3', 'GEN_DONE'] ; RTF ['ok=true', 'pred=13', 'gen.0=13', 'gen.1=12', 'gen.2=22', 'gen.3=12', 'GEN_DONE'].

## Why PARTIAL
- Synthetic small corpus; not representative NL.
- RTF CanonicalTokenizer semantics differ (token strings, not raw text roundtrip); fair bpb/bpc not established.
- Single-run only; no multi-seed/statistical comparison.
- Stage C regression not rerun in this pass.
- Goose file-I/O limitation requires harness-mediated interchange/checkpoint persistence.
