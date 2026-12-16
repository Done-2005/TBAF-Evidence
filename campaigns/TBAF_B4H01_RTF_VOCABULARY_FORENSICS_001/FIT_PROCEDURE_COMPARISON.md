# FIT_PROCEDURE_COMPARISON

## Scope
CPU-only, read-only forensic comparison for B4H-01 (RTF vocab identity mismatch). No training, no GPU, no dependency install, no frozen-evidence modification.

## Inputs (hash-verified before inspection)
- Prereg lock manifest TBAF_PHASE4G_PREREGISTRATION_LOCK_001/MANIFEST.sha256: 5/5 OK.
- Phase 4H manifest TBAF_PHASE4H_CAMPAIGN_EXECUTION_001/MANIFEST.sha256: 9/9 OK.
- 	okenizer_identity.json SHA-256: 3c57b0fcd8f7f6ecdb47948d8893f5d0afe5df61792e465f85e9a3e7481724f7.
- windows_36.json SHA-256: 95d9dd97a9034de4488d68a449cd097c01a06f1f160067d88843c5b3ca98ad6.
- 	rain.txt SHA-256: 56169677a09ecf2e8c31b88b2df40f1c889e545945da712aaffb3d850a26d16.
- RTF published wheel SHA-256: 143e77ba1f5c1991e39afd3abf900a04b0bfae8d311f1cd80b5152d33cc79945.
- RTF candidate wheel SHA-256: e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64.

## Original / sealed fit procedure (authoritative identity evidence)
Source: TBAF/configs/tbaf_config.json + TBAF/evidence/tokenizer_identity/tokenizer_identity.json.

- itting.document_words = 32
- itting.split = train
- itting.max_documents = null (all generated windows used)
- fit input: documents_for_split(..., split='train') => word_windows(train_text, 32)
- realized fit input: 300 documents, 9600 total words
- documents SHA-256: eae52eeeb94d9192977137c387d4cd3b36411d855f15c330a04b2e6b21059ff (matches 	okenizer_identity.json fit_protocol.documents_sha256)
- code path: TBAF/tbaf_common/documents.py::documents_for_split / word_windows; TBAF/tokenizer_adapters/registry.py::build_tokenizer_identity fits with ctx.config["fitting"]["split"] and ctx.config["fitting"]["document_words"] (32).

## Phase 4H preflight / runner fit procedure (used in blocked campaign prep)
Source: TBAF_PHASE4H_CAMPAIGN_EXECUTION_001/run_campaign.py and preflight smoke.

- fit input used for RTF/AWW: list(train_windows_36) from windows_36.json (	rain array)
- window size: 36 words
- document count: 267
- this is the locked 36-word *window gate / evaluation windowing* unit, not the tokenizer fit document_words (32).

## Comparison

| Aspect | Sealed/original identity fit | Phase 4H preflight/runner fit | Match? |
|---|---:|---:|---:|
| Corpus source | 	rain.txt (same hash) | 	rain.txt via windows_36.json train (same content source) | content source same |
| Window/document size | 32 words | 36 words | **NO** |
| Document count | 300 | 267 | **NO** |
| Fit input SHA-256 | eae52ee... | different (36-word windows) | **NO** |
| Uses test data | no | no | yes |
| Adapter/artifact used | same sealed wheels | same sealed wheels | yes |

## Effect (reproduced)
- 
tf_published: 32w fit => vocab 2430, vocab SHA-256 matches sealed (cd7cbd08...). 36w fit => vocab 2429, SHA mismatch (d6984e8a...).
- 
tf_candidate: 32w fit => vocab 2423, vocab SHA-256 matches sealed (eb4c6944...). 36w fit => vocab 2422, SHA mismatch (2f330847...).
- ww_candidate: 3205/3205, sealed hash matches under both 32w and 36w.
- pe_reference: size 2048/2048, but sealed hash matches only 32w; 36w hash differs (fit-input sensitive; not B4H-01 blocker but same mismatch class).
- char_reference: 61/61, sealed hash matches under both.

## Conclusion
The fit procedure difference is the window/document size (32 vs 36) and resulting document segmentation/count. The sealed RTF identity is reproducible only with the original 32-word fit documents.
