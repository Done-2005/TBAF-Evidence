# Phase 8 Reproducibility Report

**Workspace:** `TBAF_PHASE8_FINAL_CLOSURE_001`  
**Preserved Baselines:** Verified via `baseline_protected_inventory.json` (`33,775` files indexed prior to Phase 8 edits).

## 1. Environment Record
- **OS & Python:** `Windows-11-10.0.26300-SP0`, `Python 3.12.10`
- **CPU & RAM:** `Intel64 Family 6 Model 186 Stepping 2` (`12` logical cores), `15.71 GB` RAM
- **GPU (Bounded Check):** `NVIDIA GeForce RTX 3050 6GB Laptop GPU`, `CUBLAS_WORKSPACE_CONFIG=:4096:8`, `PYTHONUNBUFFERED=1`
- **Seeds:** `{20261221, 20261222, 20261223}` (`cpython_stdlib`, `6` bounded GPU runs)

## 2. Exact Reproduction Sequence

```powershell
# 1. Stage 1 protected baseline inventory
py -3 TBAF_PHASE8_FINAL_CLOSURE_001/scripts/create_baseline_inventory.py

# 2. Automated regression, edge-case & collision suite (RTF v0.4.0 & NRTF v0.3.0)
py -3 -m pytest -v TBAF_PHASE8_FINAL_CLOSURE_001/tests

# 3. Apples-to-apples CPU, OOV, storage & SHA-256 byte-exact benchmark (repeat=5)
py -3 TBAF_PHASE8_FINAL_CLOSURE_001/scripts/benchmark_phase8.py

# 4. Bounded 6-run CPython Stdlib LM check (fixing DEF-P7-01 canonical status)
$env:CUBLAS_WORKSPACE_CONFIG = ":4096:8"
py -3 -u TBAF_PHASE8_FINAL_CLOSURE_001/scripts/run_phase8_lm_bounded.py

# 5. Reproducible figures (SVG + 300 DPI PNG + Source CSV)
py -3 TBAF_PHASE8_FINAL_CLOSURE_001/scripts/make_phase8_figures.py
```

All published Phase 8 packages, scripts, results, CSVs, figures, and reports are hashed in `PHASE8_PUBLICATION_MANIFEST.sha256` and verified remotely via HTTPS download in `PHASE8_PUBLICATION_VERIFICATION.md`.
