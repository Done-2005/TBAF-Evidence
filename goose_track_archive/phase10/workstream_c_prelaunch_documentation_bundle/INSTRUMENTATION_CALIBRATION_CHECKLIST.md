# Instrumentation Calibration Checklist (Documentation Only)

Status: TEMPLATE / CHECKLIST ONLY — no calibration performed, no measurements claimed.
Controlling lock: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json`

## Purpose
Define evidence required to close `BLK-INSTRUMENTATION-CAL`.

## Measurement components (identify all used)
- [ ] Wall-clock timer source(s) (e.g., monotonic/perf counter) and resolution.
- [ ] CPU time / process timing instrumentation.
- [ ] Memory measurement instrumentation (if used).
- [ ] Throughput counters (tokens/chars/bytes/docs) and counting rules.
- [ ] I/O or harness overhead measurement points.
- [ ] Logging/aggregation pipeline affecting reported metrics.

## Calibration method
- [ ] Document calibration method per component (reference clock, known-delay loop, synthetic workload with known count, cross-check method).
- [ ] Record calibration environment (must link to runtime hash evidence).
- [ ] Record calibration procedure version and operator.
- [ ] Record raw observations and derived calibration factors/offsets.

## Acceptance criteria (must be explicit before use)
- [ ] Timer resolution/overhead within acceptable bound (bound value must be protocol-defined or explicitly justified; do not invent).
- [ ] Counter accuracy verified against known ground-truth counts.
- [ ] Clock monotonicity/drift check passes for measurement window.
- [ ] Repeated calibration runs show stable result within declared tolerance.

## Required observations / evidence format
- [ ] Raw calibration logs/artifacts (paths + SHA-256).
- [ ] Summary table: component, method, expected, observed, delta, pass/fail, tolerance.
- [ ] Date/time, machine/environment hash ref, harness version ref.

## Failure and invalidation conditions
- Missing calibration for any used component.
- Calibration performed on different environment than execution target.
- Environment change after calibration (runtime hash/config drift).
- Observed error outside declared tolerance.
- Timer non-monotonicity or unresolved clock source.

## Default-deny rule
If calibration evidence is missing/invalid: **BLK-INSTRUMENTATION-CAL remains OPEN** and pilot/RUN_002 authorization MUST NOT be granted.
