# IR-C2-001 Integrity Remediation Report
Generated: 2026-12-04T08:14:59.642325+05:30
Status: REMEDIATED_IN_CYCLE3 (new corrected manifest created; historical manifests preserved)

## Finding
IR-C2-001 (HIGH, CONFIRMED): stale hash for `manifests/stage_d_completion_manifest.sha256` in `reports/UPDATED_EVIDENCE_MANIFEST.sha256`.

## Historical evidence (preserved, not overwritten)
- `reports/UPDATED_EVIDENCE_MANIFEST.sha256`: actual SHA256 `bc0a83e882ce77d20373f6ed6a9f97d1e6d7d794f3932562387a88b6e4454641`, 96 lines, LF, 10153 bytes, self excluded.
- `manifests/stage_d_completion_manifest.sha256`: actual SHA256 `bc0a83e882ce77d20373f6ed6a9f97d1e6d7d794f3932562387a88b6e4454641`, identical content.
- Recorded hash for sibling inside manifest: `71881a5e3f5be2d66f17969cd3c4906e917040182ecc3514f422dd914e266ca6` (stale).

## Root cause
Circular/sibling manifest ordering defect: sibling manifest hash was recorded before the sibling file reached its final identical content (or the sibling was copied after manifest finalization). The manifest lacked an explicit self/sibling inclusion-exclusion policy, allowing internal inconsistency.

## Deterministic policy (CYCLE3_MANIFEST_POLICY_V1)
- Relative POSIX paths from `stage_d_completion` root; no leading `./`; no backslashes.
- Lexicographic ascending sort by normalized path.
- SHA-256 over raw bytes; format `<sha256>  <path>`.
- LF line endings; final trailing LF.
- Missing files / duplicate normalized paths / symlink ambiguity: ERROR, no silent omission.
- Self-inclusion: EXCLUDED by explicit rule; excluded paths recorded. Sibling manifests included as regular files.
- Historical manifests never overwritten.

## Corrected manifest
- Path: `cycle3/manifests/STAGE_D_COMPLETION_EVIDENCE_MANIFEST_CYCLE3_V1.sha256`
- SHA256: `e7c1bb0315a818a1b5fff2745e5e02f066468714b955a9f6c7c742a2ba79e0fe`
- File count: 107
- Excluded: ['cycle3/manifests/STAGE_D_COMPLETION_EVIDENCE_MANIFEST_CYCLE3_V1.sha256']
- Verification: all hashes recalculated = True; errors = []

## Protected files
No protected file changed by this remediation.
