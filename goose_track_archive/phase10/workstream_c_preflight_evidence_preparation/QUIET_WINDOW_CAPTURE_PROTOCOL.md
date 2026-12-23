# Quiet-Window / Background-Load Capture Protocol (Preparation Only)

Status: PROCEDURE DRAFT — NOT EXECUTED. No monitoring started. No measurements.
Controlling lock: C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK (NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json, SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5)
Harness inspection: NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_read_only_prelaunch_inventory/HARNESS_CAPTURE_POINT_INVENTORY.json

## Existing logic vs missing live capture
- Existing (code): `run002_drift.py` evaluates supplied samples (`scheduled_t_s`, `actual_t_s`, `normalized_cpu_pct`, `missing`) for sustained breach and classifies breach sequences. Defaults in code (`max_tick_delta_s=0.1`, `required_consecutive=5`) are implementation defaults — **NOT approved prelaunch bindings**.
- Missing: live CPU/memory/GPU/IO sampler, monitoring log writer, background-process policy enforcement, quiet-window evidence artifact generator.

## Required observations (when authorized)
| Observation | Source/tool | Sampling interval | Threshold source |
|---|---|---|---|
| CPU utilization (normalized) | UNDEFINED_REQUIRES_PROTOCOL_OWNER_APPROVAL | UNDEFINED_REQUIRES_PROTOCOL_OWNER_APPROVAL | Only if explicitly defined by controlling protocol; else UNDEFINED |
| Memory pressure/available | UNDEFINED | UNDEFINED | UNDEFINED |
| GPU utilization (if used) | UNDEFINED | UNDEFINED | UNDEFINED |
| Disk/IO activity | UNDEFINED | UNDEFINED | UNDEFINED |
| Process list/background tasks | UNDEFINED | UNDEFINED | Policy-based |

## Procedure
1. Define/freeze monitoring tool and sampling interval with authoritative source (protocol-owner approval required where undefined).
2. Capture pre-window baseline and during-window observations; retain raw logs with SHA-256.
3. Record missing samples/timing gaps; apply missing-sample handling rules (if undefined, mark UNDEFINED_REQUIRES_PROTOCOL_OWNER_APPROVAL).
4. Link to runtime freeze record and execution target.
5. Evaluate pass/fail only against protocol-approved thresholds/bindings.

## Default-deny
No quiet-window evidence => BLK-QUIET-WINDOW OPEN; pilot/RUN_002 authorization MUST NOT be granted.
