# C-R3.2 Implementation Spec

- Date: 2026-12-07T00:00:00+05:30
- Status: PREPARATION_ONLY
- RUN_002_AUTHORIZATION = NONE
- PILOT_AUTHORIZATION = NOT_GRANTED

## Purpose
Remediate C-R3.1-IR-01 findings F-001..F-004 with a versioned, end-to-end C-R2.2 analysis implementation that remains execution-denied.

## Modules
- `run002_config.py` - config validation; rejects run_001 contamination, invalid class mapping, missing fields, unresolved prelaunch values for execution.
- `run002_stats.py` - deterministic math: ratio/favorable ratio, percentile bootstrap CI, CV, exact two-sided sign-test p-value, Holm adjustment.
- `run002_drift.py` - deterministic drift percent-change check (inferential p-value pending validated method), breach classification, sustained-threshold tick validation.
- `run002_analysis.py` - end-to-end orchestration: schedule A/B validation, pair validation, per-schedule observed favorable-sign computation, drift fallback handling, family assembly, Holm adjustment, gate evaluation, deterministic decision record.
- `run002_report.py` - report object with provenance/limitations; no winner hardcoding.
- `run002_runner.py` - default-deny; validates config; optional synthetic analysis input; `--execute` always refused.

## C-R2.2 rules implemented (synthetic/static)
- Schedules: requires both `SCHEDULE_A` and `SCHEDULE_B`; computes per-schedule favorable sign from observed paired medians (no caller-supplied sign bypass).
- Winner family: warm-only 4 encode metrics; cold metrics descriptive-only.
- Favorable ratio: throughput `RTF/NRTF`; latency/cold `NRTF/RTF` (1/ratio_hat) so >1 means RTF favorable.
- MME/CI: favorable_ratio >= 1.10 and favorable_ratio CI lower >= 1.10 and CI excludes 1.0.
- Per-metric PASS: CI half-width <=10% and CV <=10%.
- Both schedules must have same favorable direction and both favorable.
- Holm family: `all_directly_comparable_warm_cell_metric_comparisons`; raw and adjusted p-values recorded; duplicate/incomplete family rejected/blocks candidate.
- Gates: pre_launch/post_run/pre_analysis/post_analysis must be present and pass.
- Drift: deterministic fitted percent-change rule; if STATE_DRIFT then STEADY_STATE_WARM invalidated and FRESH_PROCESS_WARM fallback required. Inferential slope p-value is **PENDING_VALIDATED_METHOD_REQUIRED** and **not execution-usable**.
- Secondary context: `SECONDARY_CONTEXT_ONLY` rows excluded from primary winner family.
- Run_001 config contamination rejected. Unresolved prelaunch fields reject execution.

## Not implemented / intentionally blocked
- Real benchmark execution, pilot execution, smoke/training/inference.
- Any final prelaunch numeric OD-05 values (remain REQUIRED_AT_FINAL_PRELAUNCH_LOCK).
- Validated inferential drift p-value method (pending).
