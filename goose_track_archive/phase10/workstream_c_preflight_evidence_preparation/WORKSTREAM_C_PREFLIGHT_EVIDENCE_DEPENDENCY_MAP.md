# Workstream C Preflight Evidence Dependency Map

Controlling lock: C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK (NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json, SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5)
Assessment: NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_prelaunch_readiness_assessment/
Inventory: NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_read_only_prelaunch_inventory/

## Stages (must remain separate)
1. Documentation prepared (this task).
2. Read-only evidence captured.
3. Preflight measurements performed under applicable authorization.
4. Evidence frozen and independently reviewed.
5. Pilot authorization requested and separately granted.
6. Pilot executed only after authorization.
7. Pilot variance/budget record populated from actual evidence.
8. RUN_002-specific evidence completed and independently reviewed.
9. RUN_002 separately authorized.
10. RUN_002 executed only after authorization.

## Blocker map (summary)
- BLK-CORPUS-LICENSE-MANIFEST: inventory + provenance review record + freeze procedure; needs human/legal/protocol-owner review, freeze, independent review.
- BLK-RUNTIME-HASHES: identity + schema/procedure; needs local capture on target, package/lock evidence, freeze approval.
- BLK-INSTRUMENTATION-CAL: protocol/schema; needs authorized measurement, raw evidence, independent review.
- BLK-QUIET-WINDOW: protocol/schema; needs authorized monitoring capture, raw evidence, independent review.
- BLK-OD05: derivation/binding schema/procedure; needs authorized preflight characterization, derivation, approval/freeze.
- BLK-SCHEMA-HARDENING-R39-IR-002: decision memo; needs protocol-owner decision; Route A also needs implementation/tests/independent review.
- BLK-PILOT-BUDGET: schema exists; needs authorized pilot measurement then populated record.
- BLK-PILOT-AUTH / BLK-RUN002-AUTH: separate explicit authorizations; no merge.

No stage implies authorization.
