# C-R2 Instrumentation Validation Specification

- **Amendment**: `C-R2`
- **Implements**: AMD-06 (secondary tokenizer-isolated instrumentation)
- **Applies to**: a future, separately authorized `run_002`
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No instrumentation change or execution is authorized by this document**

This specification defines the primary process-wide instrumentation, the optional secondary tokenizer-attributed instrumentation, the validation protocol and the labelling rules. The secondary layer is never a substitute for the primary metrics.

---

## 1. Current state (must be preserved)

`run_001` recorded:

- process CPU via Windows `GetProcessTimes` (user + kernel) because `psutil` was not pre-installed;
- process-wide Working Set / Peak Working Set RSS;
- **tokenizer-isolated CPU = `NOT_AVAILABLE`**;
- **tokenizer-isolated memory = `NOT_AVAILABLE`**;
- peak RSS labelled process-wide, not tokenizer-isolated.

`run_001` is not backfilled or relabelled. The secondary layer applies only to a future run.

---

## 2. Metric hierarchy

| Tier | Metric | Method | Use in acceptance |
|---|---|---|---|
| Primary | Wall time / throughput / latency | `time.perf_counter_ns()` around the timed unit | Yes |
| Primary | Process CPU user/system | `psutil` if pre-installed; else Windows `GetProcessTimes` | Yes, process-wide |
| Primary | Process peak RSS | Windows `GetProcessMemoryInfo` PeakWorkingSetSize | Yes, process-wide |
| Secondary | `tokenizer_attributed_cpu_single_thread` | `time.process_time_ns()` delta around the call | No |
| Secondary | `python_allocation_peak_bytes` | `tracemalloc` peak around the call | No |
| Secondary | `rss_delta_bytes` | process RSS before/after the call | No |

Primary metrics remain process-wide and are labelled as such. Secondary metrics are **attributed**, not isolated ground truth.

---

## 3. Secondary method definitions

### 3.1 Tokenizer-attributed CPU

```
cpu_start = time.process_time_ns()
tokenizer.encode(...)  # or decode
cpu_end = time.process_time_ns()
tokenizer_attributed_cpu_ns = cpu_end - cpu_start
```

Conditions:

- the worker must be single-threaded during the measured call;
- the call boundary must contain only the tokenizer call;
- `process_time` includes interpreter and allocator work, so the label is `tokenizer_attributed_cpu_single_thread`, never `tokenizer_cpu`.

### 3.2 Python allocation peak

```
tracemalloc.start()
tokenizer.encode(...)
current, peak = tracemalloc.get_traced_memory()
tracemalloc.stop()
python_allocation_peak_bytes = peak
```

Conditions:

- `tracemalloc` measures Python allocations only; native buffers are invisible;
- `tracemalloc` adds overhead and must be disabled for the primary timed run;
- the label is `python_allocation_peak_bytes`, never `tokenizer_memory`.

### 3.3 RSS delta

```
rss_before = get_process_rss()
tokenizer.encode(...)
rss_after = get_process_rss()
rss_delta_bytes = rss_after - rss_before
```

Conditions:

- RSS includes allocator retention, so a positive delta is not necessarily live tokenizer memory;
- the label is `rss_delta_bytes`, not tokenizer-isolated;
- a negative delta is possible and must be reported as recorded, not clamped.

---

## 4. Validation protocol

The secondary layer is admissible only if all checks pass. Run the validation on the same host, Python version and packages as the benchmark.

| ID | Check | Method | Pass criterion |
|---|---|---|---|
| VAL-01 | No-op overhead | Time an empty loop with and without instrumentation | Instrumentation adds ≤ 5% to the timed unit |
| VAL-02 | Overhead on real work | Compare timed-unit wall time with instrumentation on/off | ≤ 5% overhead |
| VAL-03 | Linearity | 4-point size series (e.g. 64 KB, 256 KB, 1 MB, 4 MB) | R² ≥ 0.98 for CPU vs bytes; monotone |
| VAL-04 | Repeatability | 20 repeats of the same reference call | Secondary-metric CV ≤ 10% |
| VAL-05 | Boundary isolation | Verify only the tokenizer call is inside the boundary | No unrelated work inside |
| VAL-06 | Cross-check | Compare `process_time` delta with wall time and process CPU delta | Same order of magnitude; no contradiction |
| VAL-07 | Tracemalloc sanity | Compare `tracemalloc` peak with a known allocation profile | No impossible values |
| VAL-08 | RSS sanity | Compare RSS delta with peak RSS and allocator behaviour | Plausible; label retained |

If any check fails, the affected metric is `NOT_AVAILABLE` and is excluded from acceptance. The primary process-wide metrics are unaffected.

### 4.1 Overhead measurement

Overhead must be measured as:

```
overhead_ratio = (instrumented_unit_time - plain_unit_time) / plain_unit_time
```

Use at least 30 paired units for the reference call. Report the median and CI. A ratio above 5% disables the secondary metric for the primary run; it may still be reported in a separate diagnostic pass.

### 4.2 Validation report

Produce `INSTRUMENTATION_VALIDATION.json` with:

- method definitions and code hashes;
- the VAL-01…VAL-08 results;
- the overhead ratio and CI;
- the linearity fit and R²;
- the repeatability CV;
- the final status per metric (`VALIDATED` / `NOT_AVAILABLE`);
- the reviewer sign-off field.

---

## 5. Labelling rules

Every table or JSON that contains a secondary metric must include:

- the metric name exactly as defined (`tokenizer_attributed_cpu_single_thread`, `python_allocation_peak_bytes`, `rss_delta_bytes`);
- the call boundary description;
- the statement “attributed secondary signal, not tokenizer-isolated ground truth”;
- the validation status;
- the instrumentation overhead.

Prohibited labels:

- `tokenizer_cpu` or `tokenizer_memory` without isolation proof;
- presenting process RSS as tokenizer-isolated memory;
- ranking tokenizers on a secondary metric when the primary comparability partition does not allow it.

---

## 6. Comparability

- Secondary CPU/memory are not cross-tokenizer comparable unless the same validated method and the same call boundaries are used.
- They never replace encode throughput, latency, cold import or snapshot load.
- They never enter the winner family (AMD-07).
- If RTF and NRTF have different native allocation behaviour, that difference is reported descriptively, not as a speed ranking.

---

## 7. Acceptance criteria

| ID | Criterion |
|---|---|
| AC-06a | A validation report covers no-op overhead, linearity and repeatability. |
| AC-06b | Instrumentation overhead is ≤ 5% of the timed unit. |
| AC-06c | Every secondary value carries the required label and call boundary. |
| AC-06d | Process-wide CPU and RSS remain the primary metrics. |
| AC-06e | If validation fails, the metric is `NOT_AVAILABLE` and excluded from acceptance. |
| AC-06f | Process RSS is never reported as tokenizer-isolated memory. |

---

## 8. Reviewer checklist

1. Confirm the primary/secondary hierarchy is respected.
2. Confirm the validation protocol and thresholds.
3. Confirm the overhead measurement is paired and reported.
4. Confirm the linearity and repeatability results.
5. Confirm the labels and call boundaries.
6. Confirm no secondary metric enters the winner family.
7. Confirm `run_001` remains `NOT_AVAILABLE` for tokenizer-isolated CPU/memory.
