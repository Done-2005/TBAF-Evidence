# Phase 5 Experimental Arms (DRAFT)

**Training status:** TRAINING NOT AUTHORIZED. TRAINING NOT STARTED. NO EXPERIMENTAL RESULTS GENERATED.

## Arm A — BPE Baseline
- **Type:** existing byte-level BPE reference implementation (benchmark reference; not RTF product).
- **Implementation:** `tokenizer_adapters/vendor/bpe_tokenizer.py` (ByteBpeTokenizer, vendored in TBAF).
- **Version:** 1.0.0.
- **Pinned SHA-256:** `f454c166d60b15fe2909008d60886dd4674de6749428a26fbbe4b0de7b42e0ca`.
- **Vocab/config (sealed identity):** target_vocab_size=2048 (fitted on declared train split per dataset; no test fitting).
- **Contract:** exact source-text round-trip expected (byte-level). Must be verified on held-out bytes.
- **Role in study:** baseline for all three-arm comparisons.

## Arm B — Flat RTF
- **Type:** existing published RTF implementation (canonical product artifact).
- **Implementation:** `rtf.RTFTokenizer(kind='atoms')` (flat [T,R,V] atom-ID stream).
- **Representation:** one token-ID vocabulary; one embedding space; flat atom symbols (`T:`, `R:`, `V:`/`N:`) encoded as integer IDs.
- **Package:** `relational-token-framework` 0.2.1.
- **Artifact:** `artifacts/share/relational_token_framework-0.2.1-py3-none-any.whl`.
- **Pinned SHA-256:** `143e77ba1f5c1991e39afd3abf900a04b0bfae8d311f1cd80b5152d33cc79945`.
- **Identity status:** PUBLISHED_IMMUTABLE_BASELINE.
- **Contract:** structured atom decode; **source-text round-trip NOT SUPPORTED** by declared contract.
- **Constraint:** do not rename product; do not modify frozen implementation.

## Arm C — Factored RTF — Experimental Model-Side Representation
- **Type:** EXPERIMENTAL model-side factorization over existing RTF atomization (NOT an existing published tokenizer/product).
- **Underlying tokenizer identity:** same as Arm B (Flat RTF 0.2.1 artifact/hash above). Same atom records / semantic identity / tokenizer encoding contract.
- **Model-side factorization (proposed):** decompose each RTF atom into factors (Type, Role, Value) and learn separate embeddings:
  - `E_type(type_id)`
  - `E_role(role_id)`
  - `E_value(value_id)`
  - combination `x = E_type + E_role + E_value` (preferred initial; simplest) OR `x = W_proj([E_type;E_role;E_value])` (concat+projection; higher params). Final choice must be locked before training.
- **Parameter accounting:** ALL factor embeddings and projection parameters are trainable and included in the ~5M±1% budget.
- **Must not claim:** that this is a released RTF product, or that tokenizer contract changed.
- **Must verify:** same underlying atom records as Flat RTF for identical input.

## Disallowed substitutions
- Do not use AWW/NRTF experimental artifacts as Arm B or Arm C.
- Do not use `rtf_candidate` 0.2.2-rc1 unless owner explicitly replaces Arm B identity (not proposed by default).

## Three-arm parity matrix (required)

| Requirement | BPE | Flat RTF | Factored RTF (experimental model-side) |
|---|---:|---:|---:|
| Intrinsic tokenizer evaluation | Required | Required | Required (same underlying RTF tokenizer identity + factorized representation metadata) |
| ~5M-param downstream model training | Required | Required | Required |
| Identical held-out evaluation procedure | Required | Required | Required |
| Same 5-seed schedule | Required | Required | Required |
| Resource/performance measurements | Required | Required | Required |
| Publication-quality figures | Required | Required | Required |
| Programming + mathematics reported separately | Required | Required | Required |
