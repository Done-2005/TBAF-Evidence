# Goose Compiler Track Archive (`NRTF_GOOSE_MODEL_RESEARCH_001` — Phases 9 & 10)

> [!IMPORTANT]
> **Important Two-Track Distinction — Do Not Conflate with TBAF Phase 9 / Phase 10.**
> - These directories contain the **separate Goose-compiler research track** (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/` and `phase10/`), **not** the TBAF benchmark track's Phase 9 (which remains unauthorized and unexecuted) or TBAF Phase 10 (`campaigns/PHASE10_COMPREHENSIVE_COMPARISON/`, `campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/`).
> - Evidence here must **never** be cited as proof of the TBAF track or vice versa.
> - **Phase 11:** `0` pre-existing files exist anywhere; nothing was created or fabricated.

## Contents

| Subdirectory | Track Phase | Tracked Files | Companion Scripts in Repo C (`Done-2005/TBAF-Benchmarking`) |
|---|---|---:|---|
| [`phase9/`](phase9/) | Goose Phase 9 (adapters, stage D, cycle 2 evidence, manifests, reports) | `600` | `historical_scripts/goose_track/phase9/` (`13` `.py`) |
| [`phase10/`](phase10/) | Goose Phase 10 (workstreams B/C, pilot readiness closure, reviews, `d_entry_remediation_001`) | `2,234` *(2,233 archive files + 1 provenance note)* | `historical_scripts/goose_track/phase10/` (`151` `.py`) |

## Exclusions & Preserved Backups

- Third-party installation artifacts (`compiler/install/`, `goose-v2026.5-windows-x64.zip`), embedded `venv/` (`stage_d/envs/`), `__pycache__/`, and `.pytest_cache/` directories are excluded from GitHub and remain preserved verbatim in the local backup `GOOSE_PHASE9_PHASE10_BACKUP_001/` (`5,153/5,153` SHA-256 verified).

## Notable Provenance Records

- [`phase10/D_ENTRY_REMEDIATION_001_PROVENANCE.md`](phase10/D_ENTRY_REMEDIATION_001_PROVENANCE.md) documents the resolution of the former nested gitlink `160000 3f9803e9a544a020d2abadf701bc78465983db1c` into `28` ordinary tracked archive files (`MANIFEST.sha256`: `27/27` OK; `28/28` match original workspace). *(Earlier pre-fix README text cited `2,293` files before the nested `.git/` directory was resolved.)*
- **Provenance:** Every file's source path and SHA-256 are recorded in [`../MIGRATION_PROVENANCE_REGISTER.csv`](../MIGRATION_PROVENANCE_REGISTER.csv). Historical files and manifests are preserved unmodified.
