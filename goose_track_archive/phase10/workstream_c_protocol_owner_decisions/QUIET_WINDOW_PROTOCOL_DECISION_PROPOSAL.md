# Quiet-Window Protocol Decision Proposal (Workstream C)

Status: PROPOSAL ONLY — NOT APPROVED — NOT EXECUTION AUTHORIZATION.
Controlling lock: C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK (SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5, verified). R39-IR-002 CLOSED (not reopened).

## Evidence basis
- Readiness: `workstream_c_instrumentation_quiet_window_readiness/` (3e140033..., verified). No live sampler/capture/log writer exists.
- Runtime: 16GB RAM, i5-13420H 8C/12T, RTX 3050 + Intel UHD, Windows 11 laptop (mutable background load), Balanced power plan. No psutil/pynvml.
- run002_drift evaluates supplied samples only; code defaults not approved bindings.

## Proposals (all require protocol-owner approval)

| ID | Parameter | Recommended proposal | Rationale / trade-off |
|---|---|---|---|
| DEC-QW-001 | Pre-window baseline | 10 minutes immediately before quiet window, same collectors/interval | Catches ambient load; small overhead. Shorter misses periodic tasks. |
| DEC-QW-002 | Quiet-window duration | 30 min minimum (60 min preferred) | Catches periodic Windows tasks (AV/updaters) while practical. 10m too short. |
| DEC-QW-003 | Sampling interval | 1.0s monotonic schedule; record scheduled/actual | Consistent with calibration and run002_drift consecutive-sample model. |
| DEC-QW-004 | Required metrics | Required: CPU total %, system memory used%/available MB, process memory, disk IO bytes/s or util, timestamps/tick delta/missing. GPU: REQUIRED_IF_SUPPORTED; if unsupported record UNAVAILABLE with detection evidence (NOT 0). All metrics carry OK/UNAVAILABLE/ERROR+source. | Covers contention sources; GPU conditional prevents false block but forbids silent zero. |
| DEC-QW-005 | Background process capture/policy | Snapshot every 30s (top 10 CPU, top 10 memory, total count). Exclude user workloads, Windows Update/install, AV full scan, browser media/ML/training jobs. Baseline services recorded; excluded class observed => INVALIDATED. | Auditable, low overhead. "No processes" impossible on Windows. |
| DEC-QW-006 | Missing/gap limits | 30-min/1s (1800 expected): missing/ERROR <=1.0% (18); consecutive missing <=3; tick gaps > approved max_tick_delta_s <=0.5% (9); no gap >5s. Else INVALIDATED/BLOCKED | Small tolerance for transient jitter; consecutive cap prevents blind intervals. |
| DEC-QW-007 | Resource invalidation thresholds (PROPOSED) | CPU >20% sustained 30 consecutive 1s samples OR >50% for 5 consecutive => INVALIDATED. Available memory <20% or <3GB sustained 30 => INVALIDATED. Disk IO util >50% or >100MB/s sustained 30 => INVALIDATED. GPU util >25% sustained 30 only if metric OK => INVALIDATED. Unavailable metric != breach != zero. | Conservative for 16GB laptop; sustained avoids transient spikes. **Not protocol-approved.** |
| DEC-QW-008 | Evidence completeness/invalidation | Require raw JSONL + process snapshots + collector env + summary + SHA-256 manifest + runtime freeze ref + UTC bounds + counts + metric statuses. Invalidate on missing/hash mismatch/env change/policy violation/approved-threshold breach/gap exceed/clock mismatch/wrong machine. | Fail-closed auditability. |

## Explicit non-bindings
- No CPU/memory/GPU/IO threshold is approved by this proposal.
- run002_drift defaults (`required_consecutive=5`, `max_tick_delta_s=0.1`) and config drift values are NOT approved quiet-window bindings.
- No quiet-window capture performed.
