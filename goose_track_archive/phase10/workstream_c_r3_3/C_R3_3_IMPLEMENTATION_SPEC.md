# C-R3.3 Implementation Spec

## Scope
Synthetic/static remediation of C-R3.2-IR findings. No execution.

## Key behavior
- Winner decision (A10): per-metric PASS (A7) AND CI excludes 1.0 in favorable direction (favorable_ratio) AND MME (point and CI lower >=1.10) AND same favorable direction/sign in both schedules AND all mandatory gates pass AND family complete. No p-value gate.
- CV (A7): block-level CV computed from per-block medians per tokenizer side across schedules; `cv_pct=max(cv_rtf_pct,cv_nrtf_pct)`; inputs/method recorded.
- Drift: deterministic fitted percent-change; missing/malformed fallback hard-fails; no inferential p-value used.
- Malformed required inputs: hard-fail (AnalysisError/ConfigError).
- Runner: default-deny; `--execute` refused; synthetic `--input` requires `--dry-run-validate`.

## Ambiguities (execution-blocking)
- AMB-001: adjusted-p source for COND-07-04 not frozen by A10/A5.
- AMB-002: A7 CV formula/aggregation details not fully explicit.
