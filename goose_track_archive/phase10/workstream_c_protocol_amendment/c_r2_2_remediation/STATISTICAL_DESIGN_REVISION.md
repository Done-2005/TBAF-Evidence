# C-R2.2 Statistical Design Revision

- **Remediation**: `C-R2.2`
- **Revises**: `../c_r2_1_remediation/STATISTICAL_DESIGN_REVISION.md` (C-R2.1), specifically §1, §2, §4, §5, §10
- **Closes findings in substance**: `F-03`, `F-04`, `F-15` / `SD-D3`; supports `F-01`, `F-07`
- **Addresses review revisions**: `R-01`, `R-02`, `R-05`, `R-06`
- **Applies to**: a future, separately authorized `run_002` only
- **Does not apply to**: `run_001`, which remains `WORKSTREAM_C_INCONCLUSIVE`
- **Winner default**: `NOT_DECLARED`
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No execution is authorized by this document**

This revision supersedes only the named sections of the C-R2.1 statistical revision. Every section not named here is inherited unchanged. Where this document and C-R2.1 differ, this document governs for a future `run_002`, and every difference is recorded in `CHANGED_FILE_REGISTER.json`.

---

## 0. Change log against C-R2.1

| C-R2.1 item | C-R2.2 change | Finding / review revision |
|---|---|---|
| §1 winner family lists six metrics including `cold_import_time` and `cold_snapshot_load_time` | Cold metrics are removed from **inferential** winner eligibility. The winner family is the four warm encode metrics. Cold metrics remain directly comparable **descriptively** only. | `F-03`, `R-01` |
| §2.2–§2.4 apply `df_within_cell >= 20` universally | The within-cell df floor applies **only to warm cells**. Cold cells have one fresh-process unit per block, make no within-cell df claim, are labelled `DESCRIPTIVE_ONLY_COLD`, and are never labelled `UNDERPOWERED`. | `F-03`, `R-01` |
| §4.2 pilot Monte Carlo simulates the per-tokenizer estimator | The pilot Monte Carlo simulates the **paired-ratio statistic actually consumed by the winner rule**. | `F-15`, `SD-D3`, `R-06` |
| §5.2 says `ratio_hat > 1.0` means RTF is slower (direction ambiguity) | Direction is stated explicitly per metric class. A non-invertible `favorable_ratio` is defined. Throughput `ratio_hat > 1` means RTF has **higher throughput and is faster**. | `F-04`, `R-02` |
| §10 item 3 says "at least the 10% minimum meaningful effect" without a sign/threshold convention | `minimum_meaningful_effect` is defined per metric class with an exact numeric threshold and a favorable-ratio rule. | `SD-D3`, `R-06` |
| Cold winner eligibility is implied by §1 and §10 | Cold metrics are absent from every winner predicate; §10 states this explicitly. | `F-03`, `R-01` |

---

## 1. Estimands, units and the winner family

The estimand for every `cell × tokenizer × metric` is a **block-level** distribution. A block is one independent worker process. A repetition is one timed unit inside a block. Under AMD-01 a timed unit contains `K` tokenizer calls. Repetitions are never pooled as if they were independent.

### 1.1 Inferential winner family

The inferential winner family contains exactly the four warm directly comparable metrics:

- `encode_chars_per_s`
- `encode_bytes_per_s`
- `encode_docs_per_s`
- `encode_latency_ms_per_input`

These metrics have repeated timed units inside each block, so `σ²` is estimable and the `df_within_cell >= 20` floor is meaningful.

### 1.2 Cold metrics — directly comparable, descriptive only

`cold_import_time` and `cold_snapshot_load_time` remain **directly comparable across tokenizers** in the sense that a paired ratio can be reported descriptively. They are **not** in the inferential winner family.

Reason: the frozen cold design is one fresh-process timed unit per block. Therefore `n_i = 1` in every cold block and `df_within_cell = 0`. The C-R2.1 claim that cold metrics were winner-eligible while also requiring `df_within_cell >= 20` was self-contradictory. C-R2.2 resolves the contradiction by **not fabricating degrees of freedom**:

- no within-cell df is claimed for cold cells;
- no hierarchical variance-components model is fitted to cold cells;
- cold cells are reported with descriptive statistics only (median, mean, min, max, sample CV, block count);
- any cross-tokenizer cold ratio is `DESCRIPTIVE_ONLY_COLD` and is excluded from the winner rule.

This is a documented change to the C-R2.1 partition of "winner-eligible" metrics. It is not a relaxation: it removes an inferential claim that the design could not support. It preserves the anti-fabrication principle and is recorded as `P-01-R` in `CROSS_TOKENIZER_COMPARABILITY_REVISION.md`.

### 1.3 Tokenizer-native only (never winner-eligible)

Decode throughput on the tokenizer's own id stream, end-to-end encode+decode latency and `tokens_per_second` remain tokenizer-native and are never in any cross-tokenizer winner path.

---

## 2. Timed units and minimum observation budget

### 2.1 Timed-unit construction (inherited)

Preflight 5 unmeasured calls, set `K = clamp(ceil(50 ms / m), 1, 10000)`, record `unit_start_ns`, `unit_end_ns`, `K`, bytes/chars/docs, and derive `per_call_ns = (unit_end_ns - unit_start_ns) / K`. Discard 5 warmup timed units. A measured unit below 10 ms is invalid and triggers recalibration.

### 2.2 Minimum measured timed units per block

`AC-01e` is withdrawn. The following floors are frozen in the amended plan lock and checked before any aggregate is formed:

| Cell class | `min_units_per_block` | `min_blocks` (absolute) | Inferential status |
|---|---:|---:|---|
| Micro/meso (< 1 MB), warm | 10 | 5 | `WINNER_ELIGIBLE` |
| Large (>= 1 MB), warm | 5 | 8 | `WINNER_ELIGIBLE` |
| Cold (`COLD_FRESH_PROCESS`) | 1 (one fresh-process unit per block) | 10 | `DESCRIPTIVE_ONLY_COLD` |

A single long timed unit per warm block satisfies the 50 ms target but leaves the within-block variance `σ²` unidentifiable. The warm floors ensure every warm block contributes enough repeated measurements for `σ²` to be estimated. Cold cells do not attempt to estimate `σ²`; they are descriptive.

### 2.3 Degrees-of-freedom floor (warm cells only)

For each **warm** `cell × tokenizer × metric` that is a candidate for the winner family, the achieved within-block degrees of freedom must satisfy:

```
df_within_cell = Σ_i (n_i - 1) >= 20
```

where `n_i` is the number of measured units in block `i`. If `df_within_cell < 20`, the warm cell is `UNDERPOWERED` and excluded from the winner family.

The floor applies only to warm cells. A cold cell is **not** evaluated against this floor, is **not** labelled `UNDERPOWERED`, and cannot enter the winner family regardless of its descriptive values. The cold rule and the warm rule are disjoint, so no cold cell can be silently excluded by a warm-only predicate.

The floor is separate from the block floor: no number of blocks compensates for a warm cell with too few within-block units, and no number of units compensates for too few blocks.

### 2.4 Underpowered rule (warm cells only)

If any of the following holds for a **warm** cell-metric, it is labelled `UNDERPOWERED` and excluded from the winner family:

1. fewer blocks than the class minimum (`min_blocks`);
2. fewer measured units than `min_units_per_block` in any block that is used;
3. `df_within_cell < 20`;
4. the cell reached the preregistered wall-time cap before any floor was met.

`UNDERPOWERED` is reported, never imputed, and never silently replaced by a smaller sample. No opportunistic extension after seeing the result is permitted; the only permitted extension is the preregistered adaptive stop in §4.

Cold cells are never labelled `UNDERPOWERED`. They are labelled `DESCRIPTIVE_ONLY_COLD` unconditionally, because their design does not target inferential power.

### 2.5 Acceptance criteria

| ID | Status | Text |
|---|---|---|
| `AC-01e` | **WITHDRAWN** | "At least 80% of key directly comparable metrics reach block-level CV <= 10% or the 10% CI half-width target." This is a relaxation and is removed from every decision path. |
| `AC-01e-R` | **ADOPTED** | "Each key directly comparable **warm** cell-metric is classified `PASS` only under the per-metric predicate in §7. An aggregate percentage may appear only in a descriptive, non-gating table." |
| `AC-01g-R` | **ADOPTED** | "Cold cells have one fresh-process timed unit per block with `min_blocks = 10`; they make no within-cell df claim, are labelled `DESCRIPTIVE_ONLY_COLD`, are never labelled `UNDERPOWERED`, and are absent from every winner predicate. Cold cross-tokenizer ratios are descriptive only." |

`AC-01a`, `AC-01b`, `AC-01c`, `AC-01d` and `AC-01f` are preserved unchanged. There is no `AC-01g` in the C-R2 parent; `AC-01g-R` is added by C-R2.2 to state the cold rule explicitly.

---

## 3. Hierarchical model (warm cells only)

The model `y_ij = μ + b_i + e_ij`, `b_i ~ N(0, τ²)`, `e_ij ~ N(0, σ²)`, `ICC = τ² / (τ² + σ²)` is inherited unchanged from `STATISTICAL_DESIGN.md §3` for warm cells. The primary uncertainty estimate remains a block-resampling bootstrap with 10,000 resamples, seed `20261205` and a 95% percentile CI.

This revision adds the reporting obligation that every **warm** cell-metric reports `τ̂²`, `σ̂²`, `ICC` and a bootstrap interval for `ICC` (point estimates alone are insufficient). Cold cells report descriptive statistics only and are explicitly marked as not fitted to the hierarchical model.

---

## 4. Pilot variance decomposition and block budget

This section replaces the planning table in `STATISTICAL_DESIGN.md §3.4/§3.5` as the method for choosing `B`, and closes `F-15` / `SD-D3`.

### 4.1 Pilot design

Before the amended plan lock is frozen, run a preflight pilot that is **not** a measured cell:

1. Select at least **5 blocks per warm cell class** (micro/meso, large) on the chosen host under the passing environment gate. The pilot uses its own throwaway inputs and is never pooled with the measured run.
2. For each pilot cell, collect measured timed units under the same unit-construction rule as §2.
3. Fit the variance-components model from §3 to obtain `τ̂²` and `σ̂²` per warm cell class.
4. Record the uncertainty of each estimate (bootstrap interval over pilot blocks).

The pilot is not authorized by this document and has not been executed. `PILOT_VARIANCE_AND_BUDGET.json` does not exist in C-R2.2.

### 4.2 Block-budget rule (paired-ratio statistic)

For each warm cell class, choose the **smallest** `B` such that a Monte Carlo simulation with:

- `τ̂²`, `σ̂²` fixed at the pilot estimates;
- the same block-level median estimator used by the real analysis;
- the same matched AB/BA pair construction and the same **paired-ratio statistic** `exp(median_p d_p)` that the winner rule consumes in §5 and §10 — **not** a per-tokenizer median in isolation;
- the same joint matched-pair bootstrap as §5.3;
- **2,000 simulated datasets** per candidate `B`;
- seed `20261205` for the simulation;

yields at least **90%** of simulated runs meeting the per-metric 10% CI half-width target (§7) on that paired-ratio statistic. Let this be `B_req`.

Freeze `B = max(B_req, min_blocks)` in the amended plan lock. The 5-block (micro/meso) and 8-block (large) counts are **absolute minima only**; they are not the derived budget. The pilot and this rule apply to warm cells only; cold cells remain fixed at 10 descriptive blocks.

### 4.3 Stopping rule

- The stop rule is frozen before measurement: run exactly the frozen `B` blocks per warm cell, subject only to a preregistered wall-time cap.
- Data-dependent stopping ("add blocks until it looks good") is prohibited.
- If the cap is reached before `B`, the warm cell is `UNDERPOWERED` and excluded from the winner family.
- If the pilot cannot be run (no authorization), the block budget cannot be frozen; this is a `PRE_LAUNCH_LOCK` blocker, not an amendment-acceptance defect.

### 4.4 Acceptance criteria

| ID | Status | Text |
|---|---|---|
| `AC-02b-R` | **ADOPTED** | "`B` per warm cell class is the smallest block count for which >= 90% of 2,000 pilot-based simulated runs meet the 10% CI half-width target on the paired-ratio statistic consumed by the winner rule; `B >= min_blocks`; 5/8 are minima only." |
| `AC-02g` | **ADOPTED** | "The pilot estimates `τ̂²`, `σ̂²`, their uncertainty, the chosen `B`, the cap, the paired-ratio simulation settings and the simulation seed are recorded in `PILOT_VARIANCE_AND_BUDGET.json` and frozen in the plan lock." |

`AC-02a`, `AC-02c`, `AC-02d`, `AC-02e` and `AC-02f` are preserved unchanged. `AC-02b` is superseded by `AC-02b-R`.

---

## 5. Paired cross-tokenizer ratio

This section adds the cross-tokenizer estimator and closes `F-04`.

### 5.1 Pairing rule

The original schedule is interleaved `A/B/AB/BA` or randomized blocked. For each directly comparable `cell × metric`:

- form **matched pairs** from adjacent RTF and NRTF blocks within the same schedule and the same block stratum;
- a matched pair shares the same input, the same position in the schedule window and the same environment state;
- record `pair_id` on every raw block so that pairing is reproducible from raw data.

### 5.2 Estimand

For matched pair `p`:

```
d_p = log(median_RTF,p) - log(median_NRTF,p)
```

The estimand is:

```
ratio_hat = exp( median_p( d_p ) )
```

which is the **ratio of block-level medians** (RTF relative to NRTF). The sign convention is defined per metric class in §5.2.1 and is never reinterpreted after seeing results.

### 5.2.1 Direction convention (non-invertible)

The following table is normative. It is keyed by metric class, not by a remembered sign.

| Metric class | Example metrics | `ratio_hat > 1.0` | `ratio_hat < 1.0` | `ratio_hat = 1.0` |
|---|---|---|---|---|
| Throughput (higher is better) | `encode_chars_per_s`, `encode_bytes_per_s`, `encode_docs_per_s` | RTF has **higher throughput** and is **faster** | RTF has lower throughput and is **slower** | Equal throughput |
| Latency (lower is better) | `encode_latency_ms_per_input` | RTF has higher latency and is **slower** | RTF has lower latency and is **faster** | Equal latency |
| Cold time (lower is better, descriptive only) | `cold_import_time`, `cold_snapshot_load_time` | RTF takes longer and is **slower** | RTF takes less time and is **faster** | Equal time |

The earlier C-R2.1 row that said throughput `ratio_hat > 1.0` means RTF is slower was **inverted** and is withdrawn.

To prevent inversion in code, the decision consumes a single derived quantity:

```
favorable_ratio = ratio_hat        for throughput metrics
favorable_ratio = 1 / ratio_hat    for latency and cold-time metrics
```

`favorable_ratio > 1` means RTF is faster; `favorable_ratio < 1` means RTF is slower; `favorable_ratio = 1` means equal. The winner rule in §10 uses `favorable_ratio` only, so a metric's direction cannot be flipped by swapping the sign convention after the fact.

### 5.3 Bootstrap

- Resample **matched pairs jointly with replacement**, preserving the RTF/NRTF pairing inside each resample.
- **10,000** resamples, seed `20261205`, 95% **percentile** CI on `d_p`, exponentiated to the ratio scale.
- Report the point estimate, the CI, the number of pairs and the CI half-width as a fraction of the point estimate.
- A ratio-of-means analysis and an **unpaired** analysis are **sensitivity only**; they cannot drive acceptance or the winner rule.

### 5.4 Why joint pair resampling

The two per-tokenizer hierarchical models in §3 are one-sample models. They do not by themselves produce a cross-tokenizer interval. Because the design deliberately pairs RTF and NRTF blocks within the same schedule window, resampling the pairs preserves the induced dependence and is the correct basis for a ratio CI.

### 5.5 Cold ratios

A cold cross-tokenizer ratio uses the same `d_p` formula on paired fresh-process blocks, reported descriptively with a bootstrap CI. It is labelled `DESCRIPTIVE_ONLY_COLD`, is never consumed by §10, and does not require `df_within_cell`. The absence of within-block df is stated in the output rather than hidden.

### 5.6 Acceptance criteria

| ID | Status | Text |
|---|---|---|
| `AC-02h` | **ADOPTED** | "The cross-tokenizer estimand is `exp(median_p d_p)` over matched AB/BA pairs; the bootstrap resamples matched pairs jointly, 10,000 resamples, seed `20261205`, 95% percentile CI; the direction convention in §5.2.1 is fixed per metric class." |
| `AC-02i` | **ADOPTED** | "The unpaired and ratio-of-means analyses are labelled sensitivity only and are absent from every decision path." |

---

## 6. Replication unit and two-schedule design (inherited)

The replication unit is **two pre-registered schedules inside `run_002`**:

| Schedule | Starting order | Blocks | Worker processes | Seed | Purpose |
|---|---|---|---|---|---|
| `SCHEDULE_A` | AB | disjoint from B | disjoint from B | `seed_A` | replication 1 |
| `SCHEDULE_B` | BA | disjoint from A | disjoint from A | `seed_B` | replication 2 |

- Each schedule owns its own worker processes and its own block set. A `pair_id` or `process_id` may never appear in both schedules.
- `seed_A` and `seed_B` are distinct and frozen in the amended plan lock.
- A preregistered washout separates the schedules so that state from one schedule does not carry into the other.
- The order of the two schedules is preregistered and may not be chosen after seeing results.

A metric may support a winner only if the §5 paired ratio CI excludes 1.0 **in both schedules with the same sign**. A single schedule, however clean, can produce only a `PROVISIONAL_DIRECTIONAL` statement and never a winner. No separate `run_003` is required.

---

## 7. Per-metric acceptance (warm cells)

For each key directly comparable **warm** `cell × tokenizer × metric`:

```
CI95_halfwidth(block-level median) / block-level median <= 0.10
AND
block-level CV <= 0.10
```

A metric is `PASS` only if **both** conditions hold. If either fails, the metric is `INCONCLUSIVE_FOR_PERFORMANCE_CLAIM` for that cell. Cold metrics are not evaluated by this predicate and are labelled `DESCRIPTIVE_ONLY_COLD`.

The former `AC-01e` percentage may be reported, if at all, in a table explicitly labelled:

```
NON-GATING DESCRIPTIVE SUMMARY — NOT AN ACCEPTANCE CRITERION
```

It is absent from the decision script, the Holm family and the winner rule.

| ID | Status | Text |
|---|---|---|
| `AC-07a-R` | **ADOPTED** | "Each key directly comparable warm cell-metric is `PASS` only if its own block-level 95% CI half-width <= 10% of its block-level median AND its block-level CV <= 10%; no aggregate percentage is a gate." |
| `AC-07i` | **ADOPTED** | "The winner rule consumes only per-metric `PASS` classifications and only for warm winner-eligible metrics." |

---

## 8. Warm state and drift (inherited)

`STEADY_STATE_WARM`, `FRESH_PROCESS_WARM`, `COLD_FRESH_PROCESS` and `COLD_DISK` keep their C-R2 definitions. Modes are never mixed in one mean, median, CV or CI.

Within a warm block, the fixed reference probe is measured every `n` units (`probe_interval_n`, frozen). Fit `probe_time ~ unit_index` and flag `STATE_DRIFT` when **either**:

1. the slope is statistically distinguishable from zero at `alpha = 0.05`; **or**
2. the fitted change from the first to the last probe exceeds `drift_threshold_pct = 10%` of the first-probe value.

On `STATE_DRIFT`:

- the `STEADY_STATE_WARM` estimate for that cell is marked invalid;
- the `FRESH_PROCESS_WARM` estimate becomes the valid estimand;
- both are reported with the flag.

`AC-03b-R` and `AC-03g` are preserved unchanged, as are `AC-03a`, `AC-03c`, `AC-03d`, `AC-03e` and `AC-03f`.

---

## 9. Reporting

Every results table must report, in addition to the C-R2 §9 fields:

- achieved measured units per block and the achieved `df_within_cell` for warm cells;
- the `UNDERPOWERED` label when any warm floor in §2 is missed;
- the `DESCRIPTIVE_ONLY_COLD` label, block count and descriptive statistics for cold cells, with an explicit statement that no within-cell df was claimed and no hierarchical model was fitted;
- `τ̂²`, `σ̂²`, `ICC` and the `ICC` bootstrap interval for every warm cell-metric;
- the pair count, `ratio_hat`, `favorable_ratio`, the 95% percentile CI and the CI half-width fraction for every cross-tokenizer comparison;
- the `SCHEDULE_A` / `SCHEDULE_B` consistency result and the `PROVISIONAL_DIRECTIONAL` flag where applicable.

A machine-readable `STATISTICAL_SUMMARY.json` must reproduce every number from the raw block data, and must carry the provenance fields named in `GATE_ENTRY_AND_HASH_SCHEMA_REVISION.json#statistical-summary`.

---

## 10. Winner decision rule

A faster tokenizer may be declared for a directly comparable **warm** metric only if **all** hold:

1. the metric is `PASS` under §7.1 in its own right;
2. the §5 paired ratio CI excludes 1.0 in the declared direction, expressed through `favorable_ratio` (§5.2.1) so the direction cannot be inverted;
3. `favorable_ratio >= minimum_meaningful_effect`, where
   - `minimum_meaningful_effect = 1.10` for throughput metrics (`ratio_hat >= 1.10`), and
   - `minimum_meaningful_effect = 1.10` for latency metrics expressed as `favorable_ratio = 1 / ratio_hat` (equivalently `ratio_hat <= 1 / 1.10 = 0.909090...`);
   the point estimate and the CI lower bound on `favorable_ratio` must both meet the threshold;
4. the `SCHEDULE_A` and `SCHEDULE_B` results are same-sign and both exclude 1.0 under §6.2;
5. all environment, corpus, provenance and uncertainty gates pass;
6. the metric is a warm winner-eligible metric, never a cold metric, decode, e2e or tokens-per-second metric.

Otherwise the verdict is exactly `NOT_DECLARED`.

Cold metrics are absent from this rule. They may be reported descriptively with `favorable_ratio` and a CI, but that output cannot produce a winner. The default remains `NOT_DECLARED`. No aggregate percentage, no single schedule, no cold metric and no post-hoc threshold can produce a winner.

| ID | Status | Text |
|---|---|---|
| `AC-10k-R` | **ADOPTED** | "The winner predicate consumes `favorable_ratio` (throughput: `ratio_hat`; latency: `1/ratio_hat`), requires `favorable_ratio >= 1.10` at the point estimate and the CI lower bound, requires same-sign CI-excludes-1.0 in both schedules, and excludes every cold metric." |

---

## 11. Boundary

This is a specification revision. It does not authorize execution. No benchmark, smoke test, download, install, package change, environment change, Git operation or publication was performed. `run_001` remains `WORKSTREAM_C_INCONCLUSIVE` and the winner remains `NOT_DECLARED`. The pilot required by §4 has not been authorized, executed or simulated.
