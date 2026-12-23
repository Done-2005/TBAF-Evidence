# Interchange and Authority Decision — ODR-D-007 and ODR-D-008

**Task:** `PHASE10_OWNER_DECISION_RESOLUTION_001`
**Date:** 2026-12-13
**Decision status:** `ODR-D-007` `PENDING`; `ODR-D-008` `PENDING` — **not approved, not recorded.**
**Execution authorization:** none. `ODR-D-010 = NOT_GRANTED`.
**Register of record:** `phase10/workstream_d_entry_decision_package/OWNER_DECISION_REGISTER.md` (SHA-256 `a209605f…`).
**Preserves unchanged:** `RTF_INTERCHANGE_AUTHORITY_DECISION.json`, `INTERCHANGE_AUTHORITY_RECONCILIATION.md`, `RTF_ARTIFACT_PROVENANCE_RESOLUTION.md`, `CAMPAIGN_CONFIG_V1.json`, the historical interchange, and the Cycle 2 artifacts.

---

## 1. RTF artifact authority and interchange scope — `ODR-D-007`

### 1.1 Current status

`ODR-D-007` (`D-REQ-008`, `CAM-RTF-AUTH`, `IR-C3-009`) is `PENDING`. `IR-C3-009` is `PROPOSED_REQUIRES_APPROVAL`; `CAM-RTF-AUTH` is `PROPOSED_REQUIRES_APPROVAL`. No authoritative RTF artifact is approved, and the base campaign config still points at the quarantined path.

### 1.2 Controlling evidence

| Fact | Value | Source |
|---|---|---|
| Historical interchange | `phase9/stage_d/interchange/rtf_encoded.json`; SHA-256 `2a6d30a7b4bbb5325d93381f90cbb7a6736ef57404b61822341926b2620cf2b1`; 205,213 bytes | file |
| Historical classification | `HISTORICAL_UNPROVENANCED_QUARANTINED`; `provenance_verified: false` | `RTF_INTERCHANGE_AUTHORITY_DECISION.json` |
| Cycle 2 interchange | `.../results/cycle2/rtf_revalidation/rtf_interchange_cycle2.json`; SHA-256 `0c166bd23550038780906a1ba2eb49914f852cd80066c864028bcc7be4252e8b`; 318,986 bytes | file |
| Cycle 2 manifest | SHA-256 `5760623f8933e34799ac7e492be20d1deb5bbae6404446f3dc18a0b29ef92be4`; `provenance.ok: true` | `rtf_revalidation_manifest.json` |
| Cycle 2 wheel | `relational_token_framework` wheel SHA-256 `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64` | manifest; `model_benchmark_config.json` |
| Historical vs Cycle 2 token streams | identical 360/360 documents; 9,646 tokens; 0 mismatches | `rtf_semantic_equivalence_audit.json` |
| Base config reference | cites historical path and hash `2a6d30a7…` | `CAMPAIGN_CONFIG_V1.json` (SHA-256 `9af60711…`) |

### 1.3 Superseded recommendation

The register recommends a **wheels-only D scope**. That is a **design change, not an approved fact**:

- it does not match the campaign design, which names an interchange artifact;
- it would supersede Phase 9 interchange inputs wholesale;
- it would remove historical comparability without an owner record.

Separately, the historical quarantined file must **not** be treated as authorized merely because it is on disk and referenced by the base config.

### 1.4 Technical recommendation

Select **Cycle 2 `0c166bd2…` as the authoritative RTF interchange** for the pilot:

- it is provenance-verified against the pinned wheel via `5760623f…`;
- it is token-identical to the historical file (360/360, 9,646 tokens, 0 mismatches), so this is a **provenance/fairness correction, not a data change**;
- retain `2a6d30a7…` as a preserved, quarantined historical record;
- apply a **new versioned campaign config** that points at the Cycle 2 path/hash (the existing `CAMPAIGN_CONFIG_V1.json` and `CAMPAIGN_CONFIG_AMENDMENT_V1.json` remain unchanged; the correction is additive).

Do **not** assume wheels-only is approved. If the owner prefers wheels-only, it must be recorded explicitly as a design change with the loss of historical comparability stated.

### 1.5 Alternatives and consequences

| Option | What it means | Consequence | Recommended |
|---|---|---|---|
| **I2 — Cycle 2 authoritative** | Provenance-verified artifact; versioned config correction | Removes config defect; no token changes; historical file preserved/quarantined | **Yes** |
| **I1 — Recorded historical** | Authorize `2a6d30a7…` | Authorizes an unprovenanced file; requires explicit risk acceptance | No |
| **I3 — Wheels-only** | Recompute; no interchange input | Design change; supersedes Phase 9 inputs; loses historical comparability; must be recorded | No (only if chosen deliberately) |
| **Defer** | Leave `CAM-RTF-AUTH` open | A1 stays blocked | No |

### 1.6 Exact owner approval required

Record in the register:

- the authoritative RTF artifact/procedure by **exact path and SHA-256** (recommended: Cycle 2 `0c166bd2…`);
- approval of `CAM-RTF-AUTH` for that set (`IR-C3-009` disposition);
- approval (or rejection) of the versioned config correction, with a statement that no token changed;
- if wheels-only is chosen instead, the explicit supersession of Phase 9 interchange inputs and the loss of historical comparability.

---

## 2. Semantic-equivalence disposition (`IR-C2-011`) — `ODR-D-008`

### 2.1 Current status

`ODR-D-008` (`D-REQ-009`, `IR-C2-011`) is `PENDING`. `IR-C2-011` is recorded `NOT_VERIFIED` in `CYCLE4_DEFECT_REGISTER_UPDATE.json`. No disposition is recorded. Changing that status is an **owner act**, not a task act.

### 2.2 Controlling evidence

| Fact | Value | Source |
|---|---|---|
| Audit performed | historical vs Cycle 2: 360/360 text hashes, ids, token counts, decoded token lists equal | `rtf_semantic_equivalence_audit.json` (SHA-256 `bc6b5742…`) |
| Token count | 9,646; 0 mismatches | same |
| Data lineage | training datasets and embedded arrays equal both id streams in every split; `ALL_LINEAGE_OK: true` | `data_lineage.json` (SHA-256 `f11e249e…`) |
| RTF decode behaviour | decode returns **token strings**; raw-text roundtrip is not equivalent | `INTERCHANGE_MANIFEST.json` |
| Register status | `IR-C2-011` `NOT_VERIFIED` | `CYCLE4_DEFECT_REGISTER_UPDATE.json` |

### 2.3 Superseded recommendation

The register recommends a **scope-out because verification was absent**. The read-only audit now exists, so a bare scope-out is no longer the only option. The owner must choose explicitly between **evidence-accepted** and **scope-out**; the package must not silently drop the item or silently change its status.

### 2.4 Technical recommendation

Record `IR-C2-011` as **`EVIDENCE_PROVIDED_OWNER_ACCEPTED` for token-stream identity**, with an explicit scope statement:

- **What is claimed:** the historical and Cycle 2 RTF interchanges encode the same token stream for all 360 documents (9,646 tokens, 0 mismatches); the training data is therefore unchanged if the source is switched.
- **What is not claimed:** raw-text semantic equivalence of RTF **decode** — decode returns token strings, so a raw-text roundtrip claim is not supported.
- **What is not implied:** any new model result or any historical-comparability guarantee beyond token-stream identity.

Alternatively, **scope it out** with the stated consequence that D makes no historical-comparability claim and the audit remains unadopted evidence.

### 2.5 Alternatives and consequences

| Option | What it means | Consequence | Recommended |
|---|---|---|---|
| **E2 — Evidence-accepted (token stream)** | Accept the 360/360 audit with a scope statement | Closes the "missing audit" gap honestly; no raw-text claim | **Yes** |
| **E1 — Scope-out with consequences** | D claims no historical comparability | Keeps the audit as unadopted evidence | No (defensible fallback) |
| **E3 — Require further raw-text audit** | Demand a raw-text reconstruction audit | RTF decode does not reconstruct raw text; the claim may be unattainable | No |

### 2.6 Exact owner approval required

Record the `IR-C2-011` disposition in the register:

- **E2**: `EVIDENCE_PROVIDED_OWNER_ACCEPTED` for token-stream identity, with the exact "not raw text" scope statement; or
- **E1**: explicit scope-out with consequences.

The status change in `CYCLE4_DEFECT_REGISTER_UPDATE.json` is the owner's act, not this task's. This document changes neither the register nor the defect record.

---

## 3. Cross-reference

- `ODR-D-007` and `ODR-D-008` are coupled: selecting Cycle 2 as authoritative while scoping equivalence out is coherent; selecting Cycle 2 while denying token-stream identity is not.
- Both feed `A1-2` and `A1-3` in `A1_READINESS_MATRIX.json` and remain `PARTIAL`.
- Neither decision authorizes execution; `ODR-D-010` stays `NOT_GRANTED`.

This document approves nothing and authorizes nothing.
