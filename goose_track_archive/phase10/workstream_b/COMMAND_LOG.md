# Workstream B - Command Log

Generated: 2026-12-05 (Asia/Kolkata)

Commands below were executed from the workstream_b directory. Case-level worker
invocations are also recorded in `commands/{rtf,nrtf}_commands.json`.

## RTF (1 captured orchestrator commands)

| # | first argv | timeout s | rc | elapsed s | timed out |
|---:|---|---:|---:|---:|---|
| 1 | `C:\Users\DONEMS~1\AppData\Local\Temp\opencode\phase10_a\venv_rtf_022rc1\Scripts\python.exe C:\Users\Done m s\RTF-V5\NRTF_GOOSE_MODEL_RESEARCH_001\evidence\phase9\stage_d_completion\tools\cycle2\suite1_cycle2.py --adapter rtf_frozen_canonical --corpus C:\Users\Done m s\RTF-V5\NRTF_GOOSE_MODEL_RESEARCH_001\evidence\phase9\stage_d\datasets\corpus.json ...` | 300 | 0 | 2.0128 | False |

## NRTF (1 captured orchestrator commands)

| # | first argv | timeout s | rc | elapsed s | timed out |
|---:|---|---:|---:|---:|---|
| 1 | `C:\Users\DONEMS~1\AppData\Local\Temp\opencode\phase10_a\venv_nrtf_cleanroom\Scripts\python.exe C:\Users\Done m s\RTF-V5\NRTF_GOOSE_MODEL_RESEARCH_001\evidence\phase9\stage_d_completion\tools\cycle2\suite1_cycle2.py --adapter nrtf_cleanroom --corpus C:\Users\Done m s\RTF-V5\NRTF_GOOSE_MODEL_RESEARCH_001\evidence\phase9\stage_d\datasets\corpus.json ...` | 300 | 0 | 1.0173 | False |

## Manual diagnostic / report commands

| Purpose | Command | Result |
|---|---|---|
| RTF fit-error attribution | `venv_rtf_022rc1\Scripts\python.exe tools\diag_rtf_fit_error.py` | exit 0; PROBE_MISUSE, defect=false |
| NRTF B-08 attribution | `venv_nrtf_cleanroom\Scripts\python.exe tools\diag_nrtf_idempotence.py` | exit 0; CONTRACT_LIMITED_LOSSY_OOV_ROUNDTRIP |
| Fixture generation | `python tools\make_fixtures.py` | exit 0; 70 cases; sha256 020c7bff... |
| Report assembly | `python tools\build_reports.py` | exit 0; structured outputs written |
| Manifest verification | `python tools\verify_manifest.py` | exit 0; see MANIFEST_VERIFICATION.json |

Note: `FUNCTIONAL_TEST_PLAN_LOCK.json` is a byte-identical copy of
`evidence/phase10/planning/pre_execution_locks/FUNCTIONAL_TEST_PLAN_LOCK.json`.
