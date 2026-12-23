# C-R3.6 Protocol Clarification Remediation (Documentary/Static)

- Package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_6/`
- Date: 2026-12-08T00:00:00+05:30
- Scope: documentary/static/analytical only. No execution.
- Status: prepared for separate independent review (this is not an independent review).

## 1) Preservation / provenance

- Inspected actual C-R3.5 author package and complete C-R3.5 independent-review directory (C-R3.5-IR-01 artifacts present). No historical package modified/regenerated.
- Actual raw-byte hashes (reconciled): C-R3.5 `C_R3_5_MANIFEST.sha256` = `fc444d9c1ffaabc01105afbcd21bd4490588ec448d5fc32e9bfa355ef9a3fba9` (804 bytes); C-R3.5 `_SOURCE_REFS.json` = `87c573c18a8c6d17ad7c393a20d0256b0b2c6d9298d63e41a8ebbd19a79349f2` (5725 bytes). These match C-R3.5-IR MANIFEST_VERIFICATION/SOURCE_TRACEABILITY/REPORT.
- Conflicting values reported in supplied context (`1a2fc5d9...` for manifest, `7f4f1a8c...` for source refs) were not found in actual C-R3.5 package files or C-R3.5 independent-review files by raw-byte/hash inspection. No alternate review run/copy/changed-file evidence found in phase10 evidence. Determination: **REPORTING_TRANSCRIPTION_ERROR_IN_SUPPLIED_CONTEXT** (see `C_R3_5_REVIEW_HASH_RECONCILIATION.json`).

## 2) C-R3.5-IR-F-001 (A7 CI-halfwidth object) ? REMEDIATED AS AMBIGUITY (owner decision still required)

- Frozen A7/AC-07a-R wording (STATISTICAL_DESIGN_REVISION.md #7): "CI95_halfwidth(block-level median) / block-level median <= 0.10 AND block-level CV <= 0.10" per key directly comparable warm cell-metric; no aggregate percentage gate.
- C-R3.4 implementation (`run002_analysis.py`/`run002_stats.py`) uses `ci_halfwidth_pct` from `paired_bootstrap_ratio_ci` (paired ratio object: `ratio_hat = exp(median(log(m_rtf/m_nrtf)))`, percentile bootstrap, matched pairs jointly) for per-metric PASS; CV is computed separately over per-tokenizer-side block-level medians (pooled across schedules, max side, ddof=1) ? a different object/aggregation.
- C-R3.6 documents candidate CI objects without assuming equivalence: OBJ-A7-1 per-tokenizer-side block-level median CI; OBJ-A7-2 paired ratio-of-block-level-medians CI (A5/A10 estimand, matches C-R3.4 shape); OBJ-A7-3 median of paired ratios CI. Each includes math, inputs/pairing, resampling unit, bootstrap/CI construction, halfwidth/denominator, zero/near-zero handling, schedule implications, and C-R3.4 compatibility.
- Options A7-CI-A/B/C are all **PROPOSED_NOT_APPROVED**. No option selected. Protocol-owner clarification required.

## 3) C-R3.5-IR-F-002 (AMB-001 Holm p-value) ? REMEDIATED (unsafe proposal removed; no fabrication)

- Revisited COND-07-04/A5/A6.2/A10. Frozen: Holm family = enumerated directly comparable cell-metric comparisons in combined analysis; exact list, alpha 0.05 and adjusted-p sequence frozen in plan lock; tokenizer-native excluded. A10 has no p-value/Holm gate.
- Previous C-R3.5 sign-test proposal (PVAL-CAND-1) is **REJECTED_AS_WRITTEN / NOT CARRIED FORWARD** (PROPOSED_NOT_APPROVED): estimand mismatch (sign/location shift vs A10 paired ratio/MME CI), sidedness contradiction (two-sided stated vs favorable-direction implied), undefined observation unit, tie/zero handling unspecified (existing helper drops zeros; n==0 => p=1.0), small-n discreteness (n=5 min two-sided p=0.0625; n=8 sparse achievable p-values).
- Other candidates evaluated neutrally but **NOT SELECTED / NOT FABRICATED**: PVAL-CAND-2 bootstrap-derived p-value for ratio estimand (needs H0/sidedness/acceptance decision), PVAL-CAND-3 permutation/randomization on matched pairs (needs statistic/H0/exchangeability/sidedness), PVAL-CAND-4 default unresolved (no p-value source selected). 
- Role options remain explicit and **PROPOSED_NOT_APPROVED**: reporting-only vs decision gate vs formal amendment/removal. No Holm winner gate added. No p-value source approved.

## 4) C-R3.5-IR-F-003 (neutral presentation) ? REMEDIATED

- No option is labeled "recommended"/preferred. All options/candidates marked `PROPOSED_NOT_APPROVED` with advantages, disadvantages, statistical/implementation consequences, protocol-change implications, required approval, and unresolved risks.

## 5) C-R3.5-IR-F-004 (Holm family plan-lock traceability) ? PARTIALLY REMEDIATED / BLOCKED BY MISSING SOURCE EVIDENCE

- Inspected controlling plan-lock artifacts (raw-byte hashes recorded): `workstream_c/BENCHMARK_PLAN_LOCK.json` and `workstream_c_r3_4/C_R3_4_PLAN_LOCK.json`. Neither contains a frozen Holm family list, adjusted-p sequence, or Holm alpha field; C-R3.4 plan lock records AMB-001 unresolved.
- COND-07-04 requires exact family list/alpha/adjusted-p sequence frozen in plan lock (PENDING_LOCK_RESOLUTION). The exact frozen plan-lock artifact with those fields was **not found** in inspected controlling plan-lock artifacts. Exact family/adjusted-p sequence cannot be reconstructed from memory/implementation.
- Blocker recorded: `BLK-C36-002` (BLOCKED_MISSING_FROZEN_PLAN_LOCK_ARTIFACT).

## 6) Cross-impact

See `PROTOCOL_CHANGE_IMPACT_MATRIX.json`. Distinguishes frozen requirements, C-R3.4 implementation, C-R3.5 proposals, C-R3.5 IR findings, C-R3.6 clarifications, required formal decisions, future implementation changes, tests, and independent verification. Interpretation vs clarification vs formal amendment explicitly separated.

## 7) Authorization-readiness (reassessed)

- AMB-001 formal resolution: **BLOCKED**.
- AMB-001 Holm family/adjusted-p plan-lock freeze: **BLOCKED** (missing artifact).
- AMB-002 CV clarification: **BLOCKED**.
- A7 CI-halfwidth object clarification: **BLOCKED**.
- OD-05 numeric prelaunch values: **NOT_VERIFIED**.
- `PILOT_VARIANCE_AND_BUDGET.json`: **NOT_VERIFIED**.
- Runtime environment hashes: **NOT_VERIFIED**.
- Instrumentation calibration evidence: **NOT_VERIFIED**.
- Quiet-window/background-load evidence: **NOT_VERIFIED**.
- Corpus/workload readiness: **NOT_VERIFIED**.
- Nested malformed-input/schema hardening: **NOT_VERIFIED**.
- Plan-lock completeness (execution prelaunch): **NOT_VERIFIED**.
- Manifest integrity (C-R3.4 package): **VERIFIED** (prior C-R3.4 IR verification; unchanged).
- Required independent acceptance for C-R3.5 clarification package: **BLOCKED** (C_R3_5_REVISION_REQUIRED).
- Explicit pilot authorization: **PENDING_APPROVAL**.
- Separate RUN_002 authorization: **PENDING_APPROVAL**.

## 8) Final determination

- F-001 (A7 CI-halfwidth object): **Remediated as documentary ambiguity analysis** (options documented, no selection). Blocking owner decision remains.
- F-002 (AMB-001 p-value): **Remediated** by rejecting unsafe sign-test-as-written, evaluating candidates neutrally, and refusing fabrication. Blocking owner decision remains.
- F-003 (recommendation bias): **Remediated** (neutral presentation; no recommendations).
- F-004 (Holm family plan-lock traceability): **Partially remediated / blocked** (actual plan locks inspected and recorded; required frozen family/adjusted-p sequence not found). 
- Hash reconciliation: **Resolved** as reporting/transcription error in supplied context; actual repo evidence is consistent.

**Verdict:** `C_R3_6_BLOCKED_BY_MISSING_SOURCE_EVIDENCE`

`PILOT_AUTHORIZATION = NOT_GRANTED`
`RUN_002_AUTHORIZATION = NONE`

*Stop: documentary package produced; no execution authorized.*
