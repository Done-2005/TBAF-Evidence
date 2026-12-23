# Runtime Environment Hash Checklist (Documentation Only)

Status: TEMPLATE / CHECKLIST ONLY — no environment changes, no measurements captured by this document.
Controlling lock: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json`
Assessment: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_prelaunch_readiness_assessment/PRELAUNCH_READINESS_REPORT.md`

## Purpose
Define the exact evidence required to close `BLK-RUNTIME-HASHES`. This checklist does not authorize execution or environment changes.

## Required evidence (all required before pilot/RUN_002 authorization review)
- [ ] **Execution-target identity**: machine/host identifier (non-sensitive), physical/VM/container class, CPU model, RAM, GPU (if any), storage type.
- [ ] **Operating system and build**: OS name, version, build number, kernel/build ID, locale/timezone settings relevant to execution.
- [ ] **Python/runtime version**: Python version, executable path, implementation, build flags as relevant; any other runtime (Node/Java/etc.) if used by harness.
- [ ] **Dependency lock and package hashes**: lockfile(s) present (`requirements.txt`/`poetry.lock`/`uv.lock`/`pyproject` lock as applicable); SHA-256 of lockfiles; installed package list with versions; optional wheel/package hashes.
- [ ] **Benchmark tool versions**: harness/tool versions, git-less source snapshot hash or manifest hash for benchmark code, tokenizer package versions/hashes as applicable.
- [ ] **Relevant configuration hashes**: SHA-256 of controlling lock, prelaunch bindings, harness config files, workload manifest, and any env/config files affecting execution.
- [ ] **Capture date/time and operator**: ISO-8601 capture timestamp, operator identity/role, capture method/commands used.
- [ ] **Reproducibility information**: working directory, env vars relevant to execution (redact secrets), PATH-relevant tool locations, random seed policy reference, power/perf mode if relevant.

## Evidence artifact requirements
- Record as a versioned JSON/MD evidence artifact with raw-byte SHA-256 manifest.
- Include command outputs or structured captures as attachments/evidence refs.
- If environment changes after capture, mark prior capture INVALID and recapture.

## Default-deny rule
If any required item is missing, unresolved, or post-capture environment drift is detected: **runtime hash blocker remains OPEN** and pilot/RUN_002 authorization MUST NOT be granted.
