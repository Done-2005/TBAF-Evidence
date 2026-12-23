# C-R2.1 Instrumentation Isolation Revision

- **Remediation**: `C-R2.1`
- **Revises**: `../INSTRUMENTATION_VALIDATION_SPEC.md` (C-R2), specifically §2, §4.1, §6 and AC-06b
- **Closes finding**: `F-11`
- **Applies to**: a future, separately authorized `run_002` only
- **Preserves**: `run_001` tokenizer-isolated CPU/memory = `NOT_AVAILABLE`
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No instrumentation change or execution is authorized by this document**

This revision removes the path by which secondary instrumentation can contaminate primary timing, and tightens the interleaving overhead allowance from 5% to 1% on the exact cell. The secondary layer is never a substitute for the primary metrics.

---

## 1. Scope and inheritance

The metric hierarchy (primary process-wide CPU/RSS and wall time; secondary attributed CPU/allocation/RSS delta), the method definitions and the labelling rules of C-R2 are preserved. `run_001` remains `NOT_AVAILABLE` for tokenizer-isolated CPU and memory and is not backfilled or relabelled.

The change is to **where** and **how** the secondary methods are allowed to run relative to the primary timed unit.

---

## 2. Primary timed path

Inside a primary timed unit the only permitted calls are:

1. `time.perf_counter_ns()` at the unit boundary;
2. the `K` consecutive identical tokenizer calls;
3. minimal bookkeeping to record `unit_start_ns`, `unit_end_ns`, `K`, `bytes`, `chars`, `docs` and the `call_count`.

The following are **prohibited inside a primary timed unit**:

- `time.process_time_ns()` deltas;
- `tracemalloc.start()` / `tracemalloc.get_traced_memory()` / `tracemalloc.stop()`;
- RSS reads (`GetProcessMemoryInfo`, `psutil` RSS) before/after the call;
- any Python-level allocation counting, tracing, logging or JSON serialization inside the boundary;
- any sleep, file I/O, network call or GC nudge inside the boundary.

A static source check must confirm that the primary worker's timed-unit function contains none of the prohibited calls. The check is part of the closure test for `COND-06-02`.

---

## 3. Separate-pass rule

Secondary metrics are collected in a **separate diagnostic pass or separate process** on identical inputs:

- the diagnostic pass uses the same frozen corpus, the same order and the same timed-unit construction;
- it runs after the primary pass, never interleaved with the primary measurement by default;
- its results are stored separately and labelled `SECONDARY_ATTRIBUTED`;
- it never writes into the primary raw block files.

The primary run is executed with the feature flag `secondary_instrumentation_enabled = false`. The flag is frozen false in the amended plan lock. A flag change after the lock is a provenance failure.

---

## 4. Interleaving exception

Interleaving the secondary layer with the primary timed path is permitted **only** as an explicit, preregistered exception, and only if all of the following hold:

1. the exception is documented before the run with the reason the separate pass is infeasible;
2. a **30-paired-unit** overhead test is run on the **exact cell** (same input, same `K`, same tokenizer) with instrumentation on and off;
3. the median overhead ratio satisfies:

   ```
   overhead_ratio = (instrumented_unit_time - plain_unit_time) / plain_unit_time
   median overhead_ratio <= 0.01
   ```

4. the 95% CI upper bound of the overhead ratio is `<= 0.01`;
5. the test artifact is hashed and frozen before the primary run.

If any condition fails, the secondary metric is `NOT_AVAILABLE` and **no** interleaved data are collected. There is no 5% allowance. A 5% overhead on a 50 ms unit is about 2.5 ms, which is material for a per-call estimate.

Overhead is never estimated from a different cell, a different `K` or a different input than the one being measured.

---

## 5. Labels and winner-family exclusion

Every table or JSON that contains a secondary metric must include:

- the exact metric name (`tokenizer_attributed_cpu_single_thread`, `python_allocation_peak_bytes`, `rss_delta_bytes`);
- the call-boundary description;
- the statement "attributed secondary signal, not tokenizer-isolated ground truth";
- the validation status (`VALIDATED` / `NOT_AVAILABLE`);
- the measured instrumentation overhead (and whether it came from a separate pass or the §4 exception).

Secondary metrics never enter a `PASS`/`INCONCLUSIVE` decision, the Holm family or the winner rule.

---

## 6. Revised acceptance criteria

| ID | Status | Text |
|---|---|---|
| `AC-06b` | **WITHDRAWN** | "Instrumentation overhead is ≤ 5% of the timed unit." This conflated separate-pass and interleaved measurement and was too loose for interleaving. |
| `AC-06b-R` | **ADOPTED** | "Secondary metrics are collected in a separate diagnostic pass or separate process; the primary timed-unit path contains no secondary-instrumentation call and the feature flag is frozen false." |
| `AC-06b-I` | **ADOPTED** | "If interleaving is preregistered as unavoidable, a 30-paired-unit test on the exact cell shows median overhead ratio ≤ 1% and 95% CI upper bound ≤ 1%; otherwise the secondary metric is `NOT_AVAILABLE`." |
| `AC-06g` | **ADOPTED** | "`INSTRUMENTATION_VALIDATION.json` is complete and hashed before the primary run, and no flag change is permitted after the plan lock." |

`AC-06a`, `AC-06c`, `AC-06d`, `AC-06e` and `AC-06f` are preserved unchanged.

---

## 7. Boundary

This is a specification revision. It does not authorize instrumentation changes, execution, a smoke test, a download, an install, a Git operation or publication. `run_001` remains `NOT_AVAILABLE` for tokenizer-isolated CPU/memory and remains `WORKSTREAM_C_INCONCLUSIVE`.
