# C-R2.1 Remediation Report

- **Remediation**: `C-R2.1`
- **Responds to**: independent review `C-R2-IR-01` (`C_R2_REVISION_REQUIRED`)
- **Parent amendment**: `C-R2`
- **Original run verdict preserved**: `WORKSTREAM_C_INCONCLUSIVE`
- **Winner status preserved**: `NOT_DECLARED`
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **Execution authorized**: `NO`

---

## 1. Purpose and scope

The C-R2 independent review returned `C_R2_REVISION_REQUIRED` with **9 MAJOR, 4 MODERATE, 2 MINOR and 1 INFO** findings: **13 required corrections** and 3 non-required observations. This remediation addresses every required correction at a named location, also addresses both MINOR observations, and records the INFO observation without touching frozen evidence.

This package does not approve the amendments, freeze a plan lock, resolve a corpus, change an environment, run the benchmark, declare a winner or authorize anything. It is a revision of the amendment text for fresh read-only review.

The finding-by-finding record is `REVIEW_FINDING_TRACEABILITY.json`. The per-amendment dispositions are in `AMD_01_TO_10_REVISED_DISPOSITION.json`. The machine-readable conditions are in `AMENDMENT_CONDITIONS.json`. The objective tests are in `REMEDIATION_ACCEPTANCE_TESTS.json`.

---

## 2. The 13 required corrections at a glance

| Finding | Severity | Correction | Primary location |
|---|---|---|---|
| `F-01` | MAJOR | Structured conditions for every conditional amendment | `AMENDMENT_CONDITIONS.json` (45 conditions) |
| `F-02` | MAJOR | Withdraw `AC-01e`; per-metric gate only | `STATISTICAL_DESIGN_REVISION.md §7` |
| `F-03` | MAJOR | Minimum timed-unit and df floors | `STATISTICAL_DESIGN_REVISION.md §2` |
| `F-04` | MAJOR | Paired cross-tokenizer ratio, pairing and bootstrap | `STATISTICAL_DESIGN_REVISION.md §5` |
| `F-05` | MAJOR | Two-schedule replication unit inside `run_002` | `STATISTICAL_DESIGN_REVISION.md §6` |
| `F-06` | MAJOR | OD-05 and OD-08 reclassified as PRE_LAUNCH_LOCK blockers | `OPEN_DECISIONS_AND_BLOCKERS.json` |
| `F-07` | MAJOR | Complete protocol preservation matrix | `AMD_01_TO_10_REVISED_DISPOSITION.json#protocol_preservation_matrix` |
| `F-08` | MAJOR | Measured frequency/power-state gate | `ENVIRONMENT_CONTROL_REVISION.md §2` |
| `F-09` | MODERATE | During-run CPU ceiling aligned with pre-launch | `ENVIRONMENT_CONTROL_REVISION.md §3` |
| `F-10` | MODERATE | Measurable background-activity detection | `ENVIRONMENT_CONTROL_REVISION.md §4` |
| `F-11` | MODERATE | Instrumentation separation and 1% interleaving cap | `INSTRUMENTATION_ISOLATION_REVISION.md` |
| `F-12` | MODERATE | Three-gate analysis provenance | `TOOL_AND_ANALYSIS_PROVENANCE_REVISION.md §3` |
| `F-15` | MAJOR | Pilot-derived block budget | `STATISTICAL_DESIGN_REVISION.md §4` |

The two MINOR corrections are `F-13` (consistent `NL_LONGFORM_V2` predicates) and `F-14` (exact historical cold ranges). The INFO item is `F-16` (a C-R1 register/analysis CV discrepancy that does not affect C-R2 or C-R2.1).

---

## 3. Correction detail

### 3.1 `F-01` — structured conditions (`AMD-01`, `AMD-02`, `AMD-03`, `AMD-04`, `AMD-05`, `AMD-06`, `AMD-07`, `AMD-10`)

Every conditional amendment now has an explicit `conditions` array with a stable `COND-*` ID, an exact binary predicate, a closure test, an evidence artifact, a blocking scope, a failure consequence, remaining dependencies, an owner and a `status_after_revision`. Conditions are separate from acceptance criteria so that a verification check cannot be mistaken for the normative condition. `AMD-08` and `AMD-09` remain `ACCEPT` with empty condition arrays.

Condition status is honest: 30 conditions are `SATISFIED_IN_REVISION_PENDING_REVIEW`, 8 are `PENDING_LOCK_RESOLUTION` and 7 are `PENDING_EXECUTION`. A revision-encoded condition is not closed until the independent reviewer confirms it.

### 3.2 `F-02` — `AC-01e` withdrawn

`AC-01e` allowed up to 20% of key metrics to fail the locked uncertainty target while the run still passed. It is now marked **WITHDRAWN** everywhere. `AC-01e-R` requires each key directly comparable cell-metric to satisfy, in its own right:

```
block-level 95% CI half-width <= 10% of the block-level median
AND
block-level CV <= 10%
```

The winner rule consumes only per-metric `PASS` classifications. Any aggregate figure may appear only in a table labelled `NON-GATING DESCRIPTIVE SUMMARY`.

### 3.3 `F-03` — minimum observation budget

A single 50 ms timed unit per block leaves `σ²` unidentifiable. The revision requires at least 10 measured units per block for micro/meso cells, 5 for large cells, and `df_within_cell >= 20` per cell. A cell below any floor is `UNDERPOWERED` and excluded from the winner family. The floors are plan-lock fields.

### 3.4 `F-04` — paired cross-tokenizer ratio

The previously referenced but unspecified cross-tokenizer interval is now defined: matched AB/BA pairs, `d_p = log(median_RTF,p) - log(median_NRTF,p)`, `ratio_hat = exp(median_p d_p)`, 10,000 joint matched-pair resamples, seed `20261205`, 95% percentile CI. The unpaired and ratio-of-means analyses are sensitivity only.

### 3.5 `F-05` — replication unit

The ambiguous "≥ 2 independent schedules/runs" is replaced by two pre-registered schedules inside `run_002`: `SCHEDULE_A` (AB) and `SCHEDULE_B` (BA), with disjoint blocks and processes, independent seeds and a preregistered washout. A winner requires same-sign CI-excludes-1.0 in both. A single schedule yields only `PROVISIONAL_DIRECTIONAL`. No `run_003` is assumed.

### 3.6 `F-06` — lock blockers

`OD-05` (primary warm mode, `R_max`, probe interval, drift threshold, wall cap) and `OD-08` (block/unit budget, cap, stop rule, pilot estimates) are now `blocking=true` with `blocking_scope=PRE_LAUNCH_LOCK`. `BLK-01`, `BLK-02`, `BLK-03` and `BLK-05` remain execution or hard-scope blockers. `BLK-06` now reads `REVIEW_PERFORMED_REVISION_REQUIRED` until a fresh review accepts this revision.

### 3.7 `F-07` — traceability correction

The unsupported claim that `unmapped_requirements` was empty is replaced by a derived preservation matrix in `AMD_01_TO_10_REVISED_DISPOSITION.json#protocol_preservation_matrix`. It contains 26 rows covering all 52 bullets of `BENCHMARK_PROTOCOL.md`: 10 preservation rows and 16 amendment rows. Each row has a destination and a frozen-value requirement, and the zero unmapped count is recomputed from the mapping rather than asserted.

The matrix explicitly traces clean venv/process separation, the fixed seed and identical corpus order, the interleaved/randomized schedule, equal repetition counts, the timeout policy, environment capture fields, error/timeout reporting, and the required evidence outputs.

### 3.8 `F-08` — frequency and power-state gate

`ENV-05` is superseded by `ENV-05R`. A `PASS` now requires either a verified genuine fixed-frequency plan, or High Performance plus frequency telemetry with preflight and during-run effective-clock CV ≤ 2%, max-minus-min ≤ 5% of the median, recorded turbo/boost state and zero thermal or power throttle events. High Performance alone is explicitly not a `PASS`.

### 3.9 `F-09` — during-run CPU ceiling

The during-run ceiling is now identical to the pre-launch ceiling: every 60 s window, excluding benchmark workers, has mean ≤ 5.0%, p95 ≤ 8.0% and max ≤ 10.0% normalized over all logical CPUs. The violation table maps zero, one, two-consecutive and more-than-three breaches to `ELIGIBLE`, `DESCRIPTIVE_ONLY` or `INVALID_BACKGROUND_LOAD`. `AC-04e` is withdrawn and `AC-04e-R` adopted.

### 3.10 `F-10` — background-activity detection

The qualitative audit is replaced by a measurable one: a preregistered process inventory, 1 Hz per-process CPU sampling, and harness/tool-path mtime monitoring. `ACTIVITY_DETECTED` is true if any excluded process exceeds 1.0% normalized CPU for ≥ 5 s, any unlisted process exceeds 2.0% for ≥ 5 s, or any harness/tool-path file is written during a measured window. The audit stores the series and a binary result that an independent reviewer recomputes.

### 3.11 `F-11` — instrumentation isolation

The primary timed path may contain only `perf_counter_ns` at the boundary, the `K` tokenizer calls and minimal bookkeeping. Secondary metrics run in a separate diagnostic pass or process. If interleaving is preregistered as unavoidable, a 30-paired-unit test on the exact cell must show median overhead ratio ≤ 1% and 95% CI upper bound ≤ 1%; otherwise the metric is `NOT_AVAILABLE`. The 5% allowance is removed. `AC-06b` is replaced by `AC-06b-R` and `AC-06b-I`.

### 3.12 `F-12` — three-gate analysis provenance

The two-sided gate becomes a three-gate chain plus a post-analysis verification: `pre_launch → run → post_run → pre_analysis → analysis → post_analysis`. The pre-analysis gate recomputes every analysis-file hash against `ANALYSIS_MANIFEST.sha256` and the plan-lock `analysis_manifest_sha256` and hard-STOPs on mismatch. The executed analysis source is preserved in `analysis_executed/` and re-verified after `STATISTICAL_SUMMARY.json`; a mismatch withdraws the result. The interpreter and wheels join the tool inventory.

### 3.13 `F-15` — pilot-derived block budget

A preflight pilot with at least 5 blocks per cell class estimates `τ²` and `σ²`. `B` is the smallest block count for which at least 90% of 2,000 simulated runs meet the 10% CI half-width target. The 5/8 block counts become absolute minima only. `B`, the cap and the stop rule are frozen before measurement, and data-dependent stopping is prohibited.

---

## 4. Traceability correction (`F-07`)

The original traceability matrix asserted full coverage while omitting explicit rows for several unchanged protocol requirements. C-R2.1 replaces the assertion with a mapping:

- source: `evidence/phase10/planning/BENCHMARK_PROTOCOL.md`, 52 bullets;
- rows: 26 (10 preserved, 16 amended);
- each row names its source bullets, destination type, destination artifact/section and frozen-value requirement;
- `unmapped_requirements` is recomputed from the mapping and equals 0.

The inheritance rule is explicit: **anything not named as amended is preserved verbatim**, and the preservation matrix lists every such requirement rather than relying on silence.

---

## 5. Statistical corrections (`F-02`, `F-03`, `F-04`, `F-05`, `F-15`)

The controlling statistical revision is `STATISTICAL_DESIGN_REVISION.md`. It:

- withdraws the aggregate gate and states the per-metric predicate;
- adds timed-unit and degrees-of-freedom floors;
- adds the pilot variance decomposition and derived block budget;
- specifies the paired ratio estimand, joint pair bootstrap and direction convention;
- names the two-schedule replication unit and its consistency predicate;
- makes the warm-state drift rule a binary test.

All inherited sections (the hierarchical model, block bootstrap, mode definitions, reporting fields and default `NOT_DECLARED`) are preserved.

---

## 6. Environment corrections (`F-08`, `F-09`, `F-10`)

The controlling revision is `ENVIRONMENT_CONTROL_REVISION.md`. `ENV-01` through `ENV-11` are inherited except `ENV-05` and `ENV-09`, which are superseded by `ENV-05R` and `ENV-09R`; `ENV-12` is added. Every gate result is recomputable from retained raw samples. `run_001` remains a valid descriptive run and is not reclassified.

---

## 7. Instrumentation correction (`F-11`)

The controlling revision is `INSTRUMENTATION_ISOLATION_REVISION.md`. It prohibits secondary calls inside the primary timed unit, requires a separate diagnostic pass or process by default, freezes the feature flag false, and caps the interleaving exception at 1% on the exact cell. `run_001` remains `NOT_AVAILABLE` for tokenizer-isolated CPU and memory.

---

## 8. Provenance correction (`F-12`)

The controlling revision is `TOOL_AND_ANALYSIS_PROVENANCE_REVISION.md`. It adds the pre-analysis gate, the analysis manifest, the preserved executed analysis source and the post-analysis verification, and it adds `analysis_manifest_sha256` to the plan lock. `C-R1-PF-01` remains closed prospectively only; `run_001` is unchanged.

---

## Corpus requirements addendum

This addendum closes `F-13`. The C-R2 longform specification could be read such that the document-count and total-size predicates were jointly unsatisfiable without an unstated mean length.

`NL_LONGFORM_V2` is defined as the following **conjunction**:

| Predicate | Requirement |
|---|---|
| Document count | ≥ 100 documents |
| Minimum document size | each document ≥ 10 KB |
| Total corpus size | ≥ 10 MB |
| Mean document length | documented, between 50 KB and 500 KB |

Worked examples:

- 120 documents × 100 KB = 12 MB → **PASS** (count, per-doc size, total size and mean all satisfied).
- 100 documents × 10 KB = 1 MB → **FAIL** (total size below 10 MB).

The manifest verifier checks every predicate independently and records each result. A slice that fails any predicate is `NOT_AVAILABLE`, not silently reduced. The other slice definitions (NL-small, NL-medium, multilingual, code/mixed, adversarial) are unchanged from C-R2.

---

## Historical comparability addendum

This addendum closes `F-14`. The C-R2 historical cold-import ranges were slightly imprecise relative to the preserved `run_001` table. The corrected ranges are:

| Package | Exact observed range | Containing rounded range |
|---|---|---|
| RTF | **122.4 – 194.8 ms** | 120 – 200 ms |
| NRTF | **29.6 – 45.7 ms** | 30 – 46 ms |

The exact ranges are authoritative and are cited from the preserved `run_001` cold table. Any statement using them is labelled `ORDER-OF-MAGNITUDE, DIRECTIONALLY COMPARABLE ONLY`, because `run_001` ran on a busy Balanced-power host and used single-call cold imports while `run_002` targets a quiet fixed-frequency host with amended timed-unit and cold-block rules. The full convention is in `CROSS_TOKENIZER_COMPARABILITY_REVISION.md §6`.

---

## Maintenance note

This note records `F-16` without editing frozen evidence. The C-R1 register lists within-block CV values of 5.2% and 2.3% for the 10 MB RTF cell, while `WARM_PROCESS_VARIANCE.json` reports 3.761%. C-R2 and C-R2.1 both cite the controlling analysis file (`WARM_PROCESS_VARIANCE.json`). The discrepancy is a historical annotation issue and does not affect the technical case. No C-R2.1 change is made to the frozen C-R1 package; a future maintenance record may annotate the register, and the frozen C-R1 manifest must be re-verified as unchanged before and after any such annotation.

---

## 9. Conditions and readiness

- Conditions: 45 total (3 package + 42 amendment); 30 `SATISFIED_IN_REVISION_PENDING_REVIEW`, 8 `PENDING_LOCK_RESOLUTION`, 7 `PENDING_EXECUTION`.
- Amendment dispositions: **2 ACCEPT** (`AMD-08`, `AMD-09`) and **8 ACCEPT_WITH_CONDITIONS**. No conditional acceptance is presented as unconditional.
- Review readiness: `READY` for a fresh independent review.
- Lock readiness: `BLOCKED` by `OD-05`, `OD-08` and `BLK-07`.
- Execution readiness: `BLOCKED` by `BLK-01`, `BLK-02`, `BLK-03`, `BLK-05` and the still-open `BLK-06`.

The package verdict is in `C_R2_1_READINESS_VERDICT.json`. It is one of `C_R2_1_READY_FOR_INDEPENDENT_REVIEW`, `C_R2_1_PARTIAL` or `C_R2_1_BLOCKED`. It does not declare acceptance.

---

## 10. What this package does not do

This remediation did **not**:

- execute `run_002`, a smoke test or any benchmark;
- download, substitute or modify any corpus;
- modify `run_001`, the C-R1 package, the C-R2 package, the independent review, any source, package or environment;
- resolve `OD-05`, `OD-08`, the corpora or the environment gate;
- perform a Git operation or publish anything;
- enter Workstream D or E, Goose training or inference;
- declare a winner or self-accept the revision.

`run_001` remains `WORKSTREAM_C_INCONCLUSIVE`; the winner remains `NOT_DECLARED`; execution remains unauthorized.
