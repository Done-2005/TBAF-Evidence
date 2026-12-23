# Calibration Pre-Execution Checklist (Documentary)

Record UTC: 2026-12-11T01:21:55.809430Z
Use only if/when separate approvals and explicit live-calibration authorization are granted. All items must be PASS/APPROVED before execution.

## A. Integrity / baseline
- [ ] Post-smoke readiness manifest verified (`be8549e3...`, 0 mismatches).
- [ ] Controlling lock hash verified (`9fe8d57e...`).
- [ ] `run002_drift.py` hash verified (`abe61efb...`).
- [ ] PDH correction/integration/smoke manifests verified.
- [ ] Source files match approved references; no unapproved source changes.

## B. Decision approvals (separate)
- [ ] CAL-001 approved by authorized protocol owner.
- [ ] CAL-002 approved.
- [ ] CAL-003 approved.
- [ ] CAL-004 approved.
- [ ] CAL-005 approved.
- [ ] CAL-006 approved.
- [ ] CAL-007 approved.
- [ ] CAL-008 approved.
- [ ] Bounded calibration execution specification approved.
- [ ] Explicit live-calibration authorization issued (specific run/scope/machine/time window).

## C. Technical readiness
- [ ] Target machine/runtime identity confirmed matches freeze record (or approved exception).
- [ ] Python/runtime/tools available (no installs/driver changes).
- [ ] PDH counters available (corrected path) �?" bounded precheck only if authorized.
- [ ] NVIDIA GPU visible via nvidia-smi (or GPU marked UNAVAILABLE by approved rule).
- [ ] Process snapshot path available.
- [ ] Disk space/output path writable.
- [ ] Clock resolution/consistency precheck passes.

## D. Legal/admin/runtime freeze
- [ ] Runtime freeze reviewed/approved (or accepted risk recorded).
- [ ] Corpus legal/use/redistribution clearance decision recorded.
- [ ] Corpus freeze/change-control owner recorded.
- [ ] Final prelaunch bindings relevant to calibration approved (or scope-limited binding approved).
- [ ] Resource/execution budget approved.

## E. OD-05 / scope controls
- [ ] OD-05 not being measured/invented during calibration run.
- [ ] No QW capture/benchmark/RUN_002/pilot/training/inference/Workstream D/E in scope.
- [ ] Stop conditions reviewed; abort authority identified.

## F. Evidence controls
- [ ] Output package path created (new, non-overwriting).
- [ ] Raw/summary/manifest naming defined.
- [ ] Cleanup verification steps defined.
- [ ] Hash/manifest verification step defined.

## Current precheck status (documentary)
All decision/authorization/legal/freeze/calibration-evidence items are **OPEN/NOT APPROVED/NOT AUTHORIZED** as of this package. Do not execute.
