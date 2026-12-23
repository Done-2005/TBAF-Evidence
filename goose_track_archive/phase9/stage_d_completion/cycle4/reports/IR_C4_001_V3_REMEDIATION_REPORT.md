# IR_C4_001_V3_REMEDIATION_REPORT

Generated: 2026-12-04T09:35:41.590145+05:30
Status: **IR_C4_001_REMEDIATED_PENDING_INDEPENDENT_REVIEW**

## Scope
Bounded evidence-integrity remediation only. No training, benchmarks, installs, rebuilds, publishes, git operations, source/spec changes, or protected-artifact changes.

## Preserved historical manifests
- V1: `cycle4/manifests/STAGE_D_COMPLETION_EVIDENCE_MANIFEST_CYCLE4_V1.sha256` (SHA-256 `ac34a7f7c9091254cc903bb35f805576b464e75c4257050a9d6705e68e520243`, 130 entries) ? preserved unchanged; known post-generation two-file hash mismatch remains documented.
- V2: `cycle4/manifests/STAGE_D_COMPLETION_EVIDENCE_MANIFEST_CYCLE4_V2.sha256` (SHA-256 `679ba085f8748e622110d788b7753417c6933ea88a69d4564b4f89e9481b72ea`, 149 entries) ? preserved unchanged; internally valid, scope-incomplete.

## V3 manifest
- Path: `cycle4/manifests/STAGE_D_COMPLETION_EVIDENCE_MANIFEST_CYCLE4_V3.sha256`
- SHA-256: `bfeac418e6c10bb130c922ac47c021a7d808586dfb0c8f99f8c670286deac340`
- Entries: 168
- Snapshot boundary: all regular files under `stage_d_completion` recursively at V3 generation time; explicit self-exclusion only.
- Format: SHA-256 raw bytes, POSIX relative paths, lexicographic order, lowercase hex, LF + final LF, no duplicates/missing/symlink ambiguity, no silent omissions.

## Independent inventory/verification (static, in-task)
- Inventory count matches: 168
- All listed hashes match: true
- Three IR-C4-001 omissions included: true
- No additional in-scope omissions remain at V3 generation: true
- V1/V2 hashes unchanged: true
- Protected hashes unchanged (spot-check): true

## Defect status
IR-C4-001 is **REMEDIATED_PENDING_INDEPENDENT_REVIEW**. Closure requires fresh independent review verifying V3; self-verification is not closure.

## Remaining limitations
- V3 is a point-in-time snapshot; files created after V3 require a new versioned manifest.
- Campaign readiness blockers remain unresolved; 5-seed Goose campaign remains **NOT_AUTHORIZED**.
