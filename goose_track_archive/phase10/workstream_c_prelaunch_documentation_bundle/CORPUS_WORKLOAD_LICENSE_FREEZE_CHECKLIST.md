# Corpus / Workload / License / Manifest Freeze Checklist (Documentation Only)

Status: TEMPLATE / CHECKLIST ONLY — no datasets downloaded/modified.
Controlling lock: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json`

## Purpose
Define evidence required to close `BLK-CORPUS-LICENSE-MANIFEST`.

## Corpus identity and provenance
- [ ] Corpus name, version, source/owner, acquisition path/URL (if public) or internal provenance record.
- [ ] Acquisition date and accessor.
- [ ] Inclusion/exclusion criteria and preprocessing steps (if any).

## Workload identity
- [ ] Workload name/ID, split/selection rules, input format, size/count summary.
- [ ] Mapping from corpus to workload inputs.

## Input manifests
- [ ] File-level manifest with relative path, byte size, SHA-256 for every input file.
- [ ] Aggregate manifest hash and manifest version.
- [ ] Deterministic ordering rule.

## SHA-256 requirements
- [ ] Raw-byte SHA-256 for each input artifact.
- [ ] Manifest is versioned and immutable once frozen.
- [ ] Any content change => new manifest version; old version retained.

## License and redistribution review
- [ ] License type/terms for each corpus/source.
- [ ] Redistribution/derivative-use constraints recorded.
- [ ] Attribution/notice requirements recorded.
- [ ] Approval/decision record for use in this project context.
- [ ] If license unknown/unclear: mark BLOCKED (do not assume).

## Dataset completeness
- [ ] Expected file count/size/counts verified against manifest.
- [ ] Missing/corrupt files recorded as failure.
- [ ] Encoding/format validation status.

## Frozen-version identification
- [ ] Frozen version ID, freeze date, freeze owner.
- [ ] Immutable storage/location reference.
- [ ] Change-control owner.

## Immutability and change-control
- [ ] No post-freeze modification.
- [ ] Any replacement requires new versioned manifest + review.

## Default-deny rule
If corpus/workload/license/manifest freeze evidence is missing or license is unresolved: **BLK-CORPUS-LICENSE-MANIFEST remains OPEN** and pilot/RUN_002 authorization MUST NOT be granted.
