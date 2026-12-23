# STAGE_D_D1_TOKENIZER_CONFORMANCE_AND_INTEGRATION
- Generated: (see machine/protected_hashes_pre.json)

## Protected wheels verified (core)
- AWW original 0.1.0: OK (4195c868...)
- NRTF cleanroom 0.1.0 wheel: OK (ce475cd3...)
- RTF 0.2.2rc1 wheel: OK (e1ffdb9b...)
- RTF 0.2.2rc1 sdist: OK (93b90966...)

## Pipeline A (NRTF cleanroom, actual installed wheel)
- Import: `nrtf_aww_cleanroom` version 0.1.0 from (config: 'AwwTokenizerConfig | None' = None)
- API: AwwCleanroomTokenizer(config). fit(texts)->self; encode(text,add_eos=True)->list[int]; decode(ids,skip_special=True,stop_at_eos=True)->str; save/load/to_dict/from_dict.
- Config: AwwTokenizerConfig(unknown_policy in {'unk','error'}, normalization='NFC'). validate() enforced.
- Specials: PAD=0, UNK=1, EOS=2 (per implementation/constants observed).
- Conformance (isolated env): ALL PASS
  - True: config_defaults
  - True: config_validate_unk
  - True: config_validate_error
  - True: fit
  - True: special_ids
  - True: encode_add_eos
  - True: decode_roundtrip
  - True: encode_no_eos
  - True: unknown_unk
  - True: unknown_error
  - True: nfc_normalization
  - True: determinism
  - True: snapshot_save_load
  - True: snapshot_hash_fields
  - True: decode_range_check

## Pipeline B (Frozen RTF 0.2.2rc1, actual installed wheel)
- Import: `rtf` version 0.1.7
- Observed tokenizer classes: RTFTokenizer, CanonicalTokenizer (and others). Key differences from NRTF: RTF is a broader framework (engine, registries, domains).
- RTFTokenizer(kind='structured'): built/fitted via RTF engine (`eng.fit_tokenizer(kind='structured')`) over added documents (language must be a supported domain like 'english'). `encode_text` is only for char/atoms kinds in this API surface; structured/canonical flows differ (e.g., document/atom/stream based).
- CanonicalTokenizer: `fit_texts(texts)`, `encode_text(text)->list[int]`, `decode(ids)->list[str]` (returns token strings like atoms including markers; may include `<eos>` in decoded forms depending on encoding). Vocab is atom/symbol table (small in smoke tests).
- Adapter choice for Stage D experiment: use `CanonicalTokenizer` with `fit_texts` on the shared corpus, `encode_text` for per-text token IDs (deterministic), treating `<eos>`/special markers per its actual behavior (documented). This is the closest actual installed RTF tokenizer API for free-text encoding in this wheel.

## Boundary (mandatory)
- Goose does not import Python wheels. Python adapters run in isolated venvs, call actual installed packages, write versioned interchange JSON with hashes; Goose reads interchange and trains/inferences; Python parses/saves artifacts. This boundary is preserved.

## Limitations / risks
- RTFTokenizer structured encode_text is not supported; CanonicalTokenizer behavior (atom/stream tokens, not raw whitespace words like NRTF) differs materially. Comparisons are therefore not apples-to-apples on tokenization semantics; results must be interpreted as pipeline comparisons under different actual tokenizers.
- RTF 0.2.2rc1 API surface differs from NRTF cleanroom contract; no attempt made to unify semantics.