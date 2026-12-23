# SUITE2_MEASUREMENT_REMEDIATION_PLAN_V1
Generated: 2026-12-04T08:17:57.431486+05:30
Status: DESIGN_ONLY - no rerun performed

## 1. Source findings
- IR-C2-008 (MEDIUM, CONFIRMED): 9 measured reps; cold-process includes interpreter/import overhead and high variance (NRTF cold [0.0546,0.225,0.0539]s; RTF [0.1579,0.4912,0.1627]s). p99/dispersion precision limited.
- IR-C2-014 (HIGH, BLOCKING for definitive comparative claims): CPU/utilization and tokenizer-isolated RSS unavailable; 9 reps bounded; synthetic/derived repeated corpus scaling tiers.

## 2. Measurements already supported (Cycle 2 evidence)
| Measurement | Status | Evidence | Boundary |
|---|---|---|---|
| Fit time | Supported (bounded) | suite2_*_cycle2.json | warmup 2, reps 9, in-process |
| Encode docs/s, per-doc/per-run p50/p90/p95/p99 | Supported (bounded) | suite2_*_cycle2.json | per-doc n=3240, per-run n=9 |
| Decode docs/s, per-doc/per-run p50/p90/p95/p99 | Supported (bounded) | suite2_*_cycle2.json | per-doc n=3240, per-run n=9 |
| Serialize/deserialize | Supported (bounded) | suite2_*_cycle2.json | warmup/reps as recorded |
| Cold-process subprocess | Supported (bounded, high variance) | suite2_*_cycle2.json | import+fit+encode 20 docs; includes interpreter/import |
| Process-wide Windows memory counters | Supported (process-wide) | PeakWorkingSetSize/WorkingSetSize/Pagefile | Windows counters, process-wide only |
| Throughput arithmetic reconciliation | Supported | recalculates exactly | n_docs/mean(per_run_seconds) |

## 3. Measurements provisional
- Per-run p95/p99 with n=9 runs: mathematically computed but statistically unstable; report as provisional/descriptive.
- Cold-process means: provisional due high variance and import overhead.
- Scaling tiers: provisional; derived by repeating corpus text to target char sizes, synthetic/non-NL, n=5 per tier.

## 4. Measurements unavailable
| Measurement | Status | Reason | Required tooling/action |
|---|---|---|---|
| Tokenizer-isolated RSS | NOT_AVAILABLE | psutil unavailable; no reliable isolated RSS in harness | Approve/install psutil or equivalent; isolate tokenizer allocs in subprocess with baseline subtraction |
| CPU utilization | NOT_AVAILABLE | psutil unavailable; no reliable per-process CPU sampling | Approve/install psutil/Windows perf counters with documented sampling |
| GPU utilization/VRAM | NOT_AVAILABLE | no GPU telemetry in Cycle 2 tokenizer runs | Add GPU telemetry only if GPU used; otherwise N/A |
| Native-kernel microbenchmark | NOT_AVAILABLE | Python call overhead included | Optional; only if required by claim scope |

## 5. Proposed repetition and statistical justification (for future rerun, NOT executed)
- Warmup: >=5 (discard). Measured reps: >=30 for per-run stats; report bootstrap 95% CI for mean/median and percentile CIs or justify alternative.
- Cold-process: >=20 fresh processes, interleaved A/B or randomized order, report min/median/mean/p95/max and discard first-run rationale if any.
- Scaling: use predeclared naturalistic/synthetic tier generation with documented method; n>=20 per tier.
- Report effect sizes and confidence intervals; do not claim "faster" without CI separation and practical relevance.
- Any rerun requires approved tooling, protected-hash pre/post, provenance preflight, and no tokenizer package changes.

## 6. Process isolation requirements
- One tokenizer measurement target per process for cold/isolation-sensitive metrics.
- Record PID, command line, env hash, CPU affinity/governor where possible.
- Close background load; document machine state.
- For tokenizer-isolated RSS: baseline process RSS before load/import/fit/encode, then delta; report both absolute and delta with caveats.

## 7. Memory measurement boundaries
- Process-wide RSS/peak: includes Python/runtime/imports; label as process-wide.
- Tokenizer-isolated: only if measured by baseline subtraction or allocator instrumentation; else NOT_AVAILABLE.
- GPU VRAM: separate scope.
- Never equate process-wide peak RSS to tokenizer memory footprint.

## 8. Necessity for campaign primary objective
- Campaign primary objective is comparative model behavior/learning quality under controlled protocol, not tokenizer microbenchmark championship.
- **Necessary now**: provenance-verified correctness, comparability policy, matched budgets, telemetry boundaries.
- **Not necessary to start design review**: definitive CPU/RSS microbenchmarks.
- **Necessary before definitive performance winner claims**: hardened Suite 2 rerun with approved tooling, sufficient reps, isolation, and statistical justification.
- Current Suite 2 evidence is sufficient only for bounded descriptive context, **not** definitive speed winner claims.

## 9. Verdict
Suite 2 measurement limitations remain **OPEN/UNRESOLVED for definitive performance claims**. No rerun executed in Cycle 3.
