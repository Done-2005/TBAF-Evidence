# C-R3.5 Review Requirements (for separate read-only independent review)

- Package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_5/`
- Review type required: separate read-only independent review (NOT performed by author).
- Scope: documentary/static only.

## Mandatory reviewer checks
1. Verify C-R3.4/C-R3.3/C-R3.4-IR manifest+plan-lock references cited by this package against raw bytes (no regeneration).
2. Confirm no historical package was modified.
3. Validate JSON syntax/required fields for all C-R3.5 JSON artifacts.
4. Confirm every source path exists and SHA-256 matches recorded source refs.
5. Confirm AMB-001 frozen-vs-unspecified split matches authoritative sources (COND-07-04, A10, A5/A6.2 context).
6. Confirm AMB-002 frozen-vs-unspecified split matches A7/AC-07a-R and does not promote C-R3.4 implementation choices to frozen protocol.
7. Confirm all options are marked PROPOSED ? NOT APPROVED and no option is treated as approved.
8. Confirm no p-value source/statistic is fabricated as frozen; no Holm gate is silently added to A10.
9. Confirm traceability matrix distinguishes frozen requirements / C-R3.4 implementation choices / independent-review findings / proposed clarifications / unapproved decisions.
10. Confirm authorization/readiness statuses use only VERIFIED / NOT_VERIFIED / BLOCKED / NOT_APPLICABLE / PENDING_APPROVAL and evidence paths/hashes are provided where available.
11. Confirm no authorization is granted or inferred; final values remain `PILOT_AUTHORIZATION = NOT_GRANTED` and `RUN_002_AUTHORIZATION = NONE`.
12. Verify C_R3_5_MANIFEST.sha256 (raw SHA-256, self-excluding, complete, no temp files).

## Verdicts allowed for C-R3.5 review (reviewer to choose)
- `C_R3_5_READY_FOR_INDEPENDENT_REVIEW` (author claim only; reviewer issues own verdict)
- reviewer may return ACCEPTED_WITH_CONDITIONS / REVISION_REQUIRED / REJECTED per their rubric.

## Execution boundary
No pilot, no run_002 --execute, no real workloads/benchmarks/training/inference, no env/deps changes, no source changes, no package rebuilds, no git/publish.
