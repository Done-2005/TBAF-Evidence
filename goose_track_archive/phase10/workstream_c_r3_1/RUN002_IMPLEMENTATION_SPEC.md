# RUN_002 Implementation Spec (C-R3.1 Preparation)

- Date: 2026-12-06T00:00:00+05:30
- Status: PREPARATION_ONLY
- Authority: C-R2.2 accepted amendment (`AMENDMENT_CONDITIONS.json` SHA-256 `e12150da095689e63d85126c5b947233bf114a3586e8eeb3d049bec86ee1a60e`)
- RUN_002_AUTHORIZATION = NONE

## Purpose
Prepare a C-R2.2-compliant run_002 implementation/analysis/report structure for future independent review. No execution performed.

## Module separation
- `run002_config.py` - deterministic config loading/validation; rejects run_001/missing prereg fields.
- `run002_stats.py` - median/ratio/favorable_ratio/percentile bootstrap/Holm/CV helpers.
- `run002_drift.py` - STATE_DRIFT detection and C-R2.2 breach/background sustain classification.
- `run002_analysis.py` - warm/cold analysis rules, pair handling, winner-candidate checks.
- `run002_report.py` - machine-readable report object builder.
- `run002_runner.py` - validates config and refuses execution (`--execute` returns refusal).

## C-R2.2 rules represented
- Schedules: `SCHEDULE_A`, `SCHEDULE_B`.
- Warm rule: `CELL_CLASS_AND_DRIFT_RULE_V1`; micro/meso primary `STEADY_STATE_WARM`, large primary `FRESH_PROCESS_WARM`; STATE_DRIFT => FRESH_PROCESS_WARM mandatory fallback; invalidated steady-state marked.
- Alternate variants: `SECONDARY_CONTEXT_ONLY` (not pooled, not winner).
- Winner family warm-only: `encode_chars_per_s`, `encode_bytes_per_s`, `encode_docs_per_s`, `encode_latency_ms_per_input`.
- Cold metrics descriptive-only: `cold_import_time`, `cold_snapshot_load_time` (`DESCRIPTIVE_ONLY_COLD`, never winner-eligible).
- `favorable_ratio`: throughput ratio_hat; latency/cold 1/ratio_hat; favorable_ratio>1 means RTF faster.
- MME: favorable_ratio >= 1.10 (point and CI lower) and CI excludes 1.0.
- Same favorable direction in both schedules required.
- Per-metric PASS: CI half-width <=10% of block-level median and block-level CV <=10%.
- Holm family: all directly comparable warm cell-metric comparisons (alpha 0.05).
- Breach classification: N==0 ELIGIBLE; N==1 AFFECTED_CELLS_DESCRIPTIVE_ONLY; N==2 and C==1 RERUN_REQUIRED; N>=3 or (N==2 and C==2) INVALID_BACKGROUND_LOAD.
- Sustain rule: 5 consecutive scheduled 1Hz samples above threshold; missing tick/timestamp delta>0.1s breaks run.
- Missing preregistered fields: explicit REQUIRED_* markers; no nulls/no hidden defaults.

## Not claimed
- No performance validation. No operational execution validation. No pilot executed. No run_002 executed.
