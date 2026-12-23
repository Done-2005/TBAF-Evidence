# C-R3.5 Independent Protocol Clarification Review

- Review ID: C-R3.5-IR-01
- Date: 2026-12-08T00:00:00+05:30
- Reviewed package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_5/`
- Author verdict reviewed: `C_R3_5_READY_FOR_INDEPENDENT_REVIEW`
- Verdict: **C_R3_5_REVISION_REQUIRED**

## 1) Independence / preservation / boundaries
Read-only independent review. C-R3.5 and all earlier packages preserved; no files modified/regenerated. No benchmarks/workloads/pilots/training/inference. No dependency installs. No git/publish/phase transition.

## 2) Manifest and source-traceability verification (PASS)
- C-R3.5 manifest (`C_R3_5_MANIFEST.sha256`, sha256 `fc444d9c1ffaabc01105afbcd21bd4490588ec448d5fc32e9bfa355ef9a3fba9`): 8 entries verified against raw bytes, all match, self-excluding, missing=0, extra=0, no temp/cache artifacts. `_SOURCE_REFS.json` included.
- Source refs (`_SOURCE_REFS.json`, sha256 `87c573c18a8c6d17ad7c393a20d0256b0b2c6d9298d63e41a8ebbd19a79349f2`): 22/22 references verified (path exists, SHA-256+size match), including C-R2.2 frozen sources, C-R3.4 package/IR artifacts, and C-R3.4 implementation files.

## 3) AMB-001 (COND-07-04 Holm) review
Frozen (confirmed): COND-07-04 exact predicate requires Holm family = enumerated directly comparable cell-metric comparisons in combined analysis; exact list, alpha 0.05 and adjusted-p sequence frozen in plan lock; tokenizer-native excluded. A10 contains no p-value/Holm winner gate. C-R3.5 correctly identifies the core unspecified items (p-value source/statistic, role, A10 interaction, missing/invalid handling, construction details).

**Major issue (blocks acceptance):** AMB-001-A (recommended by author as PROPOSED_NOT_APPROVED) is statistically under-specified/risky:
- Estimand mismatch: sign test on paired favorable-direction differences tests median sign/location shift, not the frozen A10/A5 estimand (paired ratio/MME/ratio CI).
- Sidedness inconsistency: "two-sided exact sign-test" vs "favorable-direction differences" is contradictory unless explicitly defined.
- Tie/zero handling unspecified; existing helper drops zeros and returns p=1.0 when n==0.
- Discreteness/power: with small n (e.g. n=5) minimum two-sided p is 0.0625 so alpha 0.05 is unattainable; sparse p-values at small n.
- Observation unit must be explicitly defined and matched to frozen pairing.

AMB-001-B correctly flagged as protocol-changing/high-risk; AMB-001-C correctly flagged as formal amendment/removal. No option selected/approved.

## 4) AMB-002 (A7/AC-07a-R CV) review
Frozen (confirmed): A7 requires block-level 95% CI half-width <= 10% of block-level median AND block-level CV <= 10%, per key directly comparable warm cell-metric; no aggregate percentage gate. C-R3.5 correctly identifies CV ambiguities (ddof, zero/near-zero, per-side/combined, pooling, max-side, per-schedule enforcement).

**Major issue (blocks acceptance):** C-R3.5 omits a material A7 ambiguity: the CI-halfwidth object. A7 wording reads as CI half-width of block-level median / block-level median, but C-R3.4 computes `ci_halfwidth_pct` from paired-ratio bootstrap (`paired_bootstrap_ratio_ci`) and uses it for per-metric PASS (`run002_analysis.py`). This A7/implementation alignment ambiguity must be resolved alongside CV; C-R3.5 did not analyze it.

Option assessments: AMB-002-A plausible but not frozen and misses CI-halfwidth object; AMB-002-B matches C-R3.4 shape but can mask schedule-specific instability and is not frozen; AMB-002-C correctly rejected (conflicts with block-level median wording / would regress C-R3.3 fix).

## 5) Cross-impact / traceability review
PASS with issues. Matrix maps requirements/options/impacts/approval needs and marks options PROPOSED_NOT_APPROVED. Correctly states C-R3.4 compliance after clarification is not assumed and follow-on impl/tests/review/lock/manifest may be needed. Fails completeness because A7 CI-halfwidth ambiguity and AMB-001-A validity constraints are missing.

## 6) Authorization-readiness review
PASS (confirmed). Blocker register is directionally correct: AMB-001/AMB-002 BLOCKED; OD-05/PILOT_VARIANCE_AND_BUDGET/runtime hashes/calibration/quiet-window/corpus-workload/nested malformed-input hardening NOT_VERIFIED; pilot and separate run_002 authorization PENDING_APPROVAL. No missing evidence inferred.

## 7) Findings (see FINDINGS.json)
- C-R3.5-IR-F-001 MAJOR (blocking): A7 CI-halfwidth object ambiguity omitted.
- C-R3.5-IR-F-002 MAJOR (blocking): AMB-001-A sign-test proposal under-specified/statistically risky.
- C-R3.5-IR-F-003 MODERATE: "Recommended" labels may bias despite unresolved risks/non-approval.
- C-R3.5-IR-F-004 MODERATE: exact family list not tied to frozen plan-lock artifact.
- C-R3.5-IR-F-005 OBSERVATION: manifest/source refs verified.
- C-R3.5-IR-F-006 OBSERVATION: authorization boundary preserved.

## 8) Verdict
**C_R3_5_REVISION_REQUIRED**

Required before acceptance: resolve F-001 and F-002 (and address F-003/F-004). No protocol option is approved by this review.

PILOT_AUTHORIZATION = NOT_GRANTED
RUN_002_AUTHORIZATION = NONE
