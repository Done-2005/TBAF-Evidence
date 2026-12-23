# Bounded Calibration Execution Specification (DRAFT �?" NOT APPROVED, NOT AUTHORIZED)

Record UTC: 2026-12-11T01:21:55.809430Z
Status: DRAFT FOR REVIEW ONLY. This document does NOT authorize live calibration.

## 0. Binding references (verified)
- Post-smoke readiness manifest: `be8549e3adb702510069230ae4fe32994a00d4025141c201a246c2f60b5d6d3e` (verified).
- Controlling lock: `C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK` SHA-256 `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5` (unchanged; not execution authorization).
- `run002_drift.py` SHA-256 `abe61efb151e5e2d4e96bed89276d03afb2ea3e97b389ebdc4f787e0b5f0ed70` (unchanged).
- PDH corrected smoke evidence: manifest `d147d9a2b924dc5c215f057e10ede3ebe50ee8663eeb09cb1795377d915ba503`.
- CAL-001..CAL-008 source: protocol owner decision register (PROPOSALS ONLY, not approved).

## 1. Preconditions (all required before any run)
- CAL-001..CAL-008 explicitly approved by authorized protocol owner (or an approved replacement). 
- This spec explicitly approved.
- Explicit live-calibration authorization issued for a specific bounded run.
- Runtime identity/freeze reviewed and accepted for target.
- Corpus/legal/admin prerequisites disposition recorded (calibration itself must not use unauthorized corpus data beyond already-approved local instrumentation scope; no benchmark workload execution).
- Evidence output path pre-created; manifests/hashes verified.

## 2. Exact collector and metric inventory (bounded calibration scope)
| Collector | Metric(s) | Unit | Source/status handling |
|---|---|---|---|
| CPU collector | `cpu_total_pct` / normalized CPU percent | pct (0-100) | OK/UNAVAILABLE/ERROR; no zero substitution for unavailable. |
| Memory collector | memory used pct and/or available MB (as approved) | pct / MB | Explicit status; no zero substitution. |
| Persistent PDH disk collector | `disk_read_bytes_per_s`, `disk_write_bytes_per_s`, `disk_util_pct` (derived), `disk_util_note` | bytes/s, pct | PDH PhysicalDisk(_Total) counters; init baseline then read; derived util labeled `source=PhysicalDisk_%IdleTime_derived;not_saturation;may_be_imprecise`; UNAVAILABLE/ERROR explicit. |
| NVIDIA GPU collector | `gpu_util_pct`, `gpu_memory_util_pct`, `gpu_memory_used_bytes`, `gpu_memory_total_bytes` | pct/bytes | nvidia-smi based; explicit UNAVAILABLE/ERROR; no Intel iGPU claim. |
| Process snapshot worker | top CPU/memory processes, total process count, snapshot status | structured JSON | async/nonblocking; 30s cadence proposed (see CAL/QW alignment); unavailable fields explicit. |
| Scheduler/timing | scheduled_t_s, actual_t_s/start/end, tick_delta_s, abs_tick_delta_s, missing flag, overhead_ms | seconds/ms | monotonic domain; raw per-sample retained. |

## 3. Sampling intervals and required sample counts (PROPOSED �?" UNAPPROVED)
- Sampling interval: **1.0s monotonic** (CAL-002 proposal).
- Per-run duration: **120s / 120 samples** (CAL-002 proposal).
- Runs: **3 independent runs** (360 total) (CAL-001 proposal). Minimum acceptable only if explicitly approved as reduced confidence: 2x60.
- Process snapshot cadence: every 30s during calibration run (bounded; nonblocking).
- No continuous/background monitoring outside bounded run windows.

## 4. Clock resolution and timing validation (PROPOSED �?" UNAPPROVED)
- Capture monotonic and perf_counter resolution; require <= 0.001s (CAL-003 proposal).
- Consistency check: monotonic-vs-perf_counter elapsed delta over 60s agrees within 0.5% or 250ms (whichever larger); else BLOCKED/FAIL (CAL-003 proposal).
- Record clock source/domain used for scheduled/actual timestamps.

## 5. Scheduling error and missing-sample handling (PROPOSED �?" UNAPPROVED)
- tick_delta_s = actual_t_s - scheduled_t_s (monotonic).
- Missing = collector failure or timestamp unavailable.
- Timing gap = abs(tick_delta_s) > approved max_tick_delta_s.
- Allow 0 missing clock timestamps; allow <=1 timing-gap sample per run only if max_abs <= 2x approved max_tick_delta_s and cause recorded; else FAIL/BLOCKED (CAL-006 proposal).
- Raw per-sample values retained.

## 6. CPU and memory measurements
- Collect every tick (1s) as OK/UNAVAILABLE/ERROR with value+unit+error.
- Record overhead per collector call.
- Do not substitute zero for unavailable.

## 7. Persistent PDH disk measurements
- Use corrected PDH path implementation (verified). Explicit Windows telemetry opt-in only.
- Initialization baseline then read pattern preserved.
- Record init UNAVAILABLE (`disk_counter_initializing`) distinctly from real values.
- Collect read/write bytes/sec and derived util note; no artificial disk load.
- Validate no-zero-substitution for unavailable.

## 8. NVIDIA GPU measurements
- Use existing nvidia-smi-based collector through persistent responder path (explicit opt-in).
- Record OK/UNAVAILABLE/ERROR with raw fields; no Intel iGPU claim.
- Bounded timeout; cleanup on stop.

## 9. Process snapshot cadence
- Async process snapshot every 30s (or approved cadence), nonblocking.
- Record status/age/staleness/errors; no claim of no-activity-between-snapshots.

## 10. Collector overhead accounting
- Per-sample overhead = actual_end_t_s - actual_start_t_s; also per-collector durations where available.
- Report min/max/mean/p95/max (CAL-004/CAL-005 proposals).
- Proposed pass bounds (UNAPPROVED): p95 <=200ms, max <=500ms at 1s interval (CAL-005 proposal).

## 11. Error, timeout, restart and cleanup handling
- Bounded timeouts for all collector requests.
- Restart policy bounded (existing max_restart_attempts/backoff/window); no unbounded restart storm.
- On timeout/error: record explicit status/error; do not convert to zero.
- On stop/abort: close PDH handles/queries, stop workers/sessions, terminate child responders, confirm no orphan python/nvidia-smi processes.

## 12. Evidence capture, hashes and immutable outputs
- Raw per-run JSONL/JSON artifacts + summary record + environment snapshot + manifest SHA-256.
- Record UTC/local timestamps, command lines, python/runtime identity, machine/power state (read-only), PID/cleanup evidence.
- Verify manifest entries (0 mismatches) before completion claim.
- No overwrite of prior evidence packages.

## 13. Maximum duration and resource safety limits
- Max run duration: 120s sampling + bounded startup/cleanup overhead (proposal; approve explicitly).
- Max total calibration window: 3 runs x 120s plus <=2 min inter-run pauses (proposal).
- Hard cap: abort if any single run exceeds 10 minutes wall-clock or cleanup cannot complete within 30s.
- No artificial load/stress; no continuous monitoring.

## 14. Explicit stop conditions and abort behavior
- See `CALIBRATION_STOP_CONDITIONS.json` (STOP-001..STOP-013). Any hard stop => abort/fail-invalid as specified; preserve evidence.

## 15. Out of scope (hard)
No QW capture, no OD-05 measurement, no benchmark/RUN_002, no pilot, no training/inference, no Workstream D/E, no source/protocol/lock edits.

## 16. Approval state
This spec is **DRAFT/UNAPPROVED**. Live calibration is **NOT AUTHORIZED**.
