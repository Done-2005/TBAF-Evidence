# Phase 10 — Workstream C Remediation Decision Review (C-R1)

- **Review verdict**: `C_PROTOCOL_AMENDMENT_REQUIRED`
- **Original Workstream C verdict (preserved)**: `WORKSTREAM_C_INCONCLUSIVE`
- **Original run**: `run_001` (256 worker processes, 0 invalid, 812.13 s wall)
- **Review mode**: read-only decision review; **no benchmark was executed**
- **Winner**: `NOT_DECLARED`
- **Generated**: 2026-12-05 (C-R1)

> Scope: this package reviews the completed Workstream C benchmark and decides whether a
> second controlled run can resolve the inconclusive result. It does not overwrite,
> revise, reinterpret, or re-execute any historical measurement. It does not start
> Workstream D/E, does not touch packages/source/environments, and does not download
> corpora or install dependencies.

---

## 1. Decision summary

A second controlled run is **justified and technically feasible**, but it **cannot be
executed under the protocol as currently locked**. The changes required to make the rerun
decision-grade alter locked protocol elements (the measurement unit, the statistical
model, the warm/cold state definition, the environment gate, the corpus set, optional
tokenizer-isolated instrumentation, and the acceptance rule). Those changes require a
**formal protocol amendment and independent review before execution**.

The correct disposition is therefore **`C_PROTOCOL_AMENDMENT_REQUIRED`**, not a direct
rerun recommendation.

Key evidence:

| Finding | Number |
|---|---|
| Warm cell-metrics exceeding the locked 10% CV rule | **108 / 108** |
| Cold metrics exceeding 10% CV | **52 / 64** |
| Warm CV minimum / median / maximum | **13.87% / 46.44% / 111.66%** |
| Metrics with median latency < 1 ms (of 108) | **42** |
| CV median for <1 ms cells vs ≥1 s cells | **69.4% vs 25.7%** |
| Spearman(CV, median latency) | **−0.524** |
| 10 MB RTF encode: within-block CV vs between-block ratio | **3.76% vs 1.63×** (η² = 0.970) |
| Agent-side activity overlap with the run | **88.9 s of 800.8 s (11.1%)**, low computational cost |
| Idle baseline CPU (60 s, 12 logical CPUs) | **mean 23.0%** (range 16.2–35.6%), ≈2.8 logical CPUs busy |

The original run is **mechanically valid** (all 256 worker processes returned valid
artifacts) but **statistically inconclusive**. The inconclusive result is remediable by
measurement design and environment control; it is **not** evidence of a package/API
defect, and it does **not** establish a performance winner in either direction.

---

## 2. Input verification (performed before analysis)

All controlling manifests were re-hashed from disk. Results are in
`REVIEW_INPUT_VERIFICATION.json`.

| Manifest | Entries | Verified | Missing | Mismatch | Intact |
|---|---:|---:|---:|---:|---|
| `workstream_c/SHA256SUMS.txt` | 830 | 830 | 0 | 0 | ✅ |
| `workstream_a/WORKSTREAM_A_MANIFEST.sha256` | 11 | 11 | 0 | 0 | ✅ |
| `workstream_b/WORKSTREAM_B_MANIFEST.sha256` | 326 | 326 | 0 | 0 | ✅ |
| `planning/pre_execution_locks/PRE_EXECUTION_LOCKS_MANIFEST.sha256` | 6 | 6 | 0 | 0 | ✅ |
| `reviews/PHASE10_PLANNING_INDEPENDENT_REVIEW/...MANIFEST.sha256` | 5 | 5 | 0 | 0 | ✅ |

Direct controls also match:

| Control | SHA-256 |
|---|---|
| Benchmark protocol lock | `d6425449…39935908d` |
| Benchmark plan lock | `11f380ec…c0012927d17` |
| Corpus manifest | `0db0bef3…552a3cea0` |
| Environment lock | `06752302…58727aef4` |
| Idle observation | `b78b8907…492310f4` |
| Approved corpus (`phase9/.../corpus.json`) | `869cb633…fbfc` |
| RTF snapshot | `731e7389…db7ef5` |
| NRTF snapshot | `ed2b81ff…e75df2` |
| RTF wheel `relational-token-framework-0.2.2rc1` | `e1ffdb9b…204b64` |
| NRTF wheel `nrtf-aww-cleanroom-prototype-0.1.0` | `ce475cd3…2f98c17` |

### 2.1 Provenance finding `C-R1-PF-01` (recorded, not blocking)

The pre-execution `BENCHMARK_PLAN_LOCK.json` (frozen 05:33:29) declares
`run_benchmarks.py = 3997b139…8f9ba1`, but the **preserved executed file** (mtime
05:33:39, hashed as `c98886fc…c29bfacd`) differs. The executed file is the one covered by
the frozen Workstream C manifest (`830/830`), and all raw worker artifacts carry its
provenance, so `run_001` remains interpretable. The lock was simply not re-frozen after
the final tool edit.

- Impact on `run_001`: **none established** — the executed artifact is known and intact.
- Impact on the review: the lock is not an exact hash-lock on the executed orchestrator.
- Carry-forward: `AMD-10` requires a tool-hash re-freeze as a hard pre-launch gate.

No original evidence was modified during this review.

---

## 3. What the original run established — and what it did not

**Established (mechanical validity).**

- 256/256 worker processes completed with valid artifacts; **0 invalid/interrupted**.
- RTF and NRTF ran independently, in separate clean environments, under their own API
  contracts; no cross-import.
- 18 warm workloads, 8 cold workloads, 8 scaling tiers; interleaved AB/BA schedule;
  preregistered repetitions; no default outlier removal.
- Network guard (`PROCESS_SOCKET_BLOCK`) active in every worker.
- Workstream C protocol compliance: **15 PASS / 2 PASS_WITH_CAVEAT / 3 NOT_AVAILABLE /
  0 FAIL**.

**Not established (statistical validity).**

- No performance claim at any aggregation level: **108/108** warm cell-metrics exceed the
  preregistered 10% CV threshold, as do **52/64** cold metrics.
- No natural-language claim: the approved corpus is explicitly synthetic (13,191 chars,
  “NOT representative natural-language benchmark”).
- No independent multilingual claim: only a 305-char authored sample exists.
- No tokenizer-isolated CPU or memory claim: both are `NOT_AVAILABLE`.
- No winner: no numeric winner threshold was preregistered.

The original verdict `WORKSTREAM_C_INCONCLUSIVE` therefore stands unchanged.

---

## 4. Review findings by task

### 4.1 Task 1 — Was the benchmark contaminated by concurrent agent-side activity?

**Answer: temporally real, computationally bounded, and not the primary cause.**

The run window was `05:50:47 → 06:04:19` (812.0 s; `RUN_MANIFEST` wall 812.13 s; 800.8 s of summed
command elapsed). Agent-side artifacts with mtimes inside that window:

| Time | Artifact | Nature | Estimated cost |
|---|---|---|---|
| 05:50:52 | `workstream_c/tools/make_manifest.py` | text write; not executed until 06:16 | negligible |
| 05:51:19 | `%TEMP%/verify_protected.py` | authored + likely executed | negligible: re-hashes **2.1 MB** of Workstream B plus small manifests |
| 05:52:20–25 | `%TEMP%/.bun-*.dll`, `*.tmp` | OpenCode/Bun harness runtime files | unknown; no sustained-CPU evidence |

- Observed activity window: `05:50:52 → 05:52:25` (93 s).
- **73 / 256** commands overlap it, but total overlap is only **88.9 s / 800.8 s = 11.1%**.
- Most of the 73 are short small-workload cells; the long 10 MB RTF block only clips the
  window for ≈2.5 s at its start.
- The most unstable large-input RTF cells ran **after** the observed window; only a short
  tail of 10 MB `block_00` overlaps.

No build, compile, test suite, download, second benchmark, or heavy job ran during the
measured window. The 2.1 MB hash is far too small to explain a 23% sustained idle load or
108/108 CV.

**Residual uncertainty:** continuous harness activity is not fully observable from file
mtimes. A quiet-window rerun (AMD-04) removes this uncertainty at low cost.

**Confound ranking** (full detail in `CONTAMINATION_ANALYSIS.json`):

1. Sub-millisecond per-rep granularity / fixed per-call overhead on small workloads.
2. Between-process/block state variance on large inputs.
3. Sustained ~23% background load + Balanced power plan.
4. Agent-side tooling overlap in the first ~93 s.
5. RTF warm-process degradation on repeated large encodes.

### 4.2 Task 2 — Where is the 108-metric CV failure concentrated?

**Answer: it is universal across operation and tokenizer, but strongly concentrated in
small workloads; large workloads still fail through a different (between-process)
mechanism.**

- By operation: encode 36/36, decode 36/36, e2e 36/36 exceed 10%.
- By tokenizer: RTF 54/54, NRTF 54/54 exceed 10%.
- By latency magnitude:

| Median latency bucket | Metrics | CV median | CV min | CV max |
|---|---:|---:|---:|---:|
| < 1 ms | 42 | **69.4%** | 13.9% | 111.7% |
| 1–10 ms | 30 | 50.4% | 27.2% | 91.4% |
| 10–100 ms | 19 | 32.2% | 15.4% | 71.1% |
| 0.1–1 s | 9 | 29.7% | 17.4% | 62.8% |
| ≥ 1 s | 8 | 25.7% | 14.5% | 30.2% |

- By workload size:

| Workload size | Metrics | CV median |
|---|---:|---:|
| < 10 KB | 54 | **63.1%** |
| 10–100 KB | 18 | 45.7% |
| 0.1–1 MB | 12 | 33.1% |
| 1–10 MB | 18 | 24.0% |
| ≥ 10 MB | 6 | 27.0% |

- Spearman(CV, median latency) = **−0.524**.

**Interpretation.** Two distinct mechanisms are present:

1. **Small cells:** 42 metrics have median latency below 1 ms (some NRTF scaling cells are
   tens of microseconds). Fixed per-call, dispatch, scheduler-migration, and frequency
   effects dominate relative variance. Relative CV for a 14 µs call is large even when the
   absolute jitter is only a few microseconds.
2. **Large cells:** the cells with median ≥ 1 s still show 14.5–30.2% CV. This is not
   within-loop noise. For the 10 MB RTF encode cell, within-block CV is only 3.76% and
   2.3%, but the two process-block means differ by 1.63× (η² = 0.970 of encode variance is
   between processes). For `longform_100x10k` RTF the between-block ratio is 2.43×.

So the 108/108 result is **not** a single homogeneous failure; it is universal because
both mechanisms independently exceed the 10% rule.

### 4.3 Task 3 — What does the high idle baseline imply?

The 60 s pre-run observation (`IDLE_OBSERVATION.json`) recorded:

- mean **23.004%**, median 22.623%, std 3.605%, min 16.234%, max 35.609%, p95 28.829%;
- on 12 logical CPUs this is ≈**2.76 logical CPUs busy** at idle;
- active power scheme: **Balanced** (`381b4222-f694-41f0-9685-ff5bb260df2e`);
- top CPU consumers at environment capture: OpenCode (two processes), `opencode-cli`,
  MSPCManager, ChatGPT, `msedgewebview2`, Discord.

Implications:

- A single-threaded benchmark can still reach ~97% of one core (observed), so the machine
  was not saturated. But on a Balanced plan, frequency scaling and core migration can add
  exactly the few-percent-to-tens-of-percent latency spread seen in the data.
- The baseline is **sustained**, not a one-off; it is the most important environment
  confound after measurement granularity.
- The locked protocol required only “stable” idle and a recorded range; it did not set a
  numeric ceiling. A rerun should preregister a ceiling (e.g. mean ≤5%, max ≤10% over
  120 s) and a fixed performance/frequency plan (AMD-04).

### 4.4 Task 4 — RTF large-input warm-process instability

**Answer: a real, reproducible-in-run measurement-state effect; not classified as a
defect.**

Observed in `run_001` (same workload, same package, same process discipline):

| Cell | Warm block mean (ms) | Between-block ratio | Within-block CV (median) | η² between-process | Cold fresh-process mean (ms) |
|---|---:|---:|---:|---:|---:|
| `derived_medium_10mb` RTF encode | 20,746 / 12,725 | **1.63×** | **3.76%** | **0.970** | **9,316** (CV 7.6%) |
| `derived_medium_10mb` NRTF encode | 1,686 / 1,024 | 1.65× | 8.35% | 0.834 | 371 |
| `longform_100x10k` RTF encode | 642 / 1,562 | **2.43×** | 36.17% | 0.491 | 618 (CV 20.1%) |
| `scaling_1048576` RTF encode | 1,536 / 1,895 | 1.23× | 10.34% | 0.501 | 586 |
| `scaling_262144` RTF encode | 113 / 179 | 1.59× | 24.89% | 0.401 | — |

- RTF 10 MB warm block means are **2.2× and 1.4×** the cold fresh-process mean (9.3 s).
- Within-process repetitions are stable; the **process-to-process** difference is the
  dominant term. That rules out simple per-rep timing noise for this cell.
- CPU stayed ~97% of one core and peak RSS ≤ 125 MB; there is no evidence of swap or a
  memory leak.
- The pattern is consistent with a warm-process state effect (allocation/GC/cache growth)
  and/or frequency/thermal state, but the **mechanism is not established** here.

**Classification:** observational measurement-state dependency, **not a defect claim**.
It is directly actionable: a rerun must define and preregister the warm-state/call-count
policy (AMD-03), and should compare a fresh-process-per-measurement variant against a
steady-state variant for large inputs.

### 4.5 Task 5 — Would larger repetition batches materially improve small-workload reliability?

**Answer: yes for small workloads; no, not by itself, for large cells.**

- 42/108 metrics have median latency < 1 ms and the <10 KB cells have median CV ~63%.
  Timing K consecutive calls per repetition (choose K so the timed unit is ≥50 ms) removes
  most fixed per-call and scheduler-quantisation overhead from the relative CV.
- Naive within-process reps needed for a ±10% CI half-width at 95%:

  | Observed CV | Reps needed |
  |---:|---:|
  | 25% | 25 |
  | 40% | 62 |
  | 60% | 139 |
  | 80% | 246 |
  | 95% | 347 |

  Running 347 reps of a sub-millisecond call is wasteful and still cannot remove
  between-process state differences. Batching is the efficient fix.
- For large cells, the problem is between-process (10 MB RTF η² = 0.970). Additional reps
  **inside one process** would estimate that process's state more precisely but would not
  estimate the population of process states. The rerun needs **more independent processes**
  and a defined warm-state policy (AMD-02, AMD-03).

### 4.6 Task 6 — What additional corpora are needed to close coverage gaps?

The approved corpus is `stage_d_synth_research_corpus_v1`: 360 documents, **13,191
characters**, deterministic synthetic, explicitly not natural language. Required additions
(no substitution is permitted; see `CORPUS_COVERAGE_GAP_ANALYSIS.json`):

| Gap | Needed | Candidate sources (license review required) |
|---|---|---|
| C-G01 NL-small | ≥1 MB natural-language text | Project Gutenberg, Wikipedia dumps |
| C-G02 NL-medium 10–100 MB | ≥10 MB (ideally 10–100 MB) across ≥2 length regimes | Project Gutenberg, Wikipedia, C4/OpenWebText subsets |
| C-G03 independent multilingual | ≥5 languages, ≥1 MB total | FLORES-200 (CC BY-SA 4.0), Tatoeba (CC BY 2.0), per-language Wikipedia |
| C-G04 natural-language longform | ≥10 MB contiguous documents | single public-domain books, long Wikipedia articles |
| C-G05 realistic code-mixed | permissively licensed source snapshot | MIT/Apache-2.0 OSS repository snapshot |

All additions require licence/provenance review, a new hash-pinned corpus manifest, and a
protocol amendment (AMD-05). **No download or substitution is authorized by this review.**

### 4.7 Task 7 — Can tokenizer-isolated CPU/memory be obtained without changing the methodology?

**Answer: not under the current locked method. It is feasible as a validated secondary
measurement, but that is a methodology change (AMD-06).**

- The protocol lock already permits tokenizer-isolated CPU **only if** a dedicated per-call
  method is validated; otherwise it must remain `NOT_AVAILABLE`.
- In a single-threaded worker, a `time.process_time()` delta around the tokenizer call can
  attribute CPU time to that code region; `tracemalloc` can capture Python allocation peaks;
  pre/post RSS deltas approximate working-set growth.
- Limitations: `tracemalloc` measures Python allocations only and adds overhead; RSS deltas
  are still process-level and noisy at small sizes; a no-op baseline and a repeatability
  check are required before the figures are reportable.
- Therefore the honest disposition is: **`NOT_AVAILABLE` under the locked protocol**, with a
  proposed validated secondary method in AMD-06. Process-wide CPU and peak RSS remain the
  primary measurements.

### 4.8 Task 8 — Which changes require formal amendment and independent review?

Eight changes require a formal amendment; two are procedural. Full text in
`PROTOCOL_AMENDMENT_REGISTER.json`.

| ID | Change | Formal amendment | Independent review |
|---|---|:---:|:---:|
| AMD-01 | Batch sub-millisecond cells into timed loops (≥50 ms units) | ✅ | ✅ |
| AMD-02 | Block-level hierarchical statistics / variance decomposition | ✅ | ✅ |
| AMD-03 | Define warm-process state and call-count policy | ✅ | ✅ |
| AMD-04 | Quiet-window + fixed frequency/power controls with numeric idle gate | ✅ | ✅ |
| AMD-05 | Add licence-reviewed NL and independent multilingual corpora | ✅ | ✅ |
| AMD-06 | Optional validated tokenizer-isolated instrumentation | ✅ | ✅ |
| AMD-07 | Preregister uncertainty target and (if desired) winner policy | ✅ | ✅ |
| AMD-08 | Clarify cold-cache semantics (keep fresh-process definition) | — | — |
| AMD-09 | Version and retain rerun without overwriting `run_001` | — | — |
| AMD-10 | Re-freeze tool hashes after final edit, before execution | ✅ | — |

---

## 5. Verdict and rationale

**Verdict: `C_PROTOCOL_AMENDMENT_REQUIRED`.**

Why this verdict and not the alternatives:

- **Not `C_RERUN_RECOMMENDED`:** a rerun is justified and feasible, but not under the
  current lock. The remedies change the measurement unit, statistics, warm-state policy,
  environment gate, corpus set, instrumentation, and acceptance rule. Recommending a
  rerun without those amendments would reproduce the same inconclusive result.
- **Not `C_RERUN_NOT_JUSTIFIED`:** the inconclusive outcome is a measurement-design and
  environment effect, not a package/API failure. The executed cells were mechanically
  valid, and the CV pattern is explainable and removable. Remediation is worthwhile.
- **Not `C_REMEDIATION_BLOCKED`:** every required measure is technically obtainable
  (batched loops, more independent processes, quiet host, licence-reviewed corpora,
  validated per-call instrumentation). No package or API defect blocks the work.

**Winner: none.** No numeric winner threshold was preregistered, token semantics and
output work differ, and the current distributions cannot support a ranking. This review
does not declare or imply a winner.

**Original verdict preserved:** `WORKSTREAM_C_INCONCLUSIVE` remains the official result of
`run_001`; nothing in this package revises it.

---

## 6. What a decision-grade rerun would require (outline)

The full proposal is in `PROPOSED_RERUN_PROTOCOL.md`. In brief:

1. **Approve the amendments** AMD-01…AMD-07 and AMD-10, with independent review.
2. **Freeze a new plan lock and corpus manifest** (including licence-reviewed NL and
   multilingual corpora), with a tool-hash re-freeze as a hard pre-launch gate.
3. **Run in a quiet window** with a numeric idle ceiling, fixed performance/frequency plan,
   and the agent harness excluded from the measured host where practical.
4. **Measure in ≥50 ms batched units** for small cells, and use **≥10 independent
   processes** per cell; report between- and within-process variance separately.
5. **Define warm-state semantics** and run a fresh-process variant for state-sensitive
   large inputs.
6. **Apply a preregistered uncertainty target** (e.g. block-level CV ≤10% and 95% CI
   half-width ≤10% of the median for primary metrics) before any claim.
7. **Retain everything as versioned `run_002`**, never overwriting `run_001`.

Order-of-magnitude effort: the original run was ~13.5 minutes; a decision-grade rerun with
more processes, batched small cells, and added corpora is likely a few hours of wall time
plus corpus/licence preparation. This is an estimate for planning, not a measurement.

---

## 7. Boundaries observed

- ❌ No benchmark re-execution.
- ❌ No modification of `workstream_c/` or any protected/historical evidence.
- ❌ No package, source, dependency, or environment change.
- ❌ No installs or corpus downloads.
- ❌ No Workstream D/E, no Goose training or inference.
- ❌ No performance winner.
- ✅ Read-only verification of all controlling hashes.
- ✅ New artifacts created only under
  `evidence/phase10/workstream_c_remediation_review/`.

---

## 8. Artifact index

| Artifact | Purpose |
|---|---|
| `REMEDIATION_DECISION_REPORT.md` | This report |
| `REVIEW_INPUT_VERIFICATION.json` | Manifest/direct-control/tool hash verification |
| `CV_FAILURE_ANALYSIS.json` | 108/108 warm + 52/64 cold CV analysis, buckets, process variance |
| `WARM_PROCESS_VARIANCE.json` | Per-cell block-level variance and cold-vs-warm figures |
| `CONTAMINATION_ANALYSIS.json` | Timeline, agent-activity overlap, idle baseline, confound ranking |
| `CORPUS_COVERAGE_GAP_ANALYSIS.json` | Coverage gaps and candidate corpus requirements |
| `PROTOCOL_AMENDMENT_REGISTER.json` | AMD-01…AMD-10 with amendment/review flags |
| `RERUN_FEASIBILITY_VERDICT.json` | Machine-readable verdict and task answers |
| `PROPOSED_RERUN_PROTOCOL.md` | Proposed (not authorized) rerun design |
| `COMMAND_LOG.json` | Review command/action log |
| `tools/analyze_review.py` | Reproduces every JSON above from frozen evidence |
| `tools/make_review_manifest.py` | Builds the self-excluding manifest |
| `SHA256SUMS.txt` | Self-excluding SHA-256 manifest of this package |

## Appendix — reproduction

```text
cd evidence/phase10/workstream_c_remediation_review
python tools/analyze_review.py
python tools/make_review_manifest.py
```

The analysis reads `../workstream_c/` and the Phase 9 approved corpus read-only. It writes
only within this review directory. No network, package, or benchmark action is performed.
