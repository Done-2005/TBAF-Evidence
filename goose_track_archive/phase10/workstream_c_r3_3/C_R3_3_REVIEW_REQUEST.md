# C-R3.3 Review Request

Request independent review of `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_3/`.

## Scope
- Documentary/implementation/synthetic-validation remediation only.
- No execution/pilot/benchmark/training/inference performed.
- C-R3.2 and earlier evidence unchanged.

## Ask reviewer to verify
1. Plan-lock/manifests/bindings (raw SHA-256, deterministic order, self-exclusion).
2. F-002: no unfrozen p-value winner gate; A10 frozen predicate enforced; AMB-001 handled without fabrication.
3. F-003: block-level median CV per A7; no per-pair-ratio CV; ambiguity AMB-002 documented.
4. F-004: malformed/missing required inputs hard-fail.
5. F-005: tests are semantic and adequate.
6. F-007: execution boundary preserved/tightened.

## Required verdict handling
Reviewer must issue one C-R3.3 verdict and state `PILOT_AUTHORIZATION = NOT_GRANTED` / `RUN_002_AUTHORIZATION = NONE`.
