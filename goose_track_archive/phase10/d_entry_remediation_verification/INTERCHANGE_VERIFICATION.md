# Interchange — Independent Verification (C-4)

**Task:** `D_REMEDIATION_INDEPENDENT_VERIFICATION_001`
**Scope:** C-4 — `nrtf_encoded.json`, `rtf_encoded.json`, their SHA-256 values, correspondence with the campaign configuration, content/schema, and what remains unresolved about RTF authority and historical semantic equivalence
**Method:** independent re-hash and schema inspection; hash comparison against `INTERCHANGE_MANIFEST.json` and `CAMPAIGN_CONFIG_V1.json`; read of the controlling authority/defect records.
**Verdict for C-4:** **Hashes and content CONFIRMED. RTF authority NOT established. Historical semantic equivalence NOT audited.**

---

## 1. Hash verification

| File | SHA-256 (recomputed) |
|---|---|
| `phase9/stage_d/interchange/nrtf_encoded.json` | `c5b197e451fdfd57bf67ed777df34c93985539b43a9f869d5a30f675b13bf4c1` |
| `phase9/stage_d/interchange/rtf_encoded.json` | `2a6d30a7b4bbb5325d93381f90cbb7a6736ef57404b61822341926b2620cf2b1` |
| `phase9/stage_d/interchange/INTERCHANGE_MANIFEST.json` | `ddb09b2767adfca778b11b36adc2efefc4807490b6df3a1d8a756d07091c35c0` |

Comparison:

| File | vs `INTERCHANGE_MANIFEST.json` | vs `CAMPAIGN_CONFIG_V1.json` |
|---|---|---|
| `nrtf_encoded.json` | **match** (`pipelines.nrtf_cleanroom.interchange_sha256`) | **match** (`tokenizers.nrtf_cleanroom.interchange_sha256`) |
| `rtf_encoded.json` | **match** (`pipelines.rtf_frozen.interchange_sha256`) | **match** (`tokenizers.rtf_frozen.interchange_sha256`) |

`results/interchange.json` → `all_hashes_match = true`. Independent reproduction of both the manifest and the campaign-config comparisons: **yes**.

## 2. Content and schema

### 2.1 NRTF `nrtf_encoded.json`

Top-level keys: `tokenizer, version, vocab_size, special_ids, unknown_policy, normalization, encode_seconds, decode_seconds, roundtrip_exact_normalized_rate, encoded`.

- `tokenizer = "nrtf_aww_cleanroom"`, `version = "0.1.0"`, `vocab_size = 37`.
- `special_ids = {PAD:0, UNK:1, EOS:2}`, `unknown_policy = "unk"`.
- `encoded` has **360** records; record keys `id, text_hash, ids, decoded, roundtrip_exact_normalized`.
- `roundtrip_exact_normalized_rate = 1.0` (per `results/interchange.json`).

### 2.2 RTF `rtf_encoded.json`

Top-level keys: `tokenizer, package, version, vocab_size, vocab_sample, encode_seconds, decode_seconds, roundtrip_exact_original_rate, encoded, note`.

- `tokenizer = "relational_token_framework_canonical"`, `package = "relational_token_framework"`, `version = "0.2.2rc1"`, `vocab_size = 37`.
- `encoded` has **360** records; record keys `id, text_hash, ids, decoded_tokens, decoded_str, roundtrip_exact_original`.
- `vocab_sample` = 30 entries, ids 0–29 (e.g. `<pad>`:0, `<unk>`:1, `<sep>`:2, `<eos>`:3, `,`:4, `.`:5, `:`:6, `ASK`:7, `E`:8, `ENGLISH`:9, `Q`:10, `T:`:11, `V:`:12, then word tokens).
- `roundtrip_exact_original_rate = 0.0` with `note`: "CanonicalTokenizer fit_texts/encode_text/decode used. decode returns token strings (atom/stream representation), not original raw text; roundtrip_exact_original is therefore not the primary NRTF-equivalent metric."

The `0.0` is **not** an alignment failure: the source is reconstructed from the `V:`-value token grammar, not from `decode()`. See `ALIGNMENT_AND_BPC_VERIFICATION.md` §3.2. The RTF token stream in fact reconstructs the source exactly 360/360.

### 2.3 Manifest aggregates

`INTERCHANGE_MANIFEST.json` (`pipeline` blocks):

| Field | NRTF | RTF |
|---|---|---|
| package | `nrtf-aww-cleanroom-prototype==0.1.0` | `relational_token_framework==0.2.2rc1` |
| wheel SHA-256 | `ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17` | `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64` |
| vocab_size | 37 | 37 |
| oov_tokens | 0 | 0 |
| oov_rate | 0.0 | 0.0 |
| total_tokens | 3301 | 9646 |
| interchange_sha256 | `c5b197e4…` | `2a6d30a7…` |

Corpus block: `id = stage_d_synth_research_corpus_v1`, SHA-256 `869cb633…`, `n_docs = 360`, leakage `{train_val:0, train_test:0, val_test:0}`.

## 3. What remains unresolved

### 3.1 RTF authority is not established

`phase9/stage_d_completion/cycle4/reports/RTF_INTERCHANGE_AUTHORITY_DECISION.json` records:

```
status: "PROPOSED_REQUIRES_APPROVAL"
historical_interchange.sha256: 2a6d30a7b4bbb5325d93381f90cbb7a6736ef57404b61822341926b2620cf2b1
historical_interchange.provenance_verified: false
historical_interchange.classification: "HISTORICAL_UNPROVENANCED_QUARANTINED"
cycle2_revalidated.sha256: 0c166bd23550038780906a1ba2eb49914f852cd80066c864028bcc7be4252e8b
cycle2_revalidated.provenance_verified: true
semantic_equivalence_to_historical: "NOT_VERIFIED"
decision: "PROPOSED: treat Cycle 2 provenance-verified RTF revalidation/interchange
           artifacts as authoritative RTF evidence ...; retain historical stage_d RTF
           interchange as preserved but unprovenanced/quarantined."
```

Two consequences:

1. **The file whose hash matches the campaign config is the quarantined historical file.** `CAMPAIGN_CONFIG_V1.json.tokenizers.rtf_frozen.interchange_path` points at `phase9/stage_d/interchange/rtf_encoded.json` — the artifact classified `HISTORICAL_UNPROVENANCED_QUARANTINED`. Hash consistency is **not** authority. The campaign config, as written, cites a file the authority record says should not be treated as authoritative until the proposal is approved.
2. **The proposed authoritative substitute is a different file.** The Cycle 2 revalidated interchange exists (verified: `phase9/stage_d_completion/results/cycle2/rtf_revalidation/rtf_interchange_cycle2.json`, SHA-256 `0c166bd23550038780906a1ba2eb49914f852cd80066c864028bcc7be4252e8b`, 318,986 bytes) and its provenance is recorded as verified, but its adoption is `PROPOSED_REQUIRES_APPROVAL`.

The controlling decisions are `ODR-D-007` (RTF artifact scope/authority) and `ODR-D-008` (semantic-equivalence disposition). Both are `PENDING` in `phase10/workstream_d_entry_decision_package/OWNER_DECISION_REGISTER.md:16-17`.

### 3.2 Historical semantic equivalence is not audited

`IR-C2-011` remains `NOT_VERIFIED` (`phase9/stage_d_completion/cycle4/reports/CYCLE4_DEFECT_REGISTER_UPDATE.json`; restated in `phase10/d_entry_remediation_001/UNRESOLVED_BLOCKERS.md:17`). No read-only semantic diff/equivalence audit between the historical RTF stream and the Cycle 2 revalidated stream has been performed. `IR-C3-009` is `PROPOSED_REQUIRES_APPROVAL` (`UNRESOLVED_BLOCKERS.md:24`).

So the following are still unknown:
- whether the Cycle 2 revalidated token stream is semantically the same as the historical stream;
- whether either stream is the intended "RTF frozen 0.2.2rc1" semantics for the campaign;
- which file a pilot should actually load.

## 4. Identity cross-checks

- The RTF environment contains `relational_token_framework-0.2.2rc1.dist-info` and an `rtf` package whose `__init__.py:8` imports `._version`; the recorded `version` field `0.2.2rc1` is consistent.
- `STD-003` (`phase9/stage_d/reports/STAGE_D_DEFECT_REGISTER.md:6-9`) records that the installed RTF 0.2.2rc1 structured tokenizer API differs from the expected free-text path; the `CanonicalTokenizer.fit_texts/encode_text/decode` workaround was selected and the limitation documented. A probe (`phase9/stage_d/logs/d1_rtf_probe.json`) shows the expected `ValueError("tokenizer is not fitted")` when the free-text path is used unfitted. This is corroborated, not newly resolved.
- Both interchange files encode **360** documents, matching the corpus. Both report `vocab_size: 37`, matching the checkpoints' `vocab`.

## 5. Uncertainty / limits of this verification

- I verified hashes and schema, not the *tokenizer implementation's* semantic correctness. Whether RTF's `V:`-value grammar is the intended frozen semantics is part of the unaudited semantic-equivalence question.
- I did not audit the Cycle 2 revalidated file's internal content beyond existence/hash; the authority record's `provenance_verified: true` is cited as recorded, not independently re-established.
- The `total_tokens` values in the manifest (3301 vs 9646) imply a `2.92×` token-count ratio at the *whole-corpus* level, distinct from the `3.17×` *training-exposure* ratio in `TRAINING_BUDGET_VERIFICATION.md`; both are correct for their respective definitions and should not be conflated.

**Status:** C-4 hashes/content `CONFIRMED`; authority `OPEN` (`ODR-D-007`); semantic equivalence `OPEN` (`ODR-D-008`, `IR-C2-011`).
