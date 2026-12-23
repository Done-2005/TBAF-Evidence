# Workstream A — Package and Provenance Validation Plan

## Purpose
Establish exact, auditable identities for the RTF and NRTF packages before any functional or performance claim.

## Scope
- Verify exact package identities for RTF and NRTF.
- Verify installed package versions and module paths.
- Verify wheel and source-distribution hashes.
- Establish reproducible clean-environment verification procedures.

## Inputs (read-only)
- `RTF_NRTF_PHASE7_RTF_IMPLEMENTATION_001/dist_phase8/relational_token_framework-0.2.2rc1-py3-none-any.whl`
- `RTF_NRTF_PHASE7_RTF_IMPLEMENTATION_001/dist_phase8/relational_token_framework-0.2.2rc1.tar.gz`
- `NRTF_AWW_CLEANROOM_IMPLEMENTATION_001/dist/nrtf_aww_cleanroom_prototype-0.1.0-py3-none-any.whl`
- `distribution/rtf-tokenizer/releases/relational_token_framework-0.2.1-py3-none-any.whl` (baseline reference only)
- Protected hash baseline: `evidence/phase9/stage_d_completion/cycle4/machine/protected_hashes_cycle4_pre.json`

## Procedure (execution-time; not run now)

### A1. Artifact identity capture (no install)
For each candidate artifact (RTF 0.2.2-rc1 wheel/sdist, NRTF clean-room wheel, RTF 0.2.1 wheel reference):
- Record absolute path, filename, size bytes, mtime (metadata only), SHA-256 (raw bytes).
- Compare to protected expected hash where available.
- Extract package metadata (`Name`, `Version`, `Requires-Python`, `Summary`, entry points) from wheel/dist metadata without executing package code beyond metadata read.
- Record result as `VERIFIED` / `MISMATCH` / `UNAVAILABLE`.

### A2. Clean-environment verification (per package, isolated)
For RTF and NRTF separately:
1. Create fresh venv in temp/workspace-approved temp path; record Python executable/version.
2. Install only the target artifact (wheel first; sdist verification as separate step). No dependency upgrades beyond required.
3. Capture `pip freeze`, `pip show`, installed distribution metadata, and SHA-256 of installed artifact used.
4. Import test in a clean process: print `module.__file__`, `module.__version__` (if present), package distribution version, and tokenizer class/entrypoint identity.
5. Confirm module path is inside the clean venv site-packages (not repo source, not another install).
6. Run a minimal smoke encode/decode probe (non-benchmark) and record output.
7. Uninstall/remove venv after evidence capture.

### A3. Cross-contamination controls
- Never install RTF and NRTF into same venv.
- Never import from repo source paths when verifying packaged artifacts.
- Record `sys.path` and working directory in probe output.
- Confirm AWW original wheel is not installed/used.

### A4. RTF interface identity
- Record which RTF tokenizer interface is canonical for free-text validation (`CanonicalTokenizer` vs other names) as observed from packaged metadata/API.
- Document semantic contract (input type, output type, decode behavior) before B/C.

## Required evidence outputs (when executed)
- `evidence/phase10/workstream_a/PACKAGE_IDENTITY_MANIFEST.json`
- `evidence/phase10/workstream_a/PACKAGE_HASH_VERIFICATION.json`
- `evidence/phase10/workstream_a/RTF_CLEAN_ENV_INSTALL.json`
- `evidence/phase10/workstream_a/NRTF_CLEAN_ENV_INSTALL.json`
- `evidence/phase10/workstream_a/IMPORT_PROVENANCE_REPORT.md`
- `evidence/phase10/workstream_a/WORKSTREAM_A_SUMMARY.md`

## Acceptance criteria
- Both candidate package hashes match protected/declared values.
- Installed version and module path are unambiguous for each package.
- Clean-env import proves package-under-test origin.
- No cross-contamination with AWW original or repo source.

## Blockers / failure handling
- Hash mismatch => **BLOCKING**, stop, no execution continuation.
- Import resolves outside clean env => **BLOCKING**.
- Metadata/version mismatch => **BLOCKING**.
- Missing sdist/wheel => record `UNAVAILABLE_UNVERIFIED` for that artifact only; do not guess.
