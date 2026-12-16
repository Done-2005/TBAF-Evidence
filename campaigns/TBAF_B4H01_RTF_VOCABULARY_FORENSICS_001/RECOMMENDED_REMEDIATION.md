# RECOMMENDED_REMEDIATION — B4H-01

**Status:** recommendation only. No remediation applied. No prereg amendment/lock replacement/campaign execution performed.

## Root cause (for reference)
Phase 4H preflight/runner used 36-word train windows as tokenizer fit input; sealed RTF identities were produced with the original 32-word train-window fit protocol (document_words=32, 300 docs, eae52ee...). 32w reproduces sealed RTF vocab size+hash exactly for both RTF arms.

## Remediation options (owner decision required)

### Option A (preferred for faithful sealed-identity reproduction) — align runner to sealed fit protocol
- Change the campaign runner/preflight to fit tokenizers using the **original sealed fit protocol** for identity reproduction: 32-word train windows from 	rain.txt per 	baf_config.json / 	okenizer_identity.json (document_words=32, split=train, 300 docs, eae52ee...).
- Keep 36-word windows for the locked **window gate / model evaluation windowing** as already sealed (windows_36.json), unless owner decides otherwise.
- Rationale: preserves sealed vocab identities/hashes and matches canonical identity evidence; fixes the actual mismatch (fit input window size) without inventing tokens.
- Requires: explicit owner authorization to adjust Phase 4H runner/preflight code (not frozen evidence) + a documented disposition note in the Phase 4H package. Does **not** require changing sealed vocab hashes; it requires using the procedure that reproduces them.

### Option B — formally re-seal identities under 36-word fit input
- Refit all arms on 36-word train windows, regenerate tokenizer identity/vocab hashes, and amend/relock preregistration + dependent evidence.
- Rationale: makes fit windowing consistent with 36-word evaluation windowing.
- Costs/risks: breaks comparability to sealed identities (TBAF-PREREG-LOCK-001 references existing identity hashes/sizes); requires prereg amendment, owner review, and re-verification. Not a minimal fix.

### Option C — investigate further only if Option A fails to reproduce
- Only needed if 32w reproduction fails in the target execution context (not observed here).

## Recommendation
Choose **Option A**: restore the original 32-word fit input for tokenizer fitting in Phase 4H runner/smoke, while keeping 36-word windows for model training/evaluation windowing as locked. This is the smallest faithful correction and is directly supported by exact reproduction evidence.

## Mandatory controls if owner authorizes Option A
- Document the disposition as a controlled execution-note/deviation record (no silent change).
- Confirm prereg lock still authoritative; do not alter frozen identity JSON/hashes.
- Re-run preflight tokenizer identity reproduction check (CPU-only) showing 32w fit reproduces sealed RTF vocab size+hash before any training.
- Preserve all existing evidence; no Git/publication.
