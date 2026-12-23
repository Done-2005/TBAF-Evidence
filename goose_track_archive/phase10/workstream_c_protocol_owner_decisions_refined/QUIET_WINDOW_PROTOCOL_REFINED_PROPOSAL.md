# Quiet-Window Protocol Refined Proposal (Workstream C)

Status: REFINED PROPOSAL ONLY — NOT APPROVED — NOT EXECUTION AUTHORIZATION.
Controlling lock: C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK (SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5, verified unchanged). R39-IR-002 CLOSED (not reopened).
Source package: workstream_c_protocol_owner_decisions/ manifest 76bd97436efbb22b1039a4f4720da85e08a96ed9220d9fd5e4670e0a57a88cf4 (verified).

## Retained starting configuration (proposed)
- Pre-window baseline: 10 minutes.
- Minimum quiet-window duration: 30 minutes (1800 samples @1s). Preferred: 60 minutes.
- Sampling interval: 1.0s monotonic. Process snapshots: every 30s.

## A. Separate disk measurements (throughput != saturation)
| Field | Unit | Meaning | If unsupported |
|---|---|---|---|
| `disk_read_bytes_per_s` | bytes/s | Read throughput | status=UNAVAILABLE/ERROR, value=null |
| `disk_write_bytes_per_s` | bytes/s | Write throughput | status=UNAVAILABLE/ERROR, value=null |
| `disk_util_pct` | % (0-100) | Device busy/utilization (only if reliable collector supports) | status=UNAVAILABLE, value=null, detection evidence recorded |
| `disk_collector_status` | enum | OK/UNAVAILABLE/ERROR | required |

- A throughput threshold must **not** be described as a saturation threshold.
- Disk utilization is evaluated only when `status==OK`. If unavailable, record UNAVAILABLE with detection evidence; do not invent value, do not treat as 0%, do not treat as breach.
- Proposed provisional throughput threshold (approval required): read or write > 100 MB/s sustained 30 consecutive OK samples => breach.
- Proposed provisional utilization threshold (approval required, only if OK): disk_util_pct > 50% sustained 30 consecutive OK samples => breach.

## B. Background-process detection / policy
- **Excluded workload classes (proposed):** user-launched benchmark/training/inference jobs; active Windows Update/install/servicing; AV/Defender full/real-time aggressive scan causing sustained load; browser media playback/streaming; ML/GPU compute jobs; package install/build workloads.
- **Normal allowed (recorded, not auto-excluded):** idle Windows/system services (System, svchost, service-hosted idle processes) unless they cause approved resource-threshold breaches or match excluded class.
- **Snapshot capture every 30s:** total process count; top 10 by CPU; top 10 by memory. For each listed process record `pid, name, cpu_pct, memory_bytes_or_pct, command_line` (or `command_line_status=UNAVAILABLE` with reason), timestamp.
- **Short-lived activity between snapshots:** cannot be proven absent. Snapshots are audit evidence only; this limitation must be recorded in the quiet-window report. Corroborate with resource time series.
- **Invalidation (proposed):** observed excluded class in snapshot or corroborated by evidence => INVALIDATED. Resource-threshold breach => INVALIDATED per QW-007. Inability to capture required process snapshots => BLOCKED/INCONCLUSIVE.

## C. Resource / missing-data criteria
All proposed thresholds provisional (PROTOCOL_OWNER_DECISION_REQUIRED). No additional thresholds invented.

### Measurement windows / sustained rules
- Sample interval 1.0s. "Sustained 30 consecutive samples" = 30 consecutive samples with metric `status==OK` and value breaching threshold. "Sustained 5 consecutive" = 5 consecutive OK samples.
- A non-OK sample (UNAVAILABLE/ERROR/missing) breaks the consecutive-breach counter for that metric and is handled as missing/collector error per limits below.
- Unavailable metric is NOT evaluated, NOT a breach, NOT zero.

### Proposed provisional resource thresholds (approval required)
| Metric | Proposed breach condition | Notes |
|---|---|---|
| CPU total | >20% sustained 30 consecutive OK samples OR >50% sustained 5 consecutive OK samples | Conservative for 16GB/8C laptop |
| Available memory | <20% of total OR <3GB free sustained 30 consecutive OK samples | Either condition triggers |
| Disk read/write throughput | >100 MB/s sustained 30 consecutive OK samples | Throughput, not saturation |
| Disk utilization | >50% sustained 30 consecutive OK samples | Only if status OK; UNAVAILABLE => not evaluated |
| GPU utilization | >25% sustained 30 consecutive OK samples | Only if status OK; UNAVAILABLE => not evaluated |

### Missing telemetry / timing gaps / collector errors
- **Missing telemetry:** required metric/sample timestamp not collected.
- **Collector error:** attempted but failed (status ERROR, value null).
- **Timing gap:** timestamps present but `abs_tick_delta_s > approved max_tick_delta_s`.
- **Unsupported optional metric:** status UNAVAILABLE with detection evidence; NOT missing/error; NOT counted against missing limits.

Proposed limits (30-min, 1800 expected; scale % for 60-min): missing_or_error required-metric samples <=1.0% (18); consecutive missing_or_error <=3; timing-gap samples <=0.5% (9); no single gap >5s. Exceeding => INVALIDATED. Missing required metric preventing evaluation => BLOCKED/INCONCLUSIVE.

### Outcome states
- **PASS:** complete evidence; no confirmed breaches/policy violations; within missing/gap limits; criteria approved.
- **INVALIDATED:** complete evidence shows breach/policy violation/hash/env issue/wrong machine/limit exceeded.
- **BLOCKED/INCONCLUSIVE:** evidence incomplete, undefined/unapproved criteria, required collector unavailable, runtime freeze missing, or cannot determine.

## Non-bindings
No CPU/memory/GPU/IO threshold approved. run002_drift defaults (`required_consecutive=5`, `max_tick_delta_s=0.1`) and config drift values are NOT approved quiet-window bindings. No capture performed.
