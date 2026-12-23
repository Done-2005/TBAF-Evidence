# C-R3.8 Independent Technical Review

## Verdict
**C_R3_8_REVISION_REQUIRED**

`PILOT_AUTHORIZATION = NOT_GRANTED`  
`RUN_002_AUTHORIZATION = NONE`  
Workstream D/E: **NOT STARTED**.

## Scope / method (read-only)
- Reviewed package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_8/`.
- Confirmed implementation path: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_8/run_002_impl/` (manifest-matched).
- No C-R3.8/C-R3.2–C-R3.7 artifacts modified; no env/dependency changes; no real workloads; no `run_002` execution; no training/inference; no Git/publish.
- Independent synthetic verification (safe): **51 passed, 0 failed, exit 0** (`python -m pytest -q ...test_c_r3_8.py ...test_c_r3_3.py ...test_c_r3_4.py`, Python 3.12.10, pytest 9.2.0, win32, PYTHONPATH=`.../workstream_c_r3_8/run_002_impl`).

## 1) Integrity / provenance
- `C_R3_8_MANIFEST.sha256`: 28 entries, raw-byte SHA-256 verified, self-excluding, no missing/mismatches/extras. **PASS**.
- `_SOURCE_REFS.json`: 28 refs, all exist, all raw-byte SHA-256 match actual files. **PASS**.
- Approval record has all 5 decisions as `APPROVED_BY_PROTOCOL_OWNER`; no name/signature/external approval/timestamp invented (null metadata + explicit note).
- Controlling plan lock (C-R3.8) supersedes C-R3.4 lock by path+SHA-256 and binds approved amendment + approval record by path+SHA-256.

## 2) Protocol amendment review
- C-R3.7-AMEND-01 preserves history and controls only C-R3.8 run_002 planning/analysis contract; no execution authorization.
- All 5 decisions present: A7 OBJ-A7-2 + Correction A; AMB-002 CV-A; AMB-001 HOLM-C; COND-07-04 amended (transparency scope retained, Holm removed); formal amendment approval.
- COND-07-04 original preserved by reference to C-R2.2 `AMENDMENT_CONDITIONS.json`; amended status declared.
- A5/A6.2/A10/warm-cold distinctions declared preserved. No unrelated frozen requirement change observed except F-C38-IR-002.

## 3) A7 statistical implementation (critical)
- **Estimand:** PASS. `ratio_hat=exp(median(log(m_rtf_p/m_nrtf_p)))` implemented (not ratio of independent medians). Independent check: rtf=[1,9,100], nrtf=[1,1,100] => 1.0 vs 9.0.
- **Bootstrap:** PASS. Joint matched-pair resampling over paired log-ratio list; local RNG `random.Random(seed)`; B=10000 default/config; seed=20261205; alpha 0.05/95% percentile; endpoints exponentiated; deterministic repeat confirmed; fail-closed on invalid/non-positive/non-finite/missing/malformed/length mismatch/insufficient resamples.
- **Halfwidth:** formula correct and <=10% boundary used.
- **BLOCKING (F-C38-IR-001, MAJOR):** Halfwidth is computed from pooled A+B bootstrap only and used for `per_metric_pass`; no per-schedule A/B halfwidth gate. Amendment/spec/plan lock require independent per-schedule halfwidth PASS (both A and B). Per-schedule CI-excludes-1/MME are independent, but halfwidth is not.

## 4) CV-A statistical implementation
- PASS (minor notes). `cv_pct` = sample std ddof=1 / abs(mean) * 100; rejects ddof!=1, n<2, zero mean, non-finite. Gate computes all 4 combos (A/RTF,A/NRTF,B/RTF,B/NRTF) independently; fail-closed reason codes. No cross-schedule pooling for gate, no paired-ratio CV, no max-side substitute. `per_metric_pass` requires CV pass and CI-halfwidth pass (CI side affected by F-C38-IR-001).
- Minor: `CV_SCHEDULE_ERROR` declared but not emitted; legacy pooled CV descriptive fields retained (F-C38-IR-003).

## 5) Holm removal / A10 integrity
- HOLM removal effective: no raw/adjusted p-values, no Holm decision path, no alpha decision threshold used in logic; config rejects active Holm/p-value controls; report states no p-values/Holm/alpha gate. `holm_adjust`/sign-test helpers remain deprecated/non-authoritative only.
- Transparency scope retained: 4 warm metrics only.
- A10 non-p-value gates preserved: paired favorable ratio, per-schedule MME (point+CI lower >=1.10), per-schedule CI excludes 1.0, same-sign both schedules, per-metric pass, gates, family completeness, warm-only/secondary exclusion, cold descriptive-only. No new winner criterion.
- **BLOCKING ambiguity (F-C38-IR-002, MODERATE):** `holm_alpha==0.05` and `holm_family` remain required config fields/emitted metadata despite HOLM-C literal alpha-removal/cleanup.

## 6) Execution boundary / runner safety
- PASS. `--execute` refused (exit 3). `--input` without `--dry-run-validate` refused. Dry-run validates/analyzes synthetic input only; no real workload execution code. Config enforces execution_authorized/pilot_authorized false and blocks unresolved for_execution. Import-compat fallback is load-only.

## 7) Historical test modifications
- PASS WITH OBSERVATIONS. Diffs vs C-R3.4 are narrow: HOLM-C/CV-A semantic expectation updates and runner invocation path for copied impl dir. Execution-refusal/dry-run tests preserved. C-R3.4 originals unchanged. Minor legacy-field assertion reduction.

## 8) Independent synthetic verification
- PASS. Independently executed: **51 passed, 0 failed, exit 0** (matches author).

## 9) Plan-lock completeness / blockers
- Plan lock binds amendment/approval/hashes and key A7/CV-A/HOLM-C controls; execution boundaries stated. Operationally incomplete (by design): OD-05, `PILOT_VARIANCE_AND_BUDGET.json`, runtime env hashes, instrumentation calibration, quiet-window/background-load evidence, corpus/workload readiness+license/manifest freeze, nested malformed-input/schema hardening (C-R3.4-IR-F-003), final prelaunch bindings incomplete. Pilot/RUN_002 authorizations remain NOT_GRANTED/NONE.

## Findings
- **F-C38-IR-001 MAJOR (blocks):** A7 halfwidth not evaluated independently per schedule A/B.
- **F-C38-IR-002 MODERATE (blocks):** residual holm_alpha/holm_family required/emitted despite HOLM-C.
- F-C38-IR-003 MINOR: CV_SCHEDULE_ERROR not emitted; legacy pooled CV descriptive fields retained.
- F-C38-IR-004 MINOR: stats bootstrap API less strict than locked config.
- F-C38-IR-005 OBSERVATION: historical test edits narrow/documented.
- F-C38-IR-006 OBSERVATION: nested malformed-input/schema hardening still limited.

## Final verdict
**C_R3_8_REVISION_REQUIRED** — protocol/implementation review only; no execution authorization granted.
