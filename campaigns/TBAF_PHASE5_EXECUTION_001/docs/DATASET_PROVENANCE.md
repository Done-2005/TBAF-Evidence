# Phase 5 Dataset Provenance (Locked execution record)

## Programming dataset (Arm domain A)
- Name: `mbpp_sanitized`
- Source: Google Research MBPP (Mostly Basic Python Problems)
- Source URL: https://github.com/google-research/google-research/tree/master/mbpp
- Raw file downloaded: https://raw.githubusercontent.com/google-research/google-research/master/mbpp/sanitized-mbpp.json
- Download date (UTC/local record): 2026-12-16
- License: CC-BY-4.0 (per MBPP dataset card / Google Research MBPP README/HF card)
- Version: sanitized-mbpp.json snapshot as downloaded 2026-12-16
- Format: JSON list of programming tasks (task_id, prompt, code, test_list, test_imports)
- Local raw path: `datasets_raw/mbpp/sanitized-mbpp.json` (also mbpp.jsonl kept for provenance)
- Deterministic split (by task_id, MBPP convention):
  - prompt: 1-10 (n=7 present in sanitized)
  - test: 11-510 (n=257)
  - validation: 511-600 (n=43)
  - train: 601-974 (n=120)
- Tokenizer fit / model training uses: train split only. Validation/test held out.
- Original test bytes preserved in `datasets_prepared/mbpp/test.txt` and JSONL.

## Mathematics dataset (Arm domain B)
- Name: `gsm8k_main`
- Source: OpenAI Grade School Math (GSM8K)
- Source URL: https://github.com/openai/grade-school-math
- Raw files downloaded:
  - https://raw.githubusercontent.com/openai/grade-school-math/master/grade_school_math/data/train.jsonl
  - https://raw.githubusercontent.com/openai/grade-school-math/master/grade_school_math/data/test.jsonl
- Download date: 2026-12-16
- License: MIT (per GSM8K README and dataset card)
- Version: grade-school-math raw jsonl snapshot as downloaded 2026-12-16
- Format: JSONL with `question` and `answer` (includes calculator annotations << >> and final #### answer)
- Local raw path: `datasets_raw/gsm8k/train.jsonl`, `datasets_raw/gsm8k/test.jsonl`
- Deterministic split:
  - test: official test.jsonl (n=1319)
  - validation: deterministic 10% carved from official train with seed 20261221 (n=747)
  - train: remaining official train (n=6726)
- Tokenizer fit / model training uses: train split only. Validation/test held out.
- Original test bytes preserved in `datasets_prepared/gsm8k/test.txt` and JSONL.

## Preprocessing (deterministic)
- Unicode line separators U+2028/U+2029 normalized to `\n`; CRLF normalized to LF.
- No content filtering beyond parse/load; text preserved.
- MBPP doc template preserves prompt/code/tests/imports fields.
- GSM8K doc template preserves question/answer including calculator annotations and final answer marker.
- Per-split manifests record n_docs, utf8_bytes, sha256_text, sha256_jsonl.
