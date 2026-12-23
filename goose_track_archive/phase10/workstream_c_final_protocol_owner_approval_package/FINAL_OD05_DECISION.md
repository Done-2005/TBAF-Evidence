# Final OD-05 Decision (Workstream C)

## Status
**MEASUREMENT_REQUIRED — NOT APPROVED / NOT SET.**

## Fields (must remain unset)
- `probe_interval_n`: **UNSET** (MEASUREMENT_REQUIRED)
- `r_max`: **UNSET** (MEASUREMENT_REQUIRED)
- `wall_time_cap_s`: **UNSET** (MEASUREMENT_REQUIRED)

## Decision
No numeric OD-05 values are proposed or approved in this package. Values remain unset pending separately authorized empirical characterization on the frozen target after calibration/quiet-window prerequisites and protocol-owner approvals.

## Required derivation evidence (when later authorized)
- `probe_interval_n`: observed scheduler/probe overhead, checkpoint interval, measurable interference evidence on frozen target.
- `r_max`: max checkpoints consistent with overhead/storage limits and approved probe interval.
- `wall_time_cap_s`: observed runtime distribution/p95/p99 and bounded safety margin on frozen target.

## Boundaries
Keeping fields unset does not authorize characterization measurement. Any measurement requires explicit protocol-owner authorization and cleared preconditions. `PILOT_AUTHORIZATION = NOT_GRANTED`. `RUN_002_AUTHORIZATION = NONE`.
