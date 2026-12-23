# Calibration Protocol Decision Proposal (Workstream C)

Status: PROPOSAL ONLY — NOT APPROVED — NOT EXECUTION AUTHORIZATION.
Controlling lock: C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK (SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5, verified). R39-IR-002 CLOSED (not reopened).

## Evidence basis
- Readiness gap: `workstream_c_instrumentation_quiet_window_readiness/` (manifest 3e140033..., verified). No calibration routine/artifact/threshold exists.
- Runtime closure: `workstream_c_runtime_corpus_evidence_closure/` (ce2c86dd..., verified). Windows 11, Python 3.12.10, no lockfile/immutable image; no nvidia-smi/psutil confirmed.
- Preflight templates exist but DRAFT/NOT EXECUTED.
- `run002_drift.py` evaluates supplied samples only; default `max_tick_delta_s=0.1` is code default, NOT approved binding.

## Proposals (all require protocol-owner approval)

| ID | Parameter | Recommended proposal | Rationale / trade-off |
|---|---|---|---|
| DEC-CAL-001 | Repetitions/samples | 3 runs x 120 samples (360 total) at 1.0s; min 2x60 marked REDUCED_CONFIDENCE | Multiple runs expose inter-run drift; 120 samples stabilizes p95/max jitter. More adds little absent known instability. |
| DEC-CAL-002 | Interval/duration | 1.0s monotonic interval, 120s/run (~6-8 min total) | Matches Windows counter granularity and quiet-window design; low overhead. Sub-second noisy; >5s misses bursty jitter. |
| DEC-CAL-003 | Clock resolution/consistency | monotonic+perf_counter resolution <=1ms reported; monotonic-vs-perf_counter agree within 0.5% or 250ms over 60s | Sufficient for 1s sampling; catches clock-domain/VM timer issues. Tighter may false-fail. |
| DEC-CAL-004 | Jitter stats | tick_delta_s per sample; report n/missing/min/max/mean/median/p95/p99/max_abs/stddev + interval stats; retain raw | Directly characterizes run002_drift tick gate; tails matter. Mean-only insufficient. |
| DEC-CAL-005 | Sampling overhead | actual_end-start per sample; proposed pass p95 <=200ms, max <=500ms at 1s interval | Bounds perturbation; Windows CIM/PowerShell can be slow. If exceeded use lighter collector. |
| DEC-CAL-006 | Missing/timing gaps | 0 missing clock timestamps; <=1 timing-gap/run only if max_abs <=2x approved max_tick_delta_s and cause recorded; else FAIL/BLOCKED | Calibration must be clean; tiny tolerance avoids churn. |
| DEC-CAL-007 | Pass/fail | PROPOSED: PASS only if CAL-003..006 satisfied + 3x120 runs + runtime freeze ref + env unchanged; tick p95 abs <=0.100s, max abs <=0.250s. Else BLOCKED/FAIL | Ties to existing 0.1s code-default concept as *proposed* binding with tail allowance. Not existing approval. |
| DEC-CAL-008 | Invalidation | raw/hash missing, env/driver/OS/Python/power/hardware/collector change, wrong machine, clock mismatch, missing timestamps, criteria fail, stale (>30 days or any env change) | Prevents stale/non-reproducible evidence. |

## Explicit non-bindings
- `max_tick_delta_s=0.1` in `run002_drift.py` is a code default, NOT an approved prelaunch binding.
- No acceptance threshold is approved by this proposal. Calibration not performed.
