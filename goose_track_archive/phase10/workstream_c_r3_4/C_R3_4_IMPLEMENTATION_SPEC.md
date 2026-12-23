# C-R3.4 Implementation Spec

## Scope
Documentary/static/synthetic remediation only. No protocol changes. No execution.

## Key code changes
- `run002_analysis.py`: per-schedule paired-ratio bootstrap CI + MME computed independently for SCHEDULE_A and SCHEDULE_B. `per_schedule_ci_ok` and `per_schedule_mme_ok_all` required. Same-sign required. Pooled bootstrap retained as `pooled_descriptive_only` and NOT a winner gate. Fallback blocks validated. Probe spacing consistency checked. `timer_ticks_required` check supported. CV method records `AMB_002_UNRESOLVED`.
- `run002_config.py`: rejects unknown top-level config fields (fail-closed). Preserves prior C-R2.2/C-R3.3 validation.
- `run002_runner.py`: unchanged boundary behavior (refuses --execute; requires --dry-run-validate for --input).

## Non-changes
- No CI method/level/resampling-unit change.
- No favorable-direction definition change.
- No p-value/Holm winner gate added.
- No AMB-001/AMB-002 fabricated resolution.
- No real execution path.
