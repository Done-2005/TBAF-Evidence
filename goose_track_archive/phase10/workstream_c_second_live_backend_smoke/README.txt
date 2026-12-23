# Workstream C - Second Bounded Live Windows Backend Smoke

Scope: bounded live Windows backend smoke for newly integrated persistent PDH disk + NVIDIA GPU handlers only.
Package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_second_live_backend_smoke/`

## Verdict
`SECOND_LIVE_BACKEND_SMOKE_PASS_WITH_LIMITATIONS`

## What was performed (bounded)
- Preflight integrity verification of required manifests/hashes/source identities (all matched; 0 mismatches).
- Bounded live persistent responder smoke using explicit opt-in: `run002_windows_persistent_responder.py --enable-windows-telemetry`.
- Bounded PDH disk attempts (4 collect_disk requests, 5s timeout, 200ms spacing, no artificial disk load/stress).
- Bounded live NVIDIA GPU samples (2 collect_gpu requests, 10s timeout, 200ms spacing).
- Bounded lifecycle/failure-path checks: unknown op, malformed raw line then ping, 0s timeout error, restart, post-restart ping, shutdown, stop.
- Bounded integration/scheduler smoke (4 one-second ticks) with real persistent disk/GPU workers and async process-snapshot cache; no periodic real monitoring.
- Cleanup verification (tracked responder PIDs stopped; no nvidia-smi left running; temp harness PID force-cleaned).
- Required regression suites rerun.

## Result summary
- GPU persistent handler: PASS (real OK payloads from live nvidia-smi-backed persistent responder; values mapped through worker/cache/scheduler).
- PDH disk persistent handler: FAIL_LIMITED_BY_MACHINE_COUNTER_AVAILABILITY. `PdhAddCounter` failed for `\PhysicalDisk(_Total)\Disk Read Bytes/sec` / Write Bytes/sec with PDH status `-2147481648` (`0x800007D0`, PDH_CSTATUS_NO_COUNTER). No real disk throughput/derived %Idle Time values obtained. Error was explicit; no zero substitution.
- Scheduler/nonblocking/cleanup: PASS_WITH_LIMITATIONS (no tick exceedance in bounded 4-sample run; explicit unavailable/error preserved; no zeros; cleanup confirmed).
- Regressions: PASS (7 passed new integration; 20 passed targeted existing suite; 133 passed established run002_impl regression).

## Not performed
No live calibration (CAL-005/CAL-007 not claimed). No quiet-window capture. No periodic real monitoring. No benchmark/RUN_002. No pilot. No training/inference. No OD-05 measurement. No artificial disk load/stress. No env/dependency/driver/CUDA changes. No installs/config changes. No tokenizer/package rebuilds. No downloads. No Git/publish/upload. No Workstream D/E. No authorization grant. No Intel iGPU coverage claim.

## Next step (blocked / not automatic)
Do NOT proceed to calibration automatically. Diagnose PDH counter availability/path on this machine under bounded explicit authorization, then rerun bounded PDH smoke. Only after both disk and GPU live handler smokes pass should separately authorized calibration be considered.
