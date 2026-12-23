# Instrumentation Calibration Protocol (Preparation Only)

Status: PROCEDURE DRAFT — NOT EXECUTED. No calibration performed. No harness changes.
Controlling lock: C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK (NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json, SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5)
Harness inspection: NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_read_only_prelaunch_inventory/HARNESS_CAPTURE_POINT_INVENTORY.json

## Known gap
Prior read-only inspection found no calibration routine, no calibration artifact schema/output, and no acceptance thresholds in run_002_impl code.

## Components (from source inspection; confirm before use)
| Component | Measured quantity | Source reference | Calibration status |
|---|---|---|---|
| Wall-clock / monotonic timer | elapsed time / scheduling ticks | run002_drift.py expects scheduled_t_s/actual_t_s (evaluation only; no capture impl) | UNCALIBRATED |
| CPU utilization sampler | normalized_cpu_pct samples | run002_drift.py expects normalized_cpu_pct (evaluation only; no sampler) | UNCALIBRATED |
| Throughput counters | chars/bytes/docs/tokens counts | run002 analysis/report paths (no calibration evidence) | UNCALIBRATED |
| Memory/GPU/IO monitors (if used) | resource usage | No implementation found in run_002_impl | UNDEFINED/MISSING |

## Procedure (only after authorization)
1. Identify exact instrumentation implementation and version/hash used for execution target.
2. For each component, define reference/comparison method using authoritative technical evidence.
3. Define acceptance criteria and tolerances **only** from controlling protocol or protocol-owner-approved technical evidence. Where undefined: `UNDEFINED_REQUIRES_PROTOCOL_OWNER_APPROVAL`.
4. Perform calibration runs; record raw evidence, calculated outputs, environment linkage (runtime freeze record hash).
5. Record uncertainty/limitations and invalidation triggers.
6. Independent review of calibration evidence before pilot/RUN_002 authorization.

## Rules
- Do not invent tolerances/thresholds/sample counts/acceptance criteria.
- No calibration claim without raw evidence + environment linkage.
- Any env/harness/config change invalidates calibration.
