# Runtime Freeze Procedure (Preparation Only)

Status: PROCEDURE DRAFT — NOT EXECUTED. No environment changes. No fake lockfile.
Controlling lock: C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK (NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json, SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5)
Prior inventory: NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_read_only_prelaunch_inventory/RUNTIME_IDENTITY_INVENTORY.json

## Known current gaps (from read-only inventory)
- No dependency lockfile found in repo.
- No frozen full package/environment hash artifact.
- No immutable environment image hash.
- No CPU microcode/BIOS/firmware/power-plan capture.
- No execution-target freeze record.

## Minimum evidence to establish execution target (before any authorized measurement)
1. Machine identity: hostname/machine ID, OS caption/version/build/arch, timezone/locale.
2. Hardware/driver identity: CPU model/cores, RAM, GPU model/VRAM/driver versions, storage type.
3. Python/runtime identity: executable path, full version, implementation, pip version, active venv/conda env name+path.
4. Package inventory: complete `pip freeze` (or equivalent) captured as artifact + SHA-256; if lockfile exists/created later through approved process, include lockfile hash. Do NOT create fake lockfile now.
5. Dependency lockfile identity/hash: record present/absent; if absent, blocker remains until an approved lock mechanism is captured.
6. Relevant configuration hashes: controlling lock, run config, harness code manifest, corpus/workload freeze manifest, calibration/quiet-window protocols.
7. Power/perf mode: OS power plan / laptop plugged-in state where relevant.
8. Capture metadata: ISO-8601 timestamp, operator, capture commands, artifact paths+SHA-256.
9. Freeze approval: reviewer/owner signs freeze record; any env change invalidates.

## Default-deny
Version strings alone are insufficient. Missing lockfile/package-hash/freeze evidence => runtime not frozen/reproducible; pilot/RUN_002 authorization MUST NOT be granted.
