# C-R3.9 Review Requirements

## Scope
Independent review of `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/` (remediation of C-R3.8 independent review findings F-C38-IR-001/F-C38-IR-002). Read-only review; no execution.

## Must verify
- C-R3.8 author package and C-R3.8 independent review remain unchanged.
- C-R3.9 implementation is a copied/remediated version under `workstream_c_r3_9/run_002_impl/` (not C-R3.8).
- F-C38-IR-001: A7 halfwidth computed independently per SCHEDULE_A and SCHEDULE_B using approved estimator/bootstrap/settings; both must pass; pooled A+B CI cannot make per-metric pass/winner candidate true when either schedule fails.
- F-C38-IR-002: `holm_alpha` and `holm_family` absent from active config validation and not emitted as active metadata; no Holm/p-value/alpha decision path.
- F-C38-IR-003/004/006 handling as documented.
- A5/A6.2/A7/CV-A/A10 rules unchanged except approved remediation; no p-value winner gate; no new winner criterion.
- CV-A all 4 combos still independently enforced and fail-closed.
- Execution refusal/default-deny intact.
- Synthetic tests pass as recorded.
- Manifest raw-byte SHA-256, self-excluding, verifies.

## Must not do
- No pilot/run_002/real workloads/training/inference.
- No env/dependency changes.
- No Git/publish.
- No Workstream D/E.
- No authorization grant.
