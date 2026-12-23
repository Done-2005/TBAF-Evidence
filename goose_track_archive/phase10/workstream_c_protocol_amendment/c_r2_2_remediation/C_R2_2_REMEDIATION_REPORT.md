# C-R2.2 Protocol Amendment Remediation Report

- **Remediation**: `C-R2.2`
- **Responds to**: `C-R2.1-IR-01`, verdict `C_R2_1_REVISION_REQUIRED`
- **Parent amendment**: `C-R2`; parent remediation: `C-R2.1`
- **Original Workstream C verdict**: `WORKSTREAM_C_INCONCLUSIVE` (preserved)
- **Winner**: `NOT_DECLARED` (preserved)
- **Execution authorization**: `NONE`
- **Verdict of this package**: `C_R2_2_READY_FOR_INDEPENDENT_REVIEW`
- **Acceptance declared**: `false` — this package requests review, it does not accept itself

This report describes what C-R2.2 changed, why, and where. It does not approve the amendment, does not freeze a plan lock, does not authorize execution and does not declare a winner. A fresh, read-only independent review is required before any further step.

---

## 1. Scope and write boundary

C-R2.2 creates exactly one directory:

```
NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_amendment/c_r2_2_remediation/
```

C-R2.1, its independent review, C-R2, C-R1, Workstreams A/B/C, the pre-execution locks, the planning review and all historical manifests are preserved unchanged. The package re-reads ten historical manifests and records their hashes in `SOURCE_ARTIFACT_INVENTORY.json`; none is regenerated or edited.

No benchmark, smoke test, pilot, `run_002`, training, inference, corpus download, corpus substitution, environment change, package change, lock change, Workstream D/E entry, Git operation or publication was performed.

---

## 2. Response to the C-R2.1 independent review

The review returned ten revision items (R-01 through R-10) and a finding-by-finding verdict over F-01 through F-16. Of the thirteen findings that required correction before acceptance, nine were resolved in substance and four were not: F-03, F-04, F-07 and F-09. C-R2.2 addresses those four substantively and closes the remaining editorial and binding gaps.

| Review item | Finding | C-R2.2 response | Location |
|---|---|---|---|
| R-01 | F-03 | Cold cells become descriptive-only; the df floor is warm-only; no df is fabricated | `STATISTICAL_DESIGN_REVISION.md` §1–§2, §10; `CROSS_TOKENIZER_COMPARABILITY_REVISION.md` §1 |
| R-02 | F-04 | Throughput direction corrected; `favorable_ratio` makes it non-invertible | both revisions §4/§5 |
| R-03 | F-07 | Preservation matrix rebuilt as 46 dash bullets + 6 corpus-table rows = 52 units | `PRESERVATION_MATRIX_REVISION.json` |
| R-04 | F-09 | Breach classification made total, including 2 non-consecutive and exactly 3 | `ENVIRONMENT_CONTROL_REVISION.md` §3.2 |
| R-05 | F-01 | Conditions-file SHA-256 bound into the plan lock; AT-01 corrected to 45 | `AMENDMENT_CONDITIONS_BINDING.json`; `REMEDIATION_ACCEPTANCE_TESTS.json` AT-01 |
| R-06 | F-15 | Pilot Monte Carlo simulates the paired-ratio statistic; 10% MME defined | `STATISTICAL_DESIGN_REVISION.md` §4.2, §10 |
| R-07 | F-10 | "Sustained >= 5 s" operationalized as five consecutive scheduled samples | `ENVIRONMENT_CONTROL_REVISION.md` §4.2 |
| R-08 | F-12 | Exactly four gate entries; summary hash fields named | `GATE_ENTRY_AND_HASH_SCHEMA_REVISION.json` |
| R-09 | F-14 | Full observed range and per-cell median range reported separately | `CROSS_TOKENIZER_COMPARABILITY_REVISION.md` §6.1 |
| R-10 | F-01 / F-06 / F-15 | Conditions binding, lock blockers and readiness split preserved and clarified | `OPEN_CONDITIONS_AND_BLOCKERS.json`; `C_R2_2_REMEDIATION_SUMMARY.json` |

All sixteen finding IDs and their original severities are retained exactly once in `REVIEW_FINDING_TRACEABILITY.json`. No finding is renamed, merged or dropped, and none is claimed closed.

---

## 3. Substantive corrections

### 3.1 F-03 — cold-cell degrees of freedom

**Defect.** C-R2.1 listed `cold_import_time` and `cold_snapshot_load_time` as winner-eligible while requiring `df_within_cell = Σ(n_i − 1) >= 20` for every cell. The cold design has one fresh-process timed unit per block, so `n_i = 1` and `df_within_cell = 0`. Every cold cell would have been labelled `UNDERPOWERED`, disabling two of the six claimed winner metrics.

**Decision.** The contradiction is removed without fabricating degrees of freedom and without adding unauthorized cold repetitions:

- the inferential winner family is exactly the four warm encode metrics (`encode_chars_per_s`, `encode_bytes_per_s`, `encode_docs_per_s`, `encode_latency_ms_per_input`);
- the `df_within_cell >= 20` floor and the `UNDERPOWERED` label apply only to warm winner-eligible cells;
- cold cells keep one fresh-process unit per block and ten blocks, are labelled `DESCRIPTIVE_ONLY_COLD`, are never labelled `UNDERPOWERED`, and are absent from every winner predicate;
- a cold cross-tokenizer ratio may be reported with a bootstrap CI, labelled `DESCRIPTIVE_ONLY_COLD`, but it cannot produce a winner;
- no hierarchical variance-components model is fitted to cold cells.

This is recorded as `P-01-R` in the comparability revision. It is a correction of an unsupported inferential claim, not a relaxation of a gate.

### 3.2 F-04 — paired-ratio direction, estimator and minimum effect

**Defect.** The C-R2.1 cross-tokenizer section said throughput `ratio_hat > 1.0` means RTF is slower. That is inverted: for a throughput metric, a ratio above one means RTF processed more per second and is faster.

**Convention (normative, non-invertible).**

```
d_p       = log(median_RTF,p) − log(median_NRTF,p)
ratio_hat = exp( median_p(d_p) )                     # RTF relative to NRTF
favorable_ratio = ratio_hat        for throughput metrics
favorable_ratio = 1 / ratio_hat    for latency and cold-time metrics
```

`favorable_ratio > 1` always means RTF is faster. The winner rule consumes `favorable_ratio`, so no metric class can be flipped after seeing results. Worked fixtures:

| Metric class | RTF | NRTF | `ratio_hat` | `favorable_ratio` | Classification |
|---|---:|---:|---:|---:|---|
| Throughput | 120 | 100 | 1.2 | 1.2 | RTF faster |
| Throughput | 100 | 120 | 0.8333 | 0.8333 | RTF slower |
| Latency | 80 | 100 | 0.8 | 1.25 | RTF faster |

The estimand is `exp(median_p d_p)` over matched AB/BA pairs, with `pair_id` recorded on every block. The interval is a 95% percentile CI from 10,000 joint matched-pair resamples with seed `20261205`. Unpaired and ratio-of-means analyses are sensitivity only.

The pilot that derives the block budget now simulates this paired-ratio statistic, not an isolated per-tokenizer median. The "10% minimum meaningful effect" is frozen as `favorable_ratio >= 1.10` at both the point estimate and the CI lower bound; for latency this is equivalently `ratio_hat <= 0.909090...`.

### 3.3 F-07 — 52 source units, not 52 bullets

**Defect.** C-R2.1 claimed 52 protocol bullets while `BENCHMARK_PROTOCOL.md` contains 46 dash bullets. The six corpus-table rows were never separately represented, so the preservation claim was neither complete nor reproducible.

**Rebuild.** `PRESERVATION_MATRIX_REVISION.json` defines an explicit extraction rule and maps:

| Unit type | IDs | Count |
|---|---|---:|
| Dash bullets (`- ` prefix) | `BP-B01` … `BP-B46` | 46 |
| Corpus-table data rows | `BP-T01` … `BP-T06` | 6 |
| **Total source units** | | **52** |

Each row carries a stable ID, the source line, the exact quote with its SHA-256, a quotation type, a disposition and a non-empty destination. Coverage is computed by set equality between the protocol-derived IDs and the matrix IDs: missing 0, duplicate 0, phantom 0, multi-mapped 0, unresolved destinations 0, coverage 100%. AT-07 was corrected from "52 bullets" to "46 dash bullets + 6 corpus-table rows".

### 3.4 F-09 — total breach-window classification

**Defect.** The C-R2.1 violation table defined 0, exactly 1, 2 consecutive and more than 3 breaching windows, leaving exactly 2 non-consecutive and exactly 3 total unlabelled.

**Fix.** `ENVIRONMENT_CONTROL_REVISION.md` §3.2 defines `N` (total breaching windows) and `C` (longest consecutive run) and assigns exactly one label to every sequence:

| Sequence | Label |
|---|---|
| 0 | `ELIGIBLE` |
| exactly 1 | `AFFECTED_CELLS_DESCRIPTIVE_ONLY` |
| exactly 2 consecutive | `INVALID_BACKGROUND_LOAD` |
| exactly 2 non-consecutive | `RERUN_REQUIRED` |
| exactly 3, any arrangement | `INVALID_BACKGROUND_LOAD` |
| more than 3 | `INVALID_BACKGROUND_LOAD` |

The during-run ceiling equals the pre-launch ceiling: mean <= 5.0%, p95 <= 8.0%, max <= 10.0% of system CPU excluding benchmark workers. `AC-04e` is withdrawn and `AC-04e-R` adopted.

---

## 4. Closure and binding corrections

### 4.1 F-01 — 45 conditions and an explicit plan-lock binding

`AMENDMENT_CONDITIONS.json` contains exactly **45** unique condition IDs (3 package + 42 amendment). `AMENDMENT_CONDITIONS_BINDING.json` records the raw-byte SHA-256 of that file and binds the value into the plan-lock field `amendment_conditions_file_sha256`. Any later edit to the conditions file changes the hash and invalidates the lock. AT-01 now says 45, not 34, and checks the binding.

### 4.2 F-10 — operational sustain rule

"Sustained for >= 5 s" is defined as **five consecutive scheduled 1 Hz samples** above threshold from the same process. A sample more than 0.1 s from its tick is missing; a missing sample breaks the run; samples are never interpolated or carried forward; a new run needs five new consecutive samples. `ACTIVITY_DETECTED` is recomputable from the timestamped series, thresholds and `BACKGROUND_ACTIVITY_AUDIT.json`.

### 4.3 F-12 — four gate entries and named summary hash fields

`GATE_ENTRY_AND_HASH_SCHEMA_REVISION.json` fixes the chain at exactly four entries: `pre_launch`, `post_run`, `pre_analysis`, `post_analysis`. `STATISTICAL_SUMMARY.json` must carry the named fields:

- `analysis_provenance.executed_source_sha256` (path-to-hash map; executed source preserved under `analysis_executed/`)
- `analysis_provenance.analysis_manifest_sha256`
- `analysis_provenance.summary_payload_sha256`
- `analysis_provenance.interpreter_sha256`
- `analysis_provenance.wheel_hashes`

---

## 5. Non-required residuals

### 5.1 F-14 — historical cold ranges

The preserved `run_001` cold fresh-process table gives:

| Package | Full observed sample range | Per-cell median range |
|---|---|---|
| RTF | 115.0929 – 416.1945 ms | 122.3509 – 194.7999 ms |
| NRTF | 27.8905 – 85.9859 ms | 29.6261 – 45.6792 ms |

The narrow range is the per-cell median range, not the full observed range. Both are now reported with correct labels and rounded containing ranges (110–420 and 120–200 ms for RTF; 27–90 and 30–46 ms for NRTF). Any historical statement carries `ORDER-OF-MAGNITUDE, DIRECTIONALLY COMPARABLE ONLY`.

### 5.2 F-16 — maintenance note

C-R1's register records 5.2% / 2.3% while `WARM_PROCESS_VARIANCE.json` records 3.761%. C-R2, C-R2.1 and C-R2.2 cite the controlling analysis file (`WARM_PROCESS_VARIANCE.json`). The discrepancy is recorded here; no frozen evidence was edited.

---

## 6. Conditions

All 45 C-R2.1 condition IDs are preserved. Only predicates, closure tests and statuses required by the corrections changed, each with a documented reason in `AMENDMENT_CONDITIONS.json#preservation.documented_changes`.

| Status | Count | Meaning |
|---|---:|---|
| `SATISFIED_IN_REVISION_PENDING_REVIEW` | 29 | Rule encoded; closure requires independent review |
| `PENDING_LOCK_RESOLUTION` | 8 | Rule defined; value must be frozen in the amended plan lock |
| `PENDING_EXECUTION` | 8 | Requires a separately authorized pilot or run |
| `RECORDED_NO_CHANGE` | 0 | — |
| **Total** | **45** | |

`COND-02-02` is `PENDING_EXECUTION`, not satisfied. No pilot artifact exists. `PILOT_VARIANCE_AND_BUDGET.json` was not created.

---

## 7. Acceptance tests

`REMEDIATION_ACCEPTANCE_TESTS.json` defines AT-01 through AT-16.

- AT-01 now requires 45 unique conditions and verifies the conditions-file hash binding.
- AT-07 now requires 46 dash bullets plus 6 corpus-table rows, with set equality and mechanically recomputed coverage.
- AT-03, AT-04, AT-09, AT-10, AT-12 and AT-14 were updated for the corrected predicates.
- AT-15 remains `DEFINED_PENDING_EXECUTION` and `at_15_passed = false`; the pilot is not authorized.
- No test is recorded as passed by the author (`tests_passed_by_author = 0`; `author_verification_claimed = false`).

Encoding a test is not passing it. An independent reviewer must execute AT-01 through AT-14 and AT-16. AT-15 can only be executed after a separately authorized pilot.

---

## 8. Readiness split

| Dimension | Status | Reason |
|---|---|---|
| Review readiness | `READY` | Corrections encoded; 45 conditions, 16 tests and 16 findings traceable; static validation recorded separately. This does not imply acceptance. |
| Lock readiness | `BLOCKED` | OD-05, OD-08, BLK-07, the conditions binding, the analysis/tool manifests and the pilot-derived block budget are not frozen. |
| Execution readiness | `BLOCKED` | BLK-01, BLK-02, BLK-03, BLK-05 and BLK-06 remain open; execution authorization is `NONE`. |

---

## 9. Corpus requirements addendum (F-13, inherited)

`NL_LONGFORM_V2` is the conjunction:

```
>= 100 documents
AND each document >= 10 KB
AND total corpus >= 10 MB
AND documented mean document length between 50 KB and 500 KB
```

Worked checks: 120 docs × 100 KB = 12 MB → PASS. 100 docs × 10 KB = 1 MB → FAIL on total size. The four predicates can hold simultaneously. This is a documentary restatement only; no corpus was downloaded or substituted.

---

## 10. Files and integrity

The package contains the artifacts listed in `CHANGED_FILE_REGISTER.json`. `C_R2_2_MANIFEST.sha256` is generated last and excludes itself. Every source artifact is recorded with its raw-byte SHA-256 in `SOURCE_ARTIFACT_INVENTORY.json`; all ten historical manifests recheck as matching.

`validate_c_r2_2.py` performs static/documentary checks over counts, IDs, coverage, the conditions binding, acceptance-test criteria, the gate schema, the register file set, the boundary flags and historical manifest preservation. Its result is recorded in `STATIC_VALIDATION_REPORT.json`. That report is the authority on static validation; this narrative does not claim a pass for it.

---

## 11. Limitations

- Static/documentary validation only. No runtime, benchmark, environment or pilot evidence is claimed.
- Historical manifest hashes match, but older manifests leave some subtree files uncovered (C-R2 leaves 38, Workstream B leaves 1). Those historical coverage anomalies are recorded, not altered.
- COND-02-02, mandatory lock values and all execution blockers cannot close without separately authorized work.
- The verdict is review readiness, not acceptance.

---

## 12. Boundary statement

C-R2.2 is a specification-remediation package. It does not authorize execution. `run_001` remains `WORKSTREAM_C_INCONCLUSIVE`; the winner remains `NOT_DECLARED`; execution authorization remains `NONE`.
