# BENCHMARK_REMEDIATION_CYCLE2_REPORT
Generated: 2026-12-04T08:04:02.106377+05:30

## Verdict
**REMEDIATION_CYCLE_PARTIAL**

## Why not complete
- Suite 1/2 were materially hardened and rerun with provenance checks, but coverage/statistical power are still bounded (not exhaustive Unicode/contract space; 9 reps; no isolated RSS/CPU). 
- RTF historical evidence was revalidated for frozen wheel, but original D1/D2 provenance gaps remain historical record and full claim reconciliation for every historical RTF-derived downstream implication requires caution.
- Full 5-seed Goose campaign remains unauthorized and unexecuted; readiness gate still `NOT_READY_BLOCKED` for full benchmark completion.

## Completed in cycle 2
- Preserved readiness-gate evidence and created cycle2 pre snapshot.
- Protected hashes verified pre cycle: all core OK.
- Suite 1 rerun with provenance preflight: NRTF {'total': 58, 'passed': 58, 'failed': 0, 'skipped': 0}, RTF {'total': 58, 'passed': 58, 'failed': 0, 'skipped': 0}; case ledger written.
- Suite 2 rerun with separated boundaries, warmup/reps, p50/p90/p95/p99, cold-process subprocess, process-wide memory, explicit NOT_AVAILABLE for CPU/isolated RSS.
- RTF D1/D2/interchange regenerated with provenance; historical outputs quarantined.
- Goose smoke evidence reviewed only; no full 5-seed campaign run.

## Not authorized / not run
- Full 5-seed-per-tokenizer Goose campaign.
- Any tokenizer package modification.
- Any protected artifact modification.
- Any publish/push/release.

## Required before next gate
- Expand Suite 1 further if independent review requires broader case coverage; add per-case provenance fields in ledger export (present in case records) and include cross-process reruns for more cases.
- Increase Suite 2 repetitions or justify precision; if CPU/RSS isolation needed, install/approve measurement tooling.
- Finalize Goose multi-seed runner with per-run experiment IDs, budget controls, and statistical plan; then request authorization for readiness gate rerun.
