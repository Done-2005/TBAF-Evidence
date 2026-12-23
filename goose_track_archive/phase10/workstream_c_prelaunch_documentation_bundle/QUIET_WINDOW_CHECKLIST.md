# Quiet-Window / Background-Load Checklist (Documentation Only)

Status: TEMPLATE / CHECKLIST ONLY — no measurements captured, no thresholds invented.
Controlling lock: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json`

## Purpose
Define evidence required to close `BLK-QUIET-WINDOW`.

## Background process policy
- [ ] Enumerate allowed/required background processes for execution window.
- [ ] Enumerate prohibited background activities (updates, backups, indexing, heavy sync, unrelated compute).
- [ ] Record user/session isolation steps.

## CPU/memory/system monitoring
- [ ] Capture CPU utilization (overall and per-core as available) before/during/after window.
- [ ] Capture memory pressure/available memory.
- [ ] Capture disk I/O and network activity if relevant to workload.
- [ ] Capture GPU utilization if GPU used.
- [ ] Record monitoring tool names/versions and sampling method.

## Sampling interval
- [ ] Record sampling interval used (value must be evidenced; do not invent here).
- [ ] Record monitoring start/end timestamps (ISO-8601).

## Load thresholds
- [ ] Apply only thresholds already defined by controlling protocol/prelaunch lock.
- [ ] If no numeric threshold is protocol-defined, record observed values and mark threshold as PENDING/NOT DEFINED — do not invent.
- [ ] Any threshold used must cite source.

## Required capture evidence
- [ ] Raw monitoring logs (path + SHA-256).
- [ ] Summary of min/median/max/load distribution.
- [ ] Environment hash ref and execution-target identity.
- [ ] Declaration of quiet-window pass/fail with reasons.

## Exclusion / invalidation criteria
- Background update/scan/backup detected during window.
- Unplanned CPU/memory spike source not attributable to harness.
- Monitoring gap or missing logs.
- Environment drift from captured runtime hashes.
- Threshold breach (where thresholds are defined).

## Default-deny rule
If quiet-window evidence is missing/invalid: **BLK-QUIET-WINDOW remains OPEN** and pilot/RUN_002 authorization MUST NOT be granted.
