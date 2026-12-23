# C-R3.6 Independent Review (Read-Only)

- Review ID: C-R3.6-IR-01
- Date: 2026-12-08T00:00:00+05:30
- Reviewed package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_6/`
- Author verdict reviewed: `C_R3_6_BLOCKED_BY_MISSING_SOURCE_EVIDENCE`
- Independent verdict: **C_R3_6_ACCEPTED_WITH_CONDITIONS**

## 1) Boundaries / preservation
Read-only independent review. No pilot/run_002 execution, no real workloads/training/inference, no env/deps changes, no source/implementation changes, no package rebuilds, no Git/publication/upload. C-R3.5, C-R3.6, frozen protocol artifacts, and historical evidence not modified. No protocol-owner decisions made.

## 2) Integrity and provenance (PASS)
- `C_R3_6_MANIFEST.sha256` (sha256 `c324c9ec1a4cdb6fa79dccdf6ab55de26e1e97955f5ca8c4432f657fd8100783`): 11 entries verified against raw bytes; all match; self-excluding; no missing/extra; no temp/cache artifacts.
- `_SOURCE_REFS.json` (sha256 `b1c4b296de8311c3deb436deb2b09f2dfb3e8aa50ec9746bdb9ac064cf019a62`): 31/31 refs verified (path exists, SHA-256 and size match).
- Hash reconciliation independently supported: actual C-R3.5 manifest = `fc444d9c1ffaabc01105afbcd21bd4490588ec448d5fc32e9bfa355ef9a3fba9` (804 B), actual C-R3.5 source refs = `87c573c18a8c6d17ad7c393a20d0256b0b2c6d9298d63e41a8ebbd19a79349f2` (5725 B), matching C-R3.5-IR records/report. The conflicting `1a2fc5d9...`/`7f4f1a8c...` values appear only as quoted reported values in the C-R3.6 reconciliation artifact; not in actual C-R3.5/C-R3.5-IR files.

## 3) C-R3.5 finding remediation review
- **F-001 (A7 CI-halfwidth object) ? REMEDIATED (documentary).** C-R3.6 correctly distinguishes side block-level median CI (OBJ-A7-1), paired ratio-of-block-level-medians CI (OBJ-A7-2; matches A5/A10 estimand and C-R3.4 shape), and median-of-paired-ratios CI (OBJ-A7-3). It correctly notes they are not mathematically equivalent and that C-R3.4 uses paired-ratio bootstrap CI halfwidth (`paired_bootstrap_ratio_ci`, `exp(median(log(m_rtf/m_nrtf)))`) while A7 wording references block-level median CI halfwidth. Options A7-CI-A/B/C are neutral, coherent, and all `PROPOSED_NOT_APPROVED`. No option selected.
- **F-002 (AMB-001 Holm p-value) ? REMEDIATED (documentary; no fabrication).** Prior sign-test proposal rejected as written (estimand mismatch, sidedness contradiction, undefined observation unit, tie/zero handling, small-n discreteness). Alternatives evaluated neutrally but not selected/fabricated (bootstrap-derived ratio p-value; permutation/randomization; default unresolved). No p-values/results/winner criteria fabricated. Reporting-only / decision-gate / formal-amendment-removal remain `PROPOSED_NOT_APPROVED`.
- **F-003 (neutrality) ? REMEDIATED.** No recommendation/preferred-option language; all options `PROPOSED_NOT_APPROVED`.
- **F-004 (Holm family plan-lock traceability) ? PARTIALLY REMEDIATED / BLOCKED.** C-R3.6 correctly inspected BENCHMARK_PLAN_LOCK.json and C_R3_4_PLAN_LOCK.json (hashes verified) and found no frozen Holm family list, adjusted-p sequence, or Holm alpha field. COND-07-04 requires exact list/alpha/adjusted-p sequence frozen in plan lock (PENDING_LOCK_RESOLUTION). No controlling frozen plan-lock artifact with required fields was found. C-R3.6 correctly records blocker; no family reconstructed.

## 4) AMB-002 / CV review
C-R3.6 accurately identifies unresolved choices (ddof; zero/near-zero mean; per-side vs pooled; cross-schedule pooling; max-side aggregation; per-schedule vs pooled evaluation; CV/CI-halfwidth gate relationship). It accurately describes C-R3.4 implementation (CV over per-side block-level medians pooled across schedules, max side, ddof=1, zero-mean raises; CI halfwidth from paired ratio bootstrap). C-R3.4 implementation choices are not promoted to frozen protocol. Neutral; no option approved.

## 5) Authorization readiness (confirmed)
- BLOCKED: AMB-001 formal resolution; Holm family/adjusted-p plan-lock freeze (missing artifact); AMB-002 CV clarification; A7 CI-halfwidth object clarification.
- NOT_VERIFIED: OD-05 numeric prelaunch values; PILOT_VARIANCE_AND_BUDGET.json; runtime environment hashes; instrumentation calibration evidence; quiet-window/background-load evidence; corpus/workload readiness; nested malformed-input/schema hardening; execution plan-lock completeness.
- VERIFIED: C-R3.4 manifest integrity (prior IR verification; unchanged).
- BLOCKED (package status): C-R3.5 clarification package remains `C_R3_5_REVISION_REQUIRED`.
- PENDING_APPROVAL: explicit pilot authorization; separate RUN_002 authorization.

## 6) Findings
- C-R3.6-IR-F-001 OBSERVATION: manifest/31 source refs verified.
- C-R3.6-IR-F-002 OBSERVATION: hash reconciliation evidence-supported.
- C-R3.6-IR-F-003 OBSERVATION: F-001 remediated (documentary).
- C-R3.6-IR-F-004 OBSERVATION: F-002 remediated (no fabrication).
- C-R3.6-IR-F-005 OBSERVATION: F-003 remediated (neutral).
- C-R3.6-IR-F-006 MAJOR (blocking condition): F-004 missing frozen Holm family/adjusted-p plan-lock artifact.
- C-R3.6-IR-F-007 MAJOR (blocking condition): AMB-001 unresolved.
- C-R3.6-IR-F-008 MAJOR (blocking condition): AMB-002/A7 CI-halfwidth object unresolved.
- C-R3.6-IR-F-009 MAJOR (blocking condition): execution prelaunch/readiness blockers unresolved.
- C-R3.6-IR-F-010 MINOR: non-material provenance wording.

## 7) Final determination
- C-R3.6 successfully remediated: F-001 (documentary CI-object ambiguity analysis), F-002 (unsafe sign-test rejected; no fabrication), F-003 (neutrality), and hash-reconciliation provenance.
- Remains unresolved: F-004 controlling frozen Holm family/adjusted-p plan-lock artifact missing; AMB-001 p-value source/role/plan-lock freeze; AMB-002 CV + A7 CI-halfwidth object protocol-owner decisions; OD-05/prelaunch/calibration/corpus/quiet-window/malformed-input/plan-lock completeness; explicit pilot and separate RUN_002 authorizations.
- Holm family is **NOT** frozen in an inspected controlling plan-lock artifact.
- A7 CI-halfwidth object is **NOT** formally determined.
- AMB-001 and AMB-002 are **NOT** resolved.
- Package is ready for use as the current documentary clarification record; no further C-R3.6 documentary remediation required for F-001..F-003. Next step is protocol-owner decisions / missing plan-lock artifact (not C-R3.7 remediation unless owner requests), followed by implementation/test/independent review updates as required.
- No execution authorization exists.

**Independent verdict: C_R3_6_ACCEPTED_WITH_CONDITIONS**

PILOT_AUTHORIZATION = NOT_GRANTED
RUN_002_AUTHORIZATION = NONE
