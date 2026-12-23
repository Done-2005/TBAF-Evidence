# C-R2 Historical Comparability Assessment

- **Amendment**: `C-R2`
- **Implements**: P-01, P-02, P-03; supports AMD-07 (area H)
- **Compares**: `run_001` (original protocol) with a future `run_002` (C-R2 amended protocol)
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No re-analysis, re-scaling or reclassification of `run_001` is authorized**

This document states exactly what may and may not be compared between `run_001` and a future `run_002`. It preserves the original `WORKSTREAM_C_INCONCLUSIVE` verdict and the `NOT_DECLARED` winner status.

---

## 1. Preservation decisions

| ID | Decision | Status |
|---|---|---|
| P-01 | Preserve and harden the original cross-tokenizer comparability partition. Do not relax it to create a winner. | Resolved |
| P-02 | `WORKSTREAM_C_INCONCLUSIVE` remains authoritative for `run_001`. C-R2 does not reclassify, repair or overwrite it. | Resolved |
| P-03 | No performance winner is declared. Any future winner requires the AMD-07 preregistered rule and separate authorization. | Resolved |

`run_001` and its 830-file manifest remain byte-identical. `run_002` is a new protocol version, not a repair.

---

## 2. What changed between versions

| Dimension | `run_001` | `run_002` (amended) | Effect on comparability |
|---|---|---|---|
| Measurement unit | One call per repetition | K calls per timed unit, ≥ 50 ms | Latency/CV not numerically comparable |
| Statistical model | Pooled per-rep CV | Block random effect, τ²/σ²/ICC, block bootstrap | CV/CI not numerically comparable |
| Warm state | 5 warmups, 10–30 reps, unbounded | `STEADY_STATE_WARM` + `FRESH_PROCESS_WARM` + drift probe | Warm throughput not comparable |
| Cold label | "cold" = fresh process | `COLD_FRESH_PROCESS`; page cache may be warm | Semantics preserved, label clarified |
| Environment | 23% idle, Balanced, agent overlap | 120 s gate mean ≤ 5%, p95 ≤ 8%, max ≤ 10%, fixed frequency | Absolute throughput not comparable |
| Corpus | 13,191-char synthetic LATIN | New licensed NL/multilingual/code slices | Per-workload comparison not comparable |
| Instrumentation | Process-wide CPU/RSS; tokenizer-isolated `NOT_AVAILABLE` | Optional validated secondary layer | Secondary not historically available |
| Acceptance | CV > 10% inconclusive; no winner threshold | Block-level CI ≤ 10%, MME 10%, Holm, replication | Decision rule not comparable |
| Tool provenance | Plan lock declared a different `run_benchmarks.py` hash | Two-sided re-freeze gate | `run_001` interpretable; `run_002` stronger |

Because the measurement unit, environment, corpus and model all change, **no absolute metric from `run_002` is numerically comparable to the same metric in `run_001`.** The two runs are separate protocol versions.

---

## 3. Comparability matrix

Labels:

- `SAME_SEMANTICS` — the metric definition is unchanged, but the numeric value is still not interchangeable because of unit/environment/corpus changes.
- `COMPARABLE_WITH_CAVEAT` — a directional or within-run comparison is meaningful with an explicit caveat.
- `NOT_COMPARABLE` — do not compare numerically or rank.
- `TOKENIZER_NATIVE` — never cross-tokenizer ranked.

| Metric / claim | Cross-run (`run_001` vs `run_002`) | Within `run_002` cross-tokenizer | Label |
|---|---|---|---|
| `encode_chars_per_s` | Directional only | Eligible for winner family | `SAME_SEMANTICS` / `COMPARABLE_WITH_CAVEAT` |
| `encode_bytes_per_s` | Directional only | Eligible | `SAME_SEMANTICS` / `COMPARABLE_WITH_CAVEAT` |
| `encode_docs_per_s` | Directional only | Eligible | `SAME_SEMANTICS` / `COMPARABLE_WITH_CAVEAT` |
| `encode_latency_ms_per_input` | Directional only | Eligible | `SAME_SEMANTICS` / `COMPARABLE_WITH_CAVEAT` |
| `cold_import_time` | Directional only | Eligible | `SAME_SEMANTICS` / `COMPARABLE_WITH_CAVEAT` |
| `cold_snapshot_load_time` | Directional only | Eligible | `SAME_SEMANTICS` / `COMPARABLE_WITH_CAVEAT` |
| `decode_throughput` | `NOT_COMPARABLE` | `TOKENIZER_NATIVE` | `TOKENIZER_NATIVE` |
| `e2e_latency` | `NOT_COMPARABLE` | `TOKENIZER_NATIVE` | `TOKENIZER_NATIVE` |
| `tokens_per_second` | `NOT_COMPARABLE` | `TOKENIZER_NATIVE` | `TOKENIZER_NATIVE` |
| `natural_language_claim` | `run_001` `NOT_SUPPORTED`; `run_002` only if NL corpora pass | Same inputs | `COMPARABLE_WITH_CAVEAT` only if both use the same NL slice |
| `multilingual_claim` | `run_001` `NOT_SUPPORTED`; `run_002` only if independent corpora pass | Same inputs | `COMPARABLE_WITH_CAVEAT` only if both use the same multilingual slice |
| `tokenizer_isolated_cpu` | `run_001` `NOT_AVAILABLE`; `run_002` secondary only | Secondary only | `NOT_COMPARABLE` |
| `tokenizer_isolated_memory` | `run_001` `NOT_AVAILABLE`; `run_002` secondary only | Secondary only | `NOT_COMPARABLE` |

### 3.1 Winner eligibility

Only the directly comparable encode metrics and cold import/snapshot load are eligible for a winner. `decode_throughput`, `e2e_latency` and `tokens_per_second` are tokenizer-native and are never ranked. This is the original partition, preserved and hardened.

---

## 4. Specific non-comparability statements

1. **Latency and CV.** `run_001` timed single calls; `run_002` times batches of K calls. The per-call derived value is not the same random variable. Do not compare medians, CVs or CIs.
2. **Warm throughput.** `run_001` did not bound process state; `run_002` separates steady-state and fresh-process modes. Do not compare warm means.
3. **Absolute throughput.** `run_001` ran at 23% idle on a Balanced plan; `run_002` requires a quiet, fixed-frequency host. Do not compare absolute rates.
4. **Corpus-dependent metrics.** `run_001` used synthetic LATIN text; `run_002` uses licensed NL/multilingual/code. Do not compare per-workload numbers across corpus versions.
5. **Natural-language and multilingual claims.** `run_001` explicitly `NOT_SUPPORTED`. `run_002` may support them only if the NL/multilingual slices pass their gates. `run_001` is not retroactively upgraded.
6. **Tokenizer-isolated CPU/memory.** `run_001` `NOT_AVAILABLE`; `run_002` secondary only. No historical series exists; do not impute.
7. **Winner.** `run_001` `NOT_DECLARED`. `run_002` defaults to `NOT_DECLARED` and can declare a winner only under the AMD-07 rule. No retroactive winner.

---

## 5. Permitted cross-run statements

The following are permitted with the caveat “different protocol version; directional only”:

- “Both runs observed that RTF cold import is on the order of ~130–195 ms and NRTF on the order of ~33–46 ms.” (Order-of-magnitude only; not a ranking.)
- “Both runs observed that large-input tokenization is more variable than small-input tokenization.” (Qualitative.)
- “`run_002` changed the measurement unit and environment relative to `run_001`; numeric results are not interchangeable.” (Methodological.)
- “`run_001` remained inconclusive; `run_002` is a separate amended run.”

## 6. Prohibited cross-run statements

- “RTF is X% faster than NRTF” using `run_001` and `run_002` numbers mixed.
- Pooling `run_001` and `run_002` repetitions, blocks or cells.
- Re-batching or re-scaling `run_001` to mimic the new unit.
- Declaring a winner from `run_001` or from a cross-run comparison.
- Presenting `run_001` synthetic scaling as natural-language performance.
- Presenting `tokens_per_second` as a cross-tokenizer speed ranking.

---

## 7. Handling of C-R1-PF-01

`C-R1-PF-01` is a non-blocking provenance finding:

- the plan lock declared `run_benchmarks.py` = `3997b139…8f9ba1`;
- the preserved executed file is `c98886fc…c29bfacd`;
- the executed file matches the frozen Workstream C manifest and all 256 raw artifacts;
- `run_001` remains interpretable;
- AMD-10 adds a two-sided re-freeze gate for `run_002`.

No retroactive invalidation, reclassification or re-analysis of `run_001` is performed.

---

## 8. Reviewer checklist

1. Confirm `run_001` hashes and verdict are unchanged.
2. Confirm the winner remains `NOT_DECLARED`.
3. Confirm no pooling or re-batching of `run_001`.
4. Confirm the comparability partition is preserved and hardened.
5. Confirm tokenizer-native metrics are never ranked.
6. Confirm `run_001` NL/multilingual `NOT_AVAILABLE` status is preserved.
7. Confirm C-R1-PF-01 is treated as non-blocking and prospectively closed.
