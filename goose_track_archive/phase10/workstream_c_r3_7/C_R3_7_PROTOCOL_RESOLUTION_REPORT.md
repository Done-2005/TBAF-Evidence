# C-R3.7 Consolidated Protocol Resolution Report (Documentary/Static)

- Package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_7/`
- Date: 2026-12-08T00:00:00+05:30
- Scope: protocol resolution + documentary preparation only. No execution.
- Status: **C_R3_7_READY_FOR_PROTOCOL_OWNER_APPROVAL** (recommendations only; no approvals granted).

## 1) Evidence base (inspected; hashes in `_SOURCE_REFS.json`)
- Frozen protocol: `STATISTICAL_DESIGN_REVISION.md` (sha256 `bbfa7bca...`), `AMENDMENT_CONDITIONS.json` (sha256 `e12150da...`).
- Plan locks: `workstream_c/BENCHMARK_PLAN_LOCK.json` (sha256 `11f380ec...`, no Holm family/adjusted-p fields), `workstream_c_r3_4/C_R3_4_PLAN_LOCK.json` (sha256 `35c24337...`, AMB-001 unresolved; no Holm family/adjusted-p fields).
- C-R3.4 impl reviewed: `run002_analysis.py`, `run002_stats.py`, `run002_config.py`, `run002_report.py`, tests.
- Independent review chain: C-R3.4 IR verdict `C_R3_4_ACCEPTED_WITH_CONDITIONS`; C-R3.5 IR verdict `C_R3_5_REVISION_REQUIRED`; C-R3.6 IR verdict `C_R3_6_ACCEPTED_WITH_CONDITIONS` (documentary remediation accepted, protocol decisions/blockers remain).
- C-R3.6 hash-reconciliation verdict `HASH_RECONCILIATION_REPORTING_ERROR` (supported Pair B: C-R3.6 manifest `c324c9ec...`, source refs `b1c4b296...`).

## 2) DEC-C-R3.7-A7-CI-OBJECT (RECOMMENDED_PENDING_PROTOCOL_OWNER_APPROVAL)
- **Original frozen A7/AC-07a-R:** `CI95_halfwidth(block-level median) / block-level median <= 0.10 AND block-level CV <= 0.10` (per key directly comparable warm cell-metric).
- **Issue:** C-R3.4 uses paired-ratio bootstrap CI halfwidth (`ratio_hat=exp(median(log(m_rtf/m_nrtf)))`, A5 bootstrap) while A7 wording names block-level median object.
- **Recommendation:** **OBJ-A7-2** ? paired ratio-of-block-level-medians CI halfwidth (A5/A10 estimand), with explicit formal wording amendment.
- **Why:** Coherent with A5/A6.2/A10 decision estimand and frozen bootstrap; avoids second inconsistent CI object; matches C-R3.4 implementation shape. OBJ-A7-1 is literal but misaligned to decision estimand; OBJ-A7-3 changes statistic.
- **Rule (proposed):** per-schedule percentile paired bootstrap over matched block-level medians (B=10000, seed=20261205, 95%); `ci_halfwidth_pct=((hi-lo)/2)/ratio_hat*100 <= 10.0`; both schedules required; non-positive/invalid medians/ratio => FAIL-CLOSED.
- **Amendment required:** Yes (wording clarification).

## 3) DEC-C-R3.7-AMB002-CV (RECOMMENDED_PENDING_PROTOCOL_OWNER_APPROVAL)
- **Original frozen A7:** block-level CV <= 10% (decomposition/denominator/zero handling unspecified).
- **Issue:** C-R3.4 pools across schedules and uses max(side) (can mask schedule-specific instability); not frozen.
- **Recommendation:** **CV-A** ? per-side, per-schedule block-level median CV (ddof=1), both sides and both schedules must pass independently.
- **Rule (proposed):** for schedule s and side t, `x_{s,t,i}` block-level medians; `mu=mean(x)`, `sigma=sample_std(x,ddof=1)`, `CV=(sigma/abs(mu))*100`; PASS iff B_s>=2, all finite/valid, `abs(mu)>0`, CV finite and <=10.0 for all s in {A,B} and t in {RTF,NRTF}. No cross-schedule pooling; no aggregate gate; missing/malformed/zero-mean => FAIL-CLOSED.
- **Interaction:** A7 PASS requires BOTH CI_HALF_WIDTH_PASS (OBJ-A7-2) and CV_PASS (CV-A), independently.
- **Amendment required:** Yes (explicit CV decomposition/zero-handling rule).

## 4) DEC-C-R3.7-AMB001-HOLM / COND-07-04 (RECOMMENDED_PENDING_PROTOCOL_OWNER_APPROVAL)
- **Original frozen COND-07-04:** Holm family is enumerated directly comparable cell-metric comparisons in combined analysis; exact list, alpha 0.05 and adjusted-p sequence frozen in plan lock; tokenizer-native excluded. (PENDING_LOCK_RESOLUTION)
- **A10:** no p-value/Holm winner gate.
- **Issue:** No p-value source/statistic/H0/H1/sidedness/observation unit defined. Prior sign-test proposal rejected as written (estimand mismatch, sidedness contradiction, undefined unit, tie/zero handling, small-n discreteness). No defensible p-value procedure established from frozen A5/A10 design.
- **Recommendation:** **HOLM-C** ? formal amendment removing mandatory Holm adjusted-p sequence / p-value gate requirement. Retain A10/A6.2/A7 as sole decision controls. Retain fixed family transparency (no fabricated p-values).
- **Family (transparency, grounded in A1/A10/COND-07-03/05):** `encode_chars_per_s`, `encode_bytes_per_s`, `encode_docs_per_s`, `encode_latency_ms_per_input`; alpha reference 0.05; tokenizer-native/cold excluded; **no adjusted-p sequence required** under HOLM-C.
- **Why not HOLM-A/B:** HOLM-A still needs a valid p-value source (none defensible/frozen). HOLM-B would also change A10 and needs valid p-value. Inventing p-values is unsafe.
- **Amendment required:** Yes (COND-07-04).

## 5) Consolidated proposed plan lock
- `C_R3_7_PROPOSED_PLAN_LOCK.json` created (complete candidate). It is **NOT CONTROLLING and NOT EXECUTABLE**. It includes metric eligibility, pairing, bootstrap, A7 OBJ-A7-2 CI rule, CV-A rule, A10 winner rule (no Holm gate), fixed family transparency, fail-closed missing/malformed handling, drift/quiet-window requirements, required prelaunch checks, and execution boundaries.

## 6) Implementation impact (after approval only)
- A7 CI: confirm/label paired-ratio object and per-schedule gate/reporting; fail-closed invalid ratios. (`run002_analysis.py`, `run002_stats.py`, `run002_report.py`, `run002_config.py`)
- CV-A: replace pooled-across-schedules max-side CV with per-side per-schedule CV; report per side/schedule. (`run002_analysis.py`, `run002_stats.py`, `run002_report.py`)
- HOLM-C: remove blocked p-value placeholders; add fixed family transparency fields; no p-value gate. (`run002_analysis.py/report/config/docs`)
- New/updated tests required (see `REQUIRED_TEST_AND_VALIDATION_MATRIX.json`).
- Fresh independent review required after implementation.

## 7) Remaining prelaunch evidence (NOT_VERIFIED)
- OD-05 numeric ceilings.
- `PILOT_VARIANCE_AND_BUDGET.json`.
- Runtime environment hashes.
- Instrumentation calibration evidence.
- Quiet-window/background-load evidence.
- Corpus/workload readiness (licenses/manifest freeze).
- Nested malformed-input/schema hardening (C-R3.4-IR-F-003).
- Approved controlling plan lock with resolved prelaunch fields.

## 8) Mandatory final answers
1. **Concrete recommendations provided:** A7 CI object = OBJ-A7-2 (paired ratio CI, amendment); AMB-002 CV = CV-A (per-side per-schedule ddof=1, amendment); AMB-001/COND-07-04 = HOLM-C (remove adjusted-p requirement by amendment; fixed family transparency only).
2. **Frozen requirements requiring formal amendment:** A7/AC-07a-R wording (CI object + CV decomposition/zero handling) and COND-07-04 (remove adjusted-p sequence/p-value gate requirement; retain transparency family).
3. **Most coherent with A5/A6.2/A10:** OBJ-A7-2 + CV-A per-schedule + HOLM-C (no p-value gate). This preserves the A5 paired-ratio estimand and A10 decision structure.
4. **Holm procedure:** **Recommend formal amendment/removal of adjusted-p/p-value gate requirement (HOLM-C).** Do not retain an unusable requirement; do not invent a p-value source.
5. **Proposed plan lock complete as a candidate:** Yes (documentary complete), but **NOT CONTROLLING / NOT EXECUTABLE** and contains unresolved prelaunch fields requiring later evidence.
6. **Exact decisions requiring user approval:** DEC-C-R3.7-A7-CI-OBJECT, DEC-C-R3.7-AMB002-CV, DEC-C-R3.7-AMB001-HOLM, DEC-C-R3.7-COND0704-FAMILY, DEC-C-R3.7-FORMAL-AMENDMENT (all `RECOMMENDED_PENDING_PROTOCOL_OWNER_APPROVAL`).
7. **Implementation work after approval:** amend protocol records (new versioned artifacts), update run002 analysis/stats/report/config/tests per impact map, create approved controlling plan lock, regenerate manifests, obtain fresh independent review.
8. **Prelaunch evidence remains:** OD-05 numeric values, PILOT_VARIANCE_AND_BUDGET.json, runtime env hashes, instrumentation calibration, quiet-window/background-load evidence, corpus/workload readiness, nested malformed-input hardening, complete approved plan-lock bindings.
9. **Pilot execution authorized:** **No.**

**Verdict:** `C_R3_7_READY_FOR_PROTOCOL_OWNER_APPROVAL`

`PILOT_AUTHORIZATION = NOT_GRANTED`
`RUN_002_AUTHORIZATION = NONE`
