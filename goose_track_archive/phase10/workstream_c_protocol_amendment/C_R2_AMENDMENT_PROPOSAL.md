# C-R2 — Phase 10 Workstream C Formal Benchmark Protocol Amendment Proposal

- **Amendment ID**: `C-R2`
- **Parent review**: `C-R1`
- **Parent verdict**: `C_PROTOCOL_AMENDMENT_REQUIRED`
- **Original Workstream C verdict (preserved)**: `WORKSTREAM_C_INCONCLUSIVE`
- **Performance winner**: `NOT_DECLARED`
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **Execution**: not authorized; no benchmark, smoke test, download, install, package rebuild, environment change, Git operation or publication was performed
- **Scope**: Phase 10 Workstream C only

This document is the controlling C-R2 amendment proposal. It converts the accepted C-R1 remediation findings into a formal, reviewable protocol amendment. It does not re-run the benchmark, does not reclassify `run_001`, and does not declare a winner. The original `WORKSTREAM_C_INCONCLUSIVE` verdict remains authoritative.

---

## 1. Why an amendment is required

C-R1 accepted that `run_001` was mechanically valid but statistically inconclusive:

- 256/256 worker processes executed and 0 were invalid or interrupted; total wall 812.13 s.
- **108/108 warm cell-metrics** exceeded the locked 10% CV rule; 52/64 cold metrics also exceeded it.
- 42/108 metric medians are below 1 ms, and sub-10 KB cells have median CV around 63%.
- Large cells fail for a different reason: between-process state. 10 MB RTF encode has within-block CV of 3.76% but a between-block ratio of 1.63× (η² = 0.970); RTF longform reaches 2.43×.
- The idle baseline was 23.004% mean over 60 s on 12 logical CPUs (about 2.76 logical CPUs busy) under a Balanced power plan.
- Only a 13,191-character synthetic LATIN corpus was available; NL-small, NL-medium, NL-longform and independent multilingual coverage are `NOT_AVAILABLE` or derived.
- Tokenizer-isolated CPU and memory are `NOT_AVAILABLE`.
- The plan lock declared `run_benchmarks.py` = `3997b139…8f9ba1`, while the preserved executed file is `c98886fc…c29bfacd`.

The original protocol is not defective as a document; it is under-specified for decision-grade measurement. The dominant remedies change locked elements — measurement unit, statistical model, warm-state policy, environment gate, corpus set, instrumentation and acceptance rule — so they cannot be applied as a free rerun. They must be formal amendments and independently reviewed before any execution.

---

## 2. Controlling inputs read for this package

All controlling manifests were verified intact before authoring:

| Manifest | Entries | Result |
|---|---:|---|
| `workstream_c/SHA256SUMS.txt` | 830 | 830/830 OK |
| `workstream_a/WORKSTREAM_A_MANIFEST.sha256` | 11 | 11/11 OK |
| `workstream_b/WORKSTREAM_B_MANIFEST.sha256` | 326 | 326/326 OK |
| `pre_execution_locks/PRE_EXECUTION_LOCKS_MANIFEST.sha256` | 6 | 6/6 OK |
| planning independent review manifest | 5 | 5/5 OK |
| `workstream_c_remediation_review/SHA256SUMS.txt` | 12 | 12/12 OK |

Direct evidence read:

- `planning/BENCHMARK_PROTOCOL.md` and `planning/pre_execution_locks/BENCHMARK_PROTOCOL_LOCK.json`
- `workstream_c/BENCHMARK_PLAN_LOCK.json`, `CORPUS_MANIFEST.json`, `ENVIRONMENT_LOCK.json`, `IDLE_OBSERVATION.json`
- `workstream_c/WORKSTREAM_C_REPORT.md`, `WORKSTREAM_C_SUMMARY.json`, `PROTOCOL_COMPLIANCE.json`, `COMPARABILITY_ASSESSMENT.md`, `LIMITATIONS_AND_ANOMALY_REGISTER.md`, `REPRODUCIBILITY.md`
- C-R1 `REMEDIATION_DECISION_REPORT.md`, `PROTOCOL_AMENDMENT_REGISTER.json`, `CV_FAILURE_ANALYSIS.json`, `WARM_PROCESS_VARIANCE.json`, `CONTAMINATION_ANALYSIS.json`, `CORPUS_COVERAGE_GAP_ANALYSIS.json`, `REVIEW_INPUT_VERIFICATION.json`, `RERUN_FEASIBILITY_VERDICT.json`
- `workstream_a/WORKSTREAM_A_EXECUTION_REPORT.md`, `workstream_b/WORKSTREAM_B_SUMMARY.md`

Input hashes are recorded in `COMMAND_LOG.json`.

---

## 3. Amendment principles

1. **Preserve history.** `run_001`, all raw evidence and `WORKSTREAM_C_INCONCLUSIVE` are immutable. The amendment applies only to a future, separately authorized run.
2. **Do not silently relax.** Where the original protocol says a metric is tokenizer-native, it stays tokenizer-native. Where it says `NOT_AVAILABLE`, the amendment either supplies a validated method or keeps `NOT_AVAILABLE`.
3. **Preregister before seeing results.** K, block counts, drift thresholds, environment gates, corpus hashes and the winner rule must be frozen before execution; none may be tuned afterwards.
4. **Separate measurement from inference.** Fix the measurement unit first (AMD-01), then model the process-level uncertainty (AMD-02/03), then set the acceptance rule (AMD-07).
5. **Default to no winner.** `NOT_DECLARED` is the honest default whenever an uncertainty target, environment gate, corpus gate or provenance gate fails.
6. **Make blockers explicit.** Missing corpora or a noisy host are recorded as blockers, not hidden or substituted.

---

## 4. Amendment summary

| ID | Title | Disposition | Mandatory area | Formal amendment | Independent review | Execution blocking |
|---|---|---|---|---|---|---|
| AMD-01 | Batch sub-millisecond cells into timed units ≥ 50 ms | ACCEPT | A — measurement granularity | Yes | Yes | No |
| AMD-02 | Block-level hierarchical statistics | ACCEPT | B — between-process variance | Yes | Yes | No |
| AMD-03 | Define warm-process state and bounded call-count policy | ACCEPT_WITH_CONDITIONS | B — between-process variance | Yes | Yes | No |
| AMD-04 | Environment eligibility gate | ACCEPT_WITH_CONDITIONS | C — environment eligibility | Yes | Yes | Yes |
| AMD-05 | License-reviewed NL and independent multilingual corpora | ACCEPT_WITH_CONDITIONS | D — corpus coverage | Yes | Yes | Yes |
| AMD-06 | Optional validated tokenizer-isolated instrumentation | ACCEPT_WITH_CONDITIONS | E — instrumentation | Yes | Yes | No |
| AMD-07 | Preregister uncertainty target, multiplicity and winner policy | ACCEPT | F + H — statistics and comparability | Yes | Yes | No |
| AMD-08 | Clarify cold-cache semantics | ACCEPT | B — cold semantics | Clarification | No | No |
| AMD-09 | Version and retain rerun without overwriting `run_001` | ACCEPT | G — provenance | Procedural | No | No |
| AMD-10 | Re-freeze tool hashes; two-sided pre-launch/post-run gate | ACCEPT | G — provenance | Procedural | No | No |

Full fields for every amendment are in `AMD_01_TO_10_DISPOSITION.json`; the requirement-to-deliverable mapping is in `AMENDMENT_TRACEABILITY_MATRIX.json`.

---

## 5. Mandatory areas A–H

| Area | Requirement | Resolution | Where specified |
|---|---|---|---|
| **A** | Measurement granularity | AMD-01: timed units ≥ 50 ms, K frozen in preflight; per-call derived estimates | §6.1, `STATISTICAL_DESIGN.md` §2 |
| **B** | Between-process variance | AMD-02: block random effect, τ²/σ²/ICC, block bootstrap; AMD-03 warm-state modes; AMD-08 cold label | §6.2–6.3, §6.8, `STATISTICAL_DESIGN.md` §3 |
| **C** | Environment eligibility | AMD-04: 120 s idle gate mean ≤ 5%, p95 ≤ 8%, max ≤ 10%; fixed-frequency plan; process exclusion | §6.4, `ENVIRONMENT_ACCEPTANCE_SPEC.md` |
| **D** | Corpus coverage | AMD-05: hash-pinned NL-small/medium/longform, multilingual, code, adversarial; no substitution | §6.5, `CORPUS_REQUIREMENTS.md` |
| **E** | Instrumentation | AMD-06: secondary `process_time`/`tracemalloc`/RSS-delta only after validation; process-wide remains primary | §6.6, `INSTRUMENTATION_VALIDATION_SPEC.md` |
| **F** | Statistical acceptance | AMD-07: block-level 95% CI half-width ≤ 10%, CV ≤ 10%, MME 10%, Holm control, replication, default `NOT_DECLARED` | §6.7, `STATISTICAL_DESIGN.md` §4–6 |
| **G** | Tool provenance | AMD-10 two-sided hash gate; AMD-09 versioned rerun; C-R1-PF-01 closed prospectively | §6.9–6.10, `TOOL_PROVENANCE_LOCK_SPEC.md` |
| **H** | Cross-tokenizer comparability | P-01: preserve and harden the original partition; encode/cold comparable, decode/e2e/tokens-per-second tokenizer-native only | §6.7, `HISTORICAL_COMPARABILITY_ASSESSMENT.md` |

Areas A, F, G and H are fully resolved. Areas B, C, D and E are resolved with conditions because B depends on the warm-mode decision, C depends on host availability, D depends on licence approval and downloads, and E is secondary-only.

---

## 6. Amendment-by-amendment specification

Each subsection states the original requirement, the observed problem, the replacement, the technical and statistical justification, the comparability impact, historical comparability, the independent-review need, the acceptance criteria and the implementation/verification procedure. The same content is machine-readable in `AMD_01_TO_10_DISPOSITION.json`.

### 6.1 AMD-01 — Measurement granularity: timed units ≥ 50 ms

**Original requirement.** `BENCHMARK_PROTOCOL.md` §Measurement design / Repetitions requires 30 measured repetitions for micro/meso cells and 10 for large cells after 5 discarded warmups. `run_001` timed one encode/decode call per repetition.

**Observed problem.** 108/108 warm metrics exceeded 10% CV. 42/108 metric medians are below 1 ms; sub-10 KB cells have median CV ~63%; Spearman(CV, median latency) = −0.524. Fixed dispatch, timer-resolution and scheduler overhead dominate.

**Replacement.** Time K consecutive identical calls as one timed unit, with K calibrated in preflight so the median unit is ≥ 50 ms, capped by memory and wall-time. Record unit totals, K and derived per-call = total/K. Warm up 5 timed units. Freeze K in the new plan lock. Inputs and tokenizer work are unchanged.

**Technical justification.** 50 ms is far above timer resolution and spans many scheduler quanta, so relative timing error falls without changing the operation. Batching identical calls is safe for stateless tokenizer calls; the same input and the same unit-duration target are used for both packages.

**Statistical justification.** Batching moves variance from fixed overhead into workload time. The batch total is the analysis unit and is analysed at block level (AMD-02); per-call values within a batch are not independent. The C-R1 table implies ~16 independent units for 20% CV, ~9 for 15% and ~4 for 10%; the batch count is set from a pilot.

**Comparability impact.** Encode throughput/latency semantics are unchanged; absolute latency distributions and CVs are not numerically interchangeable with `run_001`. Cross-tokenizer comparison remains valid under the shared unit rule.

**Historical comparability.** `NOT_DIRECTLY_COMPARABLE` for latency/CV; directional only. `run_001` is not re-batched or re-scaled.

**Independent review.** Required — the repetition definition and CV denominator change.

**Acceptance criteria.** AC-01a unit median ≥ 50 ms or COARSE cap; AC-01b K calibrated and frozen; AC-01c totals, K and derived per-call reported; AC-01d no measured unit < 10 ms; AC-01e ≥ 80% of key comparable metrics reach the CV/CI target; AC-01f batching overhead ≤ 5%.

**Implementation/verification.** Preflight 5 calls → K = ceil(50 ms / median), clamp [1, 10000]; freeze K and cap; persist `unit_start_ns`, `unit_end_ns`, `call_count`; audit script recomputes per-call; reviewer checks calibration and frozen values.

---

### 6.2 AMD-02 — Block-level hierarchical statistics

**Original requirement.** `BENCHMARK_PROTOCOL.md` §Statistical treatment and `BENCHMARK_PLAN_LOCK.json#design.statistics` require median/mean/std/MAD, 95% bootstrap CI and CV > 10% → `INCONCLUSIVE_FOR_PERFORMANCE_CLAIM`. `run_001` pooled repetitions across worker processes.

**Observed problem.** Pooled CV is dominated by between-process differences. 10 MB RTF encode: within-block CV 3.76%, between-block means 20.75 s vs 12.73 s (1.63×, η² = 0.970). RTF longform 2.43×. NRTF 10 MB η² = 0.834. More within-process reps cannot remove this.

**Replacement.** Worker process is a random effect: `y_ij = μ + b_i + e_ij`, `b_i ~ N(0, τ²)`, `e_ij ~ N(0, σ²)`. Report τ², σ², ICC = τ²/(τ²+σ²), block means/medians, within-block CV and between-block ratio. Primary CI is a block-resampling bootstrap. Apply the 10% rule to the block-level estimate and CI; pooled per-rep CV is diagnostic. Minimum 8 blocks for large cells and 5 for micro/meso.

**Technical justification.** A process carries allocator, migration, cache and frequency history. Repetitions within a process are pseudoreplicates for the between-process question.

**Statistical justification.** Effective sample size is the number of blocks, not repetitions. Block bootstrap preserves within-process correlation. ICC tells whether more reps or more blocks are needed; the C-R1 η² values show the old design understated uncertainty.

**Comparability impact.** Metric definitions unchanged; the model is stricter and shared. `run_001` pooled CVs are not numerically comparable to `run_002` block-level CVs.

**Historical comparability.** `NOT_DIRECTLY_COMPARABLE` for CV/CI. A post-hoc hierarchical re-analysis of `run_001` would be exploratory and cannot change the verdict.

**Independent review.** Required — the model and minimum-block rule drive acceptance.

**Acceptance criteria.** AC-02a model/bootstrap/seed preregistered; AC-02b block minimum or `UNDERPOWERED` label; AC-02c τ²/σ²/ICC per cell; AC-02d block bootstrap primary; AC-02e 10% rule at block level; AC-02f no pooling across versions.

**Implementation/verification.** Persist `block_id`; implement variance components and block bootstrap with frozen seed; validate on synthetic data with known τ²/σ²; reviewer recomputes one cell.

---

### 6.3 AMD-03 — Warm-process state and bounded call count

**Original requirement.** `BENCHMARK_PROTOCOL.md` §Execution modes and `BENCHMARK_PLAN_LOCK.json#design.execution_modes.warm`: 5 discarded warmups, then 10–30 measured reps in one process; state not bounded.

**Observed problem.** 10 MB RTF warm block means 20.75 s and 12.73 s versus cold fresh-process first encode 9.46 s (CV 7.6%). Longform 0.64/1.56 s versus cold 0.62 s. Within-block CV is low, so the effect is process-state dependent.

**Replacement.** Two modes: `STEADY_STATE_WARM` (5 warmup units, ≤ R_max measured units, reference-call probe every n units, drift slope and `STATE_DRIFT` flag) and `FRESH_PROCESS_WARM` (fresh process per measured unit, import/load separately measured). Use fresh-process for large cells and drift-flagged cells. Report both where feasible; never mix.

**Technical justification.** Separates steady-state throughput from process degradation. A reference call detects allocator/cache/thermal drift without relying on the tokenizer under test.

**Statistical justification.** The probe is a time-varying covariate and a formal drift test. If drift is significant, the steady-state estimate is biased and the fresh-process estimate is valid. Mode is a fixed factor.

**Comparability impact.** `run_001` warm figures are not comparable. Within `run_002`, both tokenizers use the same modes and probe schedule; decode/e2e remain tokenizer-native.

**Historical comparability.** `NOT_COMPARABLE` with `run_001` warm results; cold first-call data only directionally comparable.

**Independent review.** Required — mode choice and drift threshold change the reported number.

**Acceptance criteria.** AC-03a modes defined; AC-03b warmup/R_max/n/threshold frozen; AC-03c drift slope and flag; AC-03d both modes where feasible; AC-03e no mixing; AC-03f drift → steady-state invalid.

**Implementation/verification.** Add mode and probe; freeze parameters; pilot one large cell; analysis applies drift rule; reviewer checks pilot and mode log.

---

### 6.4 AMD-04 — Environment eligibility gate

**Original requirement.** `BENCHMARK_PROTOCOL.md` §Fairness rules / Environment capture; `BENCHMARK_PROTOCOL_LOCK.json#run_window_controls`: same machine/power/priority, no heavy jobs, 60 s idle observation, close unrelated apps, proceed only if stable. `run_001` recorded 60 s and Balanced but set no ceiling.

**Observed problem.** Idle mean 23.004% (min 16.234%, max 35.609%, p95 28.829%) on 12 logical CPUs, about 2.76 CPUs busy. Balanced plan. Agent overlap 88.95 s of 800.8 s. Large RTF instability continued after the activity window, so background load is the persistent confounder.

**Replacement.** Hard pre-launch gate: 120 s idle mean ≤ 5.0%, p95 ≤ 8.0%, max ≤ 10.0%; High Performance or fixed-frequency plan, AC, no sleep; AV/sync/browser/agent excluded or suspended; process-list snapshot; per-minute CPU during run. If the harness shares the host, require a quiet window and audit. Gate failure → do not launch, or `DESCRIPTIVE_ONLY` with no performance claim.

**Technical justification.** 23% of 12 logical CPUs is ~2.8 CPUs of competing work plus frequency scaling. Both inject single-thread variance.

**Statistical justification.** Environment is a blocking factor; reducing a persistent 20–30% load reduces τ². The gate is applied before randomisation.

**Comparability impact.** Absolute values are not numerically comparable to `run_001`'s busy Balanced host. Within-run cross-tokenizer comparison remains valid. Cross-host absolute comparison is prohibited unless host class and frequency policy match.

**Historical comparability.** `NOT_DIRECTLY_COMPARABLE` absolute values; `run_001` remains a descriptive run, not upgraded.

**Independent review.** Required — gate values determine whether any absolute claim is allowed.

**Acceptance criteria.** AC-04a signed record; AC-04b 120 s samples within limits; AC-04c power/AC; AC-04d process snapshot; AC-04e during-run CPU ≤ 10% mean excluding benchmark; AC-04f no agent/AV/sync activity; AC-04g failure handling.

**Implementation/verification.** Preflight script; hash the record into the plan lock; during-run sampler; post-run audit; reviewer checks record and audit.

---

### 6.5 AMD-05 — Corpus coverage

**Original requirement.** `BENCHMARK_PROTOCOL.md` §Corpus plan: NL-small (100–1,000 docs), NL-medium (10–100 MB), NL-longform (≥ 100 docs ≥ 10 KB), multilingual (≥ 6 scripts), code/mixed (≥ 1 MB), adversarial synthetic; per-file provenance and a frozen manifest; no online fetch during runs.

**Observed problem.** Approved corpus is 360 synthetic docs / 13,191 chars / LATIN / max 58 chars. NL and independent multilingual coverage are `NOT_AVAILABLE` or derived/authored; the 305-char multilingual sample is not independent and NRTF OOV-drops most of it. No NL claim is supported.

**Replacement.** Add hash-pinned, licence-reviewed corpora per slice: NL-small ≥ 1 MB; NL-medium ≥ 10 MB across ≥ 2 length regimes; NL-longform ≥ 10 MB contiguous; multilingual ≥ 5 languages / ≥ 6 scripts / ≥ 1 MB independent; code/mixed ≥ 1 MB permissive source; adversarial synthetic retained. Freeze `CORPUS_MANIFEST v2` with per-file and aggregate hashes. No substitution or download during C-R2.

**Technical justification.** Synthetic LATIN 58-char docs do not exercise realistic character, whitespace, Unicode, script or length effects. Tokenizer cost is content-dependent.

**Statistical justification.** Corpus is a fixed factor and stratification variable; new corpus versions are not poolable with `run_001`. Coverage gates prevent narrow-corpus generalisation.

**Comparability impact.** New corpora break per-workload comparison with `run_001`; within-run cross-tokenizer comparison remains valid on identical frozen inputs.

**Historical comparability.** `NOT_COMPARABLE` for NL/multilingual claims; `run_001` declarations preserved verbatim.

**Independent review.** Required — licence, provenance and representativeness are judgements.

**Acceptance criteria.** AC-05a provenance fields; AC-05b licence allowlist; AC-05c manifest verifies 100% with aggregate hash; AC-05d NL claims only from independent NL slices; AC-05e multilingual coverage; AC-05f no online fetch; AC-05g minimum sizes or `NOT_AVAILABLE`.

**Implementation/verification.** Licence register → authorized staging → manifest v2 → pre/post hash verification → reviewer checks.

See `CORPUS_REQUIREMENTS.md` for the full slice and provenance specification.

---

### 6.6 AMD-06 — Tokenizer-isolated instrumentation (secondary)

**Original requirement.** `BENCHMARK_PROTOCOL.md` §Metrics and `BENCHMARK_PROTOCOL_LOCK.json#cpu_sampling.tokenizer_isolated_cpu`: process CPU/RSS, with tokenizer-isolated CPU only if a validated per-call method exists; otherwise `NOT_AVAILABLE`; never present process RSS as tokenizer-isolated.

**Observed problem.** `psutil` unavailable; Windows `GetProcessTimes` fallback used. Tokenizer-isolated CPU/memory `NOT_AVAILABLE`.

**Replacement.** Secondary layer: `process_time_ns()` deltas (`tokenizer_attributed_cpu_single_thread`), `tracemalloc` peak (`python_allocation_peak_bytes`), RSS delta (`rss_delta_bytes`). Validate no-op overhead, linearity and repeatability. Keep process-wide CPU/RSS primary. If validation fails or overhead > 5%, `NOT_AVAILABLE` and excluded from acceptance.

**Technical justification.** `process_time` includes interpreter/allocator work; `tracemalloc` misses native buffers; RSS delta includes allocator retention. These are attributed secondary signals, not isolated ground truth.

**Statistical justification.** Admissible only if measurement error is small relative to the effect; secondary values are excluded from the primary acceptance test.

**Comparability impact.** Not cross-tokenizer comparable unless the same validated method and call boundaries are used; never a substitute for encode throughput.

**Historical comparability.** `run_001` has no such values; the layer cannot backfill history.

**Independent review.** Required — validation thresholds and labels are methodological.

**Acceptance criteria.** AC-06a validation report; AC-06b overhead ≤ 5%; AC-06c labels and boundaries; AC-06d primary retained; AC-06e failure → `NOT_AVAILABLE`; AC-06f no RSS-as-tokenizer.

**Implementation/verification.** Instrumentation module with explicit boundaries; no-op and linearity checks; 20-repeat CV; feature flag; reviewer checks report and labels.

See `INSTRUMENTATION_VALIDATION_SPEC.md`.

---

### 6.7 AMD-07 — Uncertainty target, multiplicity and winner policy (F + H)

**Original requirement.** `BENCHMARK_PROTOCOL.md` §Statistical treatment / Prohibitions; `BENCHMARK_PROTOCOL_LOCK.json#tokens_per_sec_comparison_rule`; `BENCHMARK_PLAN_LOCK.json#design.comparability` and `#design.winner_policy`: no winner without a preregistered threshold and effect size/CI support; CV > 10% inconclusive; tokens/sec, decode and e2e are tokenizer-native.

**Observed problem.** No numeric winner threshold or multiplicity policy was preregistered; all 108 warm metrics were inconclusive; the comparability partition was not enforced by a formal decision rule.

**Replacement.** Preregister: (1) block-level 95% CI half-width ≤ 10% of the block median, with block-level CV ≤ 10% secondary; (2) minimum meaningful effect 10%; (3) Holm–Bonferroni across the directly comparable family at α = 0.05; (4) winner only if the ratio CI excludes 1.0, the point estimate ≥ MME, the result is consistent in ≥ 2 independent schedules/runs, and all environment/corpus/provenance gates pass; otherwise `NOT_DECLARED`; (5) tokens/sec, decode and e2e are tokenizer-native only and never ranked. This hardens, and does not relax, the original partition.

**Technical justification.** Separates detectability from practical significance; multiplicity prevents a lucky cell winner; replication guards against schedule artefacts; the comparability guard prevents output-work differences from being misread as speed.

**Statistical justification.** The 10% CI target and α = 0.05 power a 10% difference only when the block CI is tight; underpowered cells are labelled, not declared tied. Holm controls family-wise error. Default `NOT_DECLARED` is honest.

**Comparability impact.** Only directly comparable encode metrics and cold import/load are eligible for a winner. Decode/e2e/tokens-per-second never rank. All tables carry labels. Area H is therefore resolved by preservation plus an explicit decision rule.

**Historical comparability.** `run_001` `NOT_DECLARED` status is preserved and cannot be changed retroactively.

**Independent review.** Required — target, MME, α and replication rule determine whether a winner can be declared.

**Acceptance criteria.** AC-07a target; AC-07b Holm; AC-07c MME; AC-07d winner rule; AC-07e default `NOT_DECLARED`; AC-07f labels; AC-07g no tokens/sec ranking.

**Implementation/verification.** Statistical analysis plan; freeze in plan lock; decision table with unit tests; machine-readable decision; reviewer recomputes one Holm family.

See `STATISTICAL_DESIGN.md` §4–6 and `HISTORICAL_COMPARABILITY_ASSESSMENT.md`.

---

### 6.8 AMD-08 — Cold-cache semantics

**Original requirement.** `BENCHMARK_PROTOCOL.md` §Execution modes and `BENCHMARK_PLAN_LOCK.json#design.execution_modes.cache_policy`: cold = fresh process, OS page/file cache not cleared, documented as not cold disk.

**Observed problem.** "Cold" can be misread as cold-disk; no cache clear or reboot was performed.

**Replacement.** Keep fresh-process cold, label it `COLD_FRESH_PROCESS`, state that page cache may be warm. If a true cold-disk estimand is required, define a separate `COLD_DISK` mode with a preregistered administrative procedure and separate analysis; never mix.

**Technical justification.** Fresh-process cold removes interpreter/import state, not OS page cache; an explicit label prevents interpretation error.

**Statistical justification.** Each cold rep is a process/block; between-process variance applies; separate labels prevent pooling.

**Comparability impact.** Semantics preserved; label clarified. `COLD_DISK` is a different estimand.

**Historical comparability.** Documentation-only relabel of `run_001`; no data, hash or verdict change.

**Independent review.** Not required (clarification); reviewer may confirm wording.

**Acceptance criteria.** AC-08a label + caveat; AC-08b no cold-disk claim; AC-08c no cold-disk claim from fresh-process data; AC-08d separate `COLD_DISK` procedure.

**Implementation/verification.** Update label; add caveat; validator rejects an unsupported cold-disk claim; reviewer confirms.

---

### 6.9 AMD-09 — Versioned rerun, no overwrite

**Original requirement.** `BENCHMARK_PROTOCOL_LOCK.json#run_window_controls.environment_interruption_handling` and `BENCHMARK_PROTOCOL.md` §Required evidence outputs: new versioned run, retain raw, no splice, no overwrite.

**Observed problem.** The policy exists but must be explicit so a rerun cannot be spliced into `workstream_c/`.

**Replacement.** Any rerun is `run_002` in a new directory; `run_001` stays byte-identical; record lineage (amendment, plan lock, corpus manifest, tool manifest); self-excluding SHA-256 manifest.

**Technical justification.** Immutable versioned runs are auditable and reproducible.

**Statistical justification.** Prevents accidental pooling with `run_001`.

**Comparability impact.** Preserves history; `run_002` is a new protocol version, not a repair.

**Historical comparability.** `run_001` unchanged and authoritative.

**Independent review.** Not required — procedural.

**Acceptance criteria.** AC-09a new directory; AC-09b `run_001` hashes unchanged; AC-09c lineage; AC-09d manifest.

**Implementation/verification.** New directory + lineage template; pre/post `run_001` 830/830 check; self-excluding manifest; reviewer verifies.

---

### 6.10 AMD-10 — Tool-hash re-freeze and two-sided gate

**Original requirement.** `BENCHMARK_PROTOCOL.md` §Preconditions; `BENCHMARK_PROTOCOL_LOCK.json` run-window controls; `BENCHMARK_PLAN_LOCK.json#tool_hashes`: frozen inputs hash-verified before the run; tools and plan locked; no package/source change during the run.

**Observed problem.** C-R1-PF-01: declared `run_benchmarks.py` = `3997b139…8f9ba1`; preserved executed file = `c98886fc…c29bfacd`. Plan lock frozen 05:33:29; file mtime 05:33:39. The executed file matches the frozen C manifest and all 256 raw artifacts, so `run_001` remains interpretable, but the lock does not exactly hash the executed orchestrator.

**Replacement.** After the final edit, generate `TOOL_MANIFEST` (path, size, mtime, SHA-256) and embed its aggregate hash in the new plan lock. Verify immediately before launch and again after the run. Mismatch = hard STOP before launch or `INVALID` after. Preserve exact executed copies. Never edit after freeze.

**Technical justification.** A hash is exact byte identity; a two-sided gate closes the edit window; preserved copies make provenance recoverable.

**Statistical justification.** None; provenance integrity only.

**Comparability impact.** No metric-semantic effect; stronger `run_002` chain; `run_001` not reclassified.

**Historical comparability.** C-R1-PF-01 recorded as non-blocking; no retroactive invalidation.

**Independent review.** Not required, though a provenance reviewer should confirm the gate.

**Acceptance criteria.** AC-10a tool manifest; AC-10b pre-launch pass; AC-10c post-run pass; AC-10d mismatch handling; AC-10e preserved copies; AC-10f plan lock embeds aggregate hash.

**Implementation/verification.** Freeze → manifest → embed hash → pre-launch gate → post-run gate → preserve copies and log both gates. See `TOOL_PROVENANCE_LOCK_SPEC.md`.

---

## 7. What is deliberately not changed

- `run_001` raw evidence, manifests, hashes and `WORKSTREAM_C_INCONCLUSIVE` remain unchanged.
- The original comparability partition is preserved, not relaxed: encode chars/bytes/docs per second, per-doc latency, cold import and snapshot load are directly comparable; decode, end-to-end latency and tokens/sec are tokenizer-native only.
- The package is not rebuilt or replaced; no source changes.
- No winner is declared.
- No Workstream D/E, Goose training or inference, Git operation or publication is authorized.

---

## 8. Implementation sequencing (for a future authorized run)

1. Approve the ten amendments and resolve OD-01…OD-08.
2. Complete the corpus licence register and stage the approved corpora (`AMD-05`).
3. Build `CORPUS_MANIFEST v2` and verify every hash.
4. Write the measurement, analysis and provenance tools; freeze K, blocks, drift thresholds and the winner rule.
5. Generate `TOOL_MANIFEST.sha256`; embed its aggregate hash in the new plan lock.
6. Run the environment preflight and sign `ENVIRONMENT_ACCEPTANCE_RECORD` (`AMD-04`).
7. Run the pre-launch hash gate; any mismatch is a STOP.
8. Execute `run_002` only after separate explicit authorization; no benchmark is authorized by C-R2.
9. Run the post-run hash gate; any mismatch marks the run `INVALID`.
10. Analyse under `STATISTICAL_DESIGN.md`; default to `NOT_DECLARED`.
11. Preserve `run_001` and produce a self-excluding `run_002` manifest.
12. Submit for independent review.

---

## 9. Readiness and blockers

- **Review readiness**: `READY`. The package specifies all ten amendments and all eight mandatory areas, with acceptance criteria and verification procedures.
- **Execution readiness**: `BLOCKED`. `BLK-01` (NL corpora), `BLK-02` (independent multilingual corpus), `BLK-03` (quiet-window gate), `BLK-05` (no run_002 authorization) and `BLK-06` (no independent review) are open.
- **Non-blocking**: `BLK-04` (secondary instrumentation not validated) and `BLK-07` (new tool manifest not yet generated).

The machine-readable register is `OPEN_DECISIONS_AND_BLOCKERS.json`; the verdict is `C_R2_READINESS_VERDICT.json`.

---

## 10. Verdict

**`C_R2_AMENDMENT_READY_FOR_INDEPENDENT_REVIEW`**

This verdict means the amendment package is complete enough for a fresh read-only independent review. It does **not** approve the amendments, authorize execution or declare a winner. The original `WORKSTREAM_C_INCONCLUSIVE` verdict and the `NOT_DECLARED` winner status remain authoritative.

**Stop condition**: stop after the C-R2 amendment package. Do not execute a benchmark.
