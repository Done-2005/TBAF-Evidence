# Open Owner Decisions (Phase 5B)

Generated: 2026-12-17 (planning pass)  
Status: **BLOCKING for execution authorization (planning complete).** No execution authorized.

## Blocking decisions

1. **Programming dataset (primary)**
   - Approve primary dataset candidate (recommended to verify first: BigCode The Stack v2/dedup Python subset with permissive-license allowlist) or alternative.
   - Approve license allowlist and redistribution constraints.
   - Approve subset size (min train bytes/docs), dedup/filter rules, contamination exclusions.

2. **MBPP role**
   - Confirm MBPP is diagnostic-only (recommended) vs excluded.

3. **GSM8K role**
   - Keep GSM8K as math dataset or add/replace; confirm split protocol.

4. **Initialization policy**
   - Approve explicit init scheme (proposed GPT-2 style normal std=0.02, residual scaling 0.02/sqrt(2*n_layers), explicit tied-init rule).
   - Approve fail-loud determinism policy (vs allowlisted fallback with disclosure).

5. **Metric comparability**
   - Approve keeping RTF BPB NOT COMPARABLE unless mapping proof passes (recommended).
   - Or authorize a separate RTF byte-likelihood mapping feasibility spike before benchmark.

6. **Training mode**
   - Fixed-budget vs early-stopping-on-val (recommended for programming) vs fixed+invalidity threshold.
   - Max steps, eval interval, patience, overfit threshold, batch/context.

7. **Sample size / statistics**
   - n=20 seeds/cell (recommended) vs staged 10→20 vs other justified n.
   - Primary endpoint(s), MDE (delta), multiplicity correction policy.

8. **Factored ablation scope**
   - Include A3/A4/A5/A6 ablations or only A0–A2.

9. **Compute/storage budget**
   - Max GPU-hours and disk.
   - Checkpoint retention (all vs best+last).

10. **Publication boundary**
    - Confirm: no publication until P0 validity blockers resolved and preregistered criteria met.

## Note
This package is planning-only. No training/benchmarking/downloads/publication are authorized.