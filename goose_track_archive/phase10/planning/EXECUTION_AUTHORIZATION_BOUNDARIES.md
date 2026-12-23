# Phase 10 Execution Authorization Boundaries

## Current status
- Phase 9 Stage D: **CLOSED** (IR-C4-001 formally closed by independent V4 review).
- Phase 10: **PLANNING COMPLETE / EXECUTION NOT AUTHORIZED** (this package).
- Goose five-seed campaign: **NOT_AUTHORIZED**.

## Authorization model

| Action | Allowed now? | Required authorization | Evidence prerequisite |
|---|---|---|---|
| Create/read planning artifacts under `evidence/phase10/planning/` | Yes (this task) | Existing task instruction | Phase 9 closure |
| Read historical evidence | Yes | None | Read-only |
| Workstream A execution (package/provenance checks, clean venv install/import probes) | **No** | Explicit human authorization for Phase 10 A execution | Approved plan + env/temp path + protected-hash baseline |
| Workstream B execution (functional tests) | **No** | Explicit human authorization for Phase 10 B execution | A complete/pass |
| Workstream C execution (benchmarks) | **No** | Explicit human authorization for Phase 10 C execution | A complete, corpus manifest frozen, B contract defined |
| Workstream D execution (real-model training validation) | **No** | Separate explicit training-execution authorization | A-C evidence + blocker disposition + approved endpoint/config/hardware/determinism + RTF authority decision |
| Goose five-seed campaign | **No** | Separate explicit campaign authorization | All campaign blockers resolved; readiness gate passed |
| Package build/rebuild/install into system env | **No** | Explicit authorization | N/A |
| Modify protected/historical evidence or manifests (V1-V4) | **No** | Never for historical manifests; new versioned artifacts only when authorized | N/A |
| Git commit/push/tag | **No** | Explicit release-control authorization | E checklist + release decision |
| GitHub publish/release | **No** | Explicit publish authorization | E checklist complete + verified artifacts/checksums |
| Source/spec/receipt changes | **No** | Separate change-control authorization | Defect record + impact review |

## Non-negotiable boundaries

1. **Planning != execution**: this package authorizes no runs.
2. **A/B/C != training authorization**: tokenizer validation/benchmark evidence does not authorize Goose training.
3. **Manifest closure != benchmark approval != training authorization**.
4. **No silent scope expansion**: any new execution request must name workstream, commands, artifacts, stop criteria, and rollback/evidence rules.
5. **Protected artifacts remain read-only**: AWW original, RTF 0.2.2-rc1 wheel/sdist, NRTF clean-room wheel, RTF 0.2.1.

## Required authorization record format (future)

A valid execution authorization must include:
- date/time and authorizer;
- workstream(s) authorized;
- exact package artifacts/hashes;
- exact commands/scope;
- environment/hardware constraints;
- stop conditions;
- required evidence outputs;
- explicit statement whether training/publish/campaign are excluded.

## Default decision
If an action is not explicitly authorized, it is **not authorized**.
