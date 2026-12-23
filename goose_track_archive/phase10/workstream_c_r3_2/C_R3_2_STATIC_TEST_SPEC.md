# C-R3.2 Static Test Spec

- Date: 2026-12-07T00:00:00+05:30
- Scope: static/synthetic only. No benchmark, pilot, smoke, training, inference, network, or environment changes.

## Command
```powershell
cd <isolated-temp-copy>
python -m pytest -q run_002_impl/tests
```

## Coverage (minimum required)
1. Schedule A and Schedule B success.
2. Missing Schedule A / Missing Schedule B.
3. Opposite favorable directions across schedules; same favorable direction passes.
4. Complete Holm family; incomplete Holm family; duplicate family membership.
5. Adjusted p-value behavior (Holm monotonicity/known values).
6. MME at 1.10 and immediately below 1.10.
7. Confidence interval lower bound above/below 1.0 via favorable-ratio behavior.
8. Latency and throughput favorable-ratio direction.
9. CV above 10% fails per-metric PASS; CI half-width above 10% fails.
10. Failed mandatory gate blocks candidate.
11. Micro/meso primary STEADY_STATE_WARM; large primary FRESH_PROCESS_WARM.
12. Drift-triggered mandatory fallback to FRESH_PROCESS_WARM.
13. SECONDARY_CONTEXT_ONLY exclusion.
14. Missing probe observations; probe-count > r_max; wall-time-cap before floor; warmup discard below min.
15. Missing timer tick / delta beyond 0.1s boundary.
16. Background-load classification boundaries (N==0,1,2/C==1,2/C==2,N>=3).
17. Invalid/missing config fields; run_001 contamination rejection; unresolved prelaunch fields rejected for execution.
18. Runner refuses --execute; dry-run reports unresolved fields; report completeness/provenance fields.

## What each test area establishes / does not establish
- Establishes deterministic behavior on synthetic in-memory fixtures for listed rules.
- Does NOT establish runtime performance, real workload correctness, pilot sufficiency, environment validity, or execution readiness.
