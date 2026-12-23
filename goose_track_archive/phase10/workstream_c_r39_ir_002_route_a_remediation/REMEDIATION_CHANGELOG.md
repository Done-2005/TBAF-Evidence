# R39-IR-002 Route A Remediation Changelog

## Decision
`PROTOCOL_OWNER_DECISION = ROUTE_A_BOUNDED_TECHNICAL_HARDENING` (protocol-owner authorized). Bounded scope A-01..A-07 only.

## Base
Copied `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/` to `.../workstream_c_r39_ir_002_route_a_remediation/run_002_impl/` (historical C-R3.9 artifacts untouched).

## Changes
- A-01 `run002_config.py`: added nested object type checks and unknown-key rejection for `statistical_rules`, `statistical_rules.drift`, `breach_classification`; retained fixed top-level allowlist. Existing locked values/semantics unchanged.
- A-02 `run002_analysis.py::_validate_block`: reject unknown block keys; require string non-empty block_id/pair_id; reject negative scheduled/actual timer ticks; reject unknown timer tick keys.
- A-03 `run002_analysis.py::_validate_warm_cell_meta`: reject unknown cell/probe keys (allow internal `schedule` key); reject negative probe indices; validate basic field types (cell_id/metric/context_role/min_units_per_block/timer_ticks_required).
- A-04 `run002_analysis.py::_validate_gates`: reject unknown gate names and unknown gate-record keys.
- A-05 `run002_analysis.py::analyze_run/_collect_pairs`: reject unknown input top-level keys and unknown per-schedule keys; require string non-empty pair_id.
- A-06 `run002_stats.py::_finite`: explicit bool/type rejection for numeric inputs (test-locked).
- A-07 `run002_report.py::build_report`: fail closed for malformed provenance/known result shapes (comparisons/gates/family/limitations/decision_reasons/comparison required fields when present); preserves legacy-shaped report objects that do not use canonical comparisons.
- Tests: added `tests/test_c_r3_9_route_a.py` (25 targeted regressions).

## Not changed
No run002_runner.py, run002_drift.py, statistical formulas, gates, CV/A7 logic, thresholds, or controlling lock.
