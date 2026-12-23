# One-Shot Windows Collector Integration Smoke Test Report

## Scope (bounded / read-only)
- One-shot, read-only Windows collector smoke test under delegated technical decision-making authority.
- No periodic scheduler, no monitoring daemon, no continuous time series, no calibration, no quiet-window capture, no benchmark/pilot/RUN_002, no training/inference.
- No system settings changed, no packages/drivers/CUDA/utilities installed, no elevated privilege required/used, no unrelated process termination/modification.
- Process metadata minimized (pid/name/memory/status only); command-line arguments excluded from evidence.

## Previous implementation manifest verification
- Verified before reliance: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_windows_collector_integration/IMPLEMENTATION_MANIFEST.sha256`
- Expected SHA-256: `4184c779a679e16734958c18268e12ac03eb1b7a7d676a3437a813a97904b370` — **match (9 entries, bad=0)**.

## Collector results (actual Windows environment)
| Collector | Source | Status | Key result | Notes |
|---|---|---|---|---|
| CPU first init | GetSystemTimes(delta) | OK (metric UNAVAILABLE as designed) | status=UNAVAILABLE, reason=`initializing_first_sample_delta_required` | Correct delta initialization (no fake zero). |
| CPU second read | GetSystemTimes(delta) | OK | 25.517% (pct), range valid | Minimal extra read only (after 200ms sleep). |
| Memory system | GlobalMemoryStatusEx | OK | total=16869146624 bytes, available=4030615552 bytes, used=12838531072 bytes, used_pct=76.1066% | Units explicit bytes/pct. |
| Process memory (self PID) | OpenProcess+GetProcessMemoryInfo | OK | 21999616 bytes | Access worked for current process. |
| Disk counters | PowerShell Get-Counter PhysicalDisk(_Total) | OK | read=57209.546 B/s, write=565455.068 B/s, util=1.1205% | Read/write separated; util derived from %IdleTime and marked `not_saturation;may_be_imprecise`. |
| GPU | nvidia-smi query | OK | NVIDIA detected (`C:\Windows\system32\nvidia-smi.EXE`), util=0%, mem util=0%, mem used=61865984 bytes, mem total=6442450944 bytes | Real NVIDIA telemetry available. |
| Process snapshot | PowerShell CIM Win32_Process | OK | total_process_count=298; sanitized top list captured | Command-line fields excluded; limitation preserved. |

## Supported / unavailable metrics
- **Supported/OK in this smoke test:** CPU delta percent (after init), system memory total/available/used/used%, process working-set memory (self), disk read bytes/s, disk write bytes/s, disk util% (derived), NVIDIA GPU util/memory util/memory used/memory total, process snapshot count/PID/name/memory.
- **Unavailable by design/condition:** CPU first sample (initialization only); process CPU% (stateful delta sampler required — not fabricated); per-process command line excluded/minimized for privacy (and may be permission-limited generally).
- **No required metric failed.** GPU was available on this machine; disk counters available.

## Per-collector invocation durations (single-shot diagnostic only; NOT calibration)
- cpu_total_first_init: 12.135 ms
- cpu_total_second_read: 0.190 ms
- memory_system: 0.086 ms
- process_memory_self: 0.276 ms
- disk_counters: 2303.929 ms (**>200 ms target; single-shot only**)
- gpu_nvidia_smi: 93.390 ms
- process_snapshot: 1172.901 ms (**>200 ms target; single-shot only**)

*Do not claim p95/p99 from one-shot observations.*

## PowerShell/counter availability
- PowerShell Get-Counter disk counters: **worked** (read/write/idle returned).
- PowerShell CIM process snapshot: **worked** (298 processes).
- nvidia-smi: **found and usable**.

## Schema validation
- Schema/type validation: **PASS** (all checks passed; see `SCHEMA_VALIDATION.json`).
- Checked: CPU init/unavailable-then-OK behavior, 0-100 range/unit, memory bytes/pct fields/ranges, process memory bytes, disk read/write separation + units + nonnegative values + derived-util note, GPU detection/status/value/null-not-zero rules, process snapshot status/count/limitation/command-line exclusion.

## Real integration defects
- **No functional collector defect observed** in this one-shot smoke test (all collectors returned expected OK/UNAVAILABLE-as-designed behavior).
- **Integration/performance risks observed (not calibration):** `disk_counters` (2303.9 ms) and `process_snapshot` (1172.9 ms) are dominated by PowerShell process startup/command cost; incompatible with a 200 ms p95 per-sample overhead target if invoked naively per 1s tick.

## Optimization recommendations (bounded; no unbounded changes made)
1. Keep stateful Windows API collectors (CPU/memory) in-process (already fast).
2. For disk/GPU/process, avoid spawning a new PowerShell process per 1s sample: use a long-lived collector subprocess/worker with JSON lines, or native APIs/perf counters (e.g., PDH/typeperf stream, WMI/CIM session reuse) in a later explicitly authorized implementation task.
3. For GPU, prefer persistent `nvidia-smi --query-gpu=... --loop-ms=...`/NVML binding only if separately approved/available; current one-shot `nvidia-smi` is ~93ms but still risky for tight 200ms p95 budget.
4. Collect expensive fields (process snapshot/command-line metadata) on the approved 30s snapshot cadence only; keep 1s samples to lightweight counters.
5. Do not mark smoke-test timings as calibration; perform authorized calibration only after optimization/validation.

## Confirmation
- No continuous capture, no periodic scheduler/daemon, no calibration, no quiet-window capture, no benchmark/pilot/RUN_002, no training/inference.
- `PILOT_AUTHORIZATION = NOT_GRANTED`. `RUN_002_AUTHORIZATION = NONE`. Workstream D/E `NOT_STARTED`. R39-IR-002 closed.
