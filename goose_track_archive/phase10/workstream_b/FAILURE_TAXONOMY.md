# Workstream B - Failure Taxonomy and Attribution

Generated: 2026-12-05 (Asia/Kolkata)
Scope: Workstream B functional correctness execution only (authorized).
Packages under test (Workstream A verified identity):

- RTF `relational-token-framework 0.2.2rc1`, wheel SHA-256 `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64`
- NRTF `nrtf-aww-cleanroom-prototype 0.1.0`, wheel SHA-256 `ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17`

## Summary

| Class | Count | Tokenizer defect? | Silent corruption? |
|---|---:|---|---|
| Unexplained FAIL / mismatch | 0 | - | - |
| Timeout / hang | 0 | - | - |
| Memory-limit breach | 0 | - | - |
| Contract-limited lossy behavior (attributed) | 1 | No | No |
| Contract-not-applicable probes | 2 | No | No |
| Probe misuse (RTF fit) | 1 | No | No |
| Skipped / unavailable / unresolved | 0 | - | - |

No genuine tokenizer defect was found in Workstream B. No package was rebuilt,
replaced, edited, or reinstalled during this workstream.

---

## F-01 - RTF `CanonicalTokenizer.fit` ValueError (required investigation)

**Observed (Stage D / Workstream A smoke):** minimal `fit(['Hello world 123', ...])`
raised `ValueError("too many values to unpack (expected 3)")`.

**Classification: PROBE_MISUSE (not a tokenizer defect).**

**Exact reproduction** (`rtf_failure/RTF_FIT_ERROR_ATTRIBUTION.json`):

```
Traceback (most recent call last):
  File "...\workstream_b\tools\diag_rtf_fit_error.py", line 34, in <module>
    CanonicalTokenizer().fit(texts)
  File "...\venv_rtf_022rc1\Lib\site-packages\rtf\canonical\tokenizer.py", line 70, in fit
    self._records = build_records(defs, relations, procedural)
  File "...\venv_rtf_022rc1\Lib\site-packages\rtf\canonical\encoder.py", line 69, in build_records
    for tag, dom, desc in defs:
ValueError: too many values to unpack (expected 3)
```

**Why it happens:** `fit(defs=None, relations=None, procedural=None)` is the
structured-table builder. `build_records` expects `defs` rows of
`(tag, dom, desc)` 3-tuples, `relations` rows of `(subj, rel, obj)`, and
`procedural` rows of 6 fields. Passing a list of raw strings as `defs` makes
each string unpack into characters, so a 15-character string raises "too many
values to unpack".

**Correct raw-text entry point:** `fit_texts(texts, languages=None, *,
filenames=None)`. The diagnostic confirms `CanonicalTokenizer().fit_texts(texts)`
succeeds on the same input (exit 0, `fit_texts_ok: true`, sample ids captured).
`fit()` with packaged defaults also succeeds (`vocab_size: 153`).

**Attribution labels:**
- `PROBE_MISUSE` - calling convention error, not `DOCS_IMPLEMENTATION_MISMATCH`.
- `TOKENIZER_DEFECT` - no.
- `FIXTURE / CALLING_CONVENTION_ERROR` - yes (calling convention).

**Remediation:** none required for package correctness; use `fit_texts()` for
raw text and `fit()` only for structured tables. No package change is authorized
or was made.

---

## F-02 - NRTF B-08 unicode idempotence non-pass

**Observed:** `B08_idempotence_unicode` (input `café naïve résumé`) returned
`encode -> [1, 1, 1, 2]`, `decode -> ""`, `encode(decode(...)) -> [2]`; ids are
not idempotent (`4` vs `1` ids).

**Classification: CONTRACT_LIMITED_LOSSY_OOV_ROUNDTRIP (not a tokenizer defect,
no silent corruption).**

**Attribution evidence** (`nrtf/NRTF_B08_IDEMPOTENCE_ATTRIBUTION.json`):
- All three words are out of the fitted vocabulary (`all_words_out_of_vocab: true`).
- `unknown_policy='unk'` maps each OOV word to `<unk>` (id 1) by design.
- `decode(ids, skip_special=True, stop_at_eos=True)` drops specials, and
  `SPECIAL_TOKENS` includes `<unk>`, so the decoded string is empty.
- Covered-text control: a corpus sentence with all words in vocabulary is
  idempotent (`ids_idempotent: true`, 12 ids).
- `unknown_policy='error'` raises `TokenizerError("unknown token under error
  policy: 'café'")`, so OOV is detectable when configured.

This is the documented lossy UNK behavior. It is retained in the raw matrix as a
non-PASS observation and is **not** counted as a contract-defined idempotence
pass. It is not silent corruption: the policy is explicit, the vocabulary is
inspectable, and the error policy raises.

**Remediation:** none required for package correctness. For strict ids
idempotence, use in-vocabulary text or `unknown_policy='error'`.

---

## N/A-01 / N/A-02 - Contract-not-applicable probes

| Adapter | Case | Reason |
|---|---|---|
| RTF + NRTF | `B04_invalid_utf8_bytes` | Both APIs accept `str` only. Raw invalid UTF-8 bytes are rejected (`TokenizerError` for NRTF; `TypeError` for RTF). The case is CONTRACT_NOT_APPLICABLE with bounded rejection recorded. |
| RTF | `B11_invalid_config` | `CanonicalTokenizer` has no user-facing config object equivalent to `AwwTokenizerConfig`; no validation surface to exercise. |

---

## Negative results (not failures)

- No case timed out under the locked per-category ceilings.
- No process exceeded the 1024 MB RSS ceiling; RTF peak was ~163.1 MB and NRTF
  peak was ~46.0 MB across all cases.
- No hang, OOM, crash on valid in-contract input, or deterministic mismatch
  other than F-02 (attributed).
- No skipped or unavailable cases.
