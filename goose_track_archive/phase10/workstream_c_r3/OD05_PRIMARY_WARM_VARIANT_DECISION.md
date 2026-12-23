# OD-05 Primary Warm Variant Decision (C-R3)

- Decision ID: OD-05
- Status: RESOLVED_BY_C_R3_POLICY_DECISION_PENDING_INDEPENDENT_REVIEW (documentary; not execution authorization)
- Date: 2026-12-06T00:00:00+05:30
- Scope: resolves OD-05 as a plan-lock blocker for C-R3; does not execute any benchmark.

## Decision
- Primary warm variant rule: `CELL_CLASS_AND_DRIFT_RULE_V1`.
- Micro/meso primary (`micro_chars_10`, `micro_chars_100`, `micro_chars_1000`, `meso_docs_10x100`): **STEADY_STATE_WARM**.
- Large primary (`large_docs_5x10000`): **FRESH_PROCESS_WARM**.
- STATE_DRIFT override (mandatory): if STEADY_STATE_WARM shows STATE_DRIFT (slope p < 0.05 OR fitted first-to-last probe change > 10%), the STEADY_STATE_WARM estimate for that cell is **invalid** and **FRESH_PROCESS_WARM** becomes the valid primary estimand; both are reported with the flag.
- Cold mode: `COLD_FRESH_PROCESS` is descriptive-only and never winner-eligible.

## Why appropriate
- Matches C-R2.2 statistical design section 8 and the prior recommended resolution.
- Micro/meso cells are short-lived/steady-state representative after warmup; steady-state captures warmed runtime without per-call process overhead.
- Large cells are exposed to allocator/cache/drift and memory-growth effects; fresh-process warm is the conservative primary estimand.
- Drift fallback prevents a drift-contaminated steady-state mean/median from becoming a winner input.

## Execution conditions
### STEADY_STATE_WARM
- Applies by default to micro/meso cells. Large uses FRESH_PROCESS_WARM by default.
- Block warmup units min: 5 (discarded). Measured units follow C-R2.2 unit-budget rules.
- Probe interval `probe_interval_n`: REQUIRED_NON_NULL_AT_PLAN_LOCK (integer >=1).
- Drift threshold: 10% (`drift_threshold_pct=10.0`, `drift_alpha=0.05`).
- STATE_DRIFT rule: slope p<0.05 OR fitted first-to-last probe change exceeds 10% of first probe.
- On drift: mark STEADY_STATE_WARM invalid for that cell; use FRESH_PROCESS_WARM as valid primary estimand; report both.

### FRESH_PROCESS_WARM
- Applies by default to `large_docs_5x10000` and as mandatory drift fallback for any affected cell.
- Fresh process per measured block or preregistered unit batch; no cross-unit in-process warm carryover except units inside same preregistered fresh-process batch.
- Warmup discarded as preregistered.

## Alternate variants
- Non-primary warm variant is SECONDARY_CONTEXT_ONLY when available.
- Never pooled with primary, never used for winner, never substitutes for missing primary except preregistered STATE_DRIFT fallback.

## Exact configuration/identity fields (lock-bound)
- `primary_warm_variant_rule=CELL_CLASS_AND_DRIFT_RULE_V1`
- `primary_mode_by_cell_class`: micro=STEADY_STATE_WARM, meso=STEADY_STATE_WARM, large=FRESH_PROCESS_WARM
- `state_drift_fallback=FRESH_PROCESS_WARM`
- `probe_interval_n=REQUIRED_NON_NULL_AT_PLAN_LOCK`
- `drift_threshold_pct=10.0`
- `drift_alpha=0.05`
- `r_max=REQUIRED_NON_NULL_AT_PLAN_LOCK`
- `wall_time_cap_s=REQUIRED_NON_NULL_AT_PLAN_LOCK`
- `warmup_units_min=5`
- `min_wall_time_per_unit_ms=10`
- `target_wall_time_per_unit_ms=50`

## Winner-criteria consistency (C-R2.2)
- Warm-only inferential winner family (4 encode metrics): `encode_chars_per_s`, `encode_bytes_per_s`, `encode_docs_per_s`, `encode_latency_ms_per_input`.
- Cold metrics descriptive-only (`DESCRIPTIVE_ONLY_COLD`), never winner-eligible.
- `favorable_ratio` MME >= 1.10 (point estimate and CI lower bound), favorable_ratio CI excludes 1.0, both schedules same sign.
- Per-metric PASS requires CI half-width <=10% of block-level median AND block-level CV <=10%.
- All gates pass; no cold/decode/e2e/tokens-per-second winner claims.
- This decision does not alter metric family, ratio direction, df/underpowered rules, or cold handling.

## Boundary
No benchmark/pilot executed. No execution authorized.
