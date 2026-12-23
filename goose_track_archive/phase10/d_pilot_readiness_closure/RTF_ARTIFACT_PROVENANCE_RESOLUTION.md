# RTF Artifact Provenance Resolution

**Task:** `D_PILOT_READINESS_CLOSURE_001`
**Date:** 2026-12-13
**Scope:** resolve, as far as evidence permits, *which* RTF interchange is authoritative, *why* the other is quarantined, *whether* the campaign points at the right file, and *what authority evidence is still missing*.
**Nature:** read-only analysis. No artifact was moved, re-encoded, approved, or superseded. `ODR-D-007` / `ODR-D-008` remain `PENDING`; `IR-C2-011` is **not** marked closed here.

---

## 1. The two candidate artifacts

| | Historical RTF interchange | Cycle 2 revalidated RTF interchange |
|---|---|---|
| Path | `phase9/stage_d/interchange/rtf_encoded.json` | `phase9/stage_d_completion/results/cycle2/rtf_revalidation/rtf_interchange_cycle2.json` |
| Bytes | 205,213 | 318,986 |
| SHA-256 | `2a6d30a7b4bbb5325d93381f90cbb7a6736ef57404b61822341926b2620cf2b1` | `0c166bd23550038780906a1ba2eb49914f852cd80066c864028bcc7be4252e8b` |
| Provenance class | `HISTORICAL_UNPROVENANCED_QUARANTINED` | `C2_PROVENANCE_VERIFIED_REVALIDATION` |
| Wheel identity recorded **inside** the file | **absent** (`version: "0.2.2rc1"` only; no wheel hash, no module path) | present (`wheel_sha256 e1ffdb9b…`, `module_file`, `dist_version 0.2.2rc1`, `module_version_attr 0.2.2-rc1`) |
| Manifest | `phase9/stage_d/interchange/INTERCHANGE_MANIFEST.json` (`ddb09b27…`) | `rtf_revalidation_manifest.json` (`5760623f…`) lists `0c166bd2…` |
| Records | 360 | 360 |
| Vocab | 37 | 37 |

## 2. Why the historical file is quarantined

The recorded reason is provenance, not content. `RTF_HISTORICAL_EVIDENCE_REVALIDATION.md` classifies the historical D1/D2 artifacts as "contaminated by workspace shadow / missing provenance; not verified frozen-wheel evidence"; for the interchange specifically it says "preserved historical output; provenance not recorded in artifact; cannot be treated as verified frozen-wheel output." `RTF_INTERCHANGE_AUTHORITY_DECISION.md` classifies it `HISTORICAL_UNPROVENANCED_QUARANTINED` with `provenance_verified: false`.

Concretely, the historical JSON cannot prove *which* package produced it:

- it names `package: relational_token_framework` and `version: 0.2.2rc1`, but
- it carries **no** `wheel_sha256`, **no** `module_file`, and **no** `dist_version`, so the installed code cannot be tied to wheel `e1ffdb9b…`.

The Cycle 2 file closes exactly that gap: `rtf_revalidation_manifest.json` records `provenance.ok = true`, `in_site_packages = true`, and `wheel_sha256_ok = true` against `e1ffdb9b…` (`relational_token_framework==0.2.2rc1`).

This is the important asymmetry: **the quarantine is about unprovable origin, not a known difference in the token stream.**

## 3. Does an authorized, verified artifact exist?

**A provenance-verified artifact exists. An *authorized* one does not.**

- `0c166bd2…` is provenance-verified (§2).
- `RTF_INTERCHANGE_AUTHORITY_DECISION.json` still records the authority status as **`PROPOSED_REQUIRES_APPROVAL`**, with `semantic_equivalence_to_historical = NOT_VERIFIED`.
- `CYCLE4_DEFECT_REGISTER_UPDATE.json` carries `IR-C3-009 = PROPOSED_REQUIRES_APPROVAL` and `IR-C2-011 = NOT_VERIFIED`.
- `OWNER_DECISION_REGISTER.md` has `ODR-D-007 = PENDING` and `ODR-D-008 = PENDING`.

So: **verified origin, unapproved authority.** The distinction matters — hash-verified provenance is not the same thing as an owner decision that says "use this file."

## 4. New evidence: the two streams are token-identical

This task performed the read-only equivalence audit that `IR-C2-011` says was missing.

Tool: `tools/audit_rtf_equivalence.py` (read-only; writes one JSON).
Result file: `results/rtf_semantic_equivalence_audit.json`.
Command: `py -3 tools/audit_rtf_equivalence.py` → exit 0, log `results/rtf_semantic_equivalence_audit.log`.

| Check | Result |
|---|---|
| Documents compared | 360 / 360 |
| `text_hash` equal per document | **360 / 360** |
| Token **id stream** equal per document | **360 / 360** |
| Token count equal per document | **360 / 360** |
| Decoded token list equal per document | **360 / 360** |
| Total tokens (historical / Cycle 2) | 9,646 / 9,646 |
| Mismatches | **0** |
| Audit verdict | `TOKEN_IDENTICAL_360_OF_360` |

The two files differ in *metadata schema* (the historical file has `vocab_sample`, `roundtrip_exact_original_rate`, and per-record `decoded_tokens` / `decoded_str` / `roundtrip_exact_original`; Cycle 2 has provenance fields and a single `decoded`), in JSON formatting/serialization (which accounts for much of the byte-size difference), and in the incidental `encode_seconds` / `decode_seconds` timings. **The encoded token streams a training run would consume are identical for every document in the corpus.**

Additional confirmation from the data-lineage audit (`tools/verify_data_lineage.py`, `results/data_lineage.json`):

- every `rtf_{train,val,test}.json` sequence equals the historical ids **and** the Cycle 2 ids for its document, in manifest order (`ALL_LINEAGE_OK True`);
- the embedded `tr/va/te_tok` arrays in the Goose program equal both.

So switching the campaign's RTF source from `2a6d30a7…` to `0c166bd2…` would **not change a single training token** for the frozen corpus. That is a strong, new, positive result.

**What this does and does not settle.** It resolves the *token-stream* question behind `IR-C2-011`. It does **not** by itself change the register status, because the required act is an owner disposition (`ODR-D-008`), not an automated one. Proposed wording for the owner, not applied: `IR-C2-011 — read-only equivalence audit performed; token ids identical 360/360; status change to EVIDENCE_PROVIDED_REQUIRES_OWNER_ACCEPTANCE`. `ODR-D-008` could then be recorded as `VERIFIED_FOR_TOKEN_STREAM` or kept `SCOPE_OUT`; either is defensible, but only the owner may record it.

## 5. Does the campaign config point at the right file?

**No. The base campaign config cites the quarantined file.**

`phase9/stage_d_completion/cycle3/campaign_design/CAMPAIGN_CONFIG_V1.json` (SHA-256 `9af60711…`) contains:

```json
"rtf_frozen": {
  "package": "relational_token_framework==0.2.2rc1",
  "wheel_sha256": "e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64",
  "interchange_path": ".../phase9/stage_d/interchange/rtf_encoded.json",
  "interchange_sha256": "2a6d30a7b4bbb5325d93381f90cbb7a6736ef57404b61822341926b2620cf2b1"
}
```

That is the quarantined historical artifact. The Cycle 4 amendment (`CAMPAIGN_CONFIG_AMENDMENT_V1.json`, SHA-256 `122b529d…`) *proposes* Cycle 2 authority in the field `rtf_interchange_authority`, but it is:

- `PROPOSED_REQUIRES_APPROVAL` (not applied),
- a **field-level** amendment that does **not** rewrite `base_config`'s `interchange_path` / `interchange_sha256`.

Therefore a reader who follows the config's actual path loads `2a6d30a7…` — the file nobody is allowed to treat as authoritative. This is a real, current, config-level defect, independent of the governance question.

## 6. Non-applied correction proposal

**Proposal only — not applied. The config is preserved unchanged.**

If `ODR-D-007` selects the Cycle 2 artifact, apply a new versioned config (do not edit `CAMPAIGN_CONFIG_V1.json`):

```json
"rtf_frozen": {
  "package": "relational_token_framework==0.2.2rc1",
  "wheel_sha256": "e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64",
  "interchange_path": "NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d_completion/results/cycle2/rtf_revalidation/rtf_interchange_cycle2.json",
  "interchange_sha256": "0c166bd23550038780906a1ba2eb49914f852cd80066c864028bcc7be4252e8b",
  "provenance_manifest_path": ".../cycle2/rtf_revalidation/rtf_revalidation_manifest.json",
  "provenance_manifest_sha256": "5760623f8933e34799ac7e492be20d1deb5bbae6404446f3dc18a0b29ef92be4",
  "authority_decision": "ODR-D-007 (to be recorded)"
}
```

Required properties of any such correction:

1. **Additive** — a new `CAMPAIGN_CONFIG_V2.json` plus an amendment note; `V1` stays as the historical record.
2. **Hash-pinned** — both the interchange and its provenance manifest.
3. **Paired with `ODR-D-007`** — the config change without the decision would just relocate the ambiguity.
4. **No token change** — because §4 shows the streams are identical, this is a provenance/fairness correction, not a data change; that must be stated in the change note so no one later claims the pilot "used different data."
5. **Historical file retained, still classified quarantined** — not deleted, not re-labelled.

If `ODR-D-007` selects the historical artifact instead, that is a different proposal: it would require an explicit risk acceptance of unprovable provenance, and the Cycle 2 file would remain the better-evidenced artifact. That option is not recommended by this task.

## 7. Missing authority evidence

| Missing item | Why it matters | Where it must be recorded |
|---|---|---|
| Owner selection of authoritative RTF interchange | hash-verified ≠ authorized | `ODR-D-007` |
| Resolution of the register's "wheels-only" recommendation vs the campaign's interchange dependency | the register row predates the campaign design and now conflicts with the artifact actually embedded in training | `ODR-D-007` scope statement |
| Disposition of `IR-C2-011` (token-stream equivalence now evidenced) | register still says `NOT_VERIFIED` | `ODR-D-008` + defect-register amendment |
| Applied config correction (path + hash) | base config still cites `2a6d30a7…` | new campaign config version |
| `IR-C3-009` approval | authority still `PROPOSED_REQUIRES_APPROVAL` | owner acceptance record |
| Statement of historical-comparability impact | switching sources must not be silently framed as "same data" | change note / analysis plan |

## 8. Conclusion

- The historical RTF file is quarantined for **unprovable provenance**, and that classification is correct.
- The Cycle 2 file is **hash-verified** and carries the provenance fields the historical file lacks.
- The two files are **token-identical for all 360 documents** (9,646 tokens, 0 mismatches) — the missing `IR-C2-011` audit now exists as evidence.
- The campaign config **still points at the quarantined file**; the amendment that proposes Cycle 2 authority was never applied to the path/hash.
- **No artifact is authorized.** `ODR-D-007` and `ODR-D-008` remain `PENDING`; the correction in §6 is proposed, not applied.

**Status:** provenance `RESOLVED_AS_EVIDENCE`; authority `NOT_GRANTED`; config correction `PROPOSED_NOT_APPLIED`.
