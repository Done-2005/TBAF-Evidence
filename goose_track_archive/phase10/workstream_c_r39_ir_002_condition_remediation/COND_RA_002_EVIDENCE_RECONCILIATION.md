# COND-RA-002 Evidence Reconciliation

## Issue
Independent review found `REGRESSION_TEST_RESULTS.json` claimed 105 passed / 0 failed but `TEST_OUTPUTS/regression_pytest.txt` in the remediation package contained an earlier failing run (`2 failed, 103 passed`). An independent rerun produced 105 passed.

## Preservation
The original immutable remediation package and its historical output were NOT modified:
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r39_ir_002_route_a_remediation/REMEDIATION_MANIFEST.sha256` (SHA-256 `8e0e50c668719f8dd570ea8d60d96f851b56b935b557bcef16acfeba508bd470`, verified before use)
- Original `TEST_OUTPUTS/regression_pytest.txt` remains unchanged in that package.

## Reconciliation
This new superseding package captures fresh final outputs after the COND-RA-001 correction:
- Targeted: `TEST_OUTPUTS/targeted_pytest.txt` / `.exit` — 27 passed, 0 failed, exit 0.
- Regression: `TEST_OUTPUTS/regression_pytest.txt` / `.exit` — 107 passed, 0 failed, exit 0.
- Commands, exit codes, environment identity, and counts are recorded in `A07_TARGETED_TEST_RESULTS.json` and `REGRESSION_TEST_RESULTS.json`.

The captured regression output file in this package matches the recorded passing result (no failing-run artifact).
