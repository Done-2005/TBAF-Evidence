# C-R2 Statistical Design

- **Amendment**: `C-R2`
- **Applies to**: a future, separately authorized `run_002` only
- **Does not apply to**: `run_001`, which remains `WORKSTREAM_C_INCONCLUSIVE`
- **Winner default**: `NOT_DECLARED`
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No execution is authorized by this document**

This document specifies the measurement unit, the hierarchical model, the uncertainty target, the multiplicity control and the winner decision rule. It is the controlling statistical specification for the amended protocol. `AMD_01_TO_10_DISPOSITION.json` holds the amendment-level dispositions; this document is the operational design.

---

## 1. Estimands and units

For each `cell × tokenizer × metric`, the estimand is a **block-level** distribution, not a pool of per-repetition values.

| Metric class | Metrics | Unit of analysis | Comparability |
|---|---|---|---|
| Directly comparable encode | `encode_chars_per_s`, `encode_bytes_per_s`, `encode_docs_per_s`, `encode_latency_ms_per_input` | block mean/median | Cross-tokenizer eligible |
| Directly comparable cold | `cold_import_time`, `cold_snapshot_load_time` | fresh-process value | Cross-tokenizer eligible |
| Tokenizer-native | `decode_throughput`, `e2e_latency`, `tokens_per_second` | block mean/median | **Never** cross-tokenizer ranked |
| Secondary instrumentation | `tokenizer_attributed_cpu_single_thread`, `python_allocation_peak_bytes`, `rss_delta_bytes` | block value | Secondary only, labelled |

`block` = one independent worker process. `repetition` = one timed unit inside a block. Under AMD-01, a timed unit contains K tokenizer calls, so a repetition is not a single call.

---

## 2. Measurement unit (AMD-01)

### 2.1 Timed unit

For each cell and tokenizer:

1. Preflight with 5 unmeasured calls; compute `m` = median single-call wall time using `time.perf_counter_ns()`.
2. Set `K = clamp(ceil(50 ms / m), 1, 10000)`, subject to the memory and wall-time cap.
3. A timed unit is `K` consecutive identical calls. Record `unit_start_ns`, `unit_end_ns`, `K`, `bytes`, `chars`, `docs`.
4. Derive `per_call_ns = (unit_end_ns - unit_start_ns) / K`.
5. Discard 5 warmup timed units, then collect measured units.

If the cap forces the median timed unit below 50 ms, label the cell `COARSE` and record the achieved median. A measured unit below 10 ms is invalid and triggers recalibration.

### 2.2 Why 50 ms

`perf_counter_ns()` resolution is sub-microsecond, but scheduler and dispatch jitter are on the order of milliseconds. A 50 ms unit reduces the relative contribution of fixed overhead to roughly ≤ 2% even if overhead is ~1 ms, and it spans many scheduler quanta. The tokenizer still performs the same work on the same input; only the aggregation window changes.

### 2.3 Fairness of per-tokenizer K

K may differ between RTF and NRTF because their per-call times differ. This is fair because:

- the target duration (50 ms) and the input are identical;
- the reported quantity is normalized per call (`total / K`);
- K and the achieved unit duration are reported for both packages;
- the unit duration is bounded below by 50 ms for both.

The reviewer must confirm that K was calibrated before measurement and not selected to produce a desired CV.

---

## 3. Hierarchical model (AMD-02)

### 3.1 Model

For block `i = 1…B` and unit `j = 1…n_i`:

```
y_ij = μ + b_i + e_ij
b_i ~ N(0, τ²)
e_ij ~ N(0, σ²)
Cov(y_ij, y_ik) = τ²  for j ≠ k
ICC = τ² / (τ² + σ²)
```

Report:

- `μ̂` (block-level grand mean/median),
- `τ̂²` between-block variance,
- `σ̂²` within-block variance,
- `ICC` and its bootstrap interval,
- per-block means/medians,
- within-block CV (median across blocks),
- between-block ratio (max block mean / min block mean).

### 3.2 Why pooling is not allowed

The `run_001` design pooled all repetitions. That treats within-process repetitions as independent, which they are not. The C-R1 evidence is decisive:

| Cell | Within-block CV | Between-block ratio | η² | Meaning |
|---|---:|---:|---:|---|
| 10 MB RTF encode | 3.76% | 1.63× | 0.970 | Almost all variance is between processes |
| 10 MB NRTF encode | 8.35% | 1.65× | 0.834 | Mostly between processes |
| RTF longform encode | 36.17% | 2.43× | 0.491 | Large between-process component |
| NRTF 10 MB decode | 7.82% | 1.65× | 0.834 | Mostly between processes |

More repetitions inside one process cannot reduce `τ²`. Only more blocks can.

### 3.3 Block-level bootstrap

- Resample **blocks with replacement** (`B` blocks), not individual repetitions.
- For each resample, recompute the block-level statistic.
- Use 10,000 resamples, seed `20261205`, 95% percentile CI.
- Report the CI half-width as a fraction of the block-level median.

Per-repetition bootstrap CIs may be reported as diagnostics but never drive acceptance.

### 3.4 Minimum block counts

| Cell class | Minimum blocks | Rationale |
|---|---:|---|
| Micro/meso (< 1 MB) | 5 | Cheap; enough to estimate τ² coarsely |
| Large (≥ 1 MB) | 8 | Between-process variance dominates; more blocks needed |
| Cold (fresh process) | 10 | Each rep is a block; import/load variance |

If a cell cannot reach the minimum within the preregistered wall-time cap, label it `UNDERPOWERED`; do not silently reduce the minimum.

### 3.5 Adaptive stopping

Within the cap, add blocks until the primary uncertainty target is met or the cap is reached. The target is:

```
CI95_halfwidth(block-level median) / block-level median <= 0.10
```

The C-R1 table gives a planning guide (assuming independent units):

| Assumed CV | Units needed for 10% CI half-width at 95% |
|---:|---:|
| 10% | 4 |
| 15% | 9 |
| 20% | 16 |
| 25% | 25 |
| 40% | 62 |
| 60% | 139 |
| 80% | 246 |
| 95% | 347 |

These are **planning** values; the actual number is set by the pilot and the cap. The stop rule must be preregistered; it cannot be “stop when the result looks good”.

---

## 4. Warm-state policy (AMD-03)

### 4.1 Modes

| Mode | Definition | Primary use |
|---|---|---|
| `STEADY_STATE_WARM` | 5 warmup units, ≤ `R_max` measured units in one process, reference probe every `n` units | Micro/meso cells and stable large cells |
| `FRESH_PROCESS_WARM` | One fresh process per measured unit; import/load measured separately | State-sensitive large cells (≥ 1 MB) and `STATE_DRIFT` cells |
| `COLD_FRESH_PROCESS` | One fresh process per cold repetition; page cache may be warm | Cold estimand (AMD-08) |
| `COLD_DISK` | Separate preregistered administrative cache-clear/reboot | Only if explicitly required; never mixed |

### 4.2 Drift test

The reference probe is a fixed call measured every `n` units. Fit `probe_time ~ unit_index` within a block. Flag `STATE_DRIFT` if the slope is statistically distinguishable from zero at the preregistered threshold (for example, > 10% change from first to last probe). If flagged:

- the `STEADY_STATE_WARM` estimate is marked invalid for that cell;
- the `FRESH_PROCESS_WARM` estimate is the valid estimand;
- both are reported, with the flag.

### 4.3 No mixing

Do not combine steady-state and fresh-process units in one mean, median, CV or CI. Mode is a fixed factor.

---

## 5. Uncertainty target and acceptance (AMD-07 / area F)

### 5.1 Primary target

For each directly comparable metric:

```
PASS  if  CI95_halfwidth(block-level median) / block-level median <= 0.10
      and block-level CV <= 0.10
```

If either fails, the metric is `INCONCLUSIVE_FOR_PERFORMANCE_CLAIM` for that cell. This preserves the original 10% CV intent but applies it at the correct level.

### 5.2 Minimum meaningful effect (MME)

The MME is a **10% ratio** in a directly comparable encode metric. A statistically detectable 2% difference is not a decision-grade winner.

### 5.3 Multiplicity

- Family = the directly comparable `cell × metric` comparisons for the two tokenizers.
- Method = Holm–Bonferroni, family-wise α = 0.05.
- Tokenizer-native metrics are not in the family and are never tested for ranking.
- Report unadjusted and adjusted p-values, and the Holm threshold sequence.

### 5.4 Winner rule

Declare a faster tokenizer only if **all** hold:

1. The block-level ratio CI excludes 1.0.
2. The point estimate is at least the 10% MME in the declared direction.
3. The result is consistent in ≥ 2 independent schedules/runs (same sign, CI excludes 1.0 in both, or a preregistered pooling rule).
4. All environment, corpus, provenance and uncertainty gates pass.
5. The metric is directly comparable (encode/cold import/load), never decode/e2e/tokens-per-second.

Otherwise: **`NOT_DECLARED`**.

### 5.5 Decision table

| Condition | Result |
|---|---|
| CI target met, ratio CI excludes 1.0, MME met, replicated, all gates pass | Winner may be declared for that metric |
| CI target met but MME not met | `NOT_DECLARED` (statistically detectable, not meaningful) |
| CI target not met | `INCONCLUSIVE_FOR_PERFORMANCE_CLAIM` |
| Environment/corpus/provenance gate fails | `DESCRIPTIVE_ONLY`; no winner |
| Metric is tokenizer-native | `TOKENIZER_NATIVE_ONLY`; never a ranking |
| Any default | `NOT_DECLARED` |

---

## 6. Cross-tokenizer comparability (area H)

The original partition is preserved exactly and is now enforced by the decision rule:

**Directly comparable (winner-eligible):**

- `encode_chars_per_s`
- `encode_bytes_per_s`
- `encode_docs_per_s`
- `encode_latency_ms_per_input`
- `cold_import_time`
- `cold_snapshot_load_time`

**Tokenizer-native only (never winner-eligible):**

- decode throughput on the tokenizer's own id stream
- end-to-end encode+decode latency
- `tokens_per_second`

`tokens_per_second` must carry the label `tokenizer-native, non-comparable across differing token semantics` whenever RTF and NRTF differ. No table may present it as a cross-tokenizer speed ranking.

---

## 7. Outliers, missing data and invalid runs

- **Outliers**: no default removal. Report primary aggregates on all valid units; report Tukey-fence sensitivity (Q1 − 1.5·IQR, Q3 + 1.5·IQR) as a secondary view only.
- **Invalid units**: a unit below 10 ms, a wrong `call_count`, a network-guard tripped, a timeout or a non-zero exit marks the unit/cell `INVALID_INTERRUPTED`; retain raw, do not splice.
- **Missing cells**: report `NOT_AVAILABLE`, not imputed.
- **Underpowered cells**: label `UNDERPOWERED`; do not extend opportunistically after seeing the result.

---

## 8. Cold design (AMD-08)

- `COLD_FRESH_PROCESS`: one fresh process per repetition; page cache may be warm; import and snapshot load measured separately; each rep is a block; minimum 10 reps; report median and bootstrap CI; never pool with warm.
- `COLD_DISK`: only if a true cold-disk estimand is required; preregister the administrative cache-clear/reboot; separate label and analysis; never mixed with `COLD_FRESH_PROCESS`.
- Documentation must state that fresh-process cold is not cold disk.

---

## 9. Reporting requirements

Every results table must include:

- cell ID, tokenizer, metric, mode (`STEADY_STATE_WARM` / `FRESH_PROCESS_WARM` / `COLD_FRESH_PROCESS` / `COLD_DISK`);
- K and achieved timed-unit median;
- block count `B`, within-block CV, between-block ratio, τ², σ², ICC;
- block-level median/mean and 95% block bootstrap CI;
- CI half-width as a fraction of the median;
- `PASS` / `INCONCLUSIVE_FOR_PERFORMANCE_CLAIM` / `UNDERPOWERED` / `TOKENIZER_NATIVE_ONLY`;
- comparability label;
- any `STATE_DRIFT` or `COARSE` flag.

A machine-readable `STATISTICAL_SUMMARY.json` must reproduce every number from the raw block data.

---

## 10. Verification checklist for the independent reviewer

1. Confirm K calibration is preflight-only and frozen.
2. Confirm the analysis unit is the timed unit and the inference unit is the block.
3. Confirm τ², σ² and ICC are reported and the block bootstrap resamples blocks.
4. Confirm the 10% CV rule is applied at block level, not to pooled per-rep CV.
5. Confirm the CI target, MME, Holm family and replication rule are preregistered.
6. Confirm tokenizer-native metrics are never ranked.
7. Confirm `NOT_DECLARED` is the default and that no post-hoc threshold was introduced.
8. Confirm no `run_001` data were pooled, re-batched or reclassified.

---

## 11. Boundary

This design is a specification. It does not authorize execution. No benchmark, smoke test, download, install, package change, environment change, Git operation or publication was performed. The `run_001` verdict remains `WORKSTREAM_C_INCONCLUSIVE` and the winner remains `NOT_DECLARED`.
