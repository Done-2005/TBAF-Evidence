# C-R2.1 Cross-Tokenizer Comparability Revision

- **Remediation**: `C-R2.1`
- **Revises**: `../STATISTICAL_DESIGN.md §6` and the comparability clauses of the C-R2 amendment
- **Closes findings**: `F-04`, `F-14`, and supports `F-02`, `F-05`
- **Preserves**: preservation decision `P-01` (the original comparability partition)
- **Applies to**: a future, separately authorized `run_002` only
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No execution is authorized by this document**

This revision keeps the original directly-comparable versus tokenizer-native partition exactly as locked, states the paired-ratio direction convention, adds the no-ranking guard, and corrects the historical cold-import ranges. It does not relax comparability to create a winner.

---

## 1. Partition preserved exactly

The partition is inherited verbatim from the original protocol lock and C-R2. No metric changes class.

### 1.1 Directly comparable (winner-eligible)

- `encode_chars_per_s`
- `encode_bytes_per_s`
- `encode_docs_per_s`
- `encode_latency_ms_per_input`
- `cold_import_time`
- `cold_snapshot_load_time`

### 1.2 Tokenizer-native only (never winner-eligible)

- decode throughput on the tokenizer's own id stream
- end-to-end encode+decode latency
- `tokens_per_second`

`tokens_per_second` must carry the label `tokenizer-native, non-comparable across differing token semantics` whenever RTF and NRTF differ, and may never be presented as a cross-tokenizer speed ranking.

### 1.3 Secondary instrumentation

`tokenizer_attributed_cpu_single_thread`, `python_allocation_peak_bytes` and `rss_delta_bytes` remain secondary and are never in the winner family (see `INSTRUMENTATION_ISOLATION_REVISION.md`).

---

## 2. Comparability labels are mandatory

Every table, JSON object and summary that contains a metric must carry one of:

| Label | Meaning |
|---|---|
| `DIRECTLY_COMPARABLE` | In the winner family; may support a cross-tokenizer ratio |
| `TOKENIZER_NATIVE_ONLY` | Not comparable across differing token semantics; never ranked |
| `SECONDARY_ATTRIBUTED` | Attributed secondary signal; never decision-grade |

A row without a label is invalid and fails the reporting check.

---

## 3. What counts as a cross-tokenizer comparison

A cross-tokenizer comparison is admissible only when:

1. both tokenizers received the **identical frozen input** (same bytes, same docs, same order, same seed);
2. both were measured under the **same environment gate** and the same accepted host;
3. both used the **same timed-unit rule** (`K` may differ per tokenizer because per-call times differ, but the 50 ms target and 10 ms floor are identical);
4. both are in the **directly comparable** class;
5. the comparison uses the paired block-level ratio of §4, not a ratio of independently bootstrapped per-tokenizer medians.

Any comparison missing one of these is `DESCRIPTIVE_ONLY`.

---

## 4. Paired ratio and direction

This section states the direction convention for the estimator defined in `STATISTICAL_DESIGN_REVISION.md §5`.

### 4.1 Matched pairs

For each directly comparable `cell × metric`, form matched pairs from adjacent RTF and NRTF blocks within the same schedule and block stratum. Record `pair_id` on every raw block.

### 4.2 Direction

For matched pair `p`:

```
d_p = log(median_RTF,p) - log(median_NRTF,p)
ratio_hat = exp( median_p( d_p ) )
```

`ratio_hat` is **RTF relative to NRTF**.

| Metric type | `ratio_hat > 1.0` means |
|---|---|
| Throughput (`encode_*_per_s`) | RTF is **slower** (lower throughput) |
| Latency (`encode_latency_ms_per_input`) | RTF is **slower** (higher latency) |
| Cold (`cold_import_time`, `cold_snapshot_load_time`) | RTF is **slower** (higher time) |

The direction convention is fixed per metric before execution and is never reinterpreted after seeing results. Every comparative table prints the convention it used.

### 4.3 Interval

The 95% percentile CI comes from 10,000 joint matched-pair resamples with seed `20261205`. The unpaired and ratio-of-means analyses are sensitivity only and cannot drive acceptance or the winner decision.

### 4.4 Replication requirement

A cross-tokenizer claim that could support a winner must hold in both `SCHEDULE_A` and `SCHEDULE_B` with the same sign and a CI excluding 1.0 in both (`STATISTICAL_DESIGN_REVISION.md §6`). A single schedule yields only `PROVISIONAL_DIRECTIONAL`.

---

## 5. No-ranking guard

The following are prohibited without exception:

- ranking tokenizers on `tokens_per_second`, decode throughput or end-to-end latency;
- presenting a tokenizer-native metric inside the Holm family;
- deriving a "speed winner" from a metric that is not directly comparable;
- using an aggregate percentage (including the withdrawn `AC-01e` figure) to imply a ranking;
- presenting process RSS as tokenizer-isolated memory in a comparative table.

A validator rejects any summary in which a tokenizer-native metric appears in a ranking field.

---

## 6. Historical directional statements

This section corrects `F-14`. The C-R2 wording gave historical cold-import ranges that were slightly imprecise relative to the preserved `run_001` cold table.

### 6.1 Corrected ranges

The exact observed `run_001` cold fresh-process import ranges are:

| Package | Exact observed range | Containing rounded range |
|---|---|---|
| RTF | **122.4 – 194.8 ms** | 120 – 200 ms |
| NRTF | **29.6 – 45.7 ms** | 30 – 46 ms |

The exact ranges are authoritative and are cited from the preserved `run_001` cold table. The rounded ranges are permitted only as containing approximations.

### 6.2 Required label

Any statement using these historical ranges must be labelled:

```
ORDER-OF-MAGNITUDE, DIRECTIONALLY COMPARABLE ONLY
```

Reasons the label is mandatory:

- `run_001` ran on a busy Balanced-power host (23.004% mean idle CPU), while `run_002` targets a quiet fixed-frequency host;
- `run_001` measured single-call cold imports, while `run_002` uses the amended timed-unit and cold block rules;
- absolute cold times are **not** numerically interchangeable between runs;
- only the within-run, cross-tokenizer comparison under §4 supports a decision-grade statement.

### 6.3 Prohibited historical claims

- No absolute cold-time claim may be carried from `run_001` into a `run_002` result.
- No `run_001` range may be widened or narrowed to make a `run_002` number look consistent.
- `run_001`'s cold data remain labelled `COLD_FRESH_PROCESS` and remain `WORKSTREAM_C_INCONCLUSIVE` for any comparative claim.

---

## 7. Acceptance criteria

| ID | Status | Text |
|---|---|---|
| `AC-07f-R` | **ADOPTED** | "Every comparative table labels each metric `DIRECTLY_COMPARABLE`, `TOKENIZER_NATIVE_ONLY` or `SECONDARY_ATTRIBUTED`; an unlabelled row fails the report." |
| `AC-07g` | preserved | "`tokens/sec` is never used as a cross-tokenizer speed ranking." |
| `AC-07j` | **ADOPTED** | "Historical cold-import statements use the exact `run_001` ranges (RTF 122.4–194.8 ms, NRTF 29.6–45.7 ms) or containing rounded ranges, labelled order-of-magnitude and directionally comparable only." |
| `AC-07k` | **ADOPTED** | "Every cross-tokenizer comparison uses the §4 paired ratio and matched `pair_id`; the unpaired analysis is sensitivity only." |

---

## 8. Boundary

This is a specification revision. It does not authorize execution, a download, an environment change, a package change, a Git operation or publication. The original comparability partition is preserved, `run_001` remains `WORKSTREAM_C_INCONCLUSIVE`, and the winner remains `NOT_DECLARED`.
