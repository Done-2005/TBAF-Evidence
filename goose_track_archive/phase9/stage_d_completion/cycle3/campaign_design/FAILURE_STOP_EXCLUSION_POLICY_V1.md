# FAILURE_STOP_EXCLUSION_POLICY_V1
Generated: 2026-12-04T08:17:27.989574+05:30
Status: DESIGN_ONLY_NOT_AUTHORIZED

## 1. Immediate BLOCKED stop
- Protected-hash mismatch (pre or post).
- Provenance preflight failure (wrong wheel/module/site-packages/dist identity).
- Evidence of tokenizer package/source mutation.
- Unauthorized data/corpus/split change.
- Any action violating execution boundary.

## 2. Run failure classification
- **Infra failure**: environment/tool crash unrelated to model metric; may be rerun only with identical frozen config and new run record marked `rerun_of`.
- **Training failure**: NaN/divergence/nonzero exit/fail_steps/checkpoint corruption; record as failed run, do not silently drop.
- **Telemetry failure**: missing required telemetry; run marked incomplete; not counted as successful independent run.
- **Comparability failure**: budget/split/provenance mismatch; invalid for comparative claim.

## 3. Exclusion rules
- No silent exclusion. Every run appears in registry.
- Excluded run must have: reason, evidence, approving reviewer, impact on n and statistics.
- Complete-case analysis only if predeclared; report excluded n.

## 4. Reruns
- Reruns are not independent additional seeds unless pre-registered. Max reruns per cell: UNRESOLVED (propose 1, requires approval).
- Original failed run retained.

## 5. Stop conditions for campaign
- >=1 tokenizer pipeline cannot produce valid provenance-verified run.
- >20% runs invalid in any required cell (threshold proposal; requires approval).
- Any unresolved comparability/provenance blocker discovered mid-campaign.
