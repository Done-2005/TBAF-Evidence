# PDH Path Correction Report

Record UTC: 2026-12-11T01:09:17.021212Z
Scope: minimal PDH counter-path correction + bounded live verification only. No calibration/QW/benchmark/pilot/RUN_002/training/inference.

## Verdict
`PDH_CORRECTION_AND_LIVE_SMOKE_PASS`

## Stage 1 - Integrity
- Diagnostic manifest verified: `e2d64da87b75744e83a82e80931ea4a89287b35ba69fc1999038a68b57f8876d` (7 entries, 0 mismatches).
- Controlling lock verified: `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5`.
- `run002_drift.py` verified unchanged: `abe61efb151e5e2d4e96bed89276d03afb2ea3e97b389ebdc4f787e0b5f0ed70`.
- No protected evidence modified.

## Stage 2 - Minimal source correction
Modified only `run002_windows_collectors.py` PDH path literals in `_PdhDiskReader.initialize()`:
- `r'\PhysicalDisk(_Total)\Disk Read Bytes/sec'`
- `r'\PhysicalDisk(_Total)\Disk Write Bytes/sec'`
- `r'\PhysicalDisk(_Total)\% Idle Time'`

Preserved: PhysicalDisk `_Total` instance, native PDH implementation, existing init/sampling pattern (baseline collect then read), explicit ERROR/UNAVAILABLE handling, no-zero-substitution behavior, derived utilization labeling (`source=PhysicalDisk_%IdleTime_derived;not_saturation;may_be_imprecise`), cleanup semantics. No LogicalDisk switch. No unrelated refactor.

## Stage 3 - Regression tests
Added focused test `test_pdh_reader_uses_exact_single_backslash_physicaldisk_paths` (asserts exact string values passed to PdhAddEnglishCounterW / single-leading-backslash chars).

Results:
- Focused file: 8 passed.
- Targeted Windows/integration: 21 passed.
- Complete run002_impl Workstream C suite: 134 passed, 0 failed, 0 errors.

## Stage 4 - Bounded live PDH verification (actual live measurement)
Launcher: `run002_windows_persistent_responder.py --enable-windows-telemetry` (explicit opt-in). 5 bounded collect_disk samples, 5s timeout, 250ms spacing. No artificial disk load/stress.

Observed:
- Sample 0: `UNAVAILABLE` / `disk_counter_initializing` (expected baseline-init behavior; no numeric zero substituted).
- Sample 1: `OK` disk_read_bytes_per_s=0.0, disk_write_bytes_per_s=2887014.63908728, disk_util_pct=0.0, note=`source=PhysicalDisk_%IdleTime_derived;not_saturation;may_be_imprecise`.
- Sample 2: `OK` disk_read_bytes_per_s=0.0, disk_write_bytes_per_s=994621.1732784729, disk_util_pct=0.1858604298485318, same note.
- Sample 3: `OK` disk_read_bytes_per_s=0.0, disk_write_bytes_per_s=293558.10999669525, disk_util_pct=1.0105425589980825, same note.
- Sample 4: `OK` disk_read_bytes_per_s=0.0, disk_write_bytes_per_s=0.0, disk_util_pct=0.020027592687341667, same note.

Checks: all 3 counters initialized successfully (live read/write/idle values returned); baseline collection succeeded; subsequent samples valid; idle-time derived utilization labeled not_saturation/may_be_imprecise; no unavailable measurement became zero; shutdown/stop clean (returncode 0 before stop, session_started false).
GPU sanity check (not reworked): `collect_gpu` returned OK with real payload on same corrected responder.

## Stage 5 - Scheduler/lifecycle (bounded)
Bounded 4x1s coordinated schedule with real persistent disk worker + async process snapshot cache (no continuous monitoring):
- 4/4 samples collected, 0 missing, 0 tick exceedances, max abs tick delta 0.0s, collector_error_count 0.
- Disk worker transitioned from initial unavailable window to OK cached disk metrics (real read/write/util values observed in scheduler records).
- No blocking/overlap/unbounded queue indicated; shutdown/cleanup correct (sessions cleared, cache thread not alive).

## Limitations / boundaries
- No artificial disk load/stress; values represent idle/light background activity only.
- GPU handler not reworked (previous live pass preserved by reference).
- No calibration, no quiet-window capture, no benchmark, no RUN_002, no pilot, no training, no inference.
- No dependency/driver/CUDA/registry/counter rebuild/Git/publication.
- PILOT_AUTHORIZATION=NOT_GRANTED, RUN_002_AUTHORIZATION=NONE preserved. Workstream D/E NOT_STARTED.
- Controlling lock and run002_drift.py unchanged.

## Next step
Do NOT proceed automatically to calibration. A separate explicitly authorized decision is required before any calibration planning/execution.
