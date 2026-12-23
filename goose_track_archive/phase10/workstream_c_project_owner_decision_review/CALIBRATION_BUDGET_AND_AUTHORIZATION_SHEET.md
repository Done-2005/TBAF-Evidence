# Calibration Budget and Authorization Sheet

Record UTC: 2026-12-11T01:31:55.095885Z
Status: PROPOSAL ONLY - NOT APPROVED - NOT AUTHORIZED.

## Proposed bounded calibration resource budget (unapproved)
Source: `workstream_c_precalibration_blocker_closure/CALIBRATION_RESOURCE_BUDGET_PROPOSAL.md` (in manifest `f9af398401bf1fbf915b6fa649ae4946db52bf5198151751db37dd3eac43b9f2`).

| Item | Proposed value | Status |
|---|---|---|
| Max calibration runs | 3 (min 2 only if explicitly approved as REDUCED_CONFIDENCE) | PROPOSED |
| Sampling interval | 1.0s monotonic | PROPOSED |
| Per-run duration | 120s (120 samples) | PROPOSED |
| Inter-run pause | <=120s | PROPOSED |
| Max total wall-clock | <=15 minutes hard cap | PROPOSED |
| Max single-run wall-clock incl startup/cleanup | <=10 minutes hard cap | PROPOSED |
| Per-collector call timeout | 5s hard timeout | PROPOSED/consistent with existing smokes |
| CPU safety limit | Do not start if sustained CPU >85%; abort on CAL-bound tick miss | PROPOSED |
| Memory safety limit | Do not start if available RAM <2 GB; abort on OOM/error | PROPOSED |
| GPU monitoring overhead | Bounded nvidia-smi query; >500ms p95 treated as FAIL per CAL-005 proposal | PROPOSED |
| Disk monitoring overhead | PDH read per tick; smoke-observed 0.51-0.78ms post-init (measured smoke, not calibration) | MEASURED smoke / limit PROPOSED |
| Process snapshot overhead | Async every 30s; nonblocking | PROPOSED |
| Output disk space | >=100 MB free | PROPOSED |
| Max restart attempts | Bounded by existing responder policy; no restart storm | EXISTING POLICY/PROPOSED |
| Stop conditions | STOP-001..STOP-013 (see calibration decision package) | PROPOSED |

## Remaining unresolved values
- CAL-001..CAL-008 approvals (all proposed).
- Final approved overhead/jitter/pass-fail bounds (CAL-005/CAL-007).
- Runtime freeze/accepted-risk decision.
- Corpus legal/use/redistribution/freeze-owner decisions.
- OD-05 numeric values remain UNSET (not measured here).
- Explicit live-calibration authorization.

## Separate explicit authorization template (must be completed by authorized owner; not an authorization)
```json
{
  "record_type": "BOUNDED_LIVE_CALIBRATION_AUTHORIZATION",
  "status": "DRAFT_NOT_AUTHORIZED",
  "authorized_by_name_role": "<REQUIRED>",
  "authorized_utc": "<REQUIRED>",
  "machine_target_identity": "<REQUIRED: hostname/model/OS/Python/runtime-freeze-ref>",
  "scope": "BOUNDED_CALIBRATION_ONLY",
  "explicitly_authorized": ["bounded calibration per approved spec only"],
  "explicitly_not_authorized": ["quiet-window capture","OD-05 measurement","benchmark","RUN_002","pilot","training","inference","Workstream D","Workstream E","continuous monitoring"],
  "approved_spec_reference": "<REQUIRED: path + SHA-256>",
  "approved_cal_decisions": ["CAL-001","CAL-002","CAL-003","CAL-004","CAL-005","CAL-006","CAL-007","CAL-008"],
  "approved_start_window_utc": "<REQUIRED>",
  "max_duration_minutes": "<REQUIRED>",
  "authorized_operator": "<REQUIRED>",
  "stop_authority": "<REQUIRED>",
  "evidence_destination_path": "<REQUIRED>",
  "resource_budget_reference": "<REQUIRED>",
  "abort_conditions_reference": "CALIBRATION_STOP_CONDITIONS.json (approved version)",
  "confirmation_bounded_calibration_only": "<REQUIRED: YES>",
  "pilot_authorization": "NOT_GRANTED",
  "run_002_authorization": "NONE"
}
```

## Boundary
This sheet does **not** authorize execution. Approval of protocol decisions does **not** authorize live execution.
