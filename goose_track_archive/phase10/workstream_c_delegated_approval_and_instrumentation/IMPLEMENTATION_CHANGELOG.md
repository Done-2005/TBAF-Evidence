# Implementation Changelog

## Added
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/run002_monitoring.py`
  - Metric status model (`OK`/`UNAVAILABLE`/`ERROR`), no non-OK coercion to zero.
  - Monotonic-scheduled sample capture with injected clocks/collectors for deterministic tests.
  - Evaluator-compatible drift input mapping (`scheduled_t_s`,`actual_t_s`,`normalized_cpu_pct`,`missing`).
  - Evaluator-reset event classification (`missing` or `abs(actual_t_s-scheduled_t_s) > approved max_tick_delta_s`).
  - JSONL writer, JSON writer, raw-byte SHA-256 manifest builder/writer.
  - Default-deny live-capture guard (`assert_no_live_execution`).
  - Quiet-window classification helper (`classify_quiet_window`) and process snapshot record helper with limitation.
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/run002_calibration.py`
  - Cross-clock error formula (`error_s <= max(0.005*delta_ref_s, 0.250s)`).
  - Per-run calibration validation against approved thresholds (max_tick_delta_s=0.100s binding, p95<=0.050s, max<=0.100s, zero missing clock timestamps, zero exceedances, overhead limits).
  - Multi-run aggregate validation (per-run primary; pooled descriptive only / no rescue).
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_9_monitoring_calibration.py`
  - Synthetic tests: normal, delayed, missing, unavailable, collector error, threshold breach, calibration pass/fail, cross-check formula, default-deny guard, manifest/JSONL output, evaluator integration, quiet-window invalidation/reset cases.

## Modified
- None to existing evaluator/config/statistics/report logic. (`run002_drift.py`, `run002_stats.py`, `run002_analysis.py`, `run002_config.py`, `run002_report.py`, `run002_runner.py` unchanged.)

## Not changed / preserved
- All historical evidence packages unchanged.
- Controlling C-R3.9 plan lock unchanged.
