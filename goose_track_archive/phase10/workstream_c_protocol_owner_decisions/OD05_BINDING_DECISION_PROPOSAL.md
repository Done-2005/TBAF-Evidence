# OD-05 Binding Decision Proposal (Workstream C)

Status: PROPOSAL ONLY — NOT APPROVED — NOT EXECUTION AUTHORIZATION.
Controlling lock: C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK (SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5, verified). BLK-OD05 OPEN.

## Fields (all UNSET)
| Field | Config rule | Current status | Recommendation |
|---|---|---|---|
| `probe_interval_n` | positive integer >=1 (run002_config.py) | UNSET (`REQUIRED_AT_FINAL_PRELAUNCH_LOCK`) | **NO NUMERIC VALUE RECOMMENDED.** Derive from authorized preflight characterization on frozen target: smallest interval where probe overhead <=5% of measured work-unit time and jitter within approved calibration bound. |
| `r_max` | positive integer >=1 | UNSET | **NO NUMERIC VALUE RECOMMENDED.** Derive from authorized preflight consecutive-pass stability observations on frozen target; minimum r_max demonstrating stable consecutive passes without unbounded run length. |
| `wall_time_cap_s` | finite number >0 seconds | UNSET | **NO NUMERIC VALUE RECOMMENDED.** Derive from authorized preflight runtime envelope (p95/p99/max observed) plus safety margin; bounded by approved pilot budget/safety constraints. |

## Why numeric values cannot be responsibly recommended now
- No preflight characterization measurements exist (none authorized/performed).
- No workload timing/overhead observations on frozen target.
- No approved pilot budget binding.
- Runtime closure provides hardware identity only, not workload runtime envelope.
- OD05_NUMERIC_DERIVATION_PROCEDURE.md is DRAFT/NOT EXECUTED; template unfilled.

## Derivation protocol (proposed, requires approval)
1. Freeze runtime target (BLK-RUNTIME-HASHES cleared/accepted) and approve corpus (BLK-CORPUS-LICENSE-MANIFEST cleared).
2. Approve calibration + quiet-window bindings and capture passing evidence.
3. Run authorized preflight characterization only (separate authorization) to collect unit runtime/probe overhead/pass-variability observations.
4. Compute candidates with derivation worksheet, raw evidence refs, runtime freeze ref.
5. Protocol-owner approves and freezes values in versioned OD-05 record before pre_launch gate.

## Dependencies
- Depends on: DEC-CAL-* approved bindings, DEC-QW-* approved bindings, runtime freeze approval, corpus freeze/legal clearance, authorized preflight characterization.
- Blocks: final prelaunch config resolution (run002_config unresolved fields), pre_launch gate, pilot/RUN_002 authorization review.
