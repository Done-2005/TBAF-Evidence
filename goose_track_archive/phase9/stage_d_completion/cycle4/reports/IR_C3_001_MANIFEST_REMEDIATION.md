# IR_C3_001_MANIFEST_REMEDIATION
Generated: 2026-12-04T08:26:36.137327+05:30
Finding: IR-C3-001 (HIGH, PARTIALLY_REMEDIATED in C3 review)

## Investigation
- C3 corrected manifest: `cycle3/manifests/STAGE_D_COMPLETION_EVIDENCE_MANIFEST_CYCLE3_V1.sha256` (generated 2026-12-04T08:14:59.642325+05:30, 107 entries, SHA256 e7c1bb0315a818a1b5fff2745e5e02f066468714b955a9f6c7c742a2ba79e0fe).
- Current tree files excluding C3 manifest self: 127. Missing from C3 corrected manifest: 20.
- All 20 missing files were created after the C3 corrected manifest generation timestamp or are Cycle 4 artifacts; they fall within declared stage_d_completion scope. No file should be silently omitted.

## Missing files
| Path | Bytes | Mtime local | In scope |
|---|---:|---|---|
| cycle3/campaign_design/CAMPAIGN_CONFIG_V1.json | 5748 | 2026-12-04T08:16:05.626509+05:30 | True |
| cycle3/campaign_design/CAMPAIGN_DESIGN_MANIFEST.sha256 | 968 | 2026-12-04T08:19:24.769380+05:30 | True |
| cycle3/campaign_design/CAMPAIGN_GO_NO_GO_CHECKLIST_V1.md | 1707 | 2026-12-04T08:17:28.007668+05:30 | True |
| cycle3/campaign_design/CAMPAIGN_PROTOCOL_V1.md | 4427 | 2026-12-04T08:17:27.991540+05:30 | True |
| cycle3/campaign_design/DATASET_LEAKAGE_CONTROL_V1.md | 1813 | 2026-12-04T08:17:27.996109+05:30 | True |
| cycle3/campaign_design/EXPERIMENT_REGISTRY_TEMPLATE.json | 1365 | 2026-12-04T08:16:05.626509+05:30 | True |
| cycle3/campaign_design/FAILURE_STOP_EXCLUSION_POLICY_V1.md | 1609 | 2026-12-04T08:17:28.007668+05:30 | True |
| cycle3/campaign_design/GOOSE_TELEMETRY_REQUIREMENTS_V1.md | 1867 | 2026-12-04T08:17:28.003231+05:30 | True |
| cycle3/campaign_design/SEED_REGISTRY_V1.json | 1979 | 2026-12-04T08:16:05.626509+05:30 | True |
| cycle3/campaign_design/STATISTICAL_ANALYSIS_PLAN_V1.md | 2380 | 2026-12-04T08:17:27.995070+05:30 | True |
| cycle3/campaign_design/TOKENIZER_COMPARABILITY_POLICY_V1.md | 2126 | 2026-12-04T08:17:28.001005+05:30 | True |
| cycle3/machine/protected_hashes_cycle3_post.json | 2045 | 2026-12-04T08:19:25.019632+05:30 | True |
| cycle3/manifests/CYCLE3_EVIDENCE_MANIFEST.sha256 | 2363 | 2026-12-04T08:19:25.487594+05:30 | True |
| cycle3/reports/CYCLE3_DEFECT_REGISTER_UPDATE.json | 7553 | 2026-12-04T08:19:25.005101+05:30 | True |
| cycle3/reports/CYCLE3_REMEDIATION_COMPLETION_REPORT.md | 5428 | 2026-12-04T08:19:25.095598+05:30 | True |
| cycle3/reports/CYCLE3_STATIC_VALIDATION.json | 3260 | 2026-12-04T08:19:25.005101+05:30 | True |
| cycle3/reports/IR_C2_001_INTEGRITY_REMEDIATION_REPORT.json | 3129 | 2026-12-04T08:14:59.733566+05:30 | True |
| cycle3/reports/IR_C2_001_INTEGRITY_REMEDIATION_REPORT.md | 2086 | 2026-12-04T08:14:59.733566+05:30 | True |
| cycle3/reports/SUITE2_MEASUREMENT_REMEDIATION_PLAN_V1.md | 4855 | 2026-12-04T08:17:57.431486+05:30 | True |
| cycle4/machine/protected_hashes_cycle4_pre.json | 2044 | 2026-12-04T08:25:54.960111+05:30 | True |

## Snapshot boundary (CYCLE4_MANIFEST_POLICY_V1)
- Scope: all regular files under `stage_d_completion` recursively.
- Self-exclusion: `cycle4/manifests/STAGE_D_COMPLETION_EVIDENCE_MANIFEST_CYCLE4_V1.sha256` only (explicit).
- POSIX relative paths, lexicographic sort, SHA-256 raw bytes, LF+final LF.
- Missing/duplicate/symlink ambiguity: ERROR. No silent omission.
- Historical C2/C3 manifests preserved unchanged.

## Disposition
Cycle 4 manifest will include all in-scope files at generation time, including the 20 identified omissions and new Cycle 4 artifacts, excluding only itself.

## C4 Manifest Result
- Path: `cycle4/manifests/STAGE_D_COMPLETION_EVIDENCE_MANIFEST_CYCLE4_V1.sha256`
- SHA-256: `ac34a7f7c9091254cc903bb35f805576b464e75c4257050a9d6705e68e520243`
- Entries: 130
- Self-excluded: true
- Verification: all hashes match; entry count matches independent inventory (130 expected, 130 included).
- Prior C3 omissions now included: 23 files.

## Prior C3 omissions included
- `cycle3/campaign_design/CAMPAIGN_CONFIG_V1.json`
- `cycle3/campaign_design/CAMPAIGN_DESIGN_MANIFEST.sha256`
- `cycle3/campaign_design/CAMPAIGN_GO_NO_GO_CHECKLIST_V1.md`
- `cycle3/campaign_design/CAMPAIGN_PROTOCOL_V1.md`
- `cycle3/campaign_design/DATASET_LEAKAGE_CONTROL_V1.md`
- `cycle3/campaign_design/EXPERIMENT_REGISTRY_TEMPLATE.json`
- `cycle3/campaign_design/FAILURE_STOP_EXCLUSION_POLICY_V1.md`
- `cycle3/campaign_design/GOOSE_TELEMETRY_REQUIREMENTS_V1.md`
- `cycle3/campaign_design/SEED_REGISTRY_V1.json`
- `cycle3/campaign_design/STATISTICAL_ANALYSIS_PLAN_V1.md`
- `cycle3/campaign_design/TOKENIZER_COMPARABILITY_POLICY_V1.md`
- `cycle3/machine/protected_hashes_cycle3_post.json`
- `cycle3/manifests/CYCLE3_EVIDENCE_MANIFEST.sha256`
- `cycle3/reports/CYCLE3_DEFECT_REGISTER_UPDATE.json`
- `cycle3/reports/CYCLE3_REMEDIATION_COMPLETION_REPORT.md`
- `cycle3/reports/CYCLE3_STATIC_VALIDATION.json`
- `cycle3/reports/IR_C2_001_INTEGRITY_REMEDIATION_REPORT.json`
- `cycle3/reports/IR_C2_001_INTEGRITY_REMEDIATION_REPORT.md`
- `cycle3/reports/SUITE2_MEASUREMENT_REMEDIATION_PLAN_V1.md`
- `cycle4/machine/protected_hashes_cycle4_pre.json`
- `cycle4/manifests/STAGE_D_COMPLETION_EVIDENCE_MANIFEST_CYCLE4_V1.sha256`
- `cycle4/reports/IR_C3_001_MANIFEST_REMEDIATION.json`
- `cycle4/reports/IR_C3_001_MANIFEST_REMEDIATION.md`
