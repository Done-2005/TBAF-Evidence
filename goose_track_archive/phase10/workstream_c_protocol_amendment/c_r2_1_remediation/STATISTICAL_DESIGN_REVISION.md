# C-R2.1 Statistical Design Revision

- **Remediation**: `C-R2.1`
- **Revises**: `../STATISTICAL_DESIGN.md` (C-R2), specifically §2, §4, §5, §10
- **Closes findings**: `F-02`, `F-03`, `F-04`, `F-05`, `F-15`
- **Applies to**: a future, separately authorized `run_002` only
- **Does not apply to**: `run_001`, which remains `WORKSTREAM_C_INCONCLUSIVE`
- **Winner default**: `NOT_DECLARED`
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No execution is authorized by this document**

This revision supersedes only the named sections of `STATISTICAL_DESIGN.md`. Every section not named here is inherited unchanged. Where this document and the C-R2 text differ, this document governs for a future `run_002`, and the difference is recorded in `AMD_01_TO_10_REVISED_DISPOSITION.json`.

---

## 0. Change log against C-R2

| C-R2 item | C-R2.1 change | Finding |
|---|---|---|
| `AC-01e` (≥ 80% of key metrics meet the target) | **WITHDRAWN**. Replaced by per-metric `AC-01e-R`. No aggregate percentage is a gate. | `F-02` |
| `STATISTICAL_DESIGN.md §2` (timed unit only) | Adds measured timed-unit floors per block and a degrees-of-freedom floor per cell. | `F-03` |
| `STATISTICAL_DESIGN.md §3.4/§3.5` (5/8 block floors as the design) | 5/8 become **absolute minima**; the block budget `B` is derived from a preflight pilot variance decomposition. | `F-15` |
| `STATISTICAL_DESIGN.md §5.4` (cross-tokenizer CI referenced, not specified) | Adds the paired block-level ratio estimand, matched AB/BA pairing, joint pair bootstrap, seed and CI. | `F-04` |
| `STATISTICAL_DESIGN.md §5.4` item 3 ("≥ 2 independent schedules/runs") | Names the replication unit: two pre-registered schedules inside `run_002`; no `run_003` is assumed. | `F-05` |
| `STATISTICAL_DESIGN.md §5.1` (block-level target) | Restated as an explicit per-metric PASS predicate that the winner rule consumes. | `F-02` |
| `STATISTICAL_DESIGN.md §4.2` (drift "for example > 10%") | Makes the drift rule a binary predicate with a stated alpha and slope test. | `F-06` |

---

## 1. Estimands and units (inherited, clarified)

The estimand for every `cell × tokenizer × metric` remains a **block-level** distribution. A block is one independent worker process. A repetition is one timed unit inside a block. Under AMD-01 a timed unit contains `K` tokenizer calls. Nothing in this revision reintroduces pooling of repetitions as if they were independent.

The directly comparable winner family remains exactly:

- `encode_chars_per_s`
- `encode_bytes_per_s`
- `encode_docs_per_s`
- `encode_latency_ms_per_input`
- `cold_import_time`
- `cold_snapshot_load_time`

Decode throughput, end-to-end latency and `tokens_per_second` remain tokenizer-native and are never in the family.

---

## 2. Timed units and minimum observation budget

This section extends `STATISTICAL_DESIGN.md §2` and closes `F-03` (and supports `F-15`).

### 2.1 Timed-unit construction (inherited)

Preflight 5 unmeasured calls, set `K = clamp(ceil(50 ms / m), 1, 10000)`, record `unit_start_ns`, `unit_end_ns`, `K`, bytes/chars/docs, and derive `per_call_ns = (unit_end_ns - unit_start_ns) / K`. Discard 5 warmup timed units. A measured unit below 10 ms is invalid and triggers recalibration.

### 2.2 Minimum measured timed units per block

`AC-01e` is withdrawn. It is replaced by the following floors, which are frozen in the amended plan lock and are checked before any aggregate is formed:

| Cell class | `min_units_per_block` | `min_blocks` (absolute) |
|---|---:|---:|
| Micro/meso (< 1 MB) | 10 | 5 |
| Large (≥ 1 MB) | 5 | 8 |
| Cold (`COLD_FRESH_PROCESS`) | n/a (one unit per block) | 10 |

A single long timed unit per block satisfies the 50 ms target but leaves the within-block variance `σ²` unidentifiable. The floors ensure that every block contributes enough repeated measurements for `σ²` to be estimated.

### 2.3 Cell-level degrees-of-freedom floor

For each `cell × tokenizer × metric`, the achieved within-block degrees of freedom must satisfy:

```
df_within_cell = Σ_i (n_i - 1) >= 20
```

where `n_i` is the number of measured units in block `i`. If `df_within_cell < 20`, the cell is `UNDERPOWERED` and excluded from the winner family. The floor is separate from the block floor: no number of blocks compensates for a cell with too few within-block units, and no number of units compensates for too few blocks.

### 2.4 Underpowered rule

If any of the following holds, the cell-metric is labelled `UNDERPOWERED` and excluded from the winner family:

1. fewer blocks than the class minimum (`min_blocks`);
2. fewer measured units than `min_units_per_block` in any block that is used;
3. `df_within_cell < 20`;
4. the cell reached the preregistered wall-time cap before any floor was met.

`UNDERPOWERED` is reported, never imputed, and never silently replaced by a smaller sample. No opportunistic extension after seeing the result is permitted; the only permitted extension is the preregistered adaptive stop in §4.

### 2.5 Acceptance criterion revision

| ID | Status | Text |
|---|---|---|
| `AC-01e` | **WITHDRAWN** | "At least 80% of key directly comparable metrics reach block-level CV ≤ 10% or the 10% CI half-width target." This is a relaxation and is removed from every decision path. |
| `AC-01e-R` | **ADOPTED** | "Each key directly comparable cell-metric is classified `PASS` only under the per-metric predicate in §7. An aggregate percentage may appear only in a descriptive, non-gating table." |

`AC-01a`, `AC-01b`, `AC-01c`, `AC-01d` and `AC-01f` are preserved unchanged.

---

## 3. Hierarchical model (inherited)

The model `y_ij = μ + b_i + e_ij`, `b_i ~ N(0, τ²)`, `e_ij ~ N(0, σ²)`, `ICC = τ² / (τ² + σ²)` is inherited unchanged from `STATISTICAL_DESIGN.md §3`. The primary uncertainty estimate remains a block-resampling bootstrap with 10,000 resamples, seed `20261205` and a 95% percentile CI.

This revision adds the reporting obligation that every cell-metric reports `τ̂²`, `σ̂²`, `ICC` and a bootstrap interval for `ICC` (point estimates alone are insufficient).

---

## 4. Pilot variance decomposition and block budget

This section replaces the planning table in `STATISTICAL_DESIGN.md §3.4/§3.5` as the method for choosing `B`, and closes `F-15`.

### 4.1 Pilot design

Before the amended plan lock is frozen, run a preflight pilot that is **not** a measured cell:

1. Select at least **5 blocks per cell class** (micro/meso, large) on the chosen host under the passing environment gate. The pilot uses its own throwaway inputs and is never pooled with the measured run.
2. For each pilot cell, collect measured timed units under the same unit-construction rule as §2.
3. Fit the variance-components model from §3 to obtain `τ̂²` and `σ̂²` per cell class.
4. Record the uncertainty of each estimate (bootstrap interval over pilot blocks).

### 4.2 Block-budget rule

For each cell class, choose the **smallest** `B` such that a Monte Carlo simulation with:

- `τ̂²`, `σ̂²` fixed at the pilot estimates;
- **2,000 simulated datasets** per candidate `B`;
- the same block-level estimator and bootstrap as the real analysis;
- seed `20261205` for the simulation;

yields at least **90%** of simulated runs meeting the per-metric 10% CI half-width target (§7). Let this be `B_req`.

Freeze `B = max(B_req, min_blocks)` in the amended plan lock. The 5-block (micro/meso) and 8-block (large) counts are **absolute minima only**; they are not the derived budget.

### 4.3 Stopping rule

- The stop rule is frozen before measurement: run exactly the frozen `B` blocks per cell, subject only to a preregistered wall-time cap.
- Data-dependent stopping ("add blocks until it looks good") is prohibited.
- If the cap is reached before `B`, the cell is `UNDERPOWERED` and excluded from the winner family.
- If the pilot cannot be run (no authorization), the block budget cannot be frozen; this is a `PRE_LAUNCH_LOCK` blocker, not an amendment-acceptance defect.

### 4.4 Acceptance criteria

| ID | Status | Text |
|---|---|---|
| `AC-02b-R` | **ADOPTED** | "`B` per cell class is the smallest block count for which ≥ 90% of 2,000 pilot-based simulated runs meet the 10% CI half-width target; `B >= min_blocks`; 5/8 are minima only." |
| `AC-02g` | **ADOPTED** | "The pilot estimates `τ̂²`, `σ̂²`, their uncertainty, the chosen `B`, the cap and the simulation seed are recorded in `PILOT_VARIANCE_AND_BUDGET.json` and frozen in the plan lock." |

`AC-02a`, `AC-02c`, `AC-02d`, `AC-02e` and `AC-02f` are preserved unchanged. `AC-02b` is superseded by `AC-02b-R`.

---

## 5. Paired cross-tokenizer ratio

This section adds the previously unspecified cross-tokenizer estimator and closes `F-04`.

### 5.1 Pairing rule

The original schedule is interleaved `A/B/AB/BA` or randomized blocked. For each directly comparable `cell × metric`:

- form **matched pairs** from adjacent RTF and NRTF blocks within the same schedule and the same block stratum;
- a matched pair shares the same input, the same position in the schedule window and the same environment state;
- record `pair_id` on every raw block so that pairing is reproducible from raw data.

### 5.2 Estimand and direction convention

For matched pair `p`:

```
d_p = log(median_RTF,p) - log(median_NRTF,p)
```

The estimand is:

```
ratio_hat = exp( median_p( d_p ) )
```

which is the **ratio of block-level medians** (RTF relative to NRTF). A value `> 1.0` means RTF is slower for latency-type metrics; the direction convention is recorded per metric in `CROSS_TOKENIZER_COMPARABILITY_REVISION.md §4`. The sign is never reinterpreted after seeing results.

### 5.3 Bootstrap

- Resample **matched pairs jointly with replacement**, preserving the RTF/NRTF pairing inside each resample.
- **10,000** resamples, seed `20261205`, 95% **percentile** CI on `d_p`, exponentiated to the ratio scale.
- Report the point estimate, the CI, the number of pairs and the CI half-width as a fraction of the point estimate.
- A ratio-of-means analysis and an **unpaired** analysis are **sensitivity only**; they cannot drive acceptance or the winner rule.

### 5.4 Why joint pair resampling

The two per-tokenizer hierarchical models in §3 are one-sample models. They do not by themselves produce a cross-tokenizer interval. Because the design deliberately pairs RTF and NRTF blocks within the same schedule window, resampling the pairs preserves the induced dependence and is the correct basis for a ratio CI.

### 5.5 Acceptance criteria

| ID | Status | Text |
|---|---|---|
| `AC-02h` | **ADOPTED** | "The cross-tokenizer estimand is `exp(median_p d_p)` over matched AB/BA pairs; the bootstrap resamples matched pairs jointly, 10,000 resamples, seed `20261205`, 95% percentile CI." |
| `AC-02i` | **ADOPTED** | "The unpaired and ratio-of-means analyses are labelled sensitivity only and are absent from every decision path." |

---

## 6. Replication unit and two-schedule design

This section replaces the ambiguous "≥ 2 independent schedules/runs" wording and closes `F-05`.

### 6.1 Replication unit

The replication unit is **two pre-registered schedules inside `run_002`**:

| Schedule | Starting order | Blocks | Worker processes | Seed | Purpose |
|---|---|---|---|---|---|
| `SCHEDULE_A` | AB | disjoint from B | disjoint from B | `seed_A` | replication 1 |
| `SCHEDULE_B` | BA | disjoint from A | disjoint from A | `seed_B` | replication 2 |

- Each schedule owns its own worker processes and its own block set. A `pair_id` or `process_id` may never appear in both schedules.
- `seed_A` and `seed_B` are distinct and frozen in the amended plan lock.
- A preregistered washout separates the schedules so that state from one schedule does not carry into the other.
- The order of the two schedules is preregistered and may not be chosen after seeing results.

No separate `run_003` is required to declare a winner, and no schedule interpretation may be deferred until after results.

### 6.2 Consistency predicate

A metric may support a winner only if the §5 paired ratio CI excludes 1.0 **in both schedules with the same sign**. A single schedule, however clean, can produce only a `PROVISIONAL_DIRECTIONAL` statement and never a winner.

### 6.3 Acceptance criteria

| ID | Status | Text |
|---|---|---|
| `AC-07d-R` | **ADOPTED** | "Replication is `SCHEDULE_A` + `SCHEDULE_B` inside `run_002`, with disjoint blocks and processes, independent seeds and a preregistered washout; a winner requires same-sign CI-excludes-1.0 in both schedules." |
| `AC-07h` | **ADOPTED** | "A single schedule yields only `PROVISIONAL_DIRECTIONAL`; `run_003` is not required and not assumed." |

---

## 7. Per-metric acceptance

This section makes the per-metric gate explicit and closes the acceptance-relaxation finding `F-02`.

### 7.1 PASS predicate

For each key directly comparable `cell × tokenizer × metric`:

```
CI95_halfwidth(block-level median) / block-level median <= 0.10
AND
block-level CV <= 0.10
```

A metric is `PASS` only if **both** conditions hold. If either fails, the metric is `INCONCLUSIVE_FOR_PERFORMANCE_CLAIM` for that cell.

### 7.2 Aggregate figure is descriptive only

The former `AC-01e` percentage may be reported, if at all, in a table explicitly labelled:

```
NON-GATING DESCRIPTIVE SUMMARY — NOT AN ACCEPTANCE CRITERION
```

It is absent from the decision script, the Holm family and the winner rule.

### 7.3 Acceptance criteria

| ID | Status | Text |
|---|---|---|
| `AC-07a-R` | **ADOPTED** | "Each key directly comparable cell-metric is `PASS` only if its own block-level 95% CI half-width ≤ 10% of its block-level median AND its block-level CV ≤ 10%; no aggregate percentage is a gate." |
| `AC-07i` | **ADOPTED** | "The winner rule consumes only per-metric `PASS` classifications." |

---

## 8. Warm state and drift

This section makes the C-R2 drift rule testable and closes the `F-06` dependency on a numeric rule.

### 8.1 Modes (inherited)

`STEADY_STATE_WARM`, `FRESH_PROCESS_WARM`, `COLD_FRESH_PROCESS` and `COLD_DISK` keep their C-R2 definitions. Modes are never mixed in one mean, median, CV or CI.

### 8.2 Drift predicate

Within a block, the fixed reference probe is measured every `n` units (`probe_interval_n`, frozen). Fit `probe_time ~ unit_index` and flag `STATE_DRIFT` when **either**:

1. the slope is statistically distinguishable from zero at `alpha = 0.05`; **or**
2. the fitted change from the first to the last probe exceeds `drift_threshold_pct = 10%` of the first-probe value.

On `STATE_DRIFT`:

- the `STEADY_STATE_WARM` estimate for that cell is marked invalid;
- the `FRESH_PROCESS_WARM` estimate becomes the valid estimand;
- both are reported with the flag.

### 8.3 Acceptance criteria

| ID | Status | Text |
|---|---|---|
| `AC-03b-R` | **ADOPTED** | "`R_max`, `probe_interval_n` and `drift_threshold_pct` are non-null and frozen; `STATE_DRIFT` is flagged by the §8.2 binary predicate." |
| `AC-03g` | **ADOPTED** | "A synthetic 12% drift series is flagged and a flat series is not flagged, as a unit test of the decision rule." |

`AC-03a`, `AC-03c`, `AC-03d`, `AC-03e` and `AC-03f` are preserved unchanged.

---

## 9. Reporting

Every results table must report, in addition to the C-R2 §9 fields:

- achieved measured units per block and the achieved `df_within_cell`;
- the `UNDERPOWERED` label when any floor in §2 is missed;
- `τ̂²`, `σ̂²`, `ICC` and the `ICC` bootstrap interval for every cell-metric;
- the pair count, `ratio_hat`, the 95% percentile CI and the CI half-width fraction for every cross-tokenizer comparison;
- the `SCHEDULE_A` / `SCHEDULE_B` consistency result and the `PROVISIONAL_DIRECTIONAL` flag where applicable.

A machine-readable `STATISTICAL_SUMMARY.json` must reproduce every number from the raw block data.

---

## 10. Winner decision rule

A faster tokenizer may be declared for a directly comparable metric only if **all** hold:

1. the metric is `PASS` under §7.1 in its own right;
2. the §5 paired ratio CI excludes 1.0 in the declared direction;
3. the point estimate is at least the 10% minimum meaningful effect;
4. the `SCHEDULE_A` and `SCHEDULE_B` results are same-sign and both exclude 1.0 under §6.2;
5. all environment, corpus, provenance and uncertainty gates pass;
6. the metric is directly comparable, never decode/e2e/tokens-per-second.

Otherwise the verdict is exactly `NOT_DECLARED`.

The default remains `NOT_DECLARED`. No aggregate percentage, no single schedule and no post-hoc threshold can produce a winner.

---

## 11. Boundary

This is a specification revision. It does not authorize execution. No benchmark, smoke test, download, install, package change, environment change, Git operation or publication was performed. `run_001` remains `WORKSTREAM_C_INCONCLUSIVE` and the winner remains `NOT_DECLARED`.
