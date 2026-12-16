# HISTORICAL_PRESERVATION_REPORT

Date (UTC): 2026-12-15
Scope: Read-only verification of historical evidence preservation after B4H-01 resolution and Phase 4H campaign execution.

## Preserved packages (manifests verified)
| Package | Manifest | Status |
|---|---|---:|
| `TBAF_PHASE4G_PREREGISTRATION_LOCK_001` | 5/5 BAD=0 | Preserved, unchanged |
| `TBAF_B4H01_RTF_VOCABULARY_FORENSICS_001` | 9/9 BAD=0 | Preserved, unchanged |
| `TBAF_PHASE4I_FIT_PROTOCOL_ALIGNMENT_001` | 7/7 BAD=0 | Preserved, unchanged |
| `TBAF_PHASE4H_CAMPAIGN_EXECUTION_001` | 52/52 BAD=0 | Preserved; contains blocked-preflight artifacts plus campaign execution evidence |

## Specific preservation checks
- Original Phase 4H blocked preflight remains present: `PREFLIGHT_CHECKS.json`, `PREFLIGHT_TOKENIZER_SMOKE.json` (blocking evidence) exist in Phase 4H.
- B4H-01 forensic investigation remains preserved: full package with manifest verified.
- Phase 4I correction package remains preserved: aligned runner/preflight/report/manifest verified.
- Preregistration lock remains unchanged: `TBAF-PREREG-LOCK-001`, lock SHA-256 and manifest verified (5/5).
- Original tokenizer wheels/artifacts unchanged (hash-verified against identity): `rtf_published` `143e77ba...`, `aww_candidate` `4195c868...`, BPE source `f454c166...`, char source `2bbca865...` (also `rtf_candidate` `e1ffdb9b...` unchanged).
- Original datasets/windows/model config unchanged: train/val/test/window hashes match locked values; config SHA-256 `1c1c2308...`.
- No historical failure records deleted/overwritten: B4H-01 blocker evidence remains; Phase 4H blocker status updated to reflect cleared+executed state while preserving smoke/preflight artifacts.

## Note (traceability)
Phase 4H directory now contains both pre-alignment blocked-preflight artifacts and post-alignment execution artifacts. This is traceable because `EXECUTION_START.json` records the aligned runner and `PREFLIGHT_TOKENIZER_SMOKE.json` retains the original B4H-01 block evidence. See finding F-002.
