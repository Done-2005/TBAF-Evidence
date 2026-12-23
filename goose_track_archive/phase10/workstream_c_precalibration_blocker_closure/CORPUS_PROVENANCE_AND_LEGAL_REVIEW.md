# Corpus Provenance and Legal Review (Documentary)

Record UTC: 2026-12-11T01:27:58.303703Z
Scope: read-only inspection of existing corpus manifest/provenance/identity records. No corpus modification/regeneration. No legal clearance claimed.

## Baseline evidence (verified)
- Calibration decision package manifest: `e2fc7465db7eb4ddc69766e99aa9e93c590aad479ab47c727b6fe4ddef9805be`.
- Runtime/corpus evidence closure manifest: `ce2c86dd2b3f439d6c717e1f1828826804593ddd8201494d20424adda1abe3b5` (verified, 0 mismatches).
- Source corpus: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d/datasets/corpus.json` SHA-256 `869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc` (39462 bytes) - verified in prior closure.
- Corpus manifest: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c/CORPUS_MANIFEST.json` SHA-256 `0db0bef304ff193f14ff592d1646cc0e028ad36a722cbd4e5a36e5b552a3cea0` (19978 bytes), sidecar matches.
- Stage D manifest SHA-256: `6c2dabb782d8b8d0f51349040dd5ea4e51adac96ed71a2753fae513c8ff552e8`.

## Reconciled inventory / identity

| Item | Evidence | Status |
|---|---|---|
| Corpus file identity | `corpus.json` present; raw-byte SHA-256 matches declared/stage_d manifest (`869cb633...`) | VERIFIED |
| Corpus manifest identity | `CORPUS_MANIFEST.json` present; SHA-256 `0db0bef3...`; sidecar matches | VERIFIED |
| Workload identity | 18/18 declared workload files present; declared hashes match (per CORPUS_PROVENANCE_LICENSE_REVIEW_RECORD / prelaunch inventory) | VERIFIED |
| Builder identity | `tools/build_workloads.py` SHA-256 `0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a` recorded | VERIFIED |
| Generation method | Manifest declares `locally generated deterministic synthetic research corpus; no external source`; stage_d generator `manual_deterministic_authoring`; builder is deterministic workload builder | DECLARED/VERIFIED_TECHNICALLY |
| External vs synthetic content | Declared synthetic/local/no external source. No external source evidence found by prior read-only review. | DECLARED (not legally adjudicated) |
| Source provenance | Self-declared local authorship/origin in manifests; technical traceability exists (hashes/builder/manifests) | TECHNICALLY TRACEABLE / LEGALLY UNAPPROVED |
| License/permission/redistribution evidence | No license file, no permission record, no redistribution review artifact found | MISSING |
| Intended research/publication use | Manifest note: "NOT representative natural-language benchmark. Created for controlled tokenizer/model pipeline comparison." Intended broader research/publication use not formally approved. | PENDING HUMAN DECISION |
| Corpus freeze/change-control ownership | Hash manifests/sidecar present; no frozen-version approval record, no change-control owner assignment, no write-protection evidence | MISSING |

## Legal/approval assessment (no clearance claimed)

**NOT CLEARED.** Although the corpus is self-declared as locally generated deterministic synthetic with no external source, this does **not** constitute legal clearance, license grant, permission-to-use approval, or redistribution/publication approval. Human/legal review is required.

## Pending review-ready decision record

| Decision | Required owner | Required evidence/decision | Current state | Closure condition |
|---|---|---|---|---|
| Provenance/authorship review | Project owner / legal reviewer | Confirm who authored/generated corpus and whether any third-party material is included | PENDING | Signed/recorded review stating provenance accepted or issues found |
| License determination | Project owner / legal reviewer | Choose/record license or internal-use-only determination | PENDING | Written license/permission determination record |
| Permission to use for intended benchmark/research purpose | Project owner | Explicit approval for intended use scope | PENDING | Recorded approval |
| Redistribution/publication decision | Legal/owner | Determine whether corpus/workloads may be redistributed/published | PENDING | Recorded decision (allow/deny/conditions) |
| Freeze/change-control ownership | Project owner | Assign owner and freeze/version rule | PENDING | Frozen-version approval + change-control owner record |

## Disposition
`TECHNICAL_IDENTITY_VERIFIED_LEGAL_CLEARANCE_PENDING` (unchanged from runtime/corpus closure record).
