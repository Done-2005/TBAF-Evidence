# STAGE_D_METHODOLOGY

## Boundary
- **Tokenizers (Python, isolated venvs)**: actual installed wheels only. `envs/nrtf_cleanroom` has `nrtf-aww-cleanroom-prototype==0.1.0`; `envs/rtf_frozen` has `relational_token_framework==0.2.2rc1` with no deps. Adapters `adapters/nrtf_encode.py`, `adapters/rtf_encode.py` load actual installed packages and emit deterministic interchange JSON.
- **Goose (model owner)**: assembles Stage C-family Transformer sources and executes forward/loss/backward/SGD/training/eval/checkpoint emission and fresh-process reload inference. No Python ML framework used for model training.
- **Harness (Python)**: env setup, wheel install/probing, corpus generation, interchange validation/hashing, Goose assembly/run, log parsing, checkpoint persistence, metrics/charts/reports. This is orchestration/verification, not model training.

## Corpus
- `stage_d_synth_research_corpus_v1`, deterministic seed 20261203, 360 docs, train/val/test 251/54/55, no leakage (verified). Synthetic research corpus only; not representative NL.

## Interchange
- Versioned JSON files `interchange/nrtf_encoded.json`, `interchange/rtf_encoded.json`, manifest `interchange/INTERCHANGE_MANIFEST.json` with SHA-256 hashes, split hashes, leakage report, vocab/special-id metadata, adapter provenance.

## Comparability
- Same corpus docs/splits and same Goose architecture/training budget family, except vocab-dependent embedding/projection and naturally different tokenized sequence lengths.
- Token-level NLL/accuracy are reported per pipeline but **not** treated as universally comparable across different tokenizers.
- Normalized bits/byte or bits/char not reported as valid in this pass due tokenizer semantic/denominator mismatch.
