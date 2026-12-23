# Workstream A ? Package and Provenance Validation (Execution Report)

- Generated: 2026-12-04T21:45:06.664762+05:30
- Authorization: Workstream A only (user-authorized, explicit)
- Status: **WORKSTREAM_A_VERIFIED** (with recorded limitation on RTF minimal fit smoke; identity/provenance verified)

## Controlling specs/locks read and followed
- `evidence/phase10/planning/WORKSTREAM_A_PACKAGE_PROVENANCE_PLAN.md`
- `evidence/phase10/planning/EXECUTION_AUTHORIZATION_BOUNDARIES.md` (A execution authorized by user message; B/C/D/E/campaign remain not authorized)
- `evidence/phase10/planning/pre_execution_locks/PACKAGE_PROVENANCE_LOCK.json` (P10-REV-004)
- `evidence/phase10/planning/pre_execution_locks/PRE_EXECUTION_LOCKS_MANIFEST.sha256` (verified before use: 6/6 OK)
- `evidence/phase10/reviews/PHASE10_PLANNING_INDEPENDENT_REVIEW/PLANNING_ACCEPTANCE_VERDICT.json` (PHASE10_PLAN_ACCEPTED)

## A1. Artifact identity + hashes (raw-byte SHA-256)

| id | role | filename | size bytes | SHA-256 | expected (protected baseline) | match |
|---|---|---|---:|---|---|---|
| rtf_022rc1_wheel | RTF primary wheel | relational_token_framework-0.2.2rc1-py3-none-any.whl | 94193 | e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64 | e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64 | YES |
| rtf_022rc1_sdist | RTF sdist (metadata-only verification) | relational_token_framework-0.2.2rc1.tar.gz | 92293 | 93b9096605f5a3d372037804d4ddba43ee81ac9ba7cca69665a5e8dd80a65815 | 93b9096605f5a3d372037804d4ddba43ee81ac9ba7cca69665a5e8dd80a65815 | YES |
| nrtf_cleanroom_wheel | NRTF primary wheel | nrtf_aww_cleanroom_prototype-0.1.0-py3-none-any.whl | 10249 | ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17 | ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17 | YES |
| rtf_021_wheel | RTF 0.2.1 reference baseline only | relational_token_framework-0.2.1-py3-none-any.whl | 20653 | 143e77ba1f5c1991e39afd3abf900a04b0bfae8d311f1cd80b5152d33cc79945 | 143e77ba1f5c1991e39afd3abf900a04b0bfae8d311f1cd80b5152d33cc79945 | YES |
| aww_original_wheel | AWW control - DO NOT INSTALL | nrtf_aww_experiment-0.1.0-py3-none-any.whl | 9122 | 4195c8685e1e59fb70d21671db5a2b96fd80c7ed1a8bea417df257acea501e84 | 4195c8685e1e59fb70d21671db5a2b96fd80c7ed1a8bea417df257acea501e84 | YES |

All artifact hashes match protected baseline. No missing/ambiguous artifact.

## A1/A4. Package metadata / identity

- RTF 0.2.2rc1 wheel: Name=`relational-token-framework`, Version=`0.2.2rc1`, Requires-Python `>=3.10`, extras torch/xlsx/dev. Top-level `rtf`. CanonicalTokenizer present (`rtf.canonical.tokenizer.CanonicalTokenizer`), RTFTokenizer present (`rtf.tokenizer.RTFTokenizer`).
- RTF 0.2.2rc1 sdist: PKG-INFO/pyproject/setup.cfg extracted (metadata-only, no build). Name/Version match wheel (`relational-token-framework 0.2.2rc1`). No build/install performed (locked primary path: metadata-only no-network).
- NRTF clean-room wheel: Name=`nrtf-aww-cleanroom-prototype`, Version=`0.1.0`, Requires-Python `>=3.10`, no runtime deps declared. Top-level `nrtf_aww_cleanroom`. Class `AwwCleanroomTokenizer` / config `AwwTokenizerConfig`.
- RTF 0.2.1 reference wheel: Name/Version `relational-token-framework 0.2.1` (baseline only; not installed).
- AWW original control wheel: Name/Version `nrtf-aww-experiment-candidate 0.1.0` (control only; NOT installed).

## A2. Clean-environment verification

### Environment
- Host: MSI / Windows 11 Home Single Language 10.0.26300 (64-bit), Intel Core i5-13420H (8C/12T), ~15.71 GB RAM.
- GPU (reported, not used): NVIDIA GeForce RTX 3050 6GB Laptop GPU (driver 32.0.16.2114), Intel UHD Graphics. No GPU training/inference run. No GPU drivers/CUDA installed.
- Python: `C:\Users\Done m s\AppData\Local\Programs\Python\Python312\python.exe` (Python 3.12.10, pip 25.0.1).

### RTF (isolated venv)
- Venv: `C:\Users\Done m s\AppData\Local\Temp\opencode\phase10_a\venv_rtf_022rc1`
- Install: `python -m pip install --disable-pip-version-check --no-input <local wheel>` (exit 0). No index URL used; local file install.
- pip freeze: `relational-token-framework @ file:///.../relational_token_framework-0.2.2rc1-py3-none-any.whl#sha256=e1ffdb9...`
- pip list: pip 25.0.1, relational-token-framework 0.2.2rc1 (only).
- Import provenance (clean process, cwd=temp): `sys.executable` venv python; `rtf.__file__` = venv site-packages; `rtf.__version__`=`0.2.2-rc1`; dist `relational-token-framework 0.2.2rc1`; direct_url hash matches wheel SHA-256.
- Contamination checks: module under venv site-packages = YES; not repo source = YES; no AWW installed = YES; no NRTF installed in RTF venv = YES.
- Minimal smoke: unfitted `encode`/`encode_text` raised expected `ValueError("tokenizer is not fitted")` (identity guard observed). A minimal `fit(['Hello world 123',...])` attempt raised `ValueError("too many values to unpack (expected 3)")` and minimal encode thereafter remained unfitted-guarded. **Not debugged/repaired** (no source changes; Workstream B owns functional contract testing). Identity/provenance is verified.

### NRTF (isolated venv)
- Venv: `C:\Users\Done m s\AppData\Local\Temp\opencode\phase10_a\venv_nrtf_cleanroom`
- Install: `python -m pip install --disable-pip-version-check --no-input <local wheel>` (exit 0). Local file install.
- pip freeze: `nrtf-aww-cleanroom-prototype @ file:///.../nrtf_aww_cleanroom_prototype-0.1.0-py3-none-any.whl#sha256=ce475cd3...`
- pip list: nrtf-aww-cleanroom-prototype 0.1.0, pip 25.0.1 (only).
- Import provenance (clean process, cwd=temp): `sys.executable` venv python; `nrtf_aww_cleanroom.__file__` = venv site-packages; version `0.1.0`; direct_url hash matches wheel SHA-256.
- Contamination checks: module under venv site-packages = YES; not repo source = YES; no AWW installed = YES; no RTF installed in NRTF venv = YES.
- Minimal smoke: `AwwCleanroomTokenizer.fit(...)` + `encode('Hello world 123') -> [4,8,3,2]` + `decode -> 'Hello world 123'`; `vocab_size=9`; same-process determinism `True`. PASS (minimal, non-benchmark).

## A3. Cross-contamination controls
- RTF and NRTF installed in separate venvs; no cross-install observed.
- Imports executed with cwd outside repo package paths; `sys.path` captured; module files resolve to venv site-packages.
- AWW original wheel not installed.
- RTF 0.2.1 reference not installed.

## A4. RTF interface identity
- `CanonicalTokenizer` has `encode`, `encode_text`, `decode`, `fit/fit_texts`, vocab/serialization methods (observed).
- `RTFTokenizer` has `encode_text` but no `encode` (observed). Stage D noted CanonicalTokenizer as free-text adapter.
- Workstream B must lock the exact contract/adapter before functional claims.

## Exceptions / limitations
1. RTF minimal fit/encode smoke not fully completed: canonical `fit` minimal probe raised `ValueError("too many values to unpack (expected 3)")`; not debugged (out of scope for A / no source changes). Import/identity/provenance and unfitted guard were verified.
2. sdist not build-installed (by design): metadata-only verification per `PACKAGE_PROVENANCE_LOCK.json` (no-network/no-unpinned-deps). Build install recorded as NOT_EXECUTED_DEPENDENCY_PINS_UNAVAILABLE / not authorized.
3. Pip emitted "new pip version available" notices; no upgrade performed.
4. GPU presence recorded for environment only; no GPU compute used.

## Boundary confirmation
- No Workstream B/C/D/E execution performed.
- No benchmarks/training/inference.
- No package rebuild/replacement.
- No source edits, no Git operations, no publish.
- No historical/protected evidence modified.
- Goose five-seed campaign remains NOT_AUTHORIZED.

## Verdict
**WORKSTREAM_A_VERIFIED** ? Package identities/hashes/metadata and clean-venv install/import provenance are verified for the selected RTF 0.2.2rc1 and NRTF clean-room wheels. Contamination checks passed. RTF functional smoke is limited (recorded) and deferred to Workstream B.
