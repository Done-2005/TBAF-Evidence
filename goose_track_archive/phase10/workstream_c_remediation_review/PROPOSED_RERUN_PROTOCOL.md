# Proposed Rerun Protocol — Phase 10 Workstream C Remediation (`run_002`)

- **Status**: `PROPOSED_NOT_AUTHORIZED`
- **Review**: C-R1 (`C_PROTOCOL_AMENDMENT_REQUIRED`)
- **Supersedes nothing**: `run_001` and `WORKSTREAM_C_INCONCLUSIVE` remain unchanged
- **Execution**: prohibited until the amendments are approved, independently reviewed,
  and a separate explicit rerun authorization is issued

This document proposes a decision-grade rerun. It is not an execution plan approval and
does not itself authorize any benchmark, download, install, or environment change.

---

## 1. Objective and estimands

**Objective.** Produce distributions of RTF and NRTF tokenizer performance that satisfy a
preregistered uncertainty target on the Intel i5-13420H host, for directly comparable
encode-side metrics and for tokenizer-native decode/e2e metrics, without cross-tokenizer
speed ranking.

**Primary estimands (per cell × tokenizer):**

| Metric | Unit | Comparability |
|---|---|---|
| Encode throughput / latency | chars/s, bytes/s, docs/s, ms/doc | directly comparable |
| Cold import / snapshot load | ms | directly comparable |
| Decode throughput on own stream | chars/s, tokens/s | tokenizer-native only |
| End-to-end latency | ms | tokenizer-native only |
| Process CPU / peak RSS | s, MB | process-wide, not tokenizer-isolated |
| Tokenizer-attributed CPU / allocation | s, bytes | secondary, only if validated |

`tokens/sec` remains tokenizer-native and is **not** a cross-tokenizer speed ranking.

---

## 2. Preconditions and hard gates

No worker may launch until all of the following are recorded:

1. Amendments **AMD-01…AMD-07 and AMD-10** approved (see
   `PROTOCOL_AMENDMENT_REGISTER.json`) and independently reviewed.
2. New `BENCHMARK_PLAN_LOCK` frozen, with **tool hashes regenerated after the final edit**
   and verified immediately before launch (`AMD-10`).
3. New `CORPUS_MANIFEST` frozen: every file hash-pinned, licence/provenance recorded,
   totals and document counts recorded.
4. Separate explicit **rerun execution authorization** referencing this protocol and the
   frozen hashes.
5. Quiet-window gate passed: 120 s observation, **mean system CPU ≤5% and max ≤10%**, no
   unrelated process above a preregistered sustained threshold.
6. Fixed power/frequency plan recorded; Balanced is not used for the measured run.
7. Network isolation armed (`PROCESS_SOCKET_BLOCK` in every worker; no downloads).
8. Fresh versioned output directory `workstream_c/raw/run_002/...`; `run_001` untouched.

Any failure of gates 1–8 is a **STOP**, not a warning.

---

## 3. Corpus plan

Freeze a new corpus manifest before the run. Keep the existing 18 workloads for
comparability and add licence-reviewed coverage:

| Dimension | Minimum | Target | Source candidates (licence review required) |
|---|---|---|---|
| NL-small | ≥1 MB | 5 MB | Project Gutenberg, Wikipedia |
| NL-medium | ≥10 MB | 10–100 MB | Gutenberg, Wikipedia, C4/OpenWebText subsets |
| NL-longform | ≥10 MB | 10–50 MB | single public-domain books, long articles |
| Independent multilingual | ≥5 languages, ≥1 MB | ≥10 MB | FLORES-200, Tatoeba, per-language Wikipedia |
| Realistic code-mixed | permissive OSS snapshot | ~10 MB | MIT/Apache-2.0 repository snapshot |

Rules:

- No synthetic substitution for a natural-language claim.
- Every file: SHA-256, byte size, character count, document count, licence, origin URL or
  local provenance, retrieval date.
- Keep one workload file shared by both tokenizers (fairness).
- Record exactly which cells are natural language vs derived/synthetic; never present
  synthetic scaling as natural-language performance.
- No download before the corpus manifest is approved and the download itself is
  authorized.

---

## 4. Cell design and measurement units

### 4.1 Warm cells

Use **independent worker processes (blocks)** as the unit of replication. Within each
process, measure in **batched timed units** so that the timed unit is large enough to make
fixed overhead negligible.

**Batch size calibration (preregistered):**

```
target_batch_seconds = 0.050
K_cell = clamp(ceil(target_batch_seconds / pilot_median_call_seconds), 1, K_max)
```

- Pilot: 5 untimed calls in a throwaway calibration process, same package/input.
- `K_max` is set per cell so a batch stays ≤1 s and within the memory ceiling; record `K`.
- Report per-call latency as `batch_total / K`; retain the batch-level distribution.
- For cells whose single call is already ≥50 ms, `K = 1` (no change).

**Replication plan (fixed, not adaptive):**

| Cell class | Independent processes | Batched reps / process | Measured calls / process |
|---|---:|---:|---:|
| Small (median < 100 ms) | 12 | 20 | 20 × K |
| Medium (0.1–1 s) | 12 | 10 | 10 × K |
| Large (≥1 s) | 10 | 5 | 5 × K |
| State-sensitive large (10 MB RTF-like) | 10 steady-state **+** 20 fresh-process | 5 steady-state | 5 × K + 20 |

The fixed design is sized so that, if the true block-level CV is ≤10%, the 95% CI
half-width of the mean is ≲6%. If block-level CV remains >10%, the result is
`INCONCLUSIVE_FOR_PERFORMANCE_CLAIM` for that metric; a preregistered extension phase (up
to 2× blocks) may be run as a **new versioned extension**, never silently spliced.

### 4.2 Warm-state policy (AMD-03)

Define and record one of two modes per cell **before** execution:

- **Steady-state**: fixed warmup (preregistered count) + bounded measured calls per
  process. Report process state at start/end (RSS, working set).
- **Fresh-process**: one measured call per fresh process for state-sensitive large inputs.

For RTF large inputs, run **both** modes where budget allows. This directly measures the
warm-process degradation seen in `run_001` without asserting a defect.

### 4.3 Cold cells

- One fresh process per repetition; 20 repetitions per cell.
- Record import, snapshot load, first encode, first decode, worker total, process CPU, peak
  RSS.
- Cold means **fresh process**, not cold disk. OS page/file cache is not cleared. If a true
  cold-disk estimand is required, that is a separate preregistered administrative procedure
  (AMD-08).

### 4.4 Schedule

- Interleaved AB/BA by block index; randomized block order within cell; preregistered seed.
- Record `order_position`, start/end timestamps, and the process list snapshot.
- No default outlier removal. Tukey fences are reported as sensitivity only.

---

## 5. Statistics and acceptance rule (AMD-02, AMD-07)

Treat the worker process (block) as a random effect. Do **not** pool away block structure.

**Required reporting per cell × tokenizer × metric:**

- per-block mean and median;
- across-block mean, median, between-block standard deviation;
- within-block standard deviation (pooled), between-process variance share (η²);
- CV (between-block and pooled, clearly labelled);
- MAD, min, max, p50, p95, p99;
- 95% bootstrap CI at the **block** level (resample blocks, 10,000 resamples, fixed seed);
- sample counts and batch size `K`.

**Acceptance (preregistered):**

A primary metric is decision-grade only if **both** hold:

1. between-block CV ≤ **10%**, and
2. 95% CI half-width ≤ **10% of the median**.

Otherwise the metric is `INCONCLUSIVE_FOR_PERFORMANCE_CLAIM`. The threshold is not relaxed
after seeing the data.

**Winner policy:** no winner is declared unless a minimum meaningful effect and a
multiplicity-control rule are preregistered *and approved before execution* (AMD-07).
Otherwise the result remains descriptive and the winner is `NOT_DECLARED`.

---

## 6. CPU and memory measurement

**Primary (unchanged):**

- CPU: `windows_GetProcessTimes` user+kernel per process, 1.0 s sampling; cell-level
  reliability only when cell wall ≥0.5 s, else `CPU_MEASUREMENT_COARSE`.
- Memory: `windows_GetProcessMemoryInfo` working set + peak working set.
- `psutil` remains optional; if available, use it as the primary sampler and record it.

**Secondary (AMD-06, only if validated):**

- `time.process_time()` delta around tokenizer encode/decode calls (single-threaded
  worker) → tokenizer-attributed CPU.
- `tracemalloc` peak around encode/decode → Python allocation peak.
- pre/post RSS delta → working-set growth.
- Validation: run a no-op baseline and a repeatability check; if overhead or noise makes
  the metric unstable, record `NOT_AVAILABLE`. Always label these as
  tokenizer-attributed/Python-only, never as a replacement for process-wide figures.

---

## 7. Environment controls (AMD-04)

| Control | Requirement |
|---|---|
| Idle gate | 120 s observation; mean ≤5%, max ≤10%; no unrelated sustained CPU |
| Power | fixed performance/frequency plan (record `powercfg /getactivescheme`) |
| Background apps | Discord, ChatGPT, AV scans, and other heavy apps suspended; process snapshot recorded |
| Agent harness | excluded from the measured host where practical; otherwise run the controller on a separate machine |
| During run | record per-minute system CPU and top processes; abort on sustained violation |
| Network | `PROCESS_SOCKET_BLOCK` in every worker; no pip/download/git |
| Sleep | disabled for the run window |

---

## 8. Stop / invalid conditions

Mark the affected cell `INVALID_INTERRUPTED` (retain raw, do not splice) on:

- any frozen input/tool hash mismatch;
- worker timeout or non-zero exit;
- network activity attempt;
- idle-gate violation during the run;
- tool code changed after the lock;
- corrupted/missing output artifact.

Stop the whole run on:

- protected/historical evidence hash change;
- missing prerequisite gate;
- discovery of a tokenizer defect/API issue (record and stop the affected comparison; do
  not patch).

A rerun is never spliced into `run_001`; it is `run_002` (or a versioned extension).

---

## 9. Deliverables for `run_002`

- `raw/run_002/` worker artifacts, logs, schedule, command manifest;
- `aggregates/run_002/` aggregates, variability, CPU/memory, cold/warm, scaling,
  comparability;
- report, protocol compliance, corpus manifest/hashes, workload definitions, limitations/
  anomaly register, reproducibility, command log;
- amendment approval record and independent-review record;
- self-excluding SHA-256 manifest;
- explicit statement of natural-language vs synthetic scope and of `NOT_AVAILABLE` items;
- explicit winner disposition (`NOT_DECLARED` unless AMD-07 was approved).

---

## 10. Effort and risk (planning estimate, not a measurement)

| Item | Estimate / risk |
|---|---|
| Small/medium cells with batching | cheap; dominated by process startup |
| Large cells (10 MB RTF, multi-block + fresh-process) | tens of minutes per cell/tokenizer; highest wall-time cost |
| NL-medium 10–100 MB | corpus prep + longer cells; budget several hours |
| Quiet-window availability | main scheduling risk; may require a dedicated host |
| Corpus licence/provenance | main non-technical risk; may delay the run |
| Tokenizer isolation validation | may fail; then `NOT_AVAILABLE` remains honest |

No numerical runtime is promised here. The original `run_001` was ~13.5 minutes; a
decision-grade rerun with added corpora and independent processes is expected to be
substantially longer.

---

## 11. Explicit non-authorizations

This proposal does **not** authorize:

- executing `run_002` or any benchmark;
- downloading corpora or installing dependencies;
- modifying packages, source, environments, or `workstream_c/` evidence;
- Workstream D or E;
- Goose model training or inference;
- declaring a performance winner.

Execution requires a separate, explicit authorization referencing the approved amendments
and the frozen hashes.
