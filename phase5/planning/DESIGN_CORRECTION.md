# Phase 5 Design Correction (DRAFT)

**Status:** DRAFT PLANNING PACKAGE — CORRECTED TERMINOLOGY / DESIGN  
**Training status:** **TRAINING NOT AUTHORIZED. TRAINING NOT STARTED. NO EXPERIMENTAL RESULTS GENERATED.**  
**Date:** 2026-12-16  
**Scope:** Planning correction only. No frozen historical evidence modified. No tokenizer/product code modified. No training/inference/benchmarks run.

## 1. What was corrected

The previous draft/planning language incorrectly used:
- `Flat RowTag`
- `Factored RowTag`

This is corrected. The intended architecture is **RTF** (Relational Token Framework), not a separate RowTag tokenizer architecture.

## 2. Corrected three experimental arms

| Arm | Name (corrected) | Status | Identity |
|---|---|---|---|
| A | **BPE Baseline** | Existing reference implementation | Byte-level BPE reference (`tokenizer_adapters/vendor/bpe_tokenizer.py`, v1.0.0, SHA-256 `f454c166d60b15fe2909008d60886dd4674de6749428a26fbbe4b0de7b42e0ca`) |
| B | **Flat RTF** | Existing published RTF implementation | `rtf.RTFTokenizer(kind='atoms')`, relational-token-framework 0.2.1, wheel `artifacts/share/relational_token_framework-0.2.1-py3-none-any.whl`, SHA-256 `143e77ba1f5c1991e39afd3abf900a04b0bfae8d311f1cd80b5152d33cc79945` |
| C | **Factored RTF — Experimental Model-Side Representation** | **NOT an existing published tokenizer/product**; proposed model-side factorization experiment over the same underlying RTF atomization | Same underlying RTF atom records/semantic identity as Flat RTF (Arm B). Model-side factor embeddings: type/role/value (+ documented combination). |

## 3. Mandatory naming/claim boundaries

- Use **Flat RTF** (not Flat RowTag).
- Use **Factored RTF — Experimental Model-Side Representation** (not Factored RowTag; not an existing published tokenizer).
- Do **not** claim Factored RTF is already part of the released RTF product.
- Do **not** rename/modify the existing RTF product or frozen implementation.
- Do **not** silently substitute AWW, NRTF, or another implementation.

## 4. Evidence parity (mandatory)

All three arms must be evaluated equally for BOTH programming and mathematics:
- A. Intrinsic tokenizer evaluation
- B. ~5M-parameter downstream model training
- C. Identical held-out evaluation procedures
- D. Statistical analysis across the same 5-seed schedule
- E. Resource/performance measurements
- F. Publication-quality figure generation

No complete evidence for one arm while others are partial. Missing/unsupported/incomparable metrics must be explicitly reported with status + reason. No invented equivalent measurements where contracts differ.

## 5. Blocking issues (must be resolved before lock/training)

1. **Factored RTF implementation choice (model-side) not locked:** requires owner-approved design (separate type/role/value embeddings + combination rule + projection/parameter accounting) and code implementation plan; no tokenizer/product code changes.
2. **BPB validity unresolved for RTF arms:** RTF atom decode contract is structured-atom decode (source-text round-trip NOT SUPPORTED by contract). A mathematically valid BPB requires documented mapping between model likelihood and original UTF-8 bytes; may be NOT COMPARABLE for RTF arms unless a documented, lossless byte-accounting method is established.
3. **Source-text round-trip limitation:** BPE expected EXACT (verify). Flat/Factored RTF source-text reconstruction is NOT SUPPORTED by current RTF contract unless a separate documented deterministic source-text preservation mechanism is used (wrapper/sidecar) — must be reported as separate component with storage overhead, never attributed to original tokenizer.
4. **No suitable prepared programming + mathematics LM datasets in workspace:** RTF_SELF_FEEDER_V1 is cell-event data, not raw source-text LM corpus. Public dataset selection requires license/provenance/contamination/split verification and owner review before download/training.
5. **5M±1% parameter parity not yet locked per arm:** Phase4H observed 4.82M–5.63M depending on vocab; per-arm architecture tuning needed.
6. **No locked preregistration:** this is a draft planning package only.

## 6. Not authorized / not done

- No model training.
- No new inference/benchmarks.
- No package installs.
- No canonical RTF product code modification.
- No frozen historical evidence modification.
- No experimental results generated.
- No model checkpoints created.
- No unverified experimental claims.
