# C-R2.2 Independent Review Report

- Review target: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_amendment/c_r2_2_remediation/`
- Author-reported verdict: `C_R2_2_READY_FOR_INDEPENDENT_REVIEW`
- Independent reviewer verdict: `C_R2_2_ACCEPTED_WITH_CONDITIONS`
- Review date: 2026-12-06
- Review mode: read-only, documentary/static. No execution, no pilot, no benchmark, no run_002.

## 1. Preservation and integrity
- Package contains **18 files**; `C_R2_2_MANIFEST.sha256` contains **17 entries** and is self-excluding (`C_R2_2_MANIFEST.sha256` not listed).
- Independent raw-byte SHA-256 recalculation: **17/17 manifest entries match** (`manifest_bad=[]`).
- `AMENDMENT_CONDITIONS.json` raw-byte SHA-256 = `e12150da095689e63d85126c5b947233bf114a3586e8eeb3d049bec86ee1a60e`; matches `AMENDMENT_CONDITIONS_BINDING.json` `conditions_file.sha256` and `plan_lock_binding.required_value`; bound count 45, IDs match.
- Historical manifests rechecked: **10/10 match** (C-R2.1, C-R2.1 review, C-R2, C-R2 review, C-R1, Workstream C, Workstream A, Workstream B, pre-execution locks, planning review). Hash equality confirmed; this is integrity evidence, not complete historical subtree coverage proof.
- Historical coverage anomalies remain unchanged and recorded (C-R2 subtree 38 files uncovered by its manifest; Workstream B 1 file uncovered). These are not C-R2.2 hash mismatches.
- C-R2.1, C-R2.1 review, C-R2, C-R1, Workstreams A/B/C, pre-execution locks, and planning review preserved (manifest hashes unchanged).

## 2. Finding-by-finding verdict (F-01..F-16)
| Finding | Severity | C-R2.1 review | C-R2.2 independent disposition |
|---|---|---|---|
| F-01 | MAJOR | Resolved with minor gap | Resolved in C-R2.2 (pending review) |
| F-02 | MAJOR | Resolved | Remains resolved |
| F-03 | MAJOR | NOT RESOLVED | **Resolved in C-R2.2 (pending review)** |
| F-04 | MAJOR | NOT RESOLVED | **Resolved in C-R2.2 (pending review)** |
| F-05 | MAJOR | Resolved | Remains resolved |
| F-06 | MAJOR | Resolved | Remains resolved |
| F-07 | MAJOR | NOT RESOLVED | **Resolved in C-R2.2 (pending review)** |
| F-08 | MAJOR | Resolved | Remains resolved |
| F-09 | MODERATE | NOT RESOLVED | **Resolved in C-R2.2 (pending review)** |
| F-10 | MODERATE | Resolved with minor gap | Resolved in C-R2.2 (pending review) |
| F-11 | MODERATE | Resolved | Remains resolved |
| F-12 | MODERATE | Resolved with minor gap | Resolved in C-R2.2 (pending review) |
| F-13 | MINOR | Resolved | Remains resolved |
| F-14 | MINOR | Editorial residual | Resolved in C-R2.2 (pending review) |
| F-15 | MAJOR | Partially resolved | **Partially resolved; pilot pending authorized execution** |
| F-16 | INFO | Recorded | Recorded/no change |

No finding ID was renamed, merged, or dropped.

## 3. Substantive defect checks
### F-03 (cold-cell statistical eligibility) - RESOLVED
- Cold metrics are explicitly `DESCRIPTIVE_ONLY_COLD` and removed from inferential winner family.
- Winner family is exactly 4 warm encode metrics (`encode_chars_per_s`, `encode_bytes_per_s`, `encode_docs_per_s`, `encode_latency_ms_per_input`).
- `df_within_cell = Σ(n_i-1) >= 20` applies only to warm cells; UNDERPOWERED applies only to warm cells.
- Cold cells: one fresh-process timed unit per block, 10 blocks, no within-cell df claim, no hierarchical model, never UNDERPOWERED, never winner-eligible.
- No fabricated df / no repeated-same-unit-as-independent replication.
- Consistent across statistical design, comparability revision, conditions (COND-01-02), preservation rows (BP-B10/BP-B16/BP-B19), and tests (AT-03).

### F-04 (ratio direction / estimator) - RESOLVED
- `ratio_hat = exp(median_p(d_p))`, `d_p = log(median_RTF,p) - log(median_NRTF,p)` (RTF/NRTF).
- Throughput (`encode_*_per_s`, higher better): `ratio_hat > 1` => RTF higher throughput/faster. Correct.
- Latency (`encode_latency_ms_per_input`, lower better): `ratio_hat > 1` => RTF higher latency/slower. Correct.
- Cold time (descriptive): same lower-better direction. Correct.
- `favorable_ratio = ratio_hat` (throughput) or `1/ratio_hat` (latency/cold); `favorable_ratio > 1` means RTF faster. Winner rule consumes only `favorable_ratio`.
- MME: `favorable_ratio >= 1.10` at point estimate and CI lower bound (latency equivalent `ratio_hat <= 0.909090...`).
- Numerical fixtures independently checked: throughput 120/100 => 1.2 faster; throughput 100/120 => 0.8333 slower; latency 80/100 => ratio 0.8 favorable 1.25 faster; latency 120/100 => ratio 1.2 favorable 0.8333 slower; equal => 1.0. No inversion found.
- Pilot simulates paired-ratio statistic (R-06 fix) with 2000 datasets / 90% target.

### F-07 (preservation coverage) - RESOLVED
- Independently reconstructed from `BENCHMARK_PROTOCOL.md`: **46 dash bullets + 6 corpus-table rows = 52 source units**.
- Matrix rows: 52; IDs `BP-B01..BP-B46`, `BP-T01..BP-T06`; set equality true; no duplicates.
- Missing 0, phantom 0, multi-mapped 0, unresolved destinations 0, empty destination/disposition 0.
- All source texts match exact protocol lines; SHA-256 of quoted text verified for every row; all marked EXACT_QUOTE.
- Six corpus-table rows individually represented with 4 cells each.

### F-09 (breach-window classification) - RESOLVED
- Total deterministic N/C algorithm: N=total breaching windows, C=longest consecutive run.
- Outcomes: 0 => ELIGIBLE; 1 => AFFECTED_CELLS_DESCRIPTIVE_ONLY; 2 consecutive (N=2,C=2) => INVALID_BACKGROUND_LOAD; 2 non-consecutive (N=2,C=1) => RERUN_REQUIRED; exactly 3 any arrangement (N=3, C=1/2/3) => INVALID_BACKGROUND_LOAD; >3 => INVALID_BACKGROUND_LOAD.
- Exhaustive, mutually exclusive, deterministic; unreachable guard present.
- Ceiling aligned to pre-launch gate: mean <=5.0%, p95 <=8.0%, max <=10.0%, benchmark workers excluded.

## 4. Editorial / closure checks
- **F-01:** 45 unique conditions, 0 missing required fields; AT-01 corrected to 45; hash binding independently verified.
- **F-10:** Five consecutive scheduled 1 Hz samples; >0.1s tick miss is missing and breaks run; no interpolation/carry-forward; reset/new run rule present; ACTIVITY_DETECTED predicate recomputable.
- **F-12:** Exactly four gate entries (`pre_launch`, `post_run`, `pre_analysis`, `post_analysis`); named hash fields `analysis_provenance.executed_source_sha256`, `analysis_provenance.analysis_manifest_sha256`, `analysis_provenance.summary_payload_sha256`.
- **F-14:** Full observed and per-cell median ranges both reported and match COLD_WARM.json exactly (RTF full 115.0929-416.1945, per-cell median 122.3509-194.7999; NRTF full 27.8905-85.9859, per-cell median 29.6261-45.6792).
- **F-16:** Recorded only; no frozen evidence modified (historical hashes unchanged).
- **COND-02-02:** `PENDING_EXECUTION` (EXECUTION_READINESS + PRE_LAUNCH_LOCK). No pilot artifact exists. Correct.
- **COND-04-03:** `SATISFIED_IN_REVISION_PENDING_REVIEW` (AMENDMENT_ACCEPTANCE). Closure basis is the encoded operational sustain rule; documentary evidence exists; execution not required. Correct.
- **COND-10-06:** `PENDING_EXECUTION` (EXECUTION_READINESS). Correct.

## 5. Conditions / acceptance tests
- Conditions: **45 total**, **45 unique**, 0 missing required fields. Status split: 29 `SATISFIED_IN_REVISION_PENDING_REVIEW`, 8 `PENDING_LOCK_RESOLUTION`, 8 `PENDING_EXECUTION`.
- No false-satisfied condition found. COND-02-02 is not marked satisfied.
- Acceptance tests: **16 total**. AT-01/AT-07 criteria corrected. AT-15 is `DEFINED_PENDING_EXECUTION` and unpassed. No author pass claimed. No test treated as passed by this review except documentary reproduction checks explicitly labeled as reproduced.

## 6. Statistical / design coherence review
The amended protocol is internally coherent for its stated scope. Specific checks:
- Warm units: timed units with K identical calls, min 10ms, 50ms target, preflight calibration preserved.
- Warm-only inferential df floor and UNDERPOWERED rule are consistent.
- AB/BA pairing, pair_id, joint pair resampling, 10,000 resamples, seed 20261205, percentile CI specified.
- Replication: two disjoint schedules, disjoint blocks/processes/seeds, washout; same-sign CI-excludes-1.0 required.
- Per-metric CV/CI gate: warm-only, both CI half-width <=10% and block-level CV <=10%.
- Winner rule: warm-only, PASS, favorable_ratio CI excludes 1.0, favorable_ratio>=1.10 point+CI lower bound, both schedules same-sign, all gates pass, no cold/decode/e2e/tokens-per-second.
- Background/CPU controls: during-run ceiling equals prelaunch; deterministic breach classification; background audit with operational sustain rule.
- Provenance: four-gate chain and named summary hash fields defined (execution evidence pending).
- Missing/invalid observations: UNDERPOWERED/DESCRIPTIVE_ONLY/INVALID/withdraw rules present.
- Rerun rules: RERUN_REQUIRED for exactly 2 non-consecutive breaches; INVALID_BACKGROUND_LOAD for consecutive/3+.
- Cold-start reporting remains descriptive only.

No new blocking contradiction found. Minor observations recorded in OBS-01..OBS-04.

## 7. Independent static validation reproduction
Author reported 14/14 PASS. Independent reproduction (read-only, no author-package mutation): manifest 17/17 verified; binding hash verified; 45 conditions/fields/statuses verified; 16 tests verified (AT-01=45, AT-07=46+6, AT-15 pending); F-07 recounted 46+6=52 with set equality and hash/quote checks; F-14 ranges recomputed from COLD_WARM.json; F-09 algorithm exhaustively exercised; F-04 numerical fixtures checked; historical manifests 10/10 hash-verified; no pilot/run_002 artifact found; execution boundary flags false. Result: **author static checks reproduced; no contradictory failures found**. The static validator script was not executed to mutate package artifacts (STATIC_VALIDATION_REPORT.json already existed); equivalent checks were reproduced independently.

## 8. Readiness (separate decisions)
- **A. Amendment acceptance:** `C_R2_2_ACCEPTED_WITH_CONDITIONS`. The C-R2.1 required findings are resolved in substance/editorially (F-15 remains design-encoded but pilot-pending by design; COND-02-02 pending). Protocol is internally coherent.
- **B. Plan-lock readiness:** **BLOCKED**. OD-05 and OD-08 unresolved; BLK-07 plan lock/tool+analysis manifests absent; COND-02-02/03 and COND-10-03/05 pending lock/pilot items remain.
- **C. Execution readiness:** **BLOCKED**. BLK-01/02/03/05/06 open; pilot/lock not complete; execution authorization NONE. No benchmark/pilot/run_002 authorized.

## 9. Verdict
`C_R2_2_ACCEPTED_WITH_CONDITIONS`

Rationale: The four previously unresolved substantive defects (F-03, F-04, F-07, F-09) are resolved in the actual artifacts; editorial/binding gaps (F-01/F-10/F-12/F-14) are fixed; F-16 preserved. The protocol is coherent and suitable for acceptance as an amended protocol **subject to conditions**. Remaining conditions are explicit and blocking where required (pilot/lock/execution). This is not execution authorization, not plan-lock freeze, and not a benchmark winner.

## 10. Boundary
Read-only review only. No benchmark/smoke/pilot/run_002 executed. No `PILOT_VARIANCE_AND_BUDGET.json` created. No corpora/env/deps/source/packages/historical evidence/locks changed. No Git operations. Execution authorization remains NONE.
