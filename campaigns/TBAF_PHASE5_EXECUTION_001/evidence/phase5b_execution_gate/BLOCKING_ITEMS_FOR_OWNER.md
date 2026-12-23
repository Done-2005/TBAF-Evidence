# BLOCKING ITEMS FOR OWNER — Phase 5B

Generated: 2026-12-17

## Hard blockers (must be resolved before any affected experiment begins)

1. **No signed-off Phase 5B owner decision register exists.** The only Phase 5B decision file is `evidence/phase5b_planning/OPEN_OWNER_DECISIONS.md`, which is explicitly BLOCKING/unauthorized.
2. **Primary programming dataset not approved.** No dataset identity/version/snapshot/license/redistribution decision is recorded. No dataset may be downloaded or substituted.
3. **Dataset filtering/split/contamination controls not approved.** No recorded dedup, contamination-exclusion, train/val/test size, or deterministic split rule.
4. **MBPP/GSM8K roles not formally signed off.** Planning recommends MBPP diagnostic-only and GSM8K retained, but no owner-signed record.
5. **Initialization numeric/procedural choices not signed off.** Std/residual scaling/determinism fail-loud vs allowlist not recorded.
6. **RTF BPB policy not signed off.** Mapping spike vs NOT COMPARABLE gate unresolved.
7. **Training/validation protocol not signed off.** Mode, max steps, eval interval, patience, overfit threshold, batch/context unresolved.
8. **Statistical design not signed off.** n/cell (or staged rule), primary endpoint(s), MDE, multiplicity correction unresolved.
9. **Factored ablation scope not signed off.** A0-A2 only vs A3-A6 unresolved.
10. **Compute/storage/checkpoint-retention/publication criteria not signed off.**
11. **Final Phase 5B preregistration not frozen.**

## Safety notes
- Phase 5 remains preserved and untouched.
- This gate package does not create a fake "signed-off" register.
- No GitHub publication was attempted (`gh` CLI not available in environment; publication also blocked by gate/audit).

## Minimal owner action
Fill and sign `evidence/phase5b_execution_gate/OWNER_DECISION_REGISTER.md` (or provide an equivalent signed record in-repo), then instruct to freeze preregistration.
