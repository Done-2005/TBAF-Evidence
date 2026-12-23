# Git Isolation Note

**Task:** `D_ENTRY_REMEDIATION_AND_TRAINING_READINESS_001`
**Date:** 2026-12-12

## Why this note exists

The task instruction asked for an isolated branch `phase10/d-entry-remediation-evidence` with no merge or publish. That instruction presumes a canonical Git repository containing the project.

## Finding: no canonical repository at the project root

- `NRTF_GOOSE_MODEL_RESEARCH_001/` is **not** a Git repository.
- The workspace root `RTF-V5/` is **not** a Git repository.
- The only `.git` in the tree belongs to an **unrelated** project: `RTF_NRTF_OPTIMIZER_POC/.git`. It was **not** touched.

Therefore it is impossible to create the requested branch inside a repository that contains the historical evidence, without either (a) initializing a repository over the entire workspace (an invasive change to unrelated directories and existing files) or (b) touching the unrelated POC repository. Both were rejected as riskier than the task warrants.

## What was done instead (scoped, additive, reversible)

A **scoped** Git repository was initialized **only** at this remediation directory:

```
NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/d_entry_remediation_001/
```

- Branch: `phase10/d-entry-remediation-evidence`.
- Only additive artifacts created by this task are tracked (tools, tests, results, patched programs, documents, manifest).
- The frozen historical evidence (Phase 9, Phase 10 reconciliation, decision package, reviews) is **outside** this repository and is **not** tracked, staged, or modified.
- No merge, push, or publish was performed.
- The repository is local and removable without affecting historical evidence.

## Deviation from the literal instruction

| Instruction | Actual |
|---|---|
| Isolated branch `phase10/d-entry-remediation-evidence` named as required | **Met** — branch created with that exact name, inside the scoped repo |
| Branch inside the canonical project repository | **Not met** — no canonical repository exists; scoped repo used instead |
| No merge/publish | **Met** |
| Historical evidence unchanged | **Met** (outside the repo; untouched) |

This deviation is recorded here and in `REMEDIATION_SUMMARY.md` §1. It does not affect the validity of any technical finding: every result is reproducible by running the tools directly, independent of Git.

## If the owner requires the literal instruction

The owner can initialize a repository at the workspace root (or a suitable ancestor) and re-create the branch from these scoped artifacts. This note and the manifest make that relocation lossless (the manifest pins every file's SHA-256).
