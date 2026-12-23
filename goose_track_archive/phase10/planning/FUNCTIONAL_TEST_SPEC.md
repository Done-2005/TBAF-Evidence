# Workstream B — Functional Correctness Test Specification

## Purpose
Expand validation beyond the existing 58/58 bounded Stage D tests for each tokenizer, with independently recorded RTF and NRTF results.

## Preconditions
- Workstream A completed with VERIFIED package identity/provenance for the exact wheel under test.
- Test corpus/fixtures are fixed, hashed, and versioned before execution.
- No source/package mutation.

## Test design principles
- **Independence**: RTF and NRTF executed in separate clean environments and separate result records.
- **Semantic honesty**: do not force equivalence where tokenizer contracts differ (e.g., RTF canonical token strings vs raw-text roundtrip semantics noted in Stage D). Comparisons use declared contract-specific or normalized metrics.
- **Determinism**: same input + same package + same env => same output.
- **Evidence-first**: raw inputs, outputs, hashes, exceptions, and exit codes captured.

## Test matrix

| ID | Category | Cases | Required observations |
|---|---|---|---|
| B-01 | Smoke/contract | minimal ASCII, single token/word, punctuation | encode/decode succeeds per contract; output types recorded |
| B-02 | Empty/boundary | empty string, whitespace-only, single char, max configured length boundary | defined behavior; no crash/hang; error type recorded if invalid |
| B-03 | Unicode/multilingual | Latin diacritics, Cyrillic, Greek, Arabic, Hebrew, Devanagari, CJK, emoji, combining marks, RTL text | deterministic encode; decode/roundtrip per contract; no silent corruption |
| B-04 | Malformed/adversarial | invalid UTF-8 bytes (where API accepts bytes), surrogate-like escapes, control chars, null byte, extremely long token, repeated punctuation, mixed scripts, path-like strings | no crash/hang/OOM; bounded error or documented behavior |
| B-05 | Long-form text | >=10KB, >=100KB representative natural-language samples (fixed corpus) | completes within timeout; deterministic; memory-safe behavior recorded |
| B-06 | Determinism | repeat same inputs N=30 in same process; N=5 fresh processes | identical outputs/hashes |
| B-07 | Encode/decode consistency | roundtrip tests by contract: NRTF raw-text roundtrip where defined; RTF canonical-token roundtrip where defined | pass/fail by declared contract; mismatches logged |
| B-08 | Stability/idempotence | encode(decode(encode(x))) invariants as contract allows | no drift |
| B-09 | Batch/ordering | same items in different batch orders | per-item outputs identical regardless of batch position |
| B-10 | Regression | all previously passing 58/58 bounded cases re-run on packaged versions | count, IDs, any delta |
| B-11 | Error handling | wrong types (None, int, list), oversized input, invalid args | explicit exception type/message class; no silent bad output |
| B-12 | Resource/limits | large repeated calls, long lines, deep repetition | no hang; timeout/memory observations; tokenizer-isolated where measurable |

## Normalization/comparability rules

- RTF and NRTF may have different public APIs and token semantics (Stage D finding). The spec requires a thin **test adapter** per tokenizer that records:
  - adapter name/version/hash
  - canonicalization rules used
  - whether roundtrip is raw-text or token-string contract
- Primary correctness claims are per-tokenizer.
- Cross-tokenizer comparison only on normalized fields: input bytes/chars, token count, encode success, decode success, deterministic hash, exception class, runtime.

## Metrics per case

- `case_id`, `tokenizer` (`rtf`/`nrtf`), `package_version`, `package_hash`, `input_sha256`, `input_len_bytes`, `input_len_chars`
- `encode_ok`, `decode_ok`, `roundtrip_ok_contract`, `roundtrip_contract_type`
- `token_count` (if available), `output_sha256`, `exception_type`, `exception_message_redacted`
- `duration_ms`, `process_fresh` (bool), `repeat_index`

## Pass/fail criteria

- **PASS (workstream)**: no unexplained crashes/hangs/data corruption; all contract-defined roundtrip/determinism cases pass; regressions explained.
- **FAIL**: deterministic mismatch, silent corruption, crash on valid in-contract input, or hang.
- **BLOCKED**: package provenance missing, contract undefined, or environment nondeterminism prevents attribution.

## Required evidence outputs (when executed)
- `evidence/phase10/workstream_b/FUNCTIONAL_TEST_PLAN_LOCK.json`
- `evidence/phase10/workstream_b/fixtures/FIXTURE_MANIFEST.sha256`
- `evidence/phase10/workstream_b/rtf/RTF_FUNCTIONAL_RESULTS.json`
- `evidence/phase10/workstream_b/nrtf/NRTF_FUNCTIONAL_RESULTS.json`
- `evidence/phase10/workstream_b/FUNCTIONAL_COMPARISON_MATRIX.csv`
- `evidence/phase10/workstream_b/FAILURE_TAXONOMY.md`
- `evidence/phase10/workstream_b/WORKSTREAM_B_SUMMARY.md`

## Explicit limits
- Functional pass does not authorize benchmarking winner claims or training.
- No fix implementation in this phase without separate defect record and authorization.
