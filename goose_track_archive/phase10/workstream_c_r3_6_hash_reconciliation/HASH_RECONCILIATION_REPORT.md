# C-R3.6-IR Hash Discrepancy Reconciliation (Read-Only Audit)

- Date: 2026-12-08T00:00:00+05:30
- Scope: read-only hash/provenance audit only. No files modified.
- Target: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_6_independent_review/` and referenced C-R3.6 files.

## 1) Actual raw-byte hashes (computed now)

| File | SHA-256 (raw bytes) | Bytes | Pair A | Pair B |
|---|---|---:|:---:|:---:|
| `workstream_c_r3_6/C_R3_6_MANIFEST.sha256` | `c324c9ec1a4cdb6fa79dccdf6ab55de26e1e97955f5ca8c4432f657fd8100783` | 1105 | no | **yes** |
| `workstream_c_r3_6/_SOURCE_REFS.json` | `b1c4b296de8311c3deb436deb2b09f2dfb3e8aa50ec9746bdb9ac064cf019a62` | 7898 | no | **yes** |

## 2) On-disk IR artifact consistency

- `IR MANIFEST_VERIFICATION.json` records manifest sha256 = `c324c9ec1a4cdb6fa79dccdf6ab55de26e1e97955f5ca8c4432f657fd8100783` (**Pair B**).
- `IR SOURCE_TRACEABILITY_ASSESSMENT.json` records source_refs sha256 = `b1c4b296de8311c3deb436deb2b09f2dfb3e8aa50ec9746bdb9ac064cf019a62` (**Pair B**).
- `IR INDEPENDENT_REVIEW_REPORT.md` contains Pair B hashes and does **not** contain Pair A hashes.
- `IR REVIEW_MANIFEST.sha256` reverified: 12 entries, all raw-byte hashes match, self-excluding, no missing/extra.

## 3) Repo-wide trace

- Pair A manifest hash (`7c0f5d2c...`): found in **0** repository files.
- Pair A source_refs hash (`0b1b4f5a...`): found in **0** repository files.
- Pair B manifest hash (`c324c9ec...`): found in IR report + IR MANIFEST_VERIFICATION.json.
- Pair B source_refs hash (`b1c4b296...`): found in C-R3.6 manifest + IR report + IR MANIFEST_VERIFICATION.json + IR SOURCE_TRACEABILITY_ASSESSMENT.json.

## 4) Determination

**HASH_RECONCILIATION_REPORTING_ERROR**

Pair B is the only hash pair supported by actual raw bytes and all on-disk C-R3.6 independent-review artifacts. Pair A is not supported by any repository evidence and appears only in the supplied chat/report text. No evidence of multiple review runs, alternate copies, or changed C-R3.6 files was found within the repository. The inconsistency is attributable to reporting/transcription error in the supplied report text.

## 5) Boundaries

- Existing independent verdict unchanged: `C_R3_6_ACCEPTED_WITH_CONDITIONS`.
- No protocol approval or execution authorization granted.
- `PILOT_AUTHORIZATION = NOT_GRANTED`
- `RUN_002_AUTHORIZATION = NONE`
