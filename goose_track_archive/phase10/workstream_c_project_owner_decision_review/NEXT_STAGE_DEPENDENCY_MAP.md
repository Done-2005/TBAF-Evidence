# Next Stage Dependency Map

Record UTC: 2026-12-11T01:31:55.095885Z

## Dependency order (no execution implied)
1. **CAL-001..CAL-008 protocol-owner decisions** (individually approved/rejected/deferred)
   -> enables approval review of calibration execution spec.
2. **Calibration execution spec approval** (after CAL decisions)
   -> required before any live-calibration authorization.
3. **Runtime freeze decision** (Choice A complete evidence then freeze, or Choice B explicit accepted-risk)
   -> required for credible calibration evidence / prelaunch bindings.
4. **Corpus provenance/legal/freeze-owner decisions** (human/legal owner)
   -> required for legal/use/redistribution clarity and final prelaunch bindings.
5. **Resource/execution budget approval**
   -> required before live-calibration authorization.
6. **Final prelaunch bindings approval** (scope-limited calibration binding acceptable only if explicitly approved)
   -> required before execution authorization.
7. **Separate explicit bounded live-calibration authorization** (specific machine/scope/window/operator/stop authority/evidence destination)
   -> only then may bounded calibration be executed.

## Hard boundaries
- Protocol approval != execution authorization.
- Calibration authorization != QW authorization != OD-05 measurement authorization != benchmark/RUN_002/pilot authorization.
- `PILOT_AUTHORIZATION=NOT_GRANTED`, `RUN_002_AUTHORIZATION=NONE`, Workstream D/E `NOT_STARTED` remain until separately changed by authorized owner.

## If owner defers/rejects
- DEFER: keep blockers open; no execution.
- REJECT any required CAL decision/spec: calibration path blocked until replacement decision is approved.
- No legal clearance: corpus remains legally uncleared; do not redistribute/publish/use beyond approved scope.
