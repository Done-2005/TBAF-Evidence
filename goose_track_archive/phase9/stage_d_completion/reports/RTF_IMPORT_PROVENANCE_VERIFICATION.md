# RTF_IMPORT_PROVENANCE_VERIFICATION
Generated: 2026-12-04T07:55:22.752853+05:30

## Objective
Verify frozen RTF 0.2.2-rc1 imports resolve to the isolated env site-packages wheel and cannot be silently shadowed by workspace source during readiness-gate runs.

## Controls implemented
- `tools/provenance.py`: fail-closed `verify_import()` records `sys.executable`, cwd, `sys.path`, `module.__file__`, `__version__`, dist metadata, `direct_url.json`, resolved wheel path/SHA-256, site-packages containment, and forbidden workspace path hits. Raises `PROVENANCE_FAIL` on mismatch.
- Runner: `tools/_run_provenance_check.py` (script-file execution; not `python -c` from shadow-sensitive cwd).

## Frozen target
- Expected dist: `relational-token-framework==0.2.2rc1`
- Expected wheel SHA-256: `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64`
- Env: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d/envs/rtf_frozen/Scripts/python.exe`

## Observed script-file runs across working directories
All recorded runs in `machine/provenance_gate_runs.json` passed with:
- `module_version_attr == 0.2.2-rc1`
- `dist_version_meta == 0.2.2rc1`
- `resolved_module_file` inside env `Lib/site-packages/rtf/__init__.py`
- `wheel_sha256_ok == true`
- no forbidden workspace `RTF-V5\rtf` / `packages\relational_token_framework\src\rtf` hits

Tested cwds included workspace root, `RTF-V5\rtf`, research workspace, stage_d, stage_d_completion, and tools dir.

## Shadow reproduction (historical mechanism)
`python -c` executed with cwd=`C:\Users\Done m s\RTF-V5` resolves `rtf.__file__` to `C:\Users\Done m s\RTF-V5\rtf\__init__.py` with `__version__==0.1.7` because `sys.path[0]==''`. This confirms STD-003/RTF D1 contamination mechanism. Readiness harnesses must not use cwd-sensitive `-c` probes without provenance checks.

## NRTF control
NRTF clean-room imports were also verified across cwds to site-packages with wheel SHA `ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17`.

## Verdict
**PASS for provenance gate controls**. Remaining work: apply provenance check inside every RTF/NRTF benchmark/adapter invocation used for completion evidence; regenerate or explicitly quarantine any unprovenanced historical RTF interchange.
