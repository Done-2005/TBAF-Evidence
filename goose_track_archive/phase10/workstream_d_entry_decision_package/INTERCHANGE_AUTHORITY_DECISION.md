# RTF Interchange Authority Decision (D-REQ-008)

**Date:** 2026-12-12
**Status:** PROPOSAL FOR OWNER APPROVAL — NOT APPROVED

## Evidence

- A-verified tokenizer artifacts (exact set): 
  - RTF: `RTF_NRTF_PHASE7_RTF_IMPLEMENTATION_001/dist_phase8/relational_token_framework-0.2.2rc1-py3-none-any.whl`, SHA-256 `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64` (Workstream A)
  - NRTF: `NRTF_AWW_CLEANROOM_IMPLEMENTATION_001/dist/nrtf_aww_cleanroom_prototype-0.1.0-py3-none-any.whl`, SHA-256 `ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17` (Workstream A)
- D protocol states "Tokenizer package/encoding pipeline only (RTF vs NRTF)" as factor under test.
- Risk register: CAM-RTF-AUTH = PROPOSED_REQUIRES_APPROVAL ("RTF interchange authority not approved"). IR-C2-011 semantic equivalence historical vs regenerated interchange NOT_VERIFIED.
- No separate "RTF interchange artifact set" (beyond these packages) identified in phase10 D planning.

## Options

### Option A (recommended): Wheels-only D scope
- Exact artifact set for D = the two A-verified wheels above only.
- No separate RTF interchange artifact set used/claimed.
- Interchange authority for other artifacts: NOT GRANTED / OUT OF SCOPE.
- Eliminates need to resolve IR-C2-011 for D entry.

### Option B: Include interchange artifacts
- Owner names exact interchange artifact paths + SHA-256 hashes.
- Owner grants explicit authority for that exact set.
- Requires IR-C2-011 resolution or explicit risk acceptance before D.

## Recommendation

Option A. It matches D protocol ("tokenizer package/encoding pipeline only") and uses already-verified artifacts.

## Owner decision required

- [ ] Approve Option A (wheels-only exact set)
- [ ] Approve Option B (specify artifacts + hashes + authority)
