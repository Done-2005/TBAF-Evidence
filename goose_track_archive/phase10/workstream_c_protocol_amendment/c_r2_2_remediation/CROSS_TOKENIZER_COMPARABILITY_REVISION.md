# C-R2.2 Cross-Tokenizer Comparability Revision

- **Remediation**: `C-R2.2`
- **Revises**: `../c_r2_1_remediation/CROSS_TOKENIZER_COMPARABILITY_REVISION.md` (C-R2.1), specifically §1, §4 and §6
- **Closes findings in substance**: `F-04` (direction), `F-14` (range labels); supports `F-03` (cold descriptive-only)
- **Addresses review revisions**: `R-01`, `R-02`, `R-09`
- **Preserves**: comparability decision `P-01`, corrected as `P-01-R` for cold metrics
- **Applies to**: a future, separately authorized `run_002` only
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No execution is authorized by this document**

This revision keeps the original directly-comparable versus tokenizer-native partition, records the one necessary correction to cold winner eligibility, states a non-invertible paired-ratio direction convention, and corrects the historical cold-import range labels. It does not relax comparability to create a winner.

---

## 0. Change log against C-R2.1

| C-R2.1 item | C-R2.2 change | Finding / review revision |
|---|---|---|
| §1.1 lists six winner-eligible metrics including cold metrics | §1.1 is the four warm encode metrics. §1.2 is the two cold metrics, now `DIRECTLY_COMPARABLE_DESCRIPTIVE_ONLY`. | `F-03`, `R-01` |
| §4.2 says throughput `ratio_hat > 1.0` means RTF is slower | Throughput `ratio_hat > 1.0` means RTF has **higher throughput and is faster**. Latency and cold-time rows are stated separately. A `favorable_ratio` removes sign ambiguity. | `F-04`, `R-02` |
| §6.1 labels the per-cell median range as the "exact observed range" | §6.1 reports both the full observed sample range and the per-cell median range, with correct labels and containing rounded ranges. | `F-14`, `R-09` |

---

## 1. Partition

The partition is inherited from the original protocol lock and C-R2, with one documented correction: cold metrics remain directly comparable but are no longer inferentially winner-eligible, because the frozen cold design has one timed unit per block and cannot support `df_within_cell >= 20`.

### 1.1 Directly comparable, inferentially winner-eligible

- `encode_chars_per_s`
- `encode_bytes_per_s`
- `encode_docs_per_s`
- `encode_latency_ms_per_input`

These four metrics have repeated timed units per warm block and are the only metrics that may enter the inferential winner family.

### 1.2 Directly comparable, descriptive only (`P-01-R`)

- `cold_import_time`
- `cold_snapshot_load_time`

These metrics remain directly comparable across tokenizers in the sense that a paired ratio and CI may be reported. They are **not** winner-eligible. The frozen cold design uses one fresh-process timed unit per block; therefore `n_i = 1` and `df_within_cell = 0`. C-R2.2 does not fabricate df and does not require repeated fresh-process units. Instead it states the consequence: cold comparisons are descriptive only and are labelled `DESCRIPTIVE_ONLY_COLD`.

This is a correction, not a relaxation. C-R2.1 simultaneously listed cold metrics as winner-eligible and imposed a df floor they could never meet. C-R2.2 removes the contradiction by removing the unsupported inferential claim.

### 1.3 Tokenizer-native only (never winner-eligible)

- decode throughput on the tokenizer's own id stream
- end-to-end encode+decode latency
- `tokens_per_second`

`tokens_per_second` must carry the label `tokenizer-native, non-comparable across differing token semantics` whenever RTF and NRTF differ, and may never be presented as a cross-tokenizer speed ranking.

### 1.4 Secondary instrumentation

`tokenizer_attributed_cpu_single_thread`, `python_allocation_peak_bytes` and `rss_delta_bytes` remain secondary and are never in the winner family (see `INSTRUMENTATION_ISOLATION_REVISION.md` in the preserved C-R2.1 package).

---

## 2. Comparability labels are mandatory

Every table, JSON object and summary that contains a metric must carry one of:

| Label | Meaning |
|---|---|
| `DIRECTLY_COMPARABLE_WINNER_ELIGIBLE` | In the inferential winner family; may support a decision-grade cross-tokenizer ratio |
| `DIRECTLY_COMPARABLE_DESCRIPTIVE_ONLY` | Cold metric; paired ratio may be reported descriptively; never winner-eligible |
| `DESCRIPTIVE_ONLY_COLD` | Row-level alias used on cold outputs; equivalent to the descriptive-only class |
| `TOKENIZER_NATIVE_ONLY` | Not comparable across differing token semantics; never ranked |
| `SECONDARY_ATTRIBUTED` | Attributed secondary signal; never decision-grade |

A row without a label is invalid and fails the reporting check. A cold row labelled as winner-eligible is invalid and fails the same check.

---

## 3. What counts as a cross-tokenizer comparison

A cross-tokenizer comparison is admissible only when:

1. both tokenizers received the **identical frozen input** (same bytes, same docs, same order, same seed);
2. both were measured under the **same environment gate** and the same accepted host;
3. both used the **same timed-unit rule** (`K` may differ per tokenizer because per-call times differ, but the 50 ms target and 10 ms floor are identical);
4. both are in the **directly comparable** class;
5. the comparison uses the paired block-level ratio of §4, not a ratio of independently bootstrapped per-tokenizer medians.

Any comparison missing one of these is `DESCRIPTIVE_ONLY`. A cold comparison that satisfies them is still `DESCRIPTIVE_ONLY_COLD` because of the df limitation, not because of an input or environment defect.

---

## 4. Paired ratio and direction

This section states the direction convention for the estimator defined in `STATISTICAL_DESIGN_REVISION.md §5`.

### 4.1 Matched pairs

For each directly comparable `cell × metric`, form matched pairs from adjacent RTF and NRTF blocks within the same schedule and block stratum. Record `pair_id` on every raw block.

### 4.2 Estimand

For matched pair `p`:

```
d_p = log(median_RTF,p) - log(median_NRTF,p)
ratio_hat = exp( median_p( d_p ) )
```

`ratio_hat` is **RTF relative to NRTF**.

### 4.3 Direction (normative, non-invertible)

The following table is normative and keyed by metric class. It corrects the inverted C-R2.1 throughput row.

| Metric class | `ratio_hat > 1.0` | `ratio_hat < 1.0` | `ratio_hat = 1.0` |
|---|---|---|---|
| Throughput (`encode_*_per_s`) | RTF has **higher throughput** and is **faster** | RTF has lower throughput and is **slower** | Equal throughput |
| Latency (`encode_latency_ms_per_input`) | RTF has higher latency and is **slower** | RTF has lower latency and is **faster** | Equal latency |
| Cold time (`cold_import_time`, `cold_snapshot_load_time`) — descriptive only | RTF takes longer and is **slower** | RTF takes less time and is **faster** | Equal time |

The C-R2.1 statement that throughput `ratio_hat > 1.0` means RTF is slower is **WITHDRAWN**.

To make inversion impossible in code, the decision consumes:

```
favorable_ratio = ratio_hat        for throughput metrics
favorable_ratio = 1 / ratio_hat    for latency and cold-time metrics
```

`favorable_ratio > 1` means RTF is faster. The winner rule requires `favorable_ratio >= 1.10` at the point estimate and at the CI lower bound, as stated in `STATISTICAL_DESIGN_REVISION.md §10`. Every comparative table prints the convention it used and the metric class.

### 4.4 Interval

The 95% percentile CI comes from 10,000 joint matched-pair resamples with seed `20261205`. The unpaired and ratio-of-means analyses are sensitivity only and cannot drive acceptance or the winner decision.

### 4.5 Replication requirement

A cross-tokenizer claim that could support a winner must hold in both `SCHEDULE_A` and `SCHEDULE_B` with the same sign and a CI excluding 1.0 in both (`STATISTICAL_DESIGN_REVISION.md §6`). A single schedule yields only `PROVISIONAL_DIRECTIONAL`.

---

## 5. No-ranking guard

The following are prohibited without exception:

- ranking tokenizers on `tokens_per_second`, decode throughput or end-to-end latency;
- presenting a tokenizer-native metric inside the Holm family;
- deriving a "speed winner" from a metric that is not directly comparable;
- deriving a winner from a cold metric, even when its descriptive ratio is large;
- using an aggregate percentage (including the withdrawn `AC-01e` figure) to imply a ranking;
- presenting process RSS as tokenizer-isolated memory in a comparative table.

A validator rejects any summary in which a tokenizer-native metric appears in a ranking field, or in which a cold metric appears in a winner field.

---

## 6. Historical directional statements

This section corrects `F-14` / `R-09`. The C-R2.1 wording called the per-cell median range the "exact observed range". That label was wrong: the per-cell medians are a summary of the cells, while the full observed sample range includes every block-level minimum and maximum.

### 6.1 Corrected ranges

The preserved `run_001` cold fresh-process import table (`workstream_c/aggregates/run_001/COLD_WARM.json`) gives:

| Package | Full observed sample range | Per-cell median range | Rounded containing range (full sample) | Rounded containing range (per-cell medians) |
|---|---|---|---|---|
| RTF | **115.0929 – 416.1945 ms** | **122.3509 – 194.7999 ms** | 110 – 420 ms | 120 – 200 ms |
| NRTF | **27.8905 – 85.9859 ms** | **29.6261 – 45.6792 ms** | 27 – 90 ms | 30 – 46 ms |

Definitions:

- **Full observed sample range** = `min(min_i)` to `max(max_i)` over all cold blocks and all repetitions. It is the only range that literally contains every observed value.
- **Per-cell median range** = `min(median_i)` to `max(median_i)` over the eight cold cells. It summarises the cell medians and is narrower than the full sample range.
- A **rounded containing range** must contain the range it is paired with. The two rounded columns are not interchangeable.

### 6.2 Required label

Any statement using these historical ranges must be labelled:

```
ORDER-OF-MAGNITUDE, DIRECTIONALLY COMPARABLE ONLY
```

Reasons the label is mandatory:

- `run_001` ran on a busy Balanced-power host (23.004% mean idle CPU), while `run_002` targets a quiet fixed-frequency host;
- `run_001` measured single-call cold imports, while `run_002` uses the amended timed-unit and cold block rules;
- absolute cold times are **not** numerically interchangeable between runs;
- only the within-run, cross-tokenizer comparison under §4 supports a decision-grade statement, and cold comparisons are descriptive only.

### 6.3 Prohibited historical claims

- No absolute cold-time claim may be carried from `run_001` into a `run_002` result.
- No `run_001` range may be widened or narrowed to make a `run_002` number look consistent.
- The per-cell median range may never be called the "full observed range" or the "exact observed range".
- `run_001`'s cold data remain labelled `COLD_FRESH_PROCESS` and remain `WORKSTREAM_C_INCONCLUSIVE` for any comparative claim.

---

## 7. Acceptance criteria

| ID | Status | Text |
|---|---|---|
| `AC-07f-R` | **ADOPTED** | "Every comparative table labels each metric `DIRECTLY_COMPARABLE_WINNER_ELIGIBLE`, `DIRECTLY_COMPARABLE_DESCRIPTIVE_ONLY` / `DESCRIPTIVE_ONLY_COLD`, `TOKENIZER_NATIVE_ONLY` or `SECONDARY_ATTRIBUTED`; an unlabelled row or a cold row labelled winner-eligible fails the report." |
| `AC-07g` | preserved | "`tokens/sec` is never used as a cross-tokenizer speed ranking." |
| `AC-07j-R` | **ADOPTED** | "Historical cold-import statements report the full observed sample range (RTF 115.0929–416.1945 ms, NRTF 27.8905–85.9859 ms), the per-cell median range (RTF 122.3509–194.7999 ms, NRTF 29.6261–45.6792 ms), or a correctly labelled containing rounded range, and carry the order-of-magnitude, directionally-comparable-only label." |
| `AC-07k` | **ADOPTED** | "Every cross-tokenizer comparison uses the §4 paired ratio and matched `pair_id`; the unpaired analysis is sensitivity only." |
| `AC-07l` | **ADOPTED** | "The direction predicate is evaluated through `favorable_ratio`; a throughput fixture with `ratio_hat = 1.2` is classified RTF faster and a fixture with `ratio_hat = 0.8333` is classified RTF slower; no metric class can invert the label." |
| `AC-07m` | **ADOPTED** | "Cold metrics are labelled `DESCRIPTIVE_ONLY_COLD`, are excluded from the winner family, and make no within-cell df claim." |

---

## 8. Boundary

This is a specification revision. It does not authorize execution, a download, an environment change, a package change, a Git operation or publication. The comparability partition is preserved with the documented cold correction, `run_001` remains `WORKSTREAM_C_INCONCLUSIVE`, and the winner remains `NOT_DECLARED`.
