# C-R3.5 Protocol Clarification & Authorization Readiness (Documentary/Static)

- Package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_5/`
- Date: 2026-12-08T00:00:00+05:30
- Scope: documentary/static only. No execution.
- Author status: prepared for separate read-only independent review (this document is not an independent review).

## 1) Preservation / preconditions (verified)

- C-R3.4 author package and C-R3.4 independent review package read. Relevant manifests/plan-lock references were independently hash-verified before reliance:
  - C-R3.4 manifest: 28 entries, all SHA-256 raw-byte matches, missing=0 extra=0 (verified).
  - C-R3.4 plan lock: 36 bound entries (control+impl+historical), all SHA-256+size matches (verified).
  - C-R3.4 independent-review manifest: 16 entries, all SHA-256 raw-byte matches (verified).
  - C-R3.3 manifest: 25 entries, all SHA-256 raw-byte matches (verified).
- Historical packages preserved and untouched: C-R3.4, C-R3.3, C-R3.2, C-R3.1, C-R3, C-R2.2 and earlier evidence. No historical manifests regenerated/modified.

## 2) Sources inspected (authoritative)

- `STATISTICAL_DESIGN_REVISION.md` (sha256 `df1e3ec1eb4305d05916b527bd6b33f5e76c9680fef36e33df340cc06831f91cc`) ? A5/A6.2/A7/A10.
- `AMENDMENT_CONDITIONS.json` (sha256 `e12150da095689e63d85126c5b947233bf114a3586e8eeb3d049bec86ee1a60e`) ? COND-07-01..07-06 incl. COND-07-04.
- `REVIEW_FINDING_TRACEABILITY.json` (sha256 `6e3cd6ac086a04d7c5e9c02dba34a2ab49851e7f501d3948c2b5c87e892f3e2d`).
- C-R2.2 remediation/independent review verdict; C-R3.4 protocol map/finding closure/readiness/plan lock/manifest/report/proposals; C-R3.4 independent review verdict/findings/AMB assessments/readiness/manifest.
- C-R3.4 implementation inspected (read-only): `run002_analysis.py`, `run002_stats.py`, `run002_config.py`.

## 3) AMB-001 (COND-07-04 Holm) ? what is frozen vs unspecified

### Definitively frozen by existing protocol text
- COND-07-04 exact predicate: "The Holm family is the enumerated set of directly comparable cell-metric comparisons in the combined analysis; the exact list, alpha 0.05 and the adjusted-p sequence are frozen in the plan lock; tokenizer-native metrics are excluded." (PENDING_LOCK_RESOLUTION in C-R2.2; requires plan-lock freeze before launch).
- Warm directly comparable winner-eligible family is the 4 warm encode metrics (A1/A10): `encode_chars_per_s`, `encode_bytes_per_s`, `encode_docs_per_s`, `encode_latency_ms_per_input`. Cold metrics are descriptive-only and excluded from winner family. Tokenizer-native metrics excluded.
- A10 winner rule requires per-metric PASS (A7), MME favorable_ratio>=1.10 (point+CI lower), same-sign CI excludes 1.0 in both schedules, all gates pass; no p-value/Holm gate is stated in A10.

### Unspecified / ambiguous (blocks formal closure)
- No p-value statistic/source is defined (what test produces p-values to Holm-adjust?).
- Role is undefined: are Holm adjusted-p values reporting-only, a decision gate, or both?
- A10/COND-07-04 interaction is unresolved: COND-07-04 requires adjusted-p sequence frozen in plan lock, but A10 defines no p-value gate.
- Missing/invalid/non-comparable family-member handling for adjusted-p sequence is undefined.
- Per-schedule vs combined-analysis p-value construction details are undefined.

### Clarification options (all PROPOSED ? NOT APPROVED)
See `AMB_001_HOLM_CLARIFICATION_OPTIONS.json`.
- **AMB-001-A (recommended, PROPOSED ? NOT APPROVED):** reporting-only Holm over frozen 4-metric warm combined-analysis family; no winner gate. Define explicit p-value source (proposed: two-sided exact sign-test on paired favorable-direction differences in combined analysis) and report raw+Holm-adjusted p sequence; missing/invalid => NOT_COMPUTABLE (no fabrication), winner remains governed by A10/A6.2/A7 only.
- **AMB-001-B (PROPOSED ? NOT APPROVED):** make Holm adjusted-p a mandatory decision gate in addition to A10. Requires explicit p-value source/sidedness/fail-closed rule. **Changes A10 winner semantics**.
- **AMB-001-C (PROPOSED ? NOT APPROVED):** formal amendment removing/replacing COND-07-04 adjusted-p lock requirement if no acceptable p-value source exists.

**Trade-offs:** A preserves A10 and is minimally invasive but requires naming a p-value source; B is stricter but conflicts with A10 and risks estimand mismatch; C is clean but formally removes an existing condition. No option is approved.

## 4) AMB-002 (A7 / AC-07a-R CV) ? what is frozen vs unspecified

### Definitively frozen by existing protocol text
- A7 / AC-07a-R: "Each key directly comparable warm cell-metric is `PASS` only if its own block-level 95% CI half-width <= 10% of its block-level median AND its block-level CV <= 10%; no aggregate percentage is a gate." (block-level; per key directly comparable warm cell-metric; 10% threshold).
- AC-07i: winner consumes only per-metric PASS classifications and only for warm winner-eligible metrics.
- C-R3.3/C-R3.4 fix established CV must be over block-level medians (not per-pair favorable ratios) ? consistent with "block-level CV" text.

### Unspecified / ambiguous (blocks formal closure)
- Sample vs population std (ddof).
- Denominator and zero/near-zero mean handling.
- Per-tokenizer-side vs combined CV; aggregation (max side / both must pass / other).
- Cross-schedule pooling vs per-schedule CV computation.
- Per-schedule vs across-schedule enforcement (and relation to A10 both-schedules rule).
- Exact CI-halfwidth object for "block-level median" when paired-ratio CI is the A10 estimand.

### Clarification options (all PROPOSED ? NOT APPROVED)
See `AMB_002_CV_CLARIFICATION_OPTIONS.json`.
- **AMB-002-A (recommended, PROPOSED ? NOT APPROVED):** per-side per-schedule block-level median CV (ddof=1), both sides and both schedules must pass; zero-mean hard fail. Aligns with per-schedule independence.
- **AMB-002-B (PROPOSED ? NOT APPROVED):** pooled-across-schedules per-side block-level median CV (ddof=1), max(side) gate ? matches current C-R3.4 shape but can mask schedule-specific instability; not frozen.
- **AMB-002-C (PROPOSED ? NOT APPROVED):** per-block paired favorable-ratio CV ? **not recommended**; conflicts with A7 block-level median wording and would regress C-R3.3 fix.

**Trade-offs:** A strongest/aligned with A6.2 but requires C-R3.4 code/test revision; B easiest but weaker (schedule-masking); C rejected.

## 5) Cross-impact / required follow-on actions

See `PROTOCOL_CHANGE_IMPACT_MATRIX.json`.
- Any AMB-001/AMB-002 clarification requires formal protocol-owner decision/approval (and likely protocol amendment/clarification record).
- AMB-001: B requires implementation revision + new tests + review + new plan lock/manifest; A/C may require schema/report/doc/test updates.
- AMB-002: A requires implementation revision + new tests + review + new plan lock/manifest; B requires at least doc/schema/test confirmation; C not recommended.
- **C-R3.4 compliance after clarification is NOT assumed.** New/updated implementation and fresh independent review would be required before any acceptance claim.

## 6) Authorization-readiness (possible future pilot)

See `AUTHORIZATION_READINESS_ASSESSMENT.json` and `OUTSTANDING_BLOCKER_REGISTER.json`.

- AMB-001 formal resolution: **BLOCKED**.
- AMB-002 formal resolution: **BLOCKED**.
- OD-05 numeric prelaunch values: **NOT_VERIFIED**.
- `PILOT_VARIANCE_AND_BUDGET.json`: **NOT_VERIFIED**.
- Runtime environment hashes: **NOT_VERIFIED**.
- Instrumentation calibration evidence: **NOT_VERIFIED**.
- Quiet-window/background-load requirements: **NOT_VERIFIED**.
- Corpus/workload readiness: **NOT_VERIFIED**.
- Runner/config validation (static/synthetic only): **VERIFIED** (not runtime/pilot validation).
- Plan-lock completeness for execution prelaunch: **NOT_VERIFIED** (package-binding lock is internally consistent).
- Manifest integrity (C-R3.4): **VERIFIED**.
- C-R3.4 documentary independent-review acceptance: **VERIFIED** (conditional; not execution acceptance).
- Explicit pilot authorization: **PENDING_APPROVAL** (currently NOT_GRANTED).
- Separate RUN_002 authorization: **PENDING_APPROVAL** (currently NONE).

## 7) Final determination

1. **Definitively resolved by existing frozen protocol text:** A5 bootstrap/CI method; A6.2 per-schedule same-sign and CI-excludes-1.0 in both schedules; A7 block-level CV<=10% and CI halfwidth<=10% of block-level median (block-level, per warm cell-metric, no aggregate gate); A10 winner rule and no-p-value gate as written; cold descriptive-only exclusion; COND-07-04 family/alpha/adjusted-p-sequence-required predicate (but not its unspecified inputs/role).
2. **Still requires formal protocol-owner decision:** AMB-001 (p-value statistic/source, role, missing/invalid handling, A10 interaction) and AMB-002 (ddof, zero/near-zero handling, side aggregation, schedule pooling/enforcement, CI-halfwidth object details). All options PROPOSED ? NOT APPROVED.
3. **Recommended clarification alternatives:** AMB-001-A and AMB-002-A (both PROPOSED ? NOT APPROVED) for A10/A6.2 consistency and minimal semantic drift; neither approved.
4. **Would C-R3.4 implementation need revision?** Possibly yes. AMB-002-A requires CV logic/test revision. AMB-001-A requires reporting/schema/test additions (no winner-logic change) but still needs approval. No change authorized now.
5. **Remaining authorization blockers:** BLK-C35-001..011 (see register) including both AMB resolutions, OD-05/prelaunch artifacts, env/calibration/corpus/quiet-window evidence, malformed-input hardening gap, and explicit pilot + separate RUN_002 authorizations.
6. **C-R3.5 documentary package readiness:** Ready for separate read-only independent review.

**Verdict:** `C_R3_5_READY_FOR_INDEPENDENT_REVIEW`

`PILOT_AUTHORIZATION = NOT_GRANTED`

`RUN_002_AUTHORIZATION = NONE`

*Stop: documentary package produced; no execution authorized.*
