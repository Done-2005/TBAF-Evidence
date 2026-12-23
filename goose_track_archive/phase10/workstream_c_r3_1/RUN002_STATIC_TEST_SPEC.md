# RUN_002 Static Test Spec (C-R3.1)

- Date: 2026-12-06T00:00:00+05:30
- Scope: static/synthetic-fixture verification only. No benchmark, no pilot, no smoke test, no training, no inference.

## Tests
1. `tests/test_config.py` - config validation rejects run_001/missing prereg fields/wrong winner family; accepts preparation config with explicit REQUIRED_* markers.
2. `tests/test_stats.py` - deterministic favorable_ratio direction (throughput higher better, latency lower better), bootstrap determinism, Holm adjustment, same-sign, CV.
3. `tests/test_drift.py` - STATE_DRIFT rule (flat vs pct-change drift), exhaustive breach classification table (N==0,1,2 consecutive,2 non-consecutive,3 total), sustained-sample missing-tick handling.
4. `tests/test_analysis.py` - cold metrics labeled DESCRIPTIVE_ONLY_COLD and not winner-eligible; warm candidate requires C-R2.2 rules; breach classifier.

## Command
`python -m pytest -q NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_1/run_002_impl/tests`

## Pass criteria
All tests pass. No real workload executed.
