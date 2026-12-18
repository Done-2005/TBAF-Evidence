# Phase 7 Reproducibility Report

**Workspace Directory:** `TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001`  
**Isolated Baselines Preserved:** `packages/relational_token_framework` (`RTF 0.2.1`), `NRTF_AWW_CLEANROOM_IMPLEMENTATION_001` (`NRTF 0.1.0`), `TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/`

## 1. Environment & Determinism Controls

- **CPU:** `13th Gen Intel(R) Core(TM) i5-13420H` (`8C/12T`), `15.71 GB` RAM, Windows 11, Python `3.12.10`.
- **GPU:** `NVIDIA GeForce RTX 3050 6GB Laptop GPU`, `CUBLAS_WORKSPACE_CONFIG=:4096:8`, `PYTHONUNBUFFERED=1`.
- **Seeds:** `{20261221, 20261222, 20261223}` per `(dataset, arm)` (`12` LM runs total: `6` `RTF_0_3_0_EXACT` + `6` `NRTF_0_2_0_EXACT`).

## 2. Exact Reproduction Commands

```powershell
# 1. Automated unit, adversarial, tamper, fresh-process & determinism suite
py -3 -m pytest -v TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/tests

# 2. Controlled before-and-after full-corpus CPU evaluation (GSM8K, Stdlib, MBPP)
py -3 TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/scripts/validate_phase7_cpu.py

# 3. 12-run GPU downstream LM integration (RTF_0_3_0_EXACT & NRTF_0_2_0_EXACT)
$env:CUBLAS_WORKSPACE_CONFIG = ":4096:8"
py -3 -u TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/scripts/run_phase7_lm_check.py

# 4. Shared 16-category validation & artifact integration
py -3 TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/scripts/run_shared_validation_suite.py
```

## 3. Checksums & Checkpoint Integrity

All `12/12` `checkpoint_best.pt` weights produced by `run_phase7_lm_check.py` carry SHA-256 digests recorded in `results/phase7_lm_runs.json`, and all source files, test suites, CSV comparisons, validation JSONs, and reports are indexed in `PHASE7_MANIFEST.sha256` and independently re-verified.
