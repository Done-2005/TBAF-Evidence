# OD-05 Numeric Derivation & Binding Procedure (Preparation Only)

Status: PROCEDURE DRAFT — NOT EXECUTED. No numeric values derived. No measurements.
Controlling lock: C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK (NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json, SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5)
Existing template: NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_prelaunch_documentation_bundle/OD05_NUMERIC_CEILING_TEMPLATE.json

## Fields (all UNSET)
| Field | Controls | Required preflight observations | Derivation method | Evidence required | Validation |
|---|---|---|---|---|---|
| `probe_interval_n` (integer >=1, measured_units) | Interval between steady-state warm drift probes | Target-machine timing characterization under authorized preflight; probe overhead observations | Derive from authorized preflight characterization; document sampling rationale. No historical guess. | Preflight observation logs, environment freeze ref, derivation worksheet, approver | integer >=1; rationale documented; frozen before pre_launch gate |
| `r_max` (integer >=1, consecutive_steady_state_probe_passes) | Consecutive passing probes required for steady-state acceptance | Stability/pass variability observations from authorized preflight | Derive from authorized preflight characterization; document consecutive-pass criterion. | Preflight logs, derivation worksheet, approver | integer >=1; rationale documented; frozen before pre_launch gate |
| `wall_time_cap_s` (number >0, seconds) | Maximum wall time cap for bounded run/probe window | Authorized preflight runtime envelope observations on target machine; budget/safety constraints | Derive from preflight runtime envelope + safety budget; document termination rationale. | Preflight logs, budget ref, derivation worksheet, approver | finite >0; rationale documented; frozen before pre_launch gate |

## Approval/freeze
- Values remain UNSET until supported by authorized preflight evidence and approved by protocol owner.
- Freeze record must include approver, date, evidence refs, runtime freeze ref, and controlling lock hash.
- Any post-observation/result change is forbidden; new versioned artifact required.

## Insufficient/contradictory evidence
If evidence missing/contradictory/derived from wrong machine or post-result data: keep UNSET, mark BLOCKED, do not authorize pilot/RUN_002.
