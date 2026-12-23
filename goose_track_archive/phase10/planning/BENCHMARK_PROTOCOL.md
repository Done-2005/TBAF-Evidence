# Workstream C — Reproducible Performance Benchmarking Protocol

## Purpose
Design a fair, reproducible benchmark comparing RTF and NRTF tokenizers without declaring a winner before sufficient evidence exists.

## Preconditions (hard gates)
- Workstream A complete for both packages (hashes, versions, module paths, clean env).
- Workstream B completed or at minimum contract/semantic adapter defined.
- Benchmark corpus manifest and SHA-256 hashes frozen before first benchmark run.
- Machine/environment inventory captured.
- Separate explicit execution authorization.

## Fairness rules

- Identical input workloads for both tokenizers.
- Same machine, same power mode, same process priority class (recorded), no concurrent heavy jobs.
- Separate clean venv/process per tokenizer; no cross-import.
- Fixed randomization seed for corpus ordering; both tokenizers see same order.
- Warm and cold measurements separated.
- Equal repetition counts and identical timeout policy.
- Report per-tokenizer results independently; comparative table includes comparability caveats.

## Corpus plan

| Corpus slice | Source policy | Size target | Purpose |
|---|---|---|---|
| NL-small | Independently sourced natural-language text (public/license-compatible), fixed snapshot | 100-1,000 docs | latency/throughput stability |
| NL-medium | Same provenance class | 10MB-100MB total | scaling/throughput |
| NL-longform | Long documents | >=100 docs, >=10KB each | long-input behavior |
| Multilingual | Fixed multilingual sample set | >=6 scripts | Unicode handling cost |
| Code/mixed | Fixed code+NL mix | >=1MB | structural stress |
| Adversarial-boundary | Synthetic but fixed/hashes | small | robustness/tail latency |

**Corpus provenance requirements**:
- Each source file has path, origin URL/dataset name/version/license, acquisition date, SHA-256.
- A `CORPUS_MANIFEST.json` lists all files, byte/char counts, and aggregate SHA-256 manifest hash.
- No mutable online fetch during benchmark runs.

## Measurement design

### Execution modes
- **Cold**: fresh process per run (or fixed N iterations inside fresh process) after cache-clear policy documented; includes import/load overhead separately measured.
- **Warm**: same process after warmup iterations discarded (warmup count preregistered).

### Repetitions
- Minimum 30 measured repetitions per cell after warmup for micro/meso cases.
- Minimum 10 repetitions for large-corpus cold process runs.
- Warmup: 5 iterations (discarded) unless tooling requires different value; record actual.
- Fixed run order: interleaved A/B/AB/BA or randomized blocked schedule to control drift; schedule preregistered.

### Metrics
- Throughput: bytes/sec, chars/sec, tokens/sec (tokens only with contract caveat), docs/sec.
- Latency: per-doc and per-batch p50/p95/p99/mean/std/min/max.
- CPU: process CPU time/user/system; CPU utilization sampled (method recorded). Tokenizer-isolated CPU only if measurable; else `NOT_AVAILABLE`.
- Memory: peak RSS (process-wide, labeled), tokenizer-isolated memory (`tracemalloc`/allocation hooks where possible) labeled separately. Do not present process RSS as tokenizer-isolated memory.
- Errors/timeouts: count and category.

### Statistical treatment
- Report median, mean, std, MAD/robust stats, 95% bootstrap CI for key metrics.
- Outlier policy: no removal by default; report with and without IQR/Tukey outliers as sensitivity only.
- No winner claim unless preregistered acceptance threshold met and effect size/confidence intervals support it.
- If variance is high (CV threshold preregistered, default >10% for key metric), mark result `INCONCLUSIVE_FOR_PERFORMANCE_CLAIM`.

## Environment capture

- OS name/version/build, CPU model/cores, RAM, disk type, Python version, power plan.
- `pip freeze` for each venv, package hashes, module paths.
- Process affinity/priority, background load check.
- Time source and timer resolution.

## Required evidence outputs (when executed)
- `evidence/phase10/workstream_c/CORPUS_MANIFEST.json`
- `evidence/phase10/workstream_c/CORPUS_MANIFEST.sha256`
- `evidence/phase10/workstream_c/ENVIRONMENT_LOCK.json`
- `evidence/phase10/workstream_c/BENCHMARK_PLAN_LOCK.json`
- `evidence/phase10/workstream_c/raw/<tokenizer>/<run>.json`
- `evidence/phase10/workstream_c/AGGREGATE_RESULTS.csv`
- `evidence/phase10/workstream_c/STATISTICAL_SUMMARY.json`
- `evidence/phase10/workstream_c/BENCHMARK_LIMITATIONS.md`
- `evidence/phase10/workstream_c/WORKSTREAM_C_SUMMARY.md`

## Prohibitions
- No synthetic-only scaling claim presented as natural-language performance.
- No winner claim before sufficient evidence.
- No benchmark execution in this planning stage.
