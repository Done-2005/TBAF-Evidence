# Alignment and BPC — Independent Verification (C-1)

**Task:** `D_REMEDIATION_INDEPENDENT_VERIFICATION_001`
**Scope:** C-1 — source alignment and bits-per-character (BPC)
**Method:** independent re-derivation written from scratch (`scripts/independent_verify.py`, function `verify_alignment_bpc`); remediation prose and `tools/alignment_audit.py` treated as claims, not as proof.
**Verdict for C-1:** **CONFIRMED**, with one corpus-scoped limitation (schema ambiguity for arbitrary text) and one governance condition (BPC adoption still requires `ODR-D-003`).

---

## 1. Inputs and hashes

All inputs are frozen Stage D artifacts; none was modified.

| Artifact | Path (relative to `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/`) | SHA-256 |
|---|---|---|
| Corpus | `phase9/stage_d/datasets/corpus.json` | `869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc` |
| NRTF interchange | `phase9/stage_d/interchange/nrtf_encoded.json` | `c5b197e451fdfd57bf67ed777df34c93985539b43a9f869d5a30f675b13bf4c1` |
| RTF interchange | `phase9/stage_d/interchange/rtf_encoded.json` | `2a6d30a7b4bbb5325d93381f90cbb7a6736ef57404b61822341926b2620cf2b1` |
| Stage D results | `phase9/stage_d/reports/STAGE_D_RESULTS.json` | (read-only; not copied) |

Corpus structure (re-read independently): 360 documents; splits `train=251`, `val=54`, `test=55`. All corpus text is 7-bit ASCII (checked every character). Therefore **bytes == characters** on this corpus; a bits-per-byte and a bits-per-character figure coincide here **only because the corpus is ASCII**, and that equality must not be generalized.

## 2. Independent reconstruction rules

I did not import the remediation module. I re-derived token→source spans from the recorded interchange files plus the frozen corpus.

- **NRTF:** token stream is the whitespace words of the source plus one EOS id. Verified `len(ids) == len(words)+1`. Reconstruction assigns the inter-word gap to the following token. Requirement: reconstruction must equal the source exactly and the spans must tile `[0, len(src))` with multiplicity 1.
- **RTF:** token stream is `decoded_tokens` from `rtf_encoded.json`. `V:` (vocab id 12) introduces exactly one value token. Structural tokens `Q : T: ENGLISH E ASK V: <pad> <unk> <sep> <eos>` carry no source characters. Punctuation `. , ! ? ;` attaches directly; a non-punctuation value is preceded by one separator space except at the start. Every distinct token must classify as structural, punctuation, or a `V:`-value; otherwise the audit fails loudly. Requirement: exact reconstruction + exact tiling.

Command actually run (from repo root):

```
py -3 NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/d_entry_remediation_verification/scripts/independent_verify.py
```

Relevant output:

```
== ALIGNMENT ==
nrtf exact 360 tiling 360 chars 13191
rtf  exact 360 tiling 360 chars 13191
unclassified vocab [] ranking {'per_token_lower_loss': 'rtf', 'lower_bpc': 'nrtf'}
bpc {'nrtf': 0.369695, 'rtf': 0.628654}
EXIT=0
```

Machine output: `results/alignment_bpc.json`.

## 3. Results

### 3.1 Exactness and tiling

| Metric | NRTF | RTF |
|---|---|---|
| Documents | 360 | 360 |
| Exact reconstructions | **360** | **360** |
| Documents whose spans tile `[0,len)` exactly | **360** | **360** |
| Charged characters | **13,191** | **13,191** |
| Source characters | **13,191** | **13,191** |
| Failures | 0 | 0 |
| Distinct tokens observed | — | 34 |
| Unclassified vocabulary tokens | — | **none** |

`results/alignment_bpc.json` → `nrtf.exact=360`, `nrtf.tiling=360`, `rtf.exact=360`, `rtf.tiling=360`, `nrtf.failures=[]`, `rtf.failures=[]`, `rtf_unclassified_vocab=[]`, `alignment_lossless_both=true`, `common_source_chars_equal=true`.

This reproduces the remediation claim of 360/360 exact alignment for both pipelines and 13,191/13,191 charged characters. The remediation's `results/alignment_audit_result.json` reports the same totals; I confirmed them by an independently written reconstruction, not by re-running their tool.

### 3.2 The `roundtrip` field is not the alignment proof

`rtf_encoded.json` records `roundtrip_exact_original_rate = 0.0` and a note that the tokenizer's own `decode()` returns token strings, not raw text. That field is **not** evidence against alignment: the audit reconstructs source from the RTF **token grammar** (`V:` + value), which is a different operation from the tokenizer's `decode()`. Exactness of 360/360 is established by reconstruction, not by the `roundtrip` field. Conversely, `rtf_encoded.json`'s `roundtrip_exact_original_rate` cannot be cited as proof of alignment either.

### 3.3 Limitation — schema ambiguity is corpus-scoped

The `V:`-value reconstruction is total and unambiguous **for this frozen corpus**, but it is an interpretation of the RTF token stream, not an RTF-documented raw-text API. It has a reserved-word collision hazard: if a source word were literally one of `Q, :, T:, ENGLISH, E, ASK, V:, <pad>, <unk>, <sep>, <eos>`, the value would be indistinguishable from a structural token. I checked the corpus: 34 distinct whitespace tokens, **zero** collisions with the reserved set, all lowercase ASCII. So the alignment is lossless and unambiguous **on this corpus only**; a future corpus containing a reserved word would break the scheme. This is a design constraint on any campaign that reuses the alignment method, not a defect in the present numbers.

## 4. BPC arithmetic

From `STAGE_D_RESULTS.json` (single Stage D run, seed 42):

| Pipeline | Test sequences | Supervised test tokens | Test loss (nats/token) |
|---|---|---|---|
| NRTF | 55 | 469 | 1.1490413426078459 |
| RTF | 55 | 1459 | 0.6280892442707812 |

`eval_split` in the training source (`phase9/stage_d/logs/train_nrtf/train.goose:5087-5120`) accumulates `total_loss` and `total_tok` over the split and returns `total_loss/total_tok`; it forwards `sl-1` tokens (the last token is target only). So the recorded loss **is** mean cross-entropy in nats per supervised token. The conversion is therefore valid:

```
bits      = loss_nats_per_token * supervised_tokens / ln(2)
BPC       = bits / source_characters
test_chars (55 test docs) = 2103   (independently re-summed from corpus.json)
```

| Pipeline | Total bits | Test source chars | BPC (bits/char) |
|---|---|---|---|
| NRTF | 777.468919728909 | 2103 | **0.36969515916733664** |
| RTF | 1322.060066161978 | 2103 | **0.6286543348368893** |

These are exactly the remediation's figures (`REMEDIATION_SUMMARY.md:62-63`). Independent reproduction: yes.

## 5. Ranking inversion

- Lower per-token loss: **RTF** (`0.6281` vs `1.1490`) — RTF looks "better".
- Lower BPC (better): **NRTF** (`0.3697` vs `0.6287`) — NRTF looks "better".

The ranking reverses. Cause: RTF emits `1459/469 = 3.11×` the supervised tokens on the same 2,103 test characters, so per-token loss and per-character loss weight the same errors differently. This is a concrete demonstration that the per-token cross-tokenizer endpoint is not interpretable, and it corroborates the reconciliation's rejection of Option A.

## 6. Is BPC now a defensible endpoint?

BPC is **constructible and mathematically defensible as a candidate unit**, but it is **not yet an approved endpoint**. Conditions still open:

1. **Preregistered acceptance of the alignment audit.** The alignment method must be accepted *before* being used on campaign outputs. This verification reproduces it but does not confer approval.
2. **Owner endpoint decision (`ODR-D-003`).** BPC adoption is an owner act. Nothing in this task grants it.
3. **Statistical plan.** BPC must be paired within-seed and aggregated under the preregistered N=5 design; a single seed-42 point estimate is not an effect claim.
4. **ASCII caveat.** BPC == BPB here only because the corpus is ASCII. Any non-ASCII corpus needs a bytes-vs-chars decision recorded.
5. **Exposure caveat.** BPC is source-normalized, which is exactly what makes it robust to the 3.17× token-exposure asymmetry (see `TRAINING_BUDGET_VERIFICATION.md`). That is a strength, but it must be stated, not assumed.

## 7. What this document does and does not establish

- **Establishes:** both token streams reconstruct their source exactly for all 360 frozen documents; character accounting is exact and equal; BPC is computable; the per-token ranking inverts under source normalization.
- **Does not establish:** owner approval of BPC; any effect/difference claim; generalization to non-ASCII or reserved-word corpora; campaign-run values (only the existing single Stage D run was used).

**Status:** C-1 `CONFIRMED`; BPC `CONDITIONAL` on `ODR-D-003` and preregistered audit acceptance.
