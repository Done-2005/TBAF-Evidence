# Interchange Authority Reconciliation (D-REQ-008/009; CAM-RTF-AUTH, IR-C2-011)

**Date:** 2026-12-12
**Status:** RECONCILIATION FOR OWNER DECISION — NOT APPROVED
**Execution authorization:** NONE.

This document resolves two factual questions the package got wrong: (1) whether an exact interchange artifact set exists, and (2) whether "wheels-only" is a passive clarification or a design change. It also verifies the artifacts on disk.

---

## 1. Adjudication of the two reviews

| Claim | Source | Adjudication |
|---|---|---|
| "No separate RTF interchange artifact set identified" | Package `INTERCHANGE_AUTHORITY_DECISION.md:13`; `D_REQUIREMENT_DECISIONS.json:182` | **REJECTED — CONTRADICTED** |
| Exact `nrtf_encoded.json` / `rtf_encoded.json` with SHA-256 are named in the controlling config | Cloud review F5 | **UPHELD — VERIFIED on disk** |
| Wheels-only is a design change, not a scope-out | Cloud review F5 / DIS-03 | **UPHELD — VERIFIED** |
| Cannot scope out an unresolved risk without validation | Qwen review | **UPHELD in part**; scope-out is permissible only with an explicit record and stated consequences |

---

## 2. On-disk verification (recomputed, 2026-12-12)

| Artifact | Path | Recorded SHA-256 | Recomputed SHA-256 | Match |
|---|---|---|---|---|
| NRTF interchange | `.../phase9/stage_d/interchange/nrtf_encoded.json` | `c5b197e451fdfd57bf67ed777df34c93985539b43a9f869d5a30f675b13bf4c1` | `c5b197e451fdfd57bf67ed777df34c93985539b43a9f869d5a30f675b13bf4c1` | **YES** |
| RTF interchange | `.../phase9/stage_d/interchange/rtf_encoded.json` | `2a6d30a7b4bbb5325d93381f90cbb7a6736ef57404b61822341926b2620cf2b1` | `2a6d30a7b4bbb5325d93381f90cbb7a6736ef57404b61822341926b2620cf2b1` | **YES** |
| RTF wheel | `RTF_NRTF_PHASE7_RTF_IMPLEMENTATION_001/dist_phase8/relational_token_framework-0.2.2rc1-py3-none-any.whl` | `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64` | (Workstream A verified) | YES |
| NRTF wheel | `NRTF_AWW_CLEANROOM_IMPLEMENTATION_001/dist/nrtf_aww_cleanroom_prototype-0.1.0-py3-none-any.whl` | `ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17` | (Workstream A verified) | YES |

**Recorded locations:** `CAMPAIGN_CONFIG_V1.json:23-24` (NRTF path+hash), `:32-33` (RTF path+hash); corroborated by `INTERCHANGE_MANIFEST.json:20-33,35-46`.

**VERIFIED FACT — the active RTF artifact in the controlling campaign is the `rtf_frozen` interchange file `2a6d30a7...`, not the Cycle-2 revalidation artifact.** The amendment proposes switching to Cycle-2 provenance-verified RTF revalidation artifacts and quarantining the historical Stage D RTF interchange (`CAMPAIGN_CONFIG_AMENDMENT_V1.json:77-80`). That proposal is **unapproved** (`PROPOSED_REQUIRES_APPROVAL`).

**Observation (positive):** the two interchange files were generated from the installed wheels in `.../stage_d/envs/{nrtf_cleanroom,rtf_frozen}` (`STAGE_D_METHODOLOGY.md:4`; adapters `.../stage_d/adapters/nrtf_encode.py`, `rtf_encode.py`). So "regenerate from wheels" is not hypothetical — the same wheels are present and the historical files record a wheel-derived encoding.

---

## 3. Authority status

- `CAM-RTF-AUTH` = `PROPOSED_REQUIRES_APPROVAL` — "RTF interchange authority not approved" (`RISK_AND_BLOCKER_REGISTER.md:21`).
- `IR-C2-011` = `NOT_VERIFIED` — historical vs regenerated semantic equivalence not verified (`RISK_AND_BLOCKER_REGISTER.md:12`).
- No authority/approval record exists for any exact artifact set (`D_GATE_REQUIREMENT_MATRIX.json`, D-REQ-008 section; `MISSING_EVIDENCE_REGISTER.json` D-REQ-008).

**VERIFIED FACT — authority is absent, artifacts are present.** The package conflated "no authority" with "no artifacts." Only the first is true.

---

## 4. Historical vs regenerated equivalence

The historical files were produced 2026-12-04 (`INTERCHANGE_MANIFEST.json:3`). A fresh run from the same wheels *should* be byte-identical if the adapter, normalization and environment are deterministic — but this is **not verified**:
- NRTF normalization is NFC and roundtrip exact-normalized rate is 1.0 (interchange file top-level fields), which makes reproducibility plausible.
- RTF roundtrip exact-original rate is 0.0 and decode is token-string based (`INTERCHANGE_MANIFEST.json:46`), so "equivalence" must be defined on the token stream, not on raw text.
- The wheels are present, but the venvs are not a frozen image and no lockfile exists (`RUNTIME_FREEZE_RECORD.json:287-296`).

**TECHNICAL CONCLUSION:** semantic equivalence is neither proven nor disproven. It is an open verification task, not a free scope-out.

---

## 5. Is wheels-only defensible?

**TECHNICAL CONCLUSION — wheels-only is defensible only as an explicit design change with disclosed consequences.**
- The controlling campaign names the recorded interchange files as inputs (`CAMPAIGN_CONFIG_V1.json:23-24,32-33`). Using fresh wheel-derived encodings instead supersedes those inputs.
- Consequence 1: D results are **not directly comparable** to the historical Stage D single-run result (`STAGE_D_RESULTS.json`) unless equivalence is shown.
- Consequence 2: `IR-C2-011` is not "resolved" by wheels-only; it is **scoped out**, and the scope-out must say D makes no historical-comparability claim.
- Consequence 3: the authority object changes — the owner would be authorizing a *procedure* (encode with pinned wheels) rather than *files* (pinned hashes). That is acceptable if the procedure pins wheel hashes, adapter versions, normalization, and a re-encoding hash.

The package's claim that wheels-only "eliminates need to resolve IR-C2-011" (`INTERCHANGE_AUTHORITY_DECISION.md:21`) is true only under this explicit scope-out framing, not as a passive clarification.

---

## 6. Proposed options (owner must select)

### Option I1 — Authorize the recorded artifacts (most conservative)
- Use `nrtf_encoded.json` (`c5b197e4...`) and `rtf_encoded.json` (`2a6d30a7...`) exactly as recorded.
- Record `CAM-RTF-AUTH` approval naming both hashes.
- Resolve `IR-C2-011` by verifying that these are the intended historical artifacts (no regeneration claim needed). This is the smallest verification burden.
- **Risk:** the recorded RTF artifact may be exactly the one the amendment wants to quarantine.

### Option I2 — Regenerate from pinned wheels and formally supersede (recommended if the amendment's RTF concern is accepted)
- Re-encode from the A-verified wheels, record new SHA-256, pin wheel hashes + adapter + normalization.
- Record an explicit supersession of the Phase 9 interchange inputs and state D makes no historical-comparability claim.
- `IR-C2-011` is scoped out with consequences, not silently dropped.
- **Cost:** a separately authorized re-encoding step; results not comparable to `STAGE_D_RESULTS.json`.

### Option I3 — Defer
- Leave D-REQ-008/009 open. Keeps D closed.

**Recommendation:** I1 if the owner accepts the recorded artifacts and wants minimal work; I2 if the RTF artifact concern in `CAMPAIGN_CONFIG_AMENDMENT_V1.json:77-80` is accepted. Do not approve a bare "wheels-only" statement without an explicit supersession and scope-out record.

---

## 7. Missing evidence

- No authority/approval record for any artifact set (`CAM-RTF-AUTH`).
- No equivalence verification record (`IR-C2-011`).
- No decision between recorded artifacts and regeneration.
- No explicit supersession/scope-out record with consequences.
- No pinned adapter version/hash in the authority object.

---

## 8. Proposed decision (owner)

**PROPOSED DECISION (ODR-D-007 / ODR-D-008):** Choose I1 or I2. If I1, approve `CAM-RTF-AUTH` naming both recorded hashes and record equivalence/acceptance. If I2, record an explicit supersession of the Phase 9 interchange inputs, a new pinned re-encoding hash, and a scope-out of `IR-C2-011` that states D makes no historical-comparability claim. Either way, record the adapter version/hash in the authority object.

**This document approves nothing and authorizes nothing.**
