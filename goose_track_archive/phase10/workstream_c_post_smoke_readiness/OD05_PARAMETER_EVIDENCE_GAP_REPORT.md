# OD-05 Parameter Evidence Gap Report (Documentary)

Record UTC: 2026-12-11T01:16:48.398821Z
Scope: read-only reconciliation. No numeric values invented.

## Current authoritative state
- C-R3.9 consolidated lock blocker: `BLK-OD05` OPEN �?" "OD-05 numeric ceiling unresolved."
- Protocol owner decision register (DEC-OD05-001/002/003): **NO NUMERIC VALUE RECOMMENDED**; values require authorized preflight measurements on frozen target. All UNSET.
- `run002_config.py`/config contract (per prior evidence) requires positive integer when resolved; unresolved remains `REQUIRED_AT_FINAL_PRELAUNCH_LOCK`/UNSET.

## Parameters
| Parameter | Current value | Status | Why numeric value cannot be responsibly set now | Evidence required |
|---|---|---|---|---|
| `probe_interval_n` | UNSET | MEASUREMENT_REQUIRED | Depends on actual workload unit duration and probe overhead on frozen target under approved monitoring; no authorized preflight workload characterization exists. | Authorized preflight characterization on frozen target: measured work-unit duration distribution, probe overhead (% of work-unit), timing jitter within approved calibration bound; derivation worksheet + raw evidence. |
| `r_max` | UNSET | MEASUREMENT_REQUIRED | Depends on observed consecutive-pass stability/variability under real preflight conditions; arbitrary value risks false acceptance or unnecessary runtime. | Authorized preflight consecutive-pass stability observations on frozen target; pass/fail variability evidence; rationale for selected integer >=1. |
| `wall_time_cap_s` | UNSET | MEASUREMENT_REQUIRED | Depends on actual per-unit runtime envelope and approved safety/budget constraints; no runtime measurements/budget approval. | Authorized preflight runtime envelope (p95/p99/max) on frozen target; approved pilot budget/safety constraints; safety-margin rationale; finite >0 seconds. |

## Dependencies / sequencing
- Requires approved runtime freeze (or explicitly accepted) and approved corpus/legal/operational bindings before preflight characterization used for authorization.
- Requires calibration and monitoring evidence to trust timing/overhead measurements.
- Requires separate explicit authorization for any live preflight measurement activity that would produce OD-05 evidence.
- Final OD-05 numeric binding must be recorded in approved prelaunch bindings before pilot/RUN_002 authorization review.

## Administrative/legal blockers intersecting OD-05
- BLK-PILOT-BUDGET (affects wall_time_cap_s safety/budget envelope).
- BLK-RUNTIME-HASHES / runtime freeze approval (measurement validity).
- BLK-CORPUS-LICENSE-MANIFEST (authorized workload/use context).
- BLK-PILOT-AUTH / BLK-RUN002-AUTH remain NOT_GRANTED/NONE.
