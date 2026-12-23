# C-R3.7 Formal Protocol Amendment Proposal (PROPOSED ? NOT APPROVED)

- Package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_7/`
- Amendment ID: `C-R3.7-AMEND-01` (proposal only)
- Status: **RECOMMENDED_PENDING_PROTOCOL_OWNER_APPROVAL** (not approved)
- Scope: documentary/static. No execution authorization.

## Amendment 1 ? A7 / AC-07a-R CI-halfwidth object (DEC-C-R3.7-A7-CI-OBJECT)

### Original wording
- A7: `CI95_halfwidth(block-level median) / block-level median <= 0.10 AND block-level CV <= 0.10`
- AC-07a-R: "Each key directly comparable warm cell-metric is `PASS` only if its own block-level 95% CI half-width <= 10% of its block-level median AND its block-level CV <= 10%; no aggregate percentage is a gate."

### Proposed replacement wording (PROPOSED ? NOT APPROVED)
"Each key directly comparable warm cell-metric is `PASS` only if (a) its paired ratio-of-block-level-medians 95% bootstrap CI half-width is <= 10% of the paired ratio point estimate, computed per schedule from matched block-level medians using the A5 percentile paired-bootstrap procedure, and (b) its per-side per-schedule block-level median CV is <= 10% under the CV rule below; both (a) and (b) must pass in SCHEDULE_A and SCHEDULE_B; no aggregate percentage is a gate."

### Technical rationale
Aligns A7 precision gate with the A5/A6.2/A10 decision estimand (`ratio_hat = exp(median(log(m_rtf/m_nrtf)))`) and frozen bootstrap. Avoids an inconsistent second CI object.

### Compatibility / implementation / tests
- Compatible with A5/A10; clarifies ambiguous object. C-R3.4 code shape is close for (a) but must be re-verified against approved text.
- Requires explicit per-schedule reporting and fail-closed invalid-input handling.
- Tests: paired-ratio CI halfwidth fixtures, non-positive median fail-closed, per-schedule gate, missing/malformed fail-closed.

## Amendment 2 ? A7 CV definition (DEC-C-R3.7-AMB002-CV)

### Original wording
"block-level CV <= 10%" (object/aggregation/denominator/zero handling unspecified).

### Proposed replacement wording (PROPOSED ? NOT APPROVED)
"For each warm directly comparable cell-metric, schedule s in {SCHEDULE_A, SCHEDULE_B}, and tokenizer side t in {RTF, NRTF}, let x_{s,t,i} be the block-level median for block i (i=1..B_s). Compute mu_{s,t}=mean(x_{s,t,*}), sigma_{s,t}=sample_std(x_{s,t,*}, ddof=1), CV_{s,t}=(sigma_{s,t}/abs(mu_{s,t}))*100. CV_PASS iff B_s>=2, all x_{s,t,i} finite/valid, abs(mu_{s,t})>0, CV_{s,t} finite, and CV_{s,t} <= 10.0 for both sides and both schedules. No cross-schedule pooling; no aggregate percentage gate; missing/malformed/zero-mean => FAIL-CLOSED."

### Technical rationale
Prevents schedule-masking and side-masking; deterministic; consistent with per-schedule A6.2/A10 logic.

### Implementation impact
C-R3.4 currently pools CV across schedules and uses max(side); must be revised if approved.

## Amendment 3 ? COND-07-04 Holm / adjusted-p (DEC-C-R3.7-AMB001-HOLM / DEC-C-R3.7-COND0704-FAMILY)

### Original wording
"The Holm family is the enumerated set of directly comparable cell-metric comparisons in the combined analysis; the exact list, alpha 0.05 and the adjusted-p sequence are frozen in the plan lock; tokenizer-native metrics are excluded." (PENDING_LOCK_RESOLUTION)

### Proposed replacement wording (PROPOSED ? NOT APPROVED)
"The directly comparable warm winner-eligible family is fixed to: encode_chars_per_s, encode_bytes_per_s, encode_docs_per_s, encode_latency_ms_per_input. Tokenizer-native and cold metrics are excluded. No Holm adjusted-p sequence or p-value winner gate is required because no defensible p-value source is defined for the frozen A5/A10 paired-ratio estimand. The benchmark winner decision is governed solely by A10/A6.2/A7 and all prelaunch/gate requirements. The fixed family must be reported in the plan lock and statistical summary for transparency."

### Technical rationale
Removes an unusable/underspecified adjusted-p lock requirement without fabricating p-values or changing the A10 estimand. Preserves A10 conservatism.

### Compatibility / implementation / tests
- Requires amendment of COND-07-04 record and removal/replacement of adjusted-p plan-lock field.
- C-R3.4 blocked p-value placeholders and reporting fields must be updated after approval.
- Tests: assert no p-value gate; assert family list exact-match and exclusions.

## Approval / boundary

- No part of this amendment is approved.
- Approval status for all decisions: `RECOMMENDED_PENDING_PROTOCOL_OWNER_APPROVAL`.
- `PILOT_AUTHORIZATION = NOT_GRANTED`
- `RUN_002_AUTHORIZATION = NONE`
