# C-R2.1 Independent Review Report

- **Review ID**: `C-R2.1-IR-01`
- **Remediation under review**: `C-R2.1`
- **Package**: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_amendment/c_r2_1_remediation/`
- **Parent review**: `C-R2-IR-01` (`C_R2_REVISION_REQUIRED`, 13 required corrections)
- **Review type**: independent, read-only, static-evidence review
- **Date**: 2026-12-05
- **Final verdict**: **`C_R2_1_REVISION_REQUIRED`**
- **Execution authorization**: `NONE`
- **Preserved**: `run_001` = `WORKSTREAM_C_INCONCLUSIVE`; winner = `NOT_DECLARED`

---

## 1. Scope and method

This review was conducted independently of the remediation author. It did not rely on the
author's verification. All 16 findings (`F-01`..`F-16`), all 45 conditions, all 16
acceptance tests, the revised statistical/environment/instrumentation/provenance/comparability
specifications, and the readiness boundaries were examined against the C-R2.1 artifacts and
the preserved historical evidence.

The review is static: no benchmark, smoke test, pilot, corpus download, environment change,
package change, Git operation or publication was performed. New artifacts were written only
inside `c_r2_1_remediation/independent_review/`.

### 1.1 Independent evidence verification

Manifest hashes were recomputed with a completeness-aware verifier (declared hash match plus
uncovered/phantom file detection). All declared hashes match.

| Manifest | Declared | Match | Manifest SHA-256 |
|---|---:|---:|---|
| C-R2.1 remediation | 13 | 13/13 | `b098d0da…f7041` |
| C-R2 package | 12 | 12/12 | `a7930a0a…3b7b1` |
| C-R2 independent review | 11 | 11/11 | `f3342996…c0679` |
| C-R1 review | 12 | 12/12 | `ea689ff3…6a0187` |
| Workstream C | 830 | 830/830 | `15142e5b…af9e16` |
| Workstream A | 11 | 11/11 | `a2eb139b…d7fbb05` |
| Workstream B | 326 | 326/326 | `c40aa913…aa7473` |
| Pre-execution locks | 6 | 6/6 | `ae7f3d0d…94adc0` |
| Planning review | 5 | 5/5 | `e6d1ff64…3615b4` |

Two **coverage anomalies** were found (not hash mismatches): the C-R2 package manifest predates
C-R2.1 and therefore does not cover the `c_r2_1_remediation/` subtree (26 uncovered files);
the Workstream B manifest leaves `MANIFEST_VERIFICATION.json` uncovered. Both are informational
and consistent with how those manifests were produced.

---

## 2. Finding-by-finding outcome

Full details are in `FINDING_BY_FINDING_VERDICT.json`.

| Finding | Severity | Outcome | Required? |
|---|---|---|---|
| F-01 | MAJOR | Resolved with minor gap (no explicit plan-lock freeze of conditions; AT-01 count stale) | Yes |
| F-02 | MAJOR | **Resolved** — AC-01e withdrawn, per-metric gate only | Yes |
| F-03 | MAJOR | **Not resolved** — cold-cell df contradiction | Yes |
| F-04 | MAJOR | **Not resolved** — throughput direction inverted | Yes |
| F-05 | MAJOR | **Resolved** — two schedules inside run_002 | Yes |
| F-06 | MAJOR | **Resolved** — OD-05/OD-08 are pre-launch lock blockers | Yes |
| F-07 | MAJOR | Partially resolved — matrix count/coverage claim not reproducible | Yes |
| F-08 | MAJOR | **Resolved** — measured frequency/power gate | Yes |
| F-09 | MODERATE | Partially resolved — violation table gaps | Yes |
| F-10 | MODERATE | Resolved with minor clarification ("sustained ≥ 5 s") | Yes |
| F-11 | MODERATE | **Resolved** — separation + ≤ 1% exact-cell exception | Yes |
| F-12 | MODERATE | Resolved with minor clarification (summary field; gate-count wording) | Yes |
| F-13 | MINOR | **Resolved** — consistent longform conjunction | No |
| F-14 | MINOR | Partially resolved — ranges are cell medians, not full sample | No |
| F-15 | MAJOR | Resolved as specification, numeric outcome pending pilot | Yes |
| F-16 | INFO | Recorded; frozen C-R1 manifest unchanged | No |

**Result: 9 of 13 required corrections are resolved in substance; 4 are not (F-03, F-04, F-07, F-09).**
Of the 9 resolved, F-01, F-10 and F-12 still need editorial or closure-test edits, and AT-01/AT-07
contain arithmetically invalid pass criteria (34 vs 45 conditions; 52 vs 46 bullets).
No finding was renamed, merged or dropped. F-16 was recorded without editing frozen evidence.

---

## 3. Substantive defects requiring revision

### R-01 (MAJOR, F-03) — Cold cells cannot satisfy the universal df floor

`STATISTICAL_DESIGN_REVISION.md §2.2` gives cold cells one timed unit per block and 10 blocks.
`§2.3` requires `df_within_cell = Σ(n_i − 1) ≥ 20` for **each** cell × tokenizer × metric.
For cold cells `n_i = 1`, so `df_within_cell = 0 < 20`, and `§2.4` would label every cold cell
`UNDERPOWERED`. Yet `§1` and `CROSS_TOKENIZER_COMPARABILITY_REVISION.md §1.1` list
`cold_import_time` and `cold_snapshot_load_time` as winner-eligible. The rule disables two of
the six winner-family metrics.

**Fix**: add a cold-cell df rule (e.g. between-block df `B − 1 ≥ 9`, or repeated fresh-process
units so `n_i > 1`) and reconcile §2.2–§2.4 with §1 and AC-01g.

### R-02 (MAJOR, F-04) — Throughput direction convention is inverted

`CROSS_TOKENIZER_COMPARABILITY_REVISION.md §4.2` states that for `encode_*_per_s`
(`ratio_hat > 1.0`) RTF is **slower**. The estimand is
`ratio_hat = exp(median_p[log(median_RTF,p) − log(median_NRTF,p)])`. A value > 1 means RTF's
median throughput is **higher**, i.e. RTF is **faster**. Because the winner rule consumes the
ratio "in the declared direction", this error can invert a throughput winner.

**Fix**: correct the throughput row (or define the per-metric sign explicitly) so the declared
direction cannot be inverted.

### R-03 (MAJOR, F-07) — Preservation matrix count and coverage claim are not reproducible

`BENCHMARK_PROTOCOL.md` has 85 lines and **46** `- ` bullets. The matrix declares
`original_bullet_count = 52` and `source_bullets_covered = 52`, while its 47 `source_bullets`
entries are **text snippets** (24 exact quotes, 23 paraphrases), not numeric indices. The extra
six are the corpus-table slices, but row 12 (`CORP-01`) collapses all six into one entry. The
`coverage_check` therefore says "against the 52 protocol bullets" although there are 46 bullets.
Substantive coverage is present, but the claim "complete and non-overlapping at the bullet level"
cannot be mechanically reproduced.

**Fix**: reconcile the count (46 bullets + 6 table rows), enumerate the six slices or quote the
bullets exactly, or relabel the matrix as a semantic mapping and recompute `unmapped_requirements`
honestly.

### R-04 (MODERATE, F-09) — During-run violation table has undefined states

`ENVIRONMENT_CONTROL_REVISION.md §3.2` defines responses for 0, exactly 1, 2 consecutive and
> 3 total breaching windows. **Exactly 2 non-consecutive** and **exactly 3 total** breaches have
no label. Every gate state must map to one eligibility outcome.

**Fix**: complete the violation table.

### R-05 to R-10 — Remaining corrections

- **R-05 (F-01)**: add an explicit plan-lock binding (conditions-file hash) and correct AT-01's
  "34 unique conditions" to 45. The finding itself is resolved in substance; this is a
  closure-test/binding fix.
- **R-06 (F-15/SD-D3)**: state that the pilot Monte Carlo simulates the paired-ratio statistic;
  define and freeze the "10% minimum meaningful effect" used by winner condition 3 (including its
  sign/threshold convention).
- **R-07 (F-10)**: define "sustained for ≥ 5 s" operationally (e.g. five consecutive 1 Hz samples).
- **R-08 (F-12)**: name the `STATISTICAL_SUMMARY.json` field carrying the executed-source hash;
  reconcile three-vs-four gate log entries.
- **R-09 (F-14)**: relabel the cold ranges as the range of per-cell medians (or use the full
  sample range) and update AT-14.
- **R-10 (COND-02-02)**: reclassify the condition or split it. It is marked
  `SATISFIED_IN_REVISION`, but its predicate and closure test require an unauthorized preflight
  pilot and `PILOT_VARIANCE_AND_BUDGET.json`. The design rule can be satisfied while the pilot
  evidence remains pending; the condition must not claim both at once.

---

## 4. Condition review (45 conditions)

Full detail is in `CONDITION_BY_CONDITION_VERDICT.json`.

- 45 conditions, **45 unique IDs**, no duplicates, no missing required fields.
- All `condition_ids` referenced by the disposition resolve; no circular/self dependency found.
- 30 are `SATISFIED_IN_REVISION_PENDING_REVIEW`; 8 `PENDING_LOCK_RESOLUTION`; 7 `PENDING_EXECUTION`.
- Independent reclassification: **24** statically verified, **8** objectively pending lock
  resolution, **6** objectively pending execution, and **7** flagged.
- Most execution-dependent conditions are correctly marked `PENDING_EXECUTION`; `COND-02-02` is
  the exception — it is marked satisfied although its closure test needs an unauthorized pilot
  (R-10).
- 7 conditions are flagged: `COND-PKG-02`, `COND-01-02`, `COND-02-01`, `COND-02-02`,
  `COND-04-02`, `COND-04-03`, `COND-10-06`. Four are blocking (`COND-PKG-02`/F-07,
  `COND-01-02`/F-03, `COND-02-01`/F-04, `COND-04-02`/F-09); three are required non-blocking
  edits (`COND-02-02`, `COND-04-03`, `COND-10-06`).
- `COND-10-02` is objectively pending execution; its `STATISTICAL_SUMMARY.json` field-naming
  note is tracked under R-08.
- The "may be"/"sufficient" string hits are in `failure_consequence` prose, not in acceptance
  predicates.

---

## 5. Acceptance-test verification

Full detail is in `ACCEPTANCE_TEST_VERIFICATION.json`. AT-15 is **not passed**.

| Class | Tests |
|---|---|
| Independently verified | AT-02, AT-06, AT-08, AT-13, AT-16 |
| Partially verified | AT-01, AT-03, AT-04, AT-05, AT-07, AT-09, AT-10, AT-11, AT-12, AT-14 |
| Requires authorized pilot | AT-15 |
| Not verified | — |

AT-15 requires an authorized pilot and remains `REQUIRES_AUTHORIZED_PILOT`. The author recorded
no test as passed. AT-01 and AT-07 have arithmetically invalid pass criteria (34 vs 45
conditions; 52 vs 46 bullets) and are therefore classified partially verified, not passed.

---

## 6. Technical review summaries

### 6.1 Statistical design

- Per-metric CV is preserved and AC-01e cannot re-enter a gating path.
- Timed-unit floors exist but conflict with cold cells (R-01).
- Process (block) vs within-process (timed unit) replication is correctly modelled, except cold.
- Pairing, ratio-of-medians estimand, joint matched-pair bootstrap, seed and percentile CI are explicit.
- Two-schedule replication unit is unambiguous.
- Outlier policy is preserved (no removal by default; Tukey as sensitivity).
- Defects: cold df (R-01), direction inversion (R-02), undefined minimum meaningful effect and
  paired-pilot simulation (R-06).

### 6.2 Environment controls

- Measurable CPU ceilings (mean ≤ 5.0%, p95 ≤ 8.0%, max ≤ 10.0%) aligned with pre-launch.
- ENV-05R requires a verified fixed-frequency plan or measured effective-clock stability; High
  Performance alone cannot pass.
- Background detection is measurable with numeric thresholds and a recomputable binary result.
- Gaps: undefined violation-table states (R-04) and "sustained" definition (R-07).

### 6.3 Instrumentation isolation and provenance

- Primary timed path permits only `perf_counter_ns`, the K calls and minimal bookkeeping.
- Secondary metrics run in a separate pass/process; the feature flag is frozen false.
- Interleaving is an explicit exception with a 30-paired-unit, ≤ 1% exact-cell test.
- Three-gate provenance plus post-analysis verification closes the edit-after-lock hole.
- Minor: summary hash field name and gate-entry count (R-08).

### 6.4 Corpus and comparability

- Provenance, licensing and hash controls are specified (`CORPUS_MANIFEST v2`, aggregate hash in
  the plan lock), but corpus staging remains an execution blocker (BLK-01/02).
- Cross-tokenizer partition is preserved; tokenizer-native and secondary metrics are never ranked.
- Mandatory comparability labels and the no-ranking guard are present.
- Defects: throughput direction inversion (R-02) and cold-range label (R-09).

---

## 7. Readiness boundaries

Full detail is in `BLOCKER_AND_READINESS_ASSESSMENT.json`.

- **OD-05 / OD-08**: correctly reclassified as `blocking=true`, `PRE_LAUNCH_LOCK` (closes F-06).
- **BLK-01 / BLK-02**: OPEN — NL and multilingual corpora not staged.
- **BLK-03**: OPEN — quiet-window/ENV-05R not demonstrated.
- **BLK-05**: OPEN — no execution authorization.
- **BLK-06**: review performed; because the verdict is `C_R2_1_REVISION_REQUIRED`, it does not
  close to accepted and remains open pending a revised package and a further review.
- **BLK-07**: EXPECTED_OPEN — no new tool/analysis manifests or plan lock exist.

Three decisions remain separate:

| Decision | Status |
|---|---|
| Review readiness | COMPLETE (this review) |
| Amendment acceptance | **NOT GRANTED** |
| Plan-lock readiness | BLOCKED (OD-05, OD-08, BLK-07) |
| Execution readiness | BLOCKED (BLK-01, BLK-02, BLK-03, BLK-05, BLK-06) |

Amendment acceptance would not imply lock readiness, and lock readiness would not imply
execution authorization.

---

## 8. Final verdict

**`C_R2_1_REVISION_REQUIRED`**

The remediation substantially improves the package: AC-01e is fully withdrawn, the paired-ratio
estimator and two-schedule replication unit are specified, the environment frequency/power gate
is measurable, background detection is recomputable, instrumentation is isolated, analysis
provenance has a third gate, and the readiness classification is corrected. Nine of thirteen
required corrections are resolved in substance.

However, four required corrections retain normative defects:

1. **F-03** — the universal within-cell degrees-of-freedom floor makes every cold cell
   `UNDERPOWERED`, contradicting the winner-eligible cold metrics.
2. **F-04** — the throughput direction convention is inverted and can invert a winner.
3. **F-07** — the preservation-matrix count (52 vs 46 bullets) and coverage claim are not
   reproducible.
4. **F-09** — the during-run violation table leaves two breach states undefined.

In addition, three resolved corrections need edits that are required before acceptance:
F-01's `AT-01` asserts 34 conditions when 45 exist and the conditions file has no plan-lock
binding; F-10's "sustained" definition and F-12's hash-field/gate-count wording are incomplete;
and `COND-02-02` overclaims satisfaction of a pilot that has not been authorized. These do not
independently reopen the four normative findings but must be corrected in the same revision.

These are correctness defects in normative rules, not merely editorial issues. A revised package
that addresses R-01..R-10 must be independently reviewed again before amendment acceptance.

---

## 9. Boundary attestation

This review was read-only with respect to the C-R2.1 package and all historical evidence. No
benchmark, smoke test, pilot, corpus download or substitution, environment change, package
change, Workstream D/E work, Goose training/inference, Git operation or publication was
performed. New files were created only in `c_r2_1_remediation/independent_review/`. No winner
was declared and no execution was authorized.

---

## 10. Review artifacts

- `C_R2_1_INDEPENDENT_REVIEW_REPORT.md` (this report)
- `FINDING_BY_FINDING_VERDICT.json`
- `CONDITION_BY_CONDITION_VERDICT.json`
- `ACCEPTANCE_TEST_VERIFICATION.json`
- `STATISTICAL_DESIGN_REVIEW.json`
- `ENVIRONMENT_CONTROL_REVIEW.json`
- `INSTRUMENTATION_AND_PROVENANCE_REVIEW.json`
- `CORPUS_AND_COMPARABILITY_REVIEW.json`
- `BLOCKER_AND_READINESS_ASSESSMENT.json`
- `INDEPENDENT_REVIEW_VERDICT.json`
- `COMMAND_LOG.json`
- `SHA256SUMS.txt` (self-excluding manifest)
