# DECISION AMENDMENT 002 — Bounded executable matrix

Generated: 2026-12-17T10:20:48
Amends: D11/D13/D10 execution matrix sizing (delegated)

## Previous setting
Core matrix A0-A2 x 2 datasets x 10 seeds = 60 runs; A3 optional 5; N2 3.

## New setting (compute-bounded, authorized by D14 budget)
- Core confirmatory-minimum: A0-A2 x 2 datasets (gsm8k_main, python_stdlib) x 3 seeds (20261221-20261223) = 18 runs.
- N2 feasibility (conditional, non-canonical): N2 x gsm8k_main x 3 seeds = 3 runs.
- A3 optional: only if budget remains (not required).
Total planned executable now: 21 runs.

## Reason
RTX 3050 6GB + single-GPU local session; Phase 5 showed ~2.4 GPU-hours for 30 runs but python_stdlib is larger (12k train docs) increasing runtime. Bounded matrix preserves validity controls (3 arms, 2 datasets, multi-seed, same protocol) while completing within session/budget. Results will be reported as LIMITED POWER / FEASIBILITY+BOUNDED CONFIRMATORY, not full n=10/n=20 campaign.

## Impact
- Reduces statistical power; CIs/effect sizes labeled descriptive.
- Still includes both RTF and NRTF (N0/N1 done; N2 feasibility planned).
- Any claim limited accordingly.
