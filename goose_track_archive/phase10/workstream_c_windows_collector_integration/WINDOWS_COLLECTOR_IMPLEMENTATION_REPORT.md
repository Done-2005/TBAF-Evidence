# Windows Collector Integration Implementation Report

## Authority / scope
- Authorized under delegated technical decision-making authority (project conversation; 2026-12-10). Bounded source implementation + synthetic/mock validation only.
- No live calibration, no live quiet-window measurement, no benchmark/pilot/RUN_002, no training/inference.
- Prior source packages verified unchanged (manifests): final approval `3f2966fea29d1bbd0bafc27a38321cb4208d5093c05e25ab39d86db7618a6edc`, threshold audit `24b3a87fa83ef77918c818ebb54dfc99efbda43d5492b8251009c03a78200827`, delegated approval record SHA-256 `4c266ab532dc5f8fecf02231ebbd146fdbf5d8f5af554c6a251ab189e2c1caa7`, prior implementation manifest `fc85f70fb461f1c4099da4bdde52dfaf95fe85579cda59e4069107cb81152903`.

## What was added (extends existing implementation; no unnecessary rebuild)
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/run002_windows_collectors.py`
  - Real Windows collector adapters (callable for later authorized capture; not invoked by tests/live capture here): CPU total (GetSystemTimes delta), memory (GlobalMemoryStatusEx + process working set), disk (PowerShell Get-Counter read/write bytes/sec + derived %IdleTime util), GPU (nvidia-smi detection/query), process snapshot (PowerShell CIM Win32_Process).
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/run002_capture.py`
  - Default-deny capture entry point + deterministic scheduler integration (injected clock/sleep/collectors), authorization-record validation, evidence package writer/manifest.
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_9_windows_collectors_capture.py`
  - Mocked/synthetic tests (no live sampling).

## Existing files modified
- None of the existing monitoring/calibration/evaluator/config/analysis/report logic was modified. (`run002_monitoring.py`, `run002_calibration.py`, `run002_drift.py`, `run002_config.py`, `run002_stats.py`, `run002_analysis.py`, `run002_report.py`, `run002_runner.py`, existing tests unchanged.)

## Default-deny / safety
- `run002_capture.py` refuses live execution by default; `--execute-live-capture` requires a valid live-capture authorization record (separate from protocol approval) with matching approval-record reference/hash/scope; even then this task/context returns refusal (implementation-only). No live scheduler/monitoring daemon started during validation.
- Protocol approval is not treated as live-measurement authorization (`protocol_approval_is_live_measurement_authorization=true` is rejected).

## Confirmation
- No live capture, no live calibration, no quiet-window measurement, no benchmark/pilot/RUN_002, no training/inference, no package/driver/CUDA install, no Git/publication.
