# C-R3.7-AMEND-01 — Formal Protocol Amendment (Approved)

- Amendment ID: `C-R3.7-AMEND-01`
- Status: `APPROVED_BY_PROTOCOL_OWNER` (recorded from explicit in-session user decision; no name/signature/external approval/timestamp invented)
- Scope: Workstream C protocol/implementation remediation for run_002 planning/analysis contract only. No execution authorization.
- Preserved history: C-R2.2 original frozen package, C-R3.4 plan lock/implementation, C-R3.5/C-R3.6/C-R3.7 packages remain unchanged.

## 1. Approved decisions (all APPROVED_BY_PROTOCOL_OWNER)
- DEC-C-R3.7-A7-CI-OBJECT = OBJ-A7-2 + Correction A (A7 estimand correction)
- DEC-C-R3.7-AMB002-CV = CV-A
- DEC-C-R3.7-AMB001-HOLM = HOLM-C
- DEC-C-R3.7-COND0704-FAMILY = amend COND-07-04 (transparency scope retained; Holm removed)
- DEC-C-R3.7-FORMAL-AMENDMENT = formalize C-R3.7-AMEND-01

## 2. Correction A (A7 CI object/estimand) — normative
- Estimand (approved): `log_ratio_p = log(m_rtf_p / m_nrtf_p)`; `ratio_hat = exp(median(log_ratio_p))`.
- `ratio_hat` is the exponentiated median of matched log-ratios (equivalently median of matched positive ratios under the log transform). It is **NOT** the ratio of two independent block-level medians.
- Paired bootstrap: resample matched block pairs jointly (preserve pairing/index association) with `B=10000`, `seed=20261205`, 95% percentile CI. For each resample compute the same log-ratio median statistic; exponentiate CI endpoints to ratio scale.
- Half-width: `ci_halfwidth_pct = ((CI_upper - CI_lower) / 2) / ratio_hat * 100`.
- PASS: `ci_halfwidth_pct <= 10.0`.
- Evaluation: per warm directly comparable cell-metric, independently per schedule (SCHEDULE_A and SCHEDULE_B). Both schedules must pass. Invalid/non-positive/non-finite/missing/malformed input fails closed with explicit reason; no silent pair drops.

## 3. Correction B / HOLM-C — normative
- Remove raw p-values, Holm-adjusted p-values/sequences, Holm-based winner decisions.
- Do not leave `alpha = 0.05` as an active decision threshold.
- Retain fixed 4-metric transparency/reporting scope only: `encode_chars_per_s`, `encode_bytes_per_s`, `encode_docs_per_s`, `encode_latency_ms_per_input`.
- Transparency scope is governed only by approved A5/A6.2/A7/CV-A/A10 rules. No p-value/adjusted-p/significance/Holm decision is produced or consumed.
- No new winner criterion added. Tokenizer-native/cold remain excluded from warm winner decisions per frozen protocol.

## 4. CV-A (AMB-002) — normative
- For each schedule `s in {A,B}` and side `t in {RTF,NRTF}` compute over valid block-level medians for that side/schedule:
  - require `n >= 2` valid finite observations
  - `mean = arithmetic_mean(values)`
  - require `abs(mean) > 0`
  - `sample_std = sqrt(sum((x-mean)^2)/(n-1))` (ddof=1)
  - `CV_percent = (sample_std / abs(mean)) * 100`
- PASS requires finite CV and `CV_percent <= 10.0`.
- All four combos must pass: `A/RTF, A/NRTF, B/RTF, B/NRTF`.
- No pooling across schedules. No CV on paired ratios. No max-side aggregate substitute as the rule.
- Missing/malformed/non-finite/zero-mean/insufficient observations fail closed with explicit reason codes.
- A7 acceptance for a warm directly comparable cell-metric requires `CI_HALF_WIDTH_PASS AND CV_PASS` (all required CV combos) per schedule; both schedules required by existing A7/A10 rules.

## 5. COND-07-04 amendment
- Original COND-07-04 (historical, preserved): required Holm-adjusted winner family over 4 warm metrics (see C-R2.2 `AMENDMENT_CONDITIONS.json`).
- C-R3.7-AMEND-01 supersedes the Holm/p-value/adjusted-p/alpha-gate requirement in COND-07-04. The 4-metric transparency/reporting scope is retained. No Holm procedure, no adjusted p-values, no p-value decision/gate, no alpha decision threshold.
- COND-07-04 status under C-R3.8: `AMENDED_BY_C_R3_7_AMEND_01_HOLM_C_TRANSPARENCY_SCOPE_RETAINED`.

## 6. Preserved frozen semantics
- A5/A6.2/A10 winner-direction/MMe/CI-excludes-1/same-sign-both-schedules rules remain in force except where this amendment removes p-value/Holm/alpha decision mechanics.
- Warm/cold separation preserved; tokenizer-native/cold descriptive-only/non-winner.
- No execution/pilot authorization granted.

## 7. Controlling effect
- This amendment is the controlling statistical/protocol amendment for C-R3.8 implementation and the C-R3.8 controlling plan lock. Historical C-R3.4 plan lock remains historical.
