# Calibration Decision Reconciliation (Documentary)

Record UTC: 2026-12-11T01:21:55.809430Z
Scope: read-only reconciliation of existing CAL-001..CAL-008 proposals. No calibration performed. No proposals promoted to approved decisions.

## Sources (verified)
- Post-smoke readiness package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_post_smoke_readiness/` (manifest SHA-256 `be8549e3adb702510069230ae4fe32994a00d4025141c201a246c2f60b5d6d3e`, 7 entries, 0 mismatches).
- Protocol owner decisions package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_owner_decisions/` (manifest SHA-256 `76bd97436efbb22b1039a4f4720da85e08a96ed9220d9fd5e4670e0a57a88cf4`, 6 entries, 0 mismatches).
- Decision register source: `.../PROTOCOL_OWNER_DECISION_REGISTER.json` (status `PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION`; all decisions require protocol owner approval).
- Controlling lock: `C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK` SHA-256 `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5` (execution not authorized).

## CAL-001..CAL-008 reconciliation
### DEC-CAL-001 - calibration_repetitions_and_sample_count
- Source: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_owner_decisions/PROTOCOL_OWNER_DECISION_REGISTER.json` (decision id `DEC-CAL-001`, area `CALIBRATION`)
- Exact proposed value/policy text: `3 independent calibration runs x 120 tick samples per run (360 total) at approved 1.0s interval; each run as separate raw JSONL with manifest. Minimum acceptable if constrained: 2 runs x 60 samples marked REDUCED_CONFIDENCE.`
- Current status: `PROPOSAL_ONLY_NOT_APPROVED` (register status: `PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION`; `requires_protocol_owner_approval=true`)
- Current authoritative status (from source): `UNDEFINED (no protocol/calibration evidence; C-R3.9 lock has no calibration threshold)`
- Technical rationale (source): Smallest defensible evidence: multiple runs expose inter-run drift; 120 samples stabilizes p95/max jitter estimate without long capture.
- Evidence supporting (source): run002_drift.sustained_above_threshold requires scheduled_t_s/actual_t_s samples; no calibration artifact exists.; INSTRUMENTATION_GAP_ANALYSIS.md: no calibration routine/evidence.; Runtime closure: Windows 11 Python 3.12; no external timing reference.
- Alternative consequences (source): Fewer samples/runs: faster but weak jitter/overhead confidence. Many more: delays prelaunch with diminishing value absent known instability.
- Unresolved ambiguity: No explicit human/protocol-owner approval record exists in evidence.
- Affects controlling protocol or operational implementation: Operational implementation binding (calibration procedure/evidence acceptance) only; does not amend C-R3.9 statistical/control definitions. However it can gate execution-readiness decisions and must not be treated as controlling-protocol amendment.
- Explicit approval required: YES - separate protocol-owner approval required before any live calibration. Also requires separate execution-spec approval and separate live-calibration authorization.

### DEC-CAL-002 - sampling_interval_and_calibration_duration
- Source: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_owner_decisions/PROTOCOL_OWNER_DECISION_REGISTER.json` (decision id `DEC-CAL-002`, area `CALIBRATION`)
- Exact proposed value/policy text: `Sampling interval = 1.0s (monotonic). Per-run duration = 120s. Total ~6-8 minutes including 3 runs and brief pauses.`
- Current status: `PROPOSAL_ONLY_NOT_APPROVED` (register status: `PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION`; `requires_protocol_owner_approval=true`)
- Current authoritative status (from source): `UNDEFINED`
- Technical rationale (source): 1.0s matches Windows counter granularity and quiet-window design; enough points for jitter distribution with low overhead.
- Evidence supporting (source): run002_drift default max_tick_delta_s=0.1 is code default NOT approved binding.; Windows perf counters/typeperf commonly 1s granularity.
- Alternative consequences (source): Sub-second: higher overhead/noise. >5s: misses bursty jitter/background activity.
- Unresolved ambiguity: No explicit human/protocol-owner approval record exists in evidence.
- Affects controlling protocol or operational implementation: Operational implementation binding (calibration procedure/evidence acceptance) only; does not amend C-R3.9 statistical/control definitions. However it can gate execution-readiness decisions and must not be treated as controlling-protocol amendment.
- Explicit approval required: YES - separate protocol-owner approval required before any live calibration. Also requires separate execution-spec approval and separate live-calibration authorization.

### DEC-CAL-003 - clock_resolution_and_monotonic_consistency
- Source: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_owner_decisions/PROTOCOL_OWNER_DECISION_REGISTER.json` (decision id `DEC-CAL-003`, area `CALIBRATION`)
- Exact proposed value/policy text: `Report monotonic/perf_counter resolution; require <= 0.001s. Consistency check: monotonic-vs-perf_counter elapsed delta over 60s agrees within 0.5% or 250ms (whichever larger); else BLOCKED.`
- Current status: `PROPOSAL_ONLY_NOT_APPROVED` (register status: `PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION`; `requires_protocol_owner_approval=true`)
- Current authoritative status (from source): `UNDEFINED`
- Technical rationale (source): 1ms resolution sufficient for 1s sampling; consistency bound catches clock-domain misuse/VM timer issues.
- Evidence supporting (source): Design requires single monotonic domain for scheduled/actual ticks.; No external reference clock available (runtime closure).
- Alternative consequences (source): Tighter: may false-fail on loaded systems. Looser: risks undetected timer skew.
- Unresolved ambiguity: No explicit human/protocol-owner approval record exists in evidence.
- Affects controlling protocol or operational implementation: Operational implementation binding (calibration procedure/evidence acceptance) only; does not amend C-R3.9 statistical/control definitions. However it can gate execution-readiness decisions and must not be treated as controlling-protocol amendment.
- Explicit approval required: YES - separate protocol-owner approval required before any live calibration. Also requires separate execution-spec approval and separate live-calibration authorization.

### DEC-CAL-004 - scheduling_jitter_measurements_and_summary_statistics
- Source: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_owner_decisions/PROTOCOL_OWNER_DECISION_REGISTER.json` (decision id `DEC-CAL-004`, area `CALIBRATION`)
- Exact proposed value/policy text: `Per sample tick_delta_s = actual_t_s - scheduled_t_s (monotonic). Report n, missing, min, max, mean, median, p95, p99, max_abs, stddev; plus inter-sample interval stats. Retain raw per-sample values.`
- Current status: `PROPOSAL_ONLY_NOT_APPROVED` (register status: `PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION`; `requires_protocol_owner_approval=true`)
- Current authoritative status (from source): `UNDEFINED`
- Technical rationale (source): Directly characterizes tick-delta gate used by run002_drift and reveals tails affecting sustained-breach detection.
- Evidence supporting (source): run002_drift.sustained_above_threshold uses abs(actual-scheduled) <= max_tick_delta_s.; Calibration design requires jitter distribution.
- Alternative consequences (source): Mean-only hides tails; full distribution needed for max_tick_delta binding.
- Unresolved ambiguity: No explicit human/protocol-owner approval record exists in evidence.
- Affects controlling protocol or operational implementation: Operational implementation binding (calibration procedure/evidence acceptance) only; does not amend C-R3.9 statistical/control definitions. However it can gate execution-readiness decisions and must not be treated as controlling-protocol amendment.
- Explicit approval required: YES - separate protocol-owner approval required before any live calibration. Also requires separate execution-spec approval and separate live-calibration authorization.

### DEC-CAL-005 - sampling_overhead_measurement
- Source: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_owner_decisions/PROTOCOL_OWNER_DECISION_REGISTER.json` (decision id `DEC-CAL-005`, area `CALIBRATION`)
- Exact proposed value/policy text: `Measure per-sample overhead as actual_end_t_s - actual_start_t_s. Report min/max/mean/p95/max. Proposed pass: p95 <= 200ms, max <= 500ms at 1s interval (BLOCKED if exceeded).`
- Current status: `PROPOSAL_ONLY_NOT_APPROVED` (register status: `PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION`; `requires_protocol_owner_approval=true`)
- Current authoritative status (from source): `UNDEFINED`
- Technical rationale (source): Overhead must be small relative to 1s interval to avoid schedule slip/perturbation; Windows CIM/PowerShell calls can be slow.
- Evidence supporting (source): No collector exists; proposed collectors include subprocess/PowerShell/CIM calls which can have 100ms+ latency on Windows.
- Alternative consequences (source): Tighter may reject viable PowerShell collector; looser risks perturbation. If exceeded require lighter collector.
- Unresolved ambiguity: No explicit human/protocol-owner approval record exists in evidence.
- Affects controlling protocol or operational implementation: Operational implementation binding (calibration procedure/evidence acceptance) only; does not amend C-R3.9 statistical/control definitions. However it can gate execution-readiness decisions and must not be treated as controlling-protocol amendment.
- Explicit approval required: YES - separate protocol-owner approval required before any live calibration. Also requires separate execution-spec approval and separate live-calibration authorization.

### DEC-CAL-006 - missing_sample_and_timing_gap_handling_calibration
- Source: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_owner_decisions/PROTOCOL_OWNER_DECISION_REGISTER.json` (decision id `DEC-CAL-006`, area `CALIBRATION`)
- Exact proposed value/policy text: `Missing = collector failure or timestamp unavailable. Timing gap = abs(tick_delta_s) > approved max_tick_delta_s. Allow 0 missing clock timestamps; allow <=1 timing-gap sample per run only if max_abs <= 2x approved max_tick_delta_s and cause recorded; else FAIL/BLOCKED.`
- Current status: `PROPOSAL_ONLY_NOT_APPROVED` (register status: `PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION`; `requires_protocol_owner_approval=true`)
- Current authoritative status (from source): `UNDEFINED (run002_drift resets run on missing/tick-delta miss; no calibration-specific policy)`
- Technical rationale (source): Calibration must be clean because it justifies timing trust; tiny tolerance avoids rerun churn while preserving integrity.
- Evidence supporting (source): run002_drift treats missing/tick miss as run reset.; Calibration design requires fail-closed on missing raw evidence.
- Alternative consequences (source): Zero-tolerance: reruns on benign transient. Loose tolerance: weakens schedule trust.
- Unresolved ambiguity: No explicit human/protocol-owner approval record exists in evidence.
- Affects controlling protocol or operational implementation: Operational implementation binding (calibration procedure/evidence acceptance) only; does not amend C-R3.9 statistical/control definitions. However it can gate execution-readiness decisions and must not be treated as controlling-protocol amendment.
- Explicit approval required: YES - separate protocol-owner approval required before any live calibration. Also requires separate execution-spec approval and separate live-calibration authorization.

### DEC-CAL-007 - calibration_pass_fail_criteria
- Source: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_owner_decisions/PROTOCOL_OWNER_DECISION_REGISTER.json` (decision id `DEC-CAL-007`, area `CALIBRATION`)
- Exact proposed value/policy text: `PROPOSED (approval required): PASS only if (a) clock resolution <=1ms monotonic+perf_counter; (b) consistency within DEC-CAL-003; (c) missing clock timestamps=0; (d) p95 abs tick_delta_s <=0.100s and max abs <=0.250s; (e) p95 overhead <=200ms max <=500ms; (f) >=3 runs completed with >=120 samples each; (g) runtime freeze ref present and env unchanged. Else BLOCKED/FAIL.`
- Current status: `PROPOSAL_ONLY_NOT_APPROVED` (register status: `PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION`; `requires_protocol_owner_approval=true`)
- Current authoritative status (from source): `UNDEFINED (no protocol thresholds)`
- Technical rationale (source): Smallest defensible set: ties tick jitter bound to code's existing 0.1s tick-delta concept as a *proposed* binding with explicit tail allowance. Not an existing approval.
- Evidence supporting (source): run002_drift code default max_tick_delta_s=0.1 (NOT approved).; 1s sampling interval proposed.; No controlling-protocol numeric calibration threshold.
- Alternative consequences (source): Stricter p95 (20ms) safer but maybe unnecessary at 1s. Looser (>250ms) risks missing drift windows.
- Unresolved ambiguity: Contains proposed numeric/threshold values not approved by controlling protocol/owner. No explicit human/protocol-owner approval record exists in evidence.
- Affects controlling protocol or operational implementation: Operational implementation binding (calibration procedure/evidence acceptance) only; does not amend C-R3.9 statistical/control definitions. However it can gate execution-readiness decisions and must not be treated as controlling-protocol amendment.
- Explicit approval required: YES - separate protocol-owner approval required before any live calibration. Also requires separate execution-spec approval and separate live-calibration authorization.

### DEC-CAL-008 - calibration_invalidation_conditions
- Source: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_owner_decisions/PROTOCOL_OWNER_DECISION_REGISTER.json` (decision id `DEC-CAL-008`, area `CALIBRATION`)
- Exact proposed value/policy text: `Invalidate when: required raw artifact missing/hash mismatch; runtime freeze ref missing or env changed (package/driver/OS/Python/power-plan/hardware/collector impl change); wrong machine; clock-domain mismatch; missing timestamps; criteria fail; stale (>30 days or any env change, whichever first).`
- Current status: `PROPOSAL_ONLY_NOT_APPROVED` (register status: `PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION`; `requires_protocol_owner_approval=true`)
- Current authoritative status (from source): `UNDEFINED`
- Technical rationale (source): Prevents stale/non-reproducible calibration reuse after environment drift.
- Evidence supporting (source): Calibration design invalidation rules.; Runtime closure: no immutable env image; mutable environment.
- Alternative consequences (source): No freshness limit risks stale evidence; too strict creates churn.
- Unresolved ambiguity: No explicit human/protocol-owner approval record exists in evidence.
- Affects controlling protocol or operational implementation: Operational implementation binding (calibration procedure/evidence acceptance) only; does not amend C-R3.9 statistical/control definitions. However it can gate execution-readiness decisions and must not be treated as controlling-protocol amendment.
- Explicit approval required: YES - separate protocol-owner approval required before any live calibration. Also requires separate execution-spec approval and separate live-calibration authorization.

## Reconciliation conclusion
- All CAL-001..CAL-008 remain **proposals only**. No approval record exists. No proposal is promoted.
- Live calibration remains **NOT AUTHORIZED** (`PILOT_AUTHORIZATION=NOT_GRANTED`, `RUN_002_AUTHORIZATION=NONE`).
- Any use of proposed numeric thresholds in an execution spec must be labeled PROPOSED/UNAPPROVED until explicitly approved.
