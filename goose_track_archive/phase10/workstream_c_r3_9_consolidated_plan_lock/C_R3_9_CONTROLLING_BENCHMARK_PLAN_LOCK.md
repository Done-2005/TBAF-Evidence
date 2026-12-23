# C-R3.9 Controlling Benchmark Plan-Lock (Consolidated Successor)

**Identity:** C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK  
**Schema:** phase10.workstream_c.c_r3_9.controlling_benchmark_plan_lock.v1  
**Status:** READY_FOR_INDEPENDENT_REVIEW_NOT_ACCEPTED_NOT_EXECUTION_AUTHORIZATION

## Purpose
Self-contained consolidated controlling protocol artifact combining the unchanged C-R3.8 base lock and the independently accepted C-R3.9 plan-lock addendum, so future readers do not manually merge base+addendum. This resolves F-ADDREV-002 by creation of a successor artifact; the successor itself requires independent review.

## Authorization boundary (preserved)
- `PILOT_AUTHORIZATION = NOT_GRANTED`
- `RUN_002_AUTHORIZATION = NONE`
- Execution authorized: **false**. Workstream D/E: **not started**.
- This is a protocol-control artifact only. It does **not** authorize pilot, RUN_002, real workloads, training, inference, Workstream D, or Workstream E.

## Source authority (verified)
- Base: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_8/C_R3_8_CONTROLLING_BENCHMARK_PLAN_LOCK.json` (SHA-256 `51da16cc27aa18936ad6e4b720271f0da43c49a6eb0283eca87e4171c088d9a9`, 7861 bytes, unchanged)
- Addendum: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_plan_lock_addendum/PLAN_LOCK_ADDENDUM.json` (C-R3.9-PLAN-LOCK-ADDENDUM-v1, manifest SHA-256 `2be89a98d5207e07b99578d0fccb93c24b629f1d41828ad1fe390df0955b5aa6`, unchanged)
- Addendum independent review: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_plan_lock_addendum_independent_review` verdict `C_R3_9_PLAN_LOCK_ADDENDUM_ACCEPTED_WITH_CONDITIONS` (manifest SHA-256 `809319ae7c420a2d3087c888a02e4ddda0d599d69f7974d0cff45ab0428c97a2`)
- C-R3.9 implementation review: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_independent_review` verdict `C_R3_9_ACCEPTED_WITH_CONDITIONS` (manifest SHA-256 `e94d10f68f11086090ab519413ce4304fde5d93be9e9e0c73979e6c297902d8a`)

## Precedence
1. This consolidated successor (when/if independently accepted) is the single controlling interpretation.
2. C-R3.9 addendum controls over C-R3.8 only for expressly amended bindings (A7 per-schedule gate, HOLM-C removal, descriptive-only constraint).
3. C-R3.8 base lock controls all non-amended requirements.
4. C-R3.4 historical only.

## Bound amendments (normative)
### BIND-A7-001 (A7 per-schedule CI halfwidth)
- Estimand: `ratio_hat=exp(median(log(m_rtf_p/m_nrtf_p)))` (forbidden: ratio of independent block medians).
- Joint matched-pair resampling independently within Schedule A and Schedule B (no cross-schedule mixing). B=10000, seed=20261205, 95% percentile, exponentiated endpoints.
- Halfwidth: `((CI_upper-CI_lower)/2)/ratio_hat*100`; PASS iff <=10.0% (inclusive) for the schedule.
- Required: **both Schedule A and Schedule B pass independently** for every eligible warm metric. `per_metric_pass = (a7_halfwidth_gate_pass AND cv_ok)`.
- Pooled A+B is **DESCRIPTIVE_ONLY_NOT_A_GATE** and MUST NOT influence pass/fail, winner candidacy, winner selection, or execution authorization.
- Fail closed on invalid/missing/malformed/non-finite/nonpositive/length-mismatch/insufficient/missing-schedule evidence.

### BIND-HOLM-001 (HOLM-C removal)
- `holm_alpha` / `holm_family` forbidden/absent; legacy presence rejected.
- No raw p-value, adjusted p-value, Holm sequence, or alpha decision threshold used for winner/acceptance decisions.
- Deprecated helpers (`holm_adjust`, `sign_test_pvalue_greater`) remain in stats module only; non-authoritative/unreachable from decision path.
- 4-metric transparency scope retained only (not a winner criterion): `encode_chars_per_s`, `encode_bytes_per_s`, `encode_docs_per_s`, `encode_latency_ms_per_input`.

### BIND-CVA-001 (CV-A preserved, no redesign)
- Per-side/per-schedule block-level median CV, ddof=1, all four required (A/RTF,A/NRTF,B/RTF,B/NRTF), pass CV<=10% with n>=2 valid finite and abs(mean)>0.
- No pooling, no ratio-CV, no max-side aggregate substitute. Fail closed (`CV_INVALID`,`CV_GT_10PCT`,`CV_SCHEDULE_ERROR`,`CV_INSUFFICIENT_OBSERVATIONS`).
- Legacy pooled CV fields descriptive-only.

### BIND-DESC-001 (descriptive-only fields)
- All fields enumerated in `DESCRIPTIVE_ONLY_FIELD_REGISTER.json` are `DESCRIPTIVE_ONLY_NOT_AN_ACCEPTANCE_INPUT` (includes pooled_descriptive_only.*, legacy top-level pooled CI mirrors, legacy pooled CV fields). No gate/winner/authorization use.

### BIND-EXEC-001 (default-deny)
- Default-deny preserved. No execution authorization granted.

## Preserved unchanged controls (from C-R3.8)
A5, A6.2, A10 non-p-value rules, CV-A, family-level/other non-Holm gates, warm/cold separation, tokenizer-native cold non-winner treatment, execution refusal/default-deny controls, existing workload/measurement/reporting requirements. No new statistical tests, winner criteria, thresholds, or protocol changes.

## Review conditions / residual risks
- R39-IR-001: carried forward; documentary enumeration resolved in this successor (no new impl verification claim).
- R39-IR-002: **OPEN_PARTIAL**. Bounded hardening exists; exhaustive adversarial nested-schema fuzzing not performed; complete schema-hardening closure NOT claimed.
- F-ADDREV-001: resolved documentarily by explicit field enumeration.
- F-ADDREV-002: addressed by this successor creation; successor requires independent review.

## Outstanding operational blockers (all OPEN)
OD-05 numeric ceiling unresolved; PILOT_VARIANCE_AND_BUDGET.json missing; runtime environment hashes unresolved; instrumentation calibration evidence missing; quiet-window/background-load evidence missing; corpus/workload readiness and license/manifest freeze unresolved; nested malformed-input/schema hardening incomplete (R39-IR-002); final approved prelaunch bindings incomplete; separate explicit pilot authorization required; separate explicit RUN_002 authorization required; Workstream D/E not started and remain blocked; this successor requires independent review.

## Verdict
`C_R3_9_CONSOLIDATED_PLAN_LOCK_READY_FOR_INDEPENDENT_REVIEW` (not accepted; not execution authorization).
