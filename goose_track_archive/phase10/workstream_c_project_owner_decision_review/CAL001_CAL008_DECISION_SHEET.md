# CAL-001..CAL-008 Decision Sheet (for Authorized Protocol/Project Owner)

Record UTC: 2026-12-11T01:31:55.095885Z
Status: PROPOSALS ONLY - NOT APPROVED. No decision promoted. No calibration authorized.

## Source
- Protocol owner decision register (manifest `76bd97436efbb22b1039a4f4720da85e08a96ed9220d9fd5e4670e0a57a88cf4`, verified 0 mismatches), status `PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION`.
- Existing delegated technical approval record is narrowly scoped to C-R3.9 addendum technical acceptance and is NOT a human/legal signature and NOT execution authorization; it does not approve CAL decisions.

## DEC-CAL-001 - calibration_repetitions_and_sample_count
- Exact existing proposal: `3 independent calibration runs x 120 tick samples per run (360 total) at approved 1.0s interval; each run as separate raw JSONL with manifest. Minimum acceptable if constrained: 2 runs x 60 samples marked REDUCED_CONFIDENCE.`
- Current authoritative status: `UNDEFINED (no protocol/calibration evidence; C-R3.9 lock has no calibration threshold)` (proposal status: PROPOSAL_ONLY_NOT_APPROVED)
- Technical rationale: Smallest defensible evidence: multiple runs expose inter-run drift; 120 samples stabilizes p95/max jitter estimate without long capture.
- Evidence: run002_drift.sustained_above_threshold requires scheduled_t_s/actual_t_s samples; no calibration artifact exists.; INSTRUMENTATION_GAP_ANALYSIS.md: no calibration routine/evidence.; Runtime closure: Windows 11 Python 3.12; no external timing reference.
- Risks/implications: Fewer samples/runs: faster but weak jitter/overhead confidence. Many more: delays prelaunch with diminishing value absent known instability. Also: using unapproved thresholds as pass/fail would create unauthorized protocol drift.
- Recommended disposition (technical, non-binding): **APPROVE_WITH_CONDITIONS** - approve only with an explicit owner record, named approver/date/scope, and confirmation values are calibration-scope bindings (not controlling-protocol amendment unless separately amended).
- Required conditions: explicit owner approval record; if numeric limits changed, update spec/checklist; no execution before separate live-calibration authorization.
- Authorized decision-maker: Authorized protocol owner / project owner (human). Final approval must be recorded by that owner; assistant recommendation is not approval.

## DEC-CAL-002 - sampling_interval_and_calibration_duration
- Exact existing proposal: `Sampling interval = 1.0s (monotonic). Per-run duration = 120s. Total ~6-8 minutes including 3 runs and brief pauses.`
- Current authoritative status: `UNDEFINED` (proposal status: PROPOSAL_ONLY_NOT_APPROVED)
- Technical rationale: 1.0s matches Windows counter granularity and quiet-window design; enough points for jitter distribution with low overhead.
- Evidence: run002_drift default max_tick_delta_s=0.1 is code default NOT approved binding.; Windows perf counters/typeperf commonly 1s granularity.
- Risks/implications: Sub-second: higher overhead/noise. >5s: misses bursty jitter/background activity. Also: using unapproved thresholds as pass/fail would create unauthorized protocol drift.
- Recommended disposition (technical, non-binding): **APPROVE_WITH_CONDITIONS** - approve only with an explicit owner record, named approver/date/scope, and confirmation values are calibration-scope bindings (not controlling-protocol amendment unless separately amended).
- Required conditions: explicit owner approval record; if numeric limits changed, update spec/checklist; no execution before separate live-calibration authorization.
- Authorized decision-maker: Authorized protocol owner / project owner (human). Final approval must be recorded by that owner; assistant recommendation is not approval.

## DEC-CAL-003 - clock_resolution_and_monotonic_consistency
- Exact existing proposal: `Report monotonic/perf_counter resolution; require <= 0.001s. Consistency check: monotonic-vs-perf_counter elapsed delta over 60s agrees within 0.5% or 250ms (whichever larger); else BLOCKED.`
- Current authoritative status: `UNDEFINED` (proposal status: PROPOSAL_ONLY_NOT_APPROVED)
- Technical rationale: 1ms resolution sufficient for 1s sampling; consistency bound catches clock-domain misuse/VM timer issues.
- Evidence: Design requires single monotonic domain for scheduled/actual ticks.; No external reference clock available (runtime closure).
- Risks/implications: Tighter: may false-fail on loaded systems. Looser: risks undetected timer skew. Also: using unapproved thresholds as pass/fail would create unauthorized protocol drift.
- Recommended disposition (technical, non-binding): **APPROVE_WITH_CONDITIONS** - approve only with an explicit owner record, named approver/date/scope, and confirmation values are calibration-scope bindings (not controlling-protocol amendment unless separately amended).
- Required conditions: explicit owner approval record; if numeric limits changed, update spec/checklist; no execution before separate live-calibration authorization.
- Authorized decision-maker: Authorized protocol owner / project owner (human). Final approval must be recorded by that owner; assistant recommendation is not approval.

## DEC-CAL-004 - scheduling_jitter_measurements_and_summary_statistics
- Exact existing proposal: `Per sample tick_delta_s = actual_t_s - scheduled_t_s (monotonic). Report n, missing, min, max, mean, median, p95, p99, max_abs, stddev; plus inter-sample interval stats. Retain raw per-sample values.`
- Current authoritative status: `UNDEFINED` (proposal status: PROPOSAL_ONLY_NOT_APPROVED)
- Technical rationale: Directly characterizes tick-delta gate used by run002_drift and reveals tails affecting sustained-breach detection.
- Evidence: run002_drift.sustained_above_threshold uses abs(actual-scheduled) <= max_tick_delta_s.; Calibration design requires jitter distribution.
- Risks/implications: Mean-only hides tails; full distribution needed for max_tick_delta binding. Also: using unapproved thresholds as pass/fail would create unauthorized protocol drift.
- Recommended disposition (technical, non-binding): **APPROVE_WITH_CONDITIONS** - approve only with an explicit owner record, named approver/date/scope, and confirmation values are calibration-scope bindings (not controlling-protocol amendment unless separately amended).
- Required conditions: explicit owner approval record; if numeric limits changed, update spec/checklist; no execution before separate live-calibration authorization.
- Authorized decision-maker: Authorized protocol owner / project owner (human). Final approval must be recorded by that owner; assistant recommendation is not approval.

## DEC-CAL-005 - sampling_overhead_measurement
- Exact existing proposal: `Measure per-sample overhead as actual_end_t_s - actual_start_t_s. Report min/max/mean/p95/max. Proposed pass: p95 <= 200ms, max <= 500ms at 1s interval (BLOCKED if exceeded).`
- Current authoritative status: `UNDEFINED` (proposal status: PROPOSAL_ONLY_NOT_APPROVED)
- Technical rationale: Overhead must be small relative to 1s interval to avoid schedule slip/perturbation; Windows CIM/PowerShell calls can be slow.
- Evidence: No collector exists; proposed collectors include subprocess/PowerShell/CIM calls which can have 100ms+ latency on Windows.
- Risks/implications: Tighter may reject viable PowerShell collector; looser risks perturbation. If exceeded require lighter collector. Also: using unapproved thresholds as pass/fail would create unauthorized protocol drift.
- Recommended disposition (technical, non-binding): **APPROVE_WITH_CONDITIONS** - approve only with an explicit owner record, named approver/date/scope, and confirmation values are calibration-scope bindings (not controlling-protocol amendment unless separately amended).
- Required conditions: explicit owner approval record; if numeric limits changed, update spec/checklist; no execution before separate live-calibration authorization.
- Authorized decision-maker: Authorized protocol owner / project owner (human). Final approval must be recorded by that owner; assistant recommendation is not approval.

## DEC-CAL-006 - missing_sample_and_timing_gap_handling_calibration
- Exact existing proposal: `Missing = collector failure or timestamp unavailable. Timing gap = abs(tick_delta_s) > approved max_tick_delta_s. Allow 0 missing clock timestamps; allow <=1 timing-gap sample per run only if max_abs <= 2x approved max_tick_delta_s and cause recorded; else FAIL/BLOCKED.`
- Current authoritative status: `UNDEFINED (run002_drift resets run on missing/tick-delta miss; no calibration-specific policy)` (proposal status: PROPOSAL_ONLY_NOT_APPROVED)
- Technical rationale: Calibration must be clean because it justifies timing trust; tiny tolerance avoids rerun churn while preserving integrity.
- Evidence: run002_drift treats missing/tick miss as run reset.; Calibration design requires fail-closed on missing raw evidence.
- Risks/implications: Zero-tolerance: reruns on benign transient. Loose tolerance: weakens schedule trust. Also: using unapproved thresholds as pass/fail would create unauthorized protocol drift.
- Recommended disposition (technical, non-binding): **APPROVE_WITH_CONDITIONS** - approve only with an explicit owner record, named approver/date/scope, and confirmation values are calibration-scope bindings (not controlling-protocol amendment unless separately amended).
- Required conditions: explicit owner approval record; if numeric limits changed, update spec/checklist; no execution before separate live-calibration authorization.
- Authorized decision-maker: Authorized protocol owner / project owner (human). Final approval must be recorded by that owner; assistant recommendation is not approval.

## DEC-CAL-007 - calibration_pass_fail_criteria
- Exact existing proposal: `PROPOSED (approval required): PASS only if (a) clock resolution <=1ms monotonic+perf_counter; (b) consistency within DEC-CAL-003; (c) missing clock timestamps=0; (d) p95 abs tick_delta_s <=0.100s and max abs <=0.250s; (e) p95 overhead <=200ms max <=500ms; (f) >=3 runs completed with >=120 samples each; (g) runtime freeze ref present and env unchanged. Else BLOCKED/FAIL.`
- Current authoritative status: `UNDEFINED (no protocol thresholds)` (proposal status: PROPOSAL_ONLY_NOT_APPROVED)
- Technical rationale: Smallest defensible set: ties tick jitter bound to code's existing 0.1s tick-delta concept as a *proposed* binding with explicit tail allowance. Not an existing approval.
- Evidence: run002_drift code default max_tick_delta_s=0.1 (NOT approved).; 1s sampling interval proposed.; No controlling-protocol numeric calibration threshold.
- Risks/implications: Stricter p95 (20ms) safer but maybe unnecessary at 1s. Looser (>250ms) risks missing drift windows. Also: using unapproved thresholds as pass/fail would create unauthorized protocol drift.
- Recommended disposition (technical, non-binding): **APPROVE_WITH_CONDITIONS** - approve only with an explicit owner record, named approver/date/scope, and confirmation values are calibration-scope bindings (not controlling-protocol amendment unless separately amended).
- Required conditions: explicit owner approval record; if numeric limits changed, update spec/checklist; no execution before separate live-calibration authorization.
- Authorized decision-maker: Authorized protocol owner / project owner (human). Final approval must be recorded by that owner; assistant recommendation is not approval.

## DEC-CAL-008 - calibration_invalidation_conditions
- Exact existing proposal: `Invalidate when: required raw artifact missing/hash mismatch; runtime freeze ref missing or env changed (package/driver/OS/Python/power-plan/hardware/collector impl change); wrong machine; clock-domain mismatch; missing timestamps; criteria fail; stale (>30 days or any env change, whichever first).`
- Current authoritative status: `UNDEFINED` (proposal status: PROPOSAL_ONLY_NOT_APPROVED)
- Technical rationale: Prevents stale/non-reproducible calibration reuse after environment drift.
- Evidence: Calibration design invalidation rules.; Runtime closure: no immutable env image; mutable environment.
- Risks/implications: No freshness limit risks stale evidence; too strict creates churn. Also: using unapproved thresholds as pass/fail would create unauthorized protocol drift.
- Recommended disposition (technical, non-binding): **APPROVE_WITH_CONDITIONS** - approve only with an explicit owner record, named approver/date/scope, and confirmation values are calibration-scope bindings (not controlling-protocol amendment unless separately amended).
- Required conditions: explicit owner approval record; if numeric limits changed, update spec/checklist; no execution before separate live-calibration authorization.
- Authorized decision-maker: Authorized protocol owner / project owner (human). Final approval must be recorded by that owner; assistant recommendation is not approval.

## Global note
Approval of CAL-001..CAL-008 does **not** authorize live calibration execution. Execution requires approved spec + runtime/corpus/budget/binding decisions + separate explicit live-calibration authorization.
