# Calibration Resource & Execution Budget Proposal (Documentary)

Record UTC: 2026-12-11T01:27:58.303703Z
Status: PROPOSAL ONLY - NOT APPROVED. No calibration executed. No new OD-05 measurements.

## Evidence basis
- Machine: MSI Thin 15 B13UDX, i5-13420H (8C/12T), 16,869,146,624 B RAM, Windows 11 Home Single Language 10.0.26300.
- GPUs: NVIDIA RTX 3050 6GB Laptop GPU (driver 32.0.16.2114), Intel UHD Graphics (driver 32.0.101.6078). Power plan Balanced.
- Bounded live smoke evidence (measured): PDH corrected handler returned OK samples with sub-millisecond per-call latencies after init (0.51-0.78 ms in recorded smoke samples) and one init sample 286.19 ms (UNAVAILABLE disk_counter_initializing) - `workstream_c_pdh_path_correction` manifest `d147d9a2b924dc5c215f057e10ede3ebe50ee8663eeb09cb1795377d915ba503`. Bounded scheduler smoke: 4/4 samples, 0 missing, 0 tick exceedances, max abs tick delta 0.0s over ~3004ms.
- Prior second smoke showed GPU nvidia-smi handler returns real values; process snapshot plumbing nonblocking in bounded smoke.
- CAL proposals (unapproved): 1.0s interval, 120s/run, 3 runs.

## Proposed bounded budget (measured vs proposed labeled)

| Item | Value | Measured/Proposed | Notes |
|---|---|---|---|
| Max calibration runs | 3 (min 2 only if explicitly approved as REDUCED_CONFIDENCE) | PROPOSED (CAL-001) | No parallel runs. |
| Sampling interval | 1.0s monotonic | PROPOSED (CAL-002) | Must be approved. |
| Per-run duration | 120s (120 samples) | PROPOSED (CAL-002) |  |
| Inter-run pause | <=120s | PROPOSED | Operator/check window; no monitoring outside run. |
| Max total wall-clock (all runs + pauses + startup/cleanup) | <= 15 minutes hard cap | PROPOSED | Abort if exceeded. |
| Max single-run wall-clock including startup/cleanup | <= 10 minutes hard cap | PROPOSED | Abort if exceeded. |
| Per-collector call timeout | 5s hard timeout (existing responder behavior) | PROPOSED/consistent with existing bounded smokes | Timeout => ERROR/UNAVAILABLE, not zero. |
| CPU safety limit (sustained host) | Do not run if sustained CPU > 85% before start; abort if calibration overhead pushes scheduler tick miss beyond approved CAL-006/007 bounds | PROPOSED | Not a CAL pass criterion; safety/abort guard. |
| Memory safety limit | Do not run if available RAM < 2 GB; abort on OOM/error | PROPOSED | Machine has ~15.7 GB total. |
| GPU monitoring overhead | Bounded nvidia-smi query per tick or approved cadence; treat >500ms p95 as FAIL per CAL-005 proposal | MEASURED evidence small in smoke; LIMIT PROPOSED | No GPU load induced. |
| Disk monitoring overhead | PDH read per tick; observed 0.51-0.78ms post-init in bounded smoke (not calibration) | MEASURED (smoke) / limit PROPOSED | Init sample may be UNAVAILABLE. |
| Process snapshot overhead | Async every 30s; nonblocking; must not cause tick miss | MEASURED plumbing only (smoke) | Stale/ERROR must be explicit. |
| Output disk space | >= 100 MB free for raw JSONL/summaries/manifests | PROPOSED | Small artifacts expected. |
| Max restart attempts | Bounded by existing responder policy; no unbounded restart storm | EXISTING POLICY (verify before run) | Abort on restart storm. |
| Failure/abort conditions | See CALIBRATION_STOP_CONDITIONS.json (STOP-001..013) | PROPOSED | Any hard stop => abort, preserve evidence. |

## OD-05 note
No OD-05 values measured or proposed. `probe_interval_n`, `r_max`, `wall_time_cap_s` remain UNSET/MEASUREMENT_REQUIRED.

## Approval needed
Resource/budget proposal requires explicit project-owner approval before any live calibration authorization.
