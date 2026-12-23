# C-R3.6 Review Requirements (for separate independent review)

- Package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_6/`
- Review type: separate read-only independent review (NOT performed by author).
- Scope: documentary/static only.

## Mandatory reviewer checks
1. Verify C-R3.6 manifest (raw-byte SHA-256, self-excluding, complete).
2. Verify `_SOURCE_REFS.json` hashes/sizes for all referenced source files.
3. Reconcile C-R3.5 manifest/_SOURCE_REFS hash claims against actual raw-byte files and C-R3.5-IR records.
4. Confirm A7 CI-halfwidth object ambiguity is analyzed against frozen A7 text and C-R3.4 implementation; no object assumed equivalent without support.
5. Confirm AMB-001 sign-test proposal is not carried forward as approved/valid without required specification; no p-value source fabricated.
6. Confirm all options/candidates are marked PROPOSED_NOT_APPROVED and presented neutrally (no recommendation bias).
7. Confirm Holm family/adjusted-p sequence traceability uses actual plan-lock artifact evidence; no family reconstructed.
8. Confirm protocol-impact matrix distinguishes interpretation/clarification/formal amendment and includes required tests/approval/impl impacts.
9. Confirm blocker register/readiness use only VERIFIED/NOT_VERIFIED/BLOCKED/NOT_APPLICABLE/PENDING_APPROVAL with evidence.
10. Confirm no execution/pilot/RUN_002 authorization is granted or inferred; final values remain NOT_GRANTED / NONE.

## Boundary
No pilot, no run_002 --execute, no real workloads/benchmarks/training/inference, no env/deps changes, no source changes, no package rebuilds, no git/publish.
