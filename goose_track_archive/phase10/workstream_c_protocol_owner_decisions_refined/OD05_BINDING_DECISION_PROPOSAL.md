# OD-05 Binding Decision Proposal (Refined, Workstream C)

Status: REFINED PROPOSAL ONLY — NOT APPROVED — NOT EXECUTION AUTHORIZATION.
Controlling lock: C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK (SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5, verified unchanged). BLK-OD05 OPEN.

## Values (must remain unset)
| Field | Config rule | Current status | Decision status | Recommendation |
|---|---|---|---|---|
| `probe_interval_n` | positive integer >=1 (run002_config.py) | UNSET (`REQUIRED_AT_FINAL_PRELAUNCH_LOCK`) | MEASUREMENT_REQUIRED | NO NUMERIC VALUE. |
| `r_max` | positive integer >=1 | UNSET | MEASUREMENT_REQUIRED | NO NUMERIC VALUE. |
| `wall_time_cap_s` | finite number >0 seconds | UNSET | MEASUREMENT_REQUIRED | NO NUMERIC VALUE. |

## Evidence required to derive each value
### probe_interval_n
- Authorized preflight characterization on frozen target with approved calibration/quiet-window evidence.
- Measured work-unit runtime distribution (p50/p95/p99) per relevant workload/cell class.
- Probe overhead measurement (absolute and % of work-unit time).
- Timing jitter evidence within approved calibration bound.
- Derivation rule: smallest integer interval where probe overhead <=5% of measured work-unit time and jitter within approved bound; rationale recorded.

### r_max
- Authorized preflight consecutive-pass stability observations on frozen target.
- Observed pass/fail variability across consecutive probe windows under approved criteria.
- Derivation rule: minimum integer r_max demonstrating stable consecutive passes without unbounded run length; include observed stability evidence and stop condition.

### wall_time_cap_s
- Authorized preflight runtime envelope on frozen target (p95/p99/max observed per unit/cell class).
- Approved pilot budget/safety constraints.
- Derivation rule: finite >0 seconds with explicit safety margin above observed envelope; bounded by budget/safety; include observed envelope and margin rationale.

## Derivation workflow (proposed)
1. Freeze runtime target (BLK-RUNTIME-HASHES cleared/accepted) and approve corpus (BLK-CORPUS-LICENSE-MANIFEST cleared).
2. Approve calibration + quiet-window bindings and capture passing evidence.
3. Run authorized preflight characterization only (separate authorization).
4. Compute candidates with derivation worksheet, raw evidence refs, runtime freeze ref.
5. Protocol-owner approves and freezes values in versioned OD-05 record before pre_launch gate.

No characterization performed. No numeric values derived.
