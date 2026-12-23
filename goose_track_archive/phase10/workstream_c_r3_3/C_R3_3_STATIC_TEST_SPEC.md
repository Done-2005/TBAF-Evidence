# C-R3.3 Static Test Spec

All tests synthetic/static only. No real workloads/benchmarks/training/inference. No --execute.

## Cases
- F-002: `test_no_pvalue_gate_in_winner_decision` proves no p-value/sign-test/Holm gate affects winner; config rejects `p_value_winner_gate=true`.
- F-003: `test_cv_uses_block_level_medians_not_pair_ratios` and `test_cv_block_level_definition_fails_when_block_medians_variable` prove block-level median CV is used (variable block medians fail even where pair-ratio view would differ); boundary check included.
- F-004: `test_malformed_warm_cell_hard_fails`, `test_missing_fallback_after_drift_hard_fails`, `test_missing_schedule_hard_fails` prove fail-closed behavior.
- A10: MME/CI-lower boundary (`test_ci_lower_below_1_10_fails_even_if_point_above`, `test_mme_boundary_exact`), opposite schedule directions fail.
- Drift: breach boundaries and missing tick reset.
- F-007: runner refuses --execute; requires --dry-run-validate for synthetic --input; report marks no execution/authorizations none.
- Config: run_001 contamination rejected; unresolved prelaunch rejects execution.
