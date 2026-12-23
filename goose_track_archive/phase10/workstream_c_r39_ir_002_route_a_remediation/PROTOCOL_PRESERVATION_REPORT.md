# Protocol Preservation Report (R39-IR-002 Route A)

## Scope
Bounded schema-hardening only (A-01..A-07). No statistical/benchmark semantic changes.

## Verified unchanged
- A7 estimand/bootstrap: `ratio_hat=exp(median(log(m_rtf_p/m_nrtf_p)))`, joint-pair percentile bootstrap, B=10000, seed=20261205, alpha=0.05, strict_locked default preserved (`run002_stats.py` only added explicit bool/type guard in `_finite`).
- A7 gate rule unchanged: per-schedule independent A and B both required; pooled descriptive-only not a gate (`run002_analysis.py` gate logic untouched).
- CV-A unchanged: per-side per-schedule block-level median CV ddof=1, all four required (`run002_analysis.py` CV logic untouched).
- HOLM/p-value gate remains removed: no p-values/Holm/alpha winner-decision; config rejects legacy holm_alpha/holm_family and p-value gate flags.
- Descriptive-only fields remain non-acceptance inputs.
- Default-deny execution behavior unchanged (`run002_runner.py` not modified).
- No pilot/RUN_002 authorization introduced; flags preserved NOT_GRANTED/NONE.

## Behavioral notes (bounded)
- Added fail-closed validation for unknown nested keys / wrong nested types / negative timer/probe indices / malformed report shapes in covered cases.
- `report.build_report` validation was bounded to known canonical fields when present to avoid regressing legacy C-R3.8 report test while still rejecting malformed known shapes (A-07).
- `analysis._validate_warm_cell_meta` allows internal `schedule` key injected by `analyze_run` (necessary to preserve valid behavior); unknown external keys still rejected.

## Evidence
- Targeted Route A tests: 25 passed.
- Full regression (C-R3.9/C-R3.8/C-R3.3/C-R3.4 + Route A): 105 passed.
- No real workloads executed.
