# C-R3.9 Plan-Lock Addendum (Versioned)

## Status
- Addendum ID: `C-R3.9-PLAN-LOCK-ADDENDUM-v1`
- Verdict: `C_R3_9_PLAN_LOCK_ADDENDUM_READY_FOR_INDEPENDENT_REVIEW` (documentary only; **not** independent acceptance; **not** execution authorization)
- `PILOT_AUTHORIZATION = NOT_GRANTED`
- `RUN_002_AUTHORIZATION = NONE`
- Workstream D/E: NOT STARTED

## Base lock (authoritative, unchanged)
- Path: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_8/C_R3_8_CONTROLLING_BENCHMARK_PLAN_LOCK.json`
- Version/ID: `C-R3.8-CONTROLLING-BENCHMARK_PLAN-LOCK` (schema `phase10.workstream_c.c_r3_8.controlling_benchmark_plan_lock.v1`)
- Raw-byte SHA-256: `51da16cc27aa18936ad6e4b720271f0da43c49a6eb0283eca87e4171c088d9a9`
- Bytes: `7861`
- Preserved unchanged: YES (no in-place edit)

Historical reference (unchanged): `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_4/C_R3_4_PLAN_LOCK.json` (SHA-256 `35c24337ba80d672b6af639f4d5da439888bc07d7ff76d658a31a94f45e0c5de`).

## Controlling sources inspected (actual hashes)
- C-R3.8 controlling lock + C-R3.8 formal amendment/approval/A7/CV-A/HOLM specs.
- C-R3.4 historical plan lock.
- C-R3.9 A7/HOLM/CV-A specs, plan-lock impact/bindings, source traceability, remediation report, execution boundary, outstanding blockers, manifest.
- C-R3.9 independent review report/manifest/findings/A7/HOLM/CV-A/malformed-input/execution/plan-lock assessments.
- C-R3.9 implementation code (`run002_stats.py`, `run002_analysis.py`, `run002_config.py`, `run002_report.py`, `run002_runner.py`).
No controlling-source ambiguity found.

## Binding changes (versioned patch/addendum; base preserved)
1. **BIND-A7-001 (A7 per-schedule CI halfwidth gate, normative):** binds approved estimand `ratio_hat=exp(median(log(m_rtf_p/m_nrtf_p)))`; joint matched-pair resampling independently within Schedule A and B; B=10000; seed=20261205; 95% percentile; exponentiated endpoints; existing halfwidth formula; inclusive `<=10%`. **Both SCHEDULE_A and SCHEDULE_B must pass independently per eligible warm metric.** Pooled A+B CI/halfwidth is descriptive-only and MUST NOT influence pass/fail, winner candidacy, winner selection, or execution authorization. Missing/malformed/non-finite/nonpositive/mismatched/insufficient evidence fails closed.
2. **BIND-HOLM-001 (HOLM-C removal, normative):** `holm_alpha`/`holm_family` forbidden/absent (legacy presence rejected). No raw/adjusted p-values, no Holm sequence/decision, no alpha decision threshold for winner selection. Deprecated helpers non-authoritative/unreachable from decision path. 4-metric transparency scope retained only; not a winner criterion. No new winner criterion.
3. **BIND-CVA-001 (CV-A preserved, normative):** ddof=1 block-level median CV per side/per schedule; all four combos (A/RTF,A/NRTF,B/RTF,B/NRTF) required; no pooling/ratio-CV/max-side substitute; fail closed; legacy pooled CV descriptive-only. No threshold/semantic change.
4. **BIND-DESC-001 (descriptive-only constraint, normative):** pooled A+B A7 and legacy pooled CV fields explicitly descriptive-only/non-gating/non-authorizing.
5. **BIND-EXEC-001 (execution boundary preserved, normative):** default-deny/execute-refusal preserved; no execution authorization granted.

## A7 / HOLM-C / CV-A / descriptive-only verification (static)
- A7: per-schedule fields/gate bound to C-R3.9 implementation (`a7_halfwidth_by_schedule.*`, `a7_halfwidth_gate_pass`, `per_metric_pass` requires A7 gate AND `cv_ok`); pooled `pooled_descriptive_only` is descriptive-only. PASS (documentary binding).
- HOLM-C: config rejects `holm_alpha`/`holm_family`; no p-value/Holm/alpha decision path; 4-metric scope retained; no new winner criterion. PASS.
- CV-A: preserved exactly; CV_SCHEDULE_ERROR hardening retained; legacy pooled CV descriptive-only. PASS.
- Descriptive-only: explicit field list + prohibition recorded. PASS.

## C-R3.9 independent-review condition disposition
- R39-IR-001 (OBSERVATION): documented; pooled legacy top-level CI descriptive mirrors remain non-gating (no bypass found). No closure claim beyond observed non-use.
- R39-IR-002 (OBSERVATION): PARTIAL/OPEN. Nested malformed-input/schema hardening bounded; exhaustive adversarial nested-schema fuzzing not performed; no complete schema-hardening closure claimed. Carried forward as blocker/risk.

## Static validation results
- Base lock hash verified unchanged. PASS.
- Source refs hashes/bytes verified. PASS.
- No conflicting duplicate bindings. PASS.
- No pooled A+B/descriptive field designated as acceptance input. PASS.
- No Holm/p-value/alpha decision gate reintroduced. PASS.
- A7 Schedule A and B both mandatory. PASS.
- CV-A four-combination independently enforced/preserved. PASS.
- Existing non-Holm gates preserved. PASS.
- Authorization default-deny preserved. PASS.

## Outstanding operational blockers (execution not authorized)
- Independent review of this addendum required.
- OD-05 numeric ceiling unresolved.
- `PILOT_VARIANCE_AND_BUDGET.json` missing.
- Runtime environment hashes unresolved.
- Instrumentation calibration evidence missing.
- Quiet-window/background-load evidence missing.
- Corpus/workload readiness and license/manifest freeze unresolved.
- Nested malformed-input/schema hardening partial (R39-IR-002 / C-R3.4-IR-F-003 class).
- Complete approved controlling prelaunch bindings/final prelaunch lock incomplete.
- Separate explicit pilot authorization and separate explicit RUN_002 authorization remain required.

## Execution boundary
This addendum does **not** authorize pilot execution, RUN_002 execution, real workloads, training, inference, Workstream D, or Workstream E.
