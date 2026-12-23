# C-R3.9 Plan-Lock Addendum Changelog

## v1 (C-R3.9-PLAN-LOCK-ADDENDUM-v1) — 2026-12-10
- Created versioned plan-lock patch/addendum over unchanged base `C_R3_8_CONTROLLING_BENCHMARK_PLAN_LOCK.json` (SHA-256 `51da16cc27aa18936ad6e4b720271f0da43c49a6eb0283eca87e4171c088d9a9`).
- BIND-A7-001: explicitly bound per-schedule A7 CI-halfwidth gate (Schedule A and Schedule B independently evaluated; both required). Pooled A+B CI/halfwidth bound as descriptive-only/non-gating.
- BIND-HOLM-001: explicitly bound HOLM-C config/metadata removal (`holm_alpha`/`holm_family` absent/rejected; no p-value/Holm/alpha decision path; deprecated helpers non-authoritative).
- BIND-CVA-001: preserved CV-A semantics exactly (ddof=1, per-side/per-schedule, all 4 combos required, fail-closed, no pooling/ratio-CV/max-side substitute).
- BIND-DESC-001: constrained pooled/descriptive fields as non-acceptance/non-winner/non-authorization inputs.
- BIND-EXEC-001: preserved default-deny execution boundary and NOT_GRANTED/NONE authorizations.
- Recorded C-R3.9 independent review conditions R39-IR-001/R39-IR-002 without claiming closure.
- No historical artifact modified. No execution authorization granted.
