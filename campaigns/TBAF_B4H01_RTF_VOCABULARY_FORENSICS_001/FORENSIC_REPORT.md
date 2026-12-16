# FORENSIC_REPORT — B4H-01 RTF Vocabulary Forensics

- Package: TBAF_B4H01_RTF_VOCABULARY_FORENSICS_001
- Date (UTC): 2026-12-15
- Scope: Investigate B4H-01 only (no training, no GPU, no dependency install, no frozen-evidence/prereg changes, no campaign execution, no Git/publication).
- Verdict: **ROOT_CAUSE_IDENTIFIED**

## 1. Authoritative evidence inspected (hash-verified)
- TBAF_PHASE4G_PREREGISTRATION_LOCK_001/MANIFEST.sha256 — verified 5/5 BAD=0.
- TBAF_PHASE4H_CAMPAIGN_EXECUTION_001/MANIFEST.sha256 — verified 9/9 BAD=0.
- Canonical tokenizer identity: TBAF/evidence/tokenizer_identity/tokenizer_identity.json (SHA-256 3c57b0fc..., overall 3325dae0...).
- RTF published wheel: rtifacts/share/relational_token_framework-0.2.1-py3-none-any.whl (SHA-256 143e77ba..., matches identity).
- RTF candidate wheel: RTF_NRTF_PHASE7_RTF_IMPLEMENTATION_001/dist_phase8/relational_token_framework-0.2.2rc1-py3-none-any.whl (SHA-256 e1ffdb9b..., matches identity).
- Corpus: TBAF/corpus/data/{train,validation,test}.txt (hashes match sealed values).
- Windows: TBAF_PHASE3C_ISOLATED_ENVIRONMENTS_001/windows_36.json (SHA-256 95d9dd9...).
- Config/provenance inspected (read-only): TBAF/configs/tbaf_config.json, TBAF/tbaf_common/documents.py, TBAF/tbaf_common/context.py, TBAF/tbaf_common/hashing.py, TBAF/tokenizer_adapters/registry.py, TBAF/tokenizer_adapters/rtf_adapter.py, TBAF/tokenizer_adapters/wheel.py, TBAF/tokenizer_adapters/base.py.

## 2. Discrepancies investigated
- 
tf_published: expected vocab 2430 / sealed vocab sha cd7cbd08...; Phase 4H smoke observed vocab 2429 / sha d6984e8a....
- 
tf_candidate: expected vocab 2423 / sealed vocab sha eb4c6944...; Phase 4H smoke observed vocab 2422 / sha 2f330847....
- Both discrepancies share the same root cause pattern.

## 3. Reproduction (CPU-only, read-only)
Fit procedure A (original/sealed): 32-word train windows (word_windows(train_text, 32)), 300 docs, 9600 words, docs SHA-256 eae52ee... (matches 	okenizer_identity.json).
Fit procedure B (Phase 4H preflight): 36-word train windows from windows_36.json (267 docs).

Results (see REPRODUCTION_RESULTS.json, summary_matrix.json):
- rtf_published: A => 2430, sha matches sealed EXACTLY. B => 2429, sha mismatch.
- rtf_candidate: A => 2423, sha matches sealed EXACTLY. B => 2422, sha mismatch.
- aww_candidate: A/B => 3205, sealed hash matches.
- bpe_reference: A/B => 2048 size; sealed hash matches A only (B differs). 
- char_reference: A/B => 61, sealed hash matches.

## 4. Token difference analysis (RTF)
See TOKEN_DIFFERENCE_ANALYSIS.json / 
tf_diff.json.
- rtf_published (36w vs 32w): 48 tokens missing in 36w, 47 extra in 36w, net -1; 2374 ID-mapping diffs among common tokens.
- rtf_candidate (36w vs 32w): 48 missing, 47 extra, net -1; 2367 ID-mapping diffs.
- Missing/extra examples are V:... atom strings (including long phrase-like atoms) — consistent with window-boundary/segmentation changes affecting RTF atom extraction. No evidence of special-token omission/addition (<pad>/<unk>/<eos> present).

## 5. Root cause
**Identified (same for both RTF arms):** Phase 4H preflight/runner fit the RTF tokenizers on 36-word train windows (windows_36.json) but the sealed tokenizer identities were fit using the original TBAF protocol of 32-word train windows (itting.document_words=32, 300 docs, eae52ee...). This changes segmentation boundaries and produces different RTF atom vocabularies (and BPE hash drift), so sealed RTF vocab identities do not reproduce under the 36w fit input.

## 6. Ruled out
- Wheel/artifact corruption (hashes match).
- RTF special-token definition/inclusion bug (32w reproduces sealed exactly).
- Non-determinism (exact 32w reproduction).
- Corpus content difference (same train hash).
- Adapter vocab serialization/hash formula mismatch for RTF (32w reproduction matches sealed hash exactly).
- "Just add one token" — the diff is 48 missing / 47 extra with widespread ID remaps, not a single missing special token.

## 7. Boundaries / non-actions
No training or inference. No GPU execution. No dependency installation. No tokenizer/dataset/prereg/lock/wheel/source modification. No campaign execution. No Git commit/push/publication. All existing evidence preserved.
