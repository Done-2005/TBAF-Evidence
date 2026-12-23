# C-R3.7 Review Requirements (separate independent review)

- Package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_7/`
- Scope: documentary/static only. No execution.
- Review type: separate independent review (not performed by author).

## Checks
1. Verify `_SOURCE_REFS.json` and `C_R3_7_MANIFEST.sha256` (raw-byte SHA-256, self-excluding).
2. Confirm A7 recommendation is mathematically coherent with A5/A6.2/A10 and does not silently rewrite frozen text without amendment proposal.
3. Confirm CV recommendation is deterministic, fail-closed, and does not mask schedule-specific instability.
4. Confirm Holm recommendation does not fabricate p-values and makes role/amendment explicit.
5. Confirm no decision marked APPROVED_BY_PROTOCOL_OWNER.
6. Confirm proposed plan lock is marked NOT CONTROLLING / NOT EXECUTABLE.
7. Confirm readiness/blockers do not grant pilot/run_002 authorization.
8. Confirm all historical packages remain unmodified.

## Boundary
No pilot, no run_002 --execute, no real workloads/benchmarks/training/inference, no env/deps changes, no source changes, no git/publish.
