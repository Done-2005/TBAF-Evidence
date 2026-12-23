# Provenance Note: `d_entry_remediation_001` Nested Gitlink Resolution

**Date:** 2026-12-23
**Track:** NRTF Goose Compiler Research Track — Phase 10 (distinct from TBAF Phase 10)
**Destination path:** `goose_track_archive/phase10/d_entry_remediation_001/`

## Defect Resolved

Commit `9f1ae0813dc7c48af3cb6fd2c74a3cb45ddb4ce8` accidentally committed
`goose_track_archive/phase10/d_entry_remediation_001` as a broken gitlink
(`160000 3f9803e9a544a020d2abadf701bc78465983db1c`) pointing to a local-only
scoped Git repository created inside the original workspace (see
`d_entry_remediation_001/GIT_ISOLATION_NOTE.md`).

Because no remote exists for that local nested repository, the gitlink was
unusable on GitHub and omitted all 28 actual archive files.

## Resolution

- Removed the `160000` gitlink index entry from `TBAF-Evidence`.
- Removed the nested `.git/` directory **only** inside the `TBAF-Evidence`
  clone copy. The original workspace repository
  `RTF-V5/NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/d_entry_remediation_001/.git`
  remains completely untouched on the author's machine.
- Committed all **28 ordinary archive files** verbatim (`.gitattributes` sets
  `* -text` to preserve exact byte content).
- Verified `d_entry_remediation_001/MANIFEST.sha256`: **27 / 27 OK, 0 missing, 0 mismatch**.
- Verified byte-for-byte against the original workspace: **28 / 28 identical**
  (only generated cache file `tests/__pycache__/test_remediation.cpython-312.pyc` omitted).

## Preserved Source Git Provenance

- **Original local branch:** `phase10/d-entry-remediation-evidence`
- **Original local commit:** `3f9803e9a544a020d2abadf701bc78465983db1c`
- **Original commit message:** `phase10: D-entry remediation evidence (additive; no training; ODR-D-010 NOT_GRANTED)`
- **Line-ending note on `results/goose_check_seedparam.log`:**
  - Original workspace & published archive SHA-256 (CRLF, 4,739 bytes): `14d9771f22bbd0ce8596062702e9b856152ffabd6650eb312f517e224cc64dc8`
  - Nested Git HEAD blob SHA-256 (LF, 4,668 bytes): `0b478dd559ecc6a7fe8a18bbcb15923ec77501cd01d7ae3b7037b4f310d030f2`
  - Verified LF-normalized content is 100% identical.
- **Cross-repository note:** The 7 Python scripts/tests inside `tools/` and `tests/`
  are also tracked verbatim in `Done-2005/TBAF-Benchmarking` under
  `historical_scripts/goose_track/phase10/d_entry_remediation_001/`.
