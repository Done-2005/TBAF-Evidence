# Phase 5 Tokenizer Identity Table (DRAFT / VERIFIED EXISTING ARTIFACTS)

**Training status:** TRAINING NOT AUTHORIZED. TRAINING NOT STARTED. NO EXPERIMENTAL RESULTS GENERATED.

## Verified existing artifacts (local files hashed 2026-12-16)

| Arm | Name | Implementation | Version | Artifact path (workspace) | SHA-256 | Vocab (sealed TBAF identity) | Decode/round-trip contract |
|---|---|---|---:|---|---|---:|---|
| A | BPE Baseline | local vendored byte-BPE (`ByteBpeTokenizer`) | 1.0.0 | `RTF_NRTF_PHASE5_DEFECT_RESOLUTION_001/TBAF/tokenizer_adapters/vendor/bpe_tokenizer.py` | `f454c166d60b15fe2909008d60886dd4674de6749428a26fbbe4b0de7b42e0ca` | 2048 (target) | Exact source text (byte-level). |
| B | Flat RTF | `rtf.RTFTokenizer(kind='atoms')` | 0.2.1 | `artifacts/share/relational_token_framework-0.2.1-py3-none-any.whl` | `143e77ba1f5c1991e39afd3abf900a04b0bfae8d311f1cd80b5152d33cc79945` | 2430 | Structured atom decode (`T:/R:/V:` symbols). **Source-text round-trip NOT SUPPORTED.** |
| C | Factored RTF — Experimental Model-Side Representation | Same as Arm B (model-side factorization only) | 0.2.1 (underlying) | Same as Arm B | Same as Arm B | Same underlying atom vocab; factor vocab decomposition TBD at lock | Same underlying tokenizer contract as Arm B; model-side factorization must not alter tokenizer contract. |

## Relevant source/config hashes (workspace, inspection)

| File | SHA-256 |
|---|---|
| `packages/relational_token_framework/src/rtf/tokenizer.py` | `5631ebbd0de44c3a99c13b12fab13e297176211afff40cb8ac21253373b79503` |
| `packages/relational_token_framework/src/rtf/tokenization/domains.py` | `320aa8d8d73ca2c1b84000c5a0dbbb71868418ddf3eadd150a84a81f7d14bf16` |
| `packages/relational_token_framework/src/rtf/tokenization/codec.py` | `1c425c91ba3b2e1af75e33174182a2d2ebcca40c7be59128192a715d632095d4` |
| `packages/relational_token_framework/src/rtf/_version.py` | `23068ac187f87bcc2f95f1261058c1c2fa7c7253271fc03a11289770ff366316` |
| `TBAF/tokenizer_adapters/rtf_adapter.py` | `cc06c8ba245418df7dc5a4e7f63d9f5230cc4ac8b0adebfd5ba9c61bd32453e5` |
| `TBAF/tokenizer_adapters/local_refs.py` | `ae02fd5c439e5a20a82799637b6162dcd757b1393643a2e13fff1be87e2ba27d` |
| `TBAF/tokenizer_adapters/reference_char.py` | `2bbca865f3014e9433a88cda458dd6efb9a8e3156e2512fc7fb49ec5feed1934` |
| `TBAF/configs/tbaf_config.json` | `cd4432ad7e4826c639ad16fdf3343d3ba4ec3b158c0a731b7499bb93345ff445` |

## Fairness / contract differences (must be reported, not hidden)

- **BPE** is byte-level and can represent arbitrary UTF-8 source text; exact source-text round-trip is a declared/measurable contract.
- **Flat RTF** emits typed atom symbols (T/R/V) in a flat sequence; it is content-preserving for covered domain atoms but source-text round-trip is not a declared capability (decode returns atom symbols, not original source bytes). Inter-token whitespace/layout handling is limited by atomization contract.
- **Factored RTF (experimental)** uses same RTF atomization as Flat RTF; factorization is model-side only. It inherits Flat RTF tokenizer contract/limitations.
- **OOV/unknown policy differs:** BPE has byte fallback behavior; RTF atoms may map uncovered symbols to `<unk>` at id level (silent at id level per prior docs) — must be measured and disclosed; AWW is not selected.
- **Sequence length differs by tokenizer:** tokens-per-byte/token-per-word differ; fixed model context may truncate differently.
- **Vocab size differs:** affects embedding parameter count; must be normalized via 5M±1% per-arm sizing.

## Verification still required before lock

- Run hash verification against pinned artifact hashes in clean environment.
- Confirm Flat RTF and Factored RTF produce identical underlying atom records for identical inputs (unit/property test in Phase 5 implementation plan).
- Confirm BPE exact source-byte round-trip on held-out samples.
- Confirm RTF structured-atom reconstruction behavior and source-text status (NOT SUPPORTED unless separate wrapper is explicitly added and labeled).
