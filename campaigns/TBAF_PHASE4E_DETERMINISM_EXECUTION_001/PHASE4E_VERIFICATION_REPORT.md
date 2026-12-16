# PHASE4E_VERIFICATION_REPORT

- Phase: `TBAF_PHASE4E_DETERMINISM_EXECUTION_001`
- Date (UTC): 2026-12-15
- Test: `TBAF-PHASE4C-DETERMINISM-REPEAT-GATE-001`
- Mode: narrow determinism gate execution only (owner Decision F explicitly authorized). No training campaign, no prereg lock, no publication.

## 1. Owner approvals recorded (explicit)
A-E: ACCEPT/APPROVED. F: AUTHORIZE (determinism gate only, max 0.05 GPU-h). G: REQUIRED_NOT_YET_DESIGNATED. H: DEFER. I: DEFER. F does not authorize I.

## 2. Preflight (all passed)
- Config SHA-256 verified: `1c1c2308b10a5b9bd837d9b69488ab1c45a02fffb4c7a6fafd867a4c232a3ce8`
- char_reference artifact SHA-256 verified: `2bbca865f3014e9433a88cda458dd6efb9a8e3156e2512fc7fb49ec5feed1934`
- Sealed char vocab: size 61, sha256 `5eedf5ffc01e1e19e647210ea6a61c12aae4e5c35a4cb76ab04da7ad8a839ff1` (pilot vocab 62 NOT used)
- Corpus/train/val/test/window hashes verified against Phase 4/3C evidence
- CUDA available: NVIDIA GeForce RTX 3050 6GB Laptop GPU; VRAM free ~5.04 GB before run
- Env: Python 3.12.10, torch 2.13.0+cu126, cu126, cuDNN 91002, Windows 11

## 3. Execution
- Run A: fresh process, seed 20261213, 100 steps, char_reference, fitted vocab 61, n_params 4,820,224, gpu_hours 0.005162, peak_alloc 604805632 bytes, loss 1/10/50/100 = 171.1375274658203/151.32062530517578/5.641204357147217/2.838156223297119
- Run B: fresh process, same config, gpu_hours 0.005029, loss 1/10/50/100 = 171.1375274658203/151.32062530517578/5.641204357147217/2.838156223297119
- Total GPU hours (this phase): 0.010191 (<= 0.05 authorized). Cumulative: 0.014374 / 4.0.

## 4. Determinism comparisons
- Initial state hash equal: True
- Final state hash equal: True
- First 10 optimizer-step batch hashes equal: True
- Loss diffs steps 1/10/50/100: 0.0/0.0/0.0/0.0 (tolerance <=1e-5)
- Max param abs diff step 50/100: 0.0/0.0 (tolerance <=1e-6)
- Checkpoint hash equal step 50/100: True/True
- Reload eval loss diff run A/B: 0.0/0.0 (tolerance <=1e-4)
- NaN/Inf/overflow: none
- Environment identity equal: True

## 5. Boundaries respected
- No full training campaign. No extra seeds/arms. No dataset/tokenizer/model/architecture change. No prereg lock. No publication. No Git commit/push. No frozen evidence modified.
- A7 independent human reviewer still NOT designated (AI review does not satisfy).

## 6. Verdict
**PHASE4E_DETERMINISM_PASSED**

This pass authorizes nothing beyond recording this gate evidence. H/I remain deferred; A7 outstanding.
