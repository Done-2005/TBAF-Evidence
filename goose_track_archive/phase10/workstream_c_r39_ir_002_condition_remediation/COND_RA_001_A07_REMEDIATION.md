# COND-RA-001 Remediation — A-07 Canonical Report Validation

## Condition
COND-RA-001 (MEDIUM, blocks closure): A-07 report validation accepted dicts missing canonical fields when fields were absent (legacy compatibility), leaving partial malformed-shape gap.

## Controlling contract basis
Canonical C-R3.9 run_002 analysis result shape is defined by `run002_analysis.analyze_run()` output (schema `phase10.workstream_c.run_002.analysis.v2_c_r3_9`). Required canonical fields used by report builder/contract: `schema, run_id, gates, family, comparisons, descriptive_or_excluded, overall_decision, overall_winner_candidate, overall_winner_declared, limitations, execution_performed, execution_authorized, pilot_authorized, run_002_authorization`.

No schema was invented beyond the existing `analyze_run` contract; validation was tightened to require those canonical fields.

## Change (smallest safe correction)
File: `run_002_impl/run002_report.py`
- Added `CANONICAL_ANALYSIS_REQUIRED_FIELDS` derived from `analyze_run` output contract.
- `build_report` now fails closed when any required canonical field is missing.
- Retains and enforces type/shape validation for canonical fields (comparisons list + required comparison keys/shapes, gates/family dicts, descriptive_or_excluded/limitations/decision_reasons lists, run_id/overall_decision strings, booleans/flags, schema/value constraints for execution authorization flags).
- No separate legacy-compatibility path was added; incomplete legacy-shaped dicts are not accepted as valid C-R3.9 canonical analysis results.

## Tests
- `tests/test_c_r3_9_route_a.py`: added `test_a07_report_rejects_missing_required_canonical_field` and `test_a07_report_rejects_noncanonical_minimal_legacy_shape`; retained malformed-type/shape rejection tests and valid canonical regression.
- `tests/test_c_r3_8.py::test_report_contains_amendment_and_no_execution_no_pvalues`: updated to pass a valid canonical-shaped C-R3.9 analysis result (same report metadata assertions) because the prior minimal legacy-shaped dict is not a canonical C-R3.9 analysis result under the tightened contract.

## What did not change
No A-01..A-06 logic changes. No stats/A7/CV/gate/schedule/descriptive-only/execution-authorization semantics changed.
