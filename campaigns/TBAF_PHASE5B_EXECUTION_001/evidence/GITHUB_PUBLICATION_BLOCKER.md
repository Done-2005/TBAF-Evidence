# GitHub Publication Blocker (Phase 5B)

Generated: 2026-12-17T10:47:01

## Status
NOT PUBLISHED.

## Blockers / checks
- `gh` CLI: NOT FOUND on PATH.
- `git`: present (`git version 2.56.1.windows.2`) but `C:\Users\Done m s\RTF-V5` is NOT a git repository (no `.git`).
- No remotes inspected (no repo).
- No authenticated push method established in this session.
- Publication also gated by scientific audit and by rights restrictions (do not publish restricted datasets/rights-uncleared NRTF package).

## Required before claiming publication
1. Identify existing target repos/remotes (TBAF-Benchmarking, TBAF-Evidence, RTF-NRTF-Tokenizer) and confirm auth.
2. Publish only permitted artifacts (no restricted datasets, no secrets, no rights-uncleared packages).
3. For any uploaded checkpoint/release asset: record original SHA-256, upload, download, recalculate SHA-256, verify equality, record result.
4. Do not force-push / rewrite history.
5. Maintain separate Phase 5 / Phase 5B directories.
