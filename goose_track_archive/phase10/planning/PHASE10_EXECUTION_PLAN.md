# PHASE 10 — RTF/NRTF Tokenizer Engineering Validation and Benchmarking (Planning / Preregistration)

- **Phase**: 10 (name/structure preserved; no phase renumbering)
- **Status**: `PHASE10_PLANNING_COMPLETE_PENDING_EXECUTION_AUTHORIZATION`
- **Mode**: Planning and preregistration only. No execution authorized by this document.
- **Date (plan authored)**: 2026-12-04
- **Precondition (recorded)**: Phase 9 Stage D formally closed after independent acceptance of V4 (`reviews/INDEPENDENT_REVIEW_20261204_C4_V4`, verdict `INDEPENDENT_REVIEW_ACCEPTED_IR_C4_001_CLOSED`, IR-C4-001 formally closed). Campaign remains `NOT_AUTHORIZED`.

## 1. Objective

Establish a controlled, evidence-backed validation and benchmarking program for the actual packaged RTF and NRTF tokenizers before any model-training campaign decision. This phase evaluates tokenizer package/provenance integrity, functional correctness, and reproducible performance. Real-model training validation is protocol-only in this planning stage and requires separate explicit execution authorization.

## 2. Scope boundaries

### In scope (planning only)
- Workstream A: package/provenance validation plan.
- Workstream B: functional correctness test specification.
- Workstream C: reproducible performance benchmark protocol.
- Workstream D: real-model training validation protocol (design only).
- Workstream E: GitHub release readiness checklist (preparation only).
- Risk/blocker register and explicit execution authorization boundaries.

### Out of scope / prohibited during this stage
- No benchmark execution.
- No model training or inference campaigns.
- No package install/rebuild/publish/release.
- No modification of protected historical evidence or Phase 9 artifacts.
- No Git operations.
- No GitHub publish/push.
- No Goose five-seed campaign start.
- No phase structure changes.

## 3. Inputs and preserved evidence

| Input | Path / ID | Use | Integrity note |
|---|---|---|---|
| Stage D closure review | `evidence/phase9/stage_d_completion/reviews/INDEPENDENT_REVIEW_20261204_C4_V4/INDEPENDENT_REVIEW_REPORT.md` | Closure gate evidence | Read-only preserved |
| Stage D V4 manifest | `evidence/phase9/stage_d_completion/cycle4/manifests/STAGE_D_COMPLETION_EVIDENCE_MANIFEST_CYCLE4_V4.sha256` | Final accepted snapshot | Preserved; do not alter |
| Cycle 2 benchmark limitations | `evidence/phase9/stage_d_completion/cycle2/reports/BENCHMARK_LIMITATIONS.md` (and cycle2 reports) | Known benchmark defects/limits | Must be carried forward |
| Stage D limitations | `evidence/phase9/stage_d/reports/STAGE_D_LIMITATIONS.md` | Tokenizer comparability/corpus limits | Must be carried forward |
| Campaign config amendment | `evidence/phase9/stage_d_completion/cycle4/campaign_design/CAMPAIGN_CONFIG_AMENDMENT_V1.json` | Unresolved campaign blockers | NOT_AUTHORIZED |
| Statistical plan V2 | `evidence/phase9/stage_d_completion/cycle4/campaign_design/STATISTICAL_ANALYSIS_PLAN_V2.json` | Endpoint/analysis blockers | Not final |
| Protected hashes (C4 pre/post) | `evidence/phase9/stage_d_completion/cycle4/reports/PROTECTED_HASH_CYCLE4_PRE_POST_COMPARE.json` | Protected artifact baseline | Read-only reference |
| RTF wheel (candidate) | `RTF_NRTF_PHASE7_RTF_IMPLEMENTATION_001/dist_phase8/relational_token_framework-0.2.2rc1-py3-none-any.whl` | A/B provenance target | Protected; hash-verified |
| RTF sdist (candidate) | `RTF_NRTF_PHASE7_RTF_IMPLEMENTATION_001/dist_phase8/relational_token_framework-0.2.2rc1.tar.gz` | A/B provenance target | Protected; hash-verified |
| RTF 0.2.1 wheel | `distribution/rtf-tokenizer/releases/relational_token_framework-0.2.1-py3-none-any.whl` | Published baseline reference | Protected; immutable |
| NRTF clean-room wheel | `NRTF_AWW_CLEANROOM_IMPLEMENTATION_001/dist/nrtf_aww_cleanroom_prototype-0.1.0-py3-none-any.whl` | B/C target | Protected; hash-verified |
| AWW original wheel | `RTF_NRTF_OPTIMIZER_POC/artifacts/nrtf_aww_experiment-0.1.0-py3-none-any.whl` | Contamination/provenance control only | Protected; not a test subject |

## 4. Workstreams (planning)

| WS | Name | Planning deliverable | Execution dependency | Execution authorization |
|---|---|---|---|---|
| A | Package and provenance validation | `WORKSTREAM_A_PACKAGE_PROVENANCE_PLAN.md` | None (first) | Separate explicit authorization required |
| B | Functional correctness | `FUNCTIONAL_TEST_SPEC.md` | A required before execution | Separate explicit authorization required |
| C | Reproducible performance benchmarking | `BENCHMARK_PROTOCOL.md` | A required; B recommended before interpretive claims | Separate explicit authorization required |
| D | Real-model training validation | `REAL_MODEL_VALIDATION_PROTOCOL.md` | A + B + C evidence required; campaign blockers resolved | Separate explicit authorization required; NOT granted |
| E | GitHub release preparation | `GITHUB_RELEASE_READINESS_CHECKLIST.md` | A-C complete; D only if training claims made | Separate explicit authorization required |

## 5. Execution sequence (when authorized)

1. **Gate 0 (planning complete, this stage):** all Phase 10 planning artifacts reviewed. No execution.
2. **Gate 1 (A execution):** verify package identities/hashes/clean-env install/import provenance for RTF and NRTF independently. Record module paths and versions. Stop on any identity ambiguity.
3. **Gate 2 (B execution):** run functional correctness suite per spec on verified packages only. Record RTF and NRTF results independently; no merged pass/fail.
4. **Gate 3 (C execution):** run preregistered benchmark protocol only after corpus manifest/hashes frozen and environment captured. No winner claim without sufficient evidence.
5. **Gate 4 (D protocol readiness):** only after A-C evidence reviewed and campaign/config/training blockers dispositioned. Training execution remains blocked pending explicit authorization.
6. **Gate 5 (E packaging):** prepare release artifacts/docs/checklists only from verified evidence; no publish.

## 6. Evidence and reporting rules

- All new Phase 10 execution evidence (if later authorized) goes under `evidence/phase10/` with immutable manifests/hashes.
- RTF and NRTF results are recorded in separate result records and may be summarized side-by-side only with explicit comparability caveats.
- Every executed command/test/benchmark must capture: timestamp, cwd, Python/runtime version, OS, CPU/RAM, package name/version/hash, module path, command line, exit code, stdout/stderr artifact, and SHA-256 of outputs.
- Failures are evidence. Do not delete or overwrite failed-run artifacts; append new versioned records.
- No claim of "validated", "faster", "equivalent", "release-ready", or "training-ready" without preregistered criteria satisfied and evidence cited.

## 7. Stop conditions

Stop and record a blocker (no workaround that changes meaning) if:
- Package hash/path/version ambiguity exists.
- Clean-environment import resolves to unexpected module path.
- RTF/NRTF tokenization semantics are compared without declared normalization.
- Benchmark corpus provenance/hashes are incomplete.
- Tokenizer-isolated memory/CPU measurement method is unavailable (record as NOT_AVAILABLE; do not substitute process-wide RSS as equivalent).
- Any protected artifact hash differs from preserved baseline.
- A required authorization is missing.

## 8. Exit criteria for this planning stage

- Deliverables 1-8 created.
- Workstream dependencies and authorization boundaries explicit.
- No prohibited execution performed.
- Status set to `PHASE10_PLANNING_COMPLETE_PENDING_EXECUTION_AUTHORIZATION`.
