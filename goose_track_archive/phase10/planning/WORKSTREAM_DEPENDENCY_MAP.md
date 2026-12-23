# Phase 10 Workstream Dependency Map

## Dependency graph (text)

```
[Phase 9 Stage D CLOSED / V4 accepted]
                |
                v
      (A) Package & Provenance  -----> [A evidence pack + hashes + import provenance]
                |                                  |
                +------------------+---------------+
                                   v
                     (B) Functional Correctness
                                   |
                                   v
                     (C) Reproducible Benchmarking
                                   |
                                   +------------------------------+
                                                                  v
                                         (D) Real-model Training Validation Protocol
                                           (execution BLOCKED pending separate auth
                                            + campaign/config blockers resolved)
                                                                  |
                                                                  v
                                              (E) GitHub Release Preparation
                                                (publish/push BLOCKED)
```

## Dependency table

| Workstream | Depends on | Hard gate before execution | Outputs required | Can run in parallel? |
|---|---|---|---|---|
| A. Package/provenance | Phase 9 closure; protected hash baselines | Explicit execution authorization; clean test env available; no package rebuild | Package identity record, hash table, module-path/import record, clean-env procedure record | No (first) |
| B. Functional correctness | A complete for both packages | A pass; test spec frozen; verified package identities | Per-tokenizer test results, failure taxonomy, reproducibility log | RTF and NRTF test *execution* may run independently after A, but results must be recorded separately |
| C. Performance benchmarking | A complete; B recommended | A pass; corpus manifest+SHA-256 frozen; environment locked; measurement tooling validated | Benchmark raw runs, aggregates, variance/CI report, limitations | RTF/NRTF benchmark jobs may be scheduled separately but on identical machine/state policy; not concurrent in same resource contention window |
| D. Real-model training validation | A, B, C evidence; blocker disposition | Separate explicit training authorization; resolved campaign config/endpoint/estimand/eval/hardware/determinism; interchange authority approved | Protocol only now; future run manifests/results | No (blocked) |
| E. GitHub release preparation | A-C evidence; D only for training claims | No publish authorization required for checklist; publish requires separate authorization | Release checklist, artifact manifest, docs/checksums draft | Doc drafting may proceed after A-C planning; publication blocked |

## Critical path

`A -> B -> C -> (D decision gate) -> E release-readiness decision`

## Parallel-safe planning tasks (completed by this package)

- Draft A-E specs/checklists in parallel (planning only).
- Risk/blocker register compiled from existing Stage D/Cycle 2-4 evidence.

## Forbidden shortcuts

- Do not run C before A.
- Do not claim benchmark comparability before B semantic differences are documented.
- Do not start D execution from planning artifacts.
- Do not publish E artifacts as a release.
- Do not treat A/B/C pass as Goose campaign authorization.
