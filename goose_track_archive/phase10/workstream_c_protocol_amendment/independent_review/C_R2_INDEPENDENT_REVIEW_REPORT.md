# C-R2 Independent Review Report

- **Review ID**: `C-R2-IR-01`
- **Review type**: Independent, read-only technical and statistical review
- **Reviewed package**: `evidence/phase10/workstream_c_protocol_amendment/`
- **Reviewed verdict**: `C_R2_AMENDMENT_READY_FOR_INDEPENDENT_REVIEW`
- **Review verdict**: `C_R2_REVISION_REQUIRED`
- **Run_001 status preserved**: `WORKSTREAM_C_INCONCLUSIVE`
- **Winner status preserved**: `NOT_DECLARED`
- **Execution authorized**: **NO**

---

## 1. Mission and independence

This review independently assesses whether the C-R2 benchmark protocol amendment is technically sound, statistically defensible, sufficiently specified, and suitable for eventual pre-launch locking. It is not an implementation action and does not authorize execution.

The review was performed from the controlling primary sources, not from the author's summary:

- the original `BENCHMARK_PROTOCOL.md` and the locked `BENCHMARK_PROTOCOL_LOCK.json` / `BENCHMARK_PLAN_LOCK.json`;
- the C-R2 package: proposal, statistical design, environment, corpus, instrumentation and tool-provenance specifications, amendment dispositions, traceability matrix, open decisions and readiness verdict;
- the C-R1 remediation evidence: variance decomposition, CV-failure analysis, contamination analysis, amendment register and input verification.

The package author's readiness verdict was not treated as evidence of acceptance. It was checked and, where necessary, contradicted.

### 1.1 Verified facts, interpretations and open questions

The review distinguishes three categories:

- **Verified facts**: hash counts, manifest integrity, recorded run_001 numbers and preserved statuses, each independently recomputed or read from the controlling artifact.
- **Reviewer interpretations**: whether a specification is enforceable, whether a rule is a relaxation, and whether an estimand is identifiable. These are reasoned judgements and are labelled as such.
- **Open questions**: items the package leaves undefined (the cross-tokenizer ratio estimand, the winner replication unit, the primary warm mode and the block budget).

---

## 2. Manifest and historical preservation verification

Every manifest was verified independently by recomputing SHA-256 for each entry. No reviewed or historical file was modified.

| Evidence set | Manifest | Entries | OK | Missing | Mismatch |
|---|---|---:|---:|---:|---:|
| C-R2 amendment package | `SHA256SUMS.txt` | 12 | 12 | 0 | 0 |
| Workstream C | `SHA256SUMS.txt` | 830 | 830 | 0 | 0 |
| Workstream A | `WORKSTREAM_A_MANIFEST.sha256` | 11 | 11 | 0 | 0 |
| Workstream B | `WORKSTREAM_B_MANIFEST.sha256` | 326 | 326 | 0 | 0 |
| Pre-execution locks | `PRE_EXECUTION_LOCKS_MANIFEST.sha256` | 6 | 6 | 0 | 0 |
| Planning independent review | `PHASE10_PLANNING_INDEPENDENT_REVIEW_MANIFEST.sha256` | 5 | 5 | 0 | 0 |
| C-R1 review | `SHA256SUMS.txt` | 12 | 12 | 0 | 0 |

The C-R2 manifest SHA-256 is `a7930a0ac4a29ccd5011bfee28e363e82bc29ebcecffda291ad6d919ce63b7b1` and is self-excluding. All required historical counts are intact.

Preservation checks:

- `WORKSTREAM_C_INCONCLUSIVE` remains authoritative.
- No performance winner has been declared; the default is `NOT_DECLARED`.
- `run_001` has not been replaced, re-batched, re-scaled or retrospectively reinterpreted.
- `C-R1-PF-01` is correctly described and prospectively addressed by AMD-10.

---

## 3. Amendment-by-amendment verdict

Verdict vocabulary: `ACCEPT`, `ACCEPT_WITH_CONDITIONS`, `REJECT`, `INSUFFICIENT_EVIDENCE`.

| Amendment | Area | Author disposition | Reviewer verdict | Principal basis |
|---|---|---|---|---|
| AMD-01 | Measurement granularity | ACCEPT | **ACCEPT_WITH_CONDITIONS** | Batching is sound; AC-01e relaxes the per-metric CV gate; no minimum unit count; B not pilot-derived (F-02, F-03, F-15) |
| AMD-02 | Between-process variance | ACCEPT | **ACCEPT_WITH_CONDITIONS** | Correct hierarchical model; ratio estimand, pairing and power not specified (F-04, F-05, F-06, F-07, F-15) |
| AMD-03 | Warm-state policy | ACCEPT_WITH_CONDITIONS | **ACCEPT_WITH_CONDITIONS** | Two-mode design and drift probe sound; conditions unenumerated; drift threshold and primary mode unfrozen (F-01, F-06) |
| AMD-04 | Environment gate | ACCEPT_WITH_CONDITIONS | **ACCEPT_WITH_CONDITIONS** | Gate is objective and strong; High Performance is not fixed frequency; during-run ceiling looser; activity detection vague (F-01, F-08, F-09, F-10) |
| AMD-05 | Corpus coverage | ACCEPT_WITH_CONDITIONS | **ACCEPT_WITH_CONDITIONS** | Provenance/licence/hash regime strong; conditions unenumerated; longform predicate inconsistent; traceability gap (F-01, F-07, F-13) |
| AMD-06 | Instrumentation | ACCEPT_WITH_CONDITIONS | **ACCEPT_WITH_CONDITIONS** | Primary/secondary hierarchy correct; 5% interleaving allowance can contaminate primary timing (F-01, F-11) |
| AMD-07 | Winner policy | ACCEPT | **ACCEPT_WITH_CONDITIONS** | Right ingredients; ratio CI, pairing, replication unit and per-metric gate inconsistent (F-02, F-04, F-05) |
| AMD-08 | Cold-cache semantics | ACCEPT | **ACCEPT** | Correct, low-risk clarification; no defect found |
| AMD-09 | Versioned rerun | ACCEPT | **ACCEPT** | New directory, no-overwrite, lineage and manifest are correct |
| AMD-10 | Tool-hash freeze | ACCEPT | **ACCEPT_WITH_CONDITIONS** | Correct prospective closure of C-R1-PF-01; analysis-script window not covered (F-12) |

Summary: **2 ACCEPT, 8 ACCEPT_WITH_CONDITIONS, 0 REJECT, 0 INSUFFICIENT_EVIDENCE.**

`ACCEPT_WITH_CONDITIONS` means the direction is accepted but the amendment is not lock-ready until the named conditions are encoded and frozen. It does not authorize execution.

The four author `ACCEPT_WITH_CONDITIONS` entries (AMD-03, AMD-04, AMD-05, AMD-06) do not contain an explicit, structured `conditions` array. Their condition-like text is embedded in `risk` and `implementation_and_verification`, and risk is not a normative condition. This is MAJOR finding F-01.

---

## 4. Deep technical review

### 4.1 Statistical validity

**Measurement units and batching (AMD-01).** A timed unit of K identical calls with a 50 ms target is technically sound. It reduces the relative weight of fixed dispatch and timer overhead while preserving the tokenizer work and the identical input. Preflight-only calibration of K, the COARSE label and the 10 ms hard floor are appropriate safeguards. However, AC-01e introduces an 80% aggregate pass that relaxes the original per-metric 10% CV rule, and the amendment removes the old 30/10 repetition floor without adding a minimum measured-unit count (F-02, F-03).

**Process-level replication (AMD-02).** The design genuinely addresses between-process variance rather than merely increasing within-process repetitions. The block is one independent worker process, `b_i` is a random effect, and the block bootstrap resamples blocks. The design explicitly states that more repetitions inside one process cannot reduce `tau²`. This is a direct and correct response to the C-R1 evidence (108/108 warm and 52/64 cold CV failures; eta-squared up to 0.9696; between-block ratios 1.63x and 2.43x).

The block floors of 5 (micro/meso) and 8 (large) are heuristics, not a power calculation. With 5-8 blocks, `tau²` and the bootstrap interval are unstable. The floors should be absolute minima, with B derived from a preflight pilot (F-15).

**Confidence intervals and minimum observations.** The block-resampling bootstrap with 10,000 resamples, seed `20261205` and a 95% percentile interval is correct for the one-sample per-tokenizer model. But the design never specifies the cross-tokenizer ratio CI, and it never states a minimum number of measured timed units per block. A single long unit per block could satisfy the 50 ms target while leaving `sigma²` unidentifiable (F-03, F-04).

**Variability thresholds.** Moving the 10% CV rule to the block-level estimate is the central statistical repair and is correct. AC-01e is inconsistent with it: up to 20% of key directly comparable metrics could fail the uncertainty target while the run still passes. The per-metric gate in `STATISTICAL_DESIGN.md` section 5.1 is correct; AC-01e is the artifact to remove (F-02).

**Outlier handling.** No default removal; primary aggregates on all valid units; Tukey-fence view secondary only; invalid units retained and flagged; missing cells `NOT_AVAILABLE`, not imputed. This is conservative and correct.

**Warm-state policy and cold design.** Separating `STEADY_STATE_WARM` from `FRESH_PROCESS_WARM` is the right response to the state-dependent block differences. The fixed reference-call probe is sound because it does not depend on the tokenizer under test. Mode as a fixed factor and the no-mixing rule are correct. The numeric drift threshold, `R_max`, probe interval and primary mode are not frozen, and OD-05 is misclassified as non-blocking (F-06). The cold design is correct: `COLD_FRESH_PROCESS` is not misrepresented as cold disk, and `COLD_DISK` is separated (AMD-08 accepted).

**Winner policy.** The uncertainty target, 10% minimum meaningful effect, Holm control and default `NOT_DECLARED` are the right ingredients. The policy is not executable because the cross-tokenizer ratio estimand and block pairing are undefined, and the replication unit ("at least 2 independent schedules/runs") is ambiguous when only run_002 is authorized (F-04, F-05).

**Between-process variance conclusion:** the design genuinely addresses the observed between-process variance, conditionally. It is a real repair of run_001's pseudoreplication, but it needs a minimum unit count and a pilot-derived block budget to be informative at the declared cap.

### 4.2 Environment control

The hard pre-launch gate is a substantial improvement over run_001's 23.004% idle baseline, Balanced power plan and 88.95 s of agent overlap. The 120 s observation and the 5%/8%/10% idle limits are objective and measurable, and the failure handling is honest. Three enforceability gaps remain:

- **High Performance is accepted as a fixed-frequency plan (F-08).** It is a power policy, not a clock guarantee; it does not necessarily pin frequency, disable turbo or prevent thermal throttling. The record schema has no effective-clock, turbo-state or throttle field. A High Performance plan alone must not yield a PASS.
- **The during-run ceiling is looser than the pre-launch gate (F-09).** Pre-launch mean is <= 5.0%, but during-run mean is <= 10% excluding benchmark processes. A host can nearly double its background load and still pass.
- **Harness/AV/sync detection has no measurable threshold (F-10).** The gate requires an "audit" but defines no detection method, threshold or recomputable binary result.

Interruption invalidation is adequate: affected cells are `INVALID_INTERRUPTED`, raw is retained, nothing is spliced, and reruns are versioned.

### 4.3 Corpus validity

The corpus requirements correctly close the C-R1 gap. The provenance schema is comprehensive, the licence allowlist and approval/prohibition classes are explicit, the manifest requires per-file SHA-256 and an aggregate hash frozen in the plan lock, and substitution is prohibited. The synthetic corpus is retained only as a separately labelled `SYNTHETIC_CONTROL` class and can never support an NL or multilingual claim. No corpus was downloaded during C-R2.

One specification defect: `NL_LONGFORM_V2` requires ">= 10 MB contiguous" and ">= 100 docs >= 10 KB each", which is not a coherent joint predicate (100 x 10 KB is about 1 MB). This is MINOR finding F-13. The traceability matrix also fails to preserve the original same-input and fixed-corpus-order requirements explicitly (part of F-07).

The absence of NL and multilingual corpora (BLK-01, BLK-02) blocks execution and claim scope, not amendment acceptance. A technically acceptable amendment is not permission to execute it.

### 4.4 Instrumentation

The primary/secondary hierarchy is conceptually correct and appropriately conservative. Primary metrics are wall time/throughput/latency, process-wide CPU and process peak RSS. Secondary metrics are attributed, not isolated: `process_time` includes interpreter/allocator work, `tracemalloc` is Python-only, and RSS delta is not tokenizer-isolated. Secondary metrics are excluded from acceptance and the winner family. run_001 remains `NOT_AVAILABLE` for tokenizer-isolated CPU/memory.

The implementation rule is not strict enough: it permits secondary instrumentation to share the primary timed run subject to a 5% overhead allowance. A 5% overhead on a 50 ms unit is about 2.5 ms, which is not negligible. Secondary instrumentation should run in a separate diagnostic pass or separate process; if interleaving is unavoidable, the tolerance should be <= 1% and demonstrated on the exact cell (F-11).

### 4.5 Tool provenance

AMD-10 is the correct prospective closure of `C-R1-PF-01`. The tool inventory is complete, the re-freeze procedure is explicit, the pre-launch and post-run gates are logged, preserved executed copies are required, and the failure rules are hard STOP before launch and `INVALID_PROVENANCE` after launch. There is no "small edit" exception.

The single material gap: the post-run gate occurs before the statistical analysis runs, so an edit to the analysis script after the post-run gate would not be caught. The analysis script determines the acceptance and winner outcomes and needs at least the same provenance strength as the measurement tools. Add a pre-analysis hash gate or freeze the analysis environment, and preserve the exact executed analysis script with its outputs (F-12).

`C-R1-PF-01` is correctly treated as non-blocking: the plan lock declared `run_benchmarks.py = 3997b139...`, the preserved executed file is `c98886fc...`, and the executed file matches the frozen Workstream C manifest and all raw artifacts. run_001 remains interpretable. No retroactive action is taken.

### 4.6 Historical comparability

Historical preservation is the strongest part of the package. The comparability matrix correctly declares that no absolute metric is comparable across run_001 and run_002, because the measurement unit, statistical model, warm state, environment, corpus and acceptance rule all change. It correctly distinguishes cross-run directional statements from within-run cross-tokenizer eligibility, and it preserves the original partition: encode metrics and cold import/load are winner-eligible; decode throughput, end-to-end latency and tokens-per-second are tokenizer-native and never ranked.

One MINOR correction: the permitted cold-import ranges (RTF `~130-195 ms`, NRTF `~33-46 ms`) do not contain the preserved observed minima (RTF 122.4 ms, NRTF 29.6 ms). Use exact or containing rounded ranges (F-14).

---

## 5. Findings register summary

Sixteen findings were recorded: **9 MAJOR, 4 MODERATE, 2 MINOR, 1 INFO**. Thirteen require correction before acceptance (the MAJOR and MODERATE findings).

| ID | Severity | Title |
|---|---|---|
| F-01 | MAJOR | Conditional dispositions lack a structured `conditions` field |
| F-02 | MAJOR | AC-01e's 80% aggregate relaxes the per-metric 10% CV rule |
| F-03 | MAJOR | 30/10 repetition minimum removed with no replacement unit floor |
| F-04 | MAJOR | Cross-tokenizer ratio estimand, CI and block pairing unspecified |
| F-05 | MAJOR | Winner replication unit ambiguous; run_002 alone may be unexecutable |
| F-06 | MAJOR | OD-05 and OD-08 wrongly non-blocking for plan-lock readiness |
| F-07 | MAJOR | Traceability matrix overclaims full original-protocol coverage |
| F-08 | MAJOR | High Performance accepted as fixed-frequency without frequency telemetry |
| F-15 | MAJOR | Block floors not derived from a pilot variance decomposition |
| F-09 | MODERATE | During-run CPU ceiling looser than the pre-launch gate |
| F-10 | MODERATE | Harness/AV/sync detection has no measurable threshold |
| F-11 | MODERATE | Secondary instrumentation may contaminate primary timing; 5% too loose |
| F-12 | MODERATE | Provenance gate does not cover the analysis script after the run |
| F-13 | MINOR | NL-longform size and document regime inconsistent |
| F-14 | MINOR | Permitted historical cold-import ranges slightly imprecise |
| F-16 | INFO | C-R1 register within-block CV values differ from the analysis file |

Full evidence, rationale, required action and verification-of-correction are in `FINDINGS_REGISTER.json`. Per-amendment conditions are in `AMENDMENT_BY_AMENDMENT_VERDICT.json`.

---

## 6. Blocker disposition

| Blocker | Classification | Amendment-acceptance blocker | Execution blocker |
|---|---|---|---|
| BLK-01 NL corpora unavailable | Execution readiness | No | Yes |
| BLK-02 Multilingual corpus unavailable | Execution readiness | No | Yes |
| BLK-03 Quiet-window gate not demonstrated | Execution readiness | No | Yes |
| BLK-04 Instrumentation not validated | Non-blocking | No | No |
| BLK-05 No run_002 authorization | Hard scope boundary | No | Yes |
| BLK-06 Independent review pending | Approval blocker | Yes (now `REVIEW_PERFORMED_REVISION_REQUIRED`) | Yes |
| BLK-07 No new tool manifest / plan lock | Lock readiness | No | Yes |

The distinction matters: BLK-01, BLK-02, BLK-03 and BLK-05 prevent execution but do not by themselves invalidate the amendment specification. The revision-required verdict is driven by the package specification findings, not by the operational blockers.

Two open decisions are misclassified. **OD-05** (primary warm mode) and **OD-08** (block/unit budget and wall-time cap) are marked non-blocking, but they are required plan-lock inputs that determine the reported number and its precision. They must be reclassified as lock-readiness blockers (F-06).

BLK-06 is now satisfied in the sense that an independent review has been performed. Its approval function is not closed: the outcome is `C_R2_REVISION_REQUIRED`, so correction and re-review are required before approval. Details are in `BLOCKER_DISPOSITION.json`.

---

## 7. Final verdict

**`C_R2_REVISION_REQUIRED`**

The C-R2 amendment is directionally correct, statistically better founded than run_001, honest about its limits, and preserves all historical evidence. It is not yet lock-ready. Thirteen findings must be corrected before acceptance, including one relaxation of a locked statistical rule, an unspecified cross-tokenizer estimand, an ambiguous winner replication unit, a missing minimum observation budget, and three environment/instrumentation enforceability gaps.

The package is not rejected. The approach is repairable and two amendments are accepted outright. The mandatory corrections are enumerated in section 8.

### Mandatory corrections before acceptance

1. Add structured, testable `conditions` arrays to AMD-03, AMD-04, AMD-05 and AMD-06.
2. Remove AC-01e as a gate; apply the 10% CV / 10% CI half-width target per key directly comparable metric.
3. Add a minimum measured timed-unit count per block and per cell.
4. Specify the cross-tokenizer ratio estimand, AB/BA pairing and paired block-bootstrap CI.
5. Define the winner replication unit (two schedules within run_002 or a separate authorized run_003).
6. Reclassify and resolve OD-05 and OD-08 as lock-readiness blockers.
7. Correct the traceability matrix and add preservation rows for all unchanged original requirements.
8. Require genuine frequency stability or frequency telemetry, not High Performance alone.
9. Derive B from a preflight variance decomposition; keep 5/8 as absolute minima.
10. Align the during-run CPU ceiling with the pre-launch gate.
11. Define measurable harness/AV/sync detection and thresholds.
12. Require separate-pass secondary instrumentation or a <= 1% exact-cell overhead test.
13. Add a pre-analysis hash gate and preserve the executed analysis script.

### Recommended minor corrections

14. Make the NL-longform predicates consistent (MINOR).
15. Make the permitted cold-import ranges contain the observed values (MINOR).

After correction, the package must be re-manifested, re-verified and re-reviewed. Only then may the phase owner consider approval and a separate execution authorization.

---

## 8. Explicit boundaries observed

This review was read-only plus creation of new review artifacts. It did **not**:

- execute benchmark `run_002` or any smoke test;
- modify the original C-R2 package or any historical evidence;
- change packages, source code or environments;
- download or substitute corpora;
- start Workstream D or E;
- train or run Goose;
- perform Git operations or publish anything.

**This review does not authorize execution, implicitly or otherwise.** `run_001` remains `WORKSTREAM_C_INCONCLUSIVE`; the winner remains `NOT_DECLARED`.

---

## 9. Review artifact manifest

The following artifacts comprise this independent review:

- `C_R2_INDEPENDENT_REVIEW_REPORT.md`
- `AMENDMENT_BY_AMENDMENT_VERDICT.json`
- `STATISTICAL_VALIDITY_ASSESSMENT.json`
- `ENVIRONMENT_CONTROL_ASSESSMENT.json`
- `CORPUS_AND_INSTRUMENTATION_ASSESSMENT.json`
- `TOOL_PROVENANCE_ASSESSMENT.json`
- `HISTORICAL_COMPARABILITY_VERDICT.json`
- `BLOCKER_DISPOSITION.json`
- `FINDINGS_REGISTER.json`
- `INDEPENDENT_REVIEW_VERDICT.json`
- `COMMAND_LOG.json`
- `SHA256SUMS.txt` (self-excluding manifest over the eleven artifacts above)
