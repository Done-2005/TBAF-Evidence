# CHECKPOINT_REPRODUCIBILITY_REPORT

- Phase: `TBAF_PHASE4E_DETERMINISM_EXECUTION_001`
- Test: `TBAF-PHASE4C-DETERMINISM-REPEAT-GATE-001`
- Date (UTC): 2026-12-15
- Arm: `char_reference` | Seed: `20261213` | Runs: 2 (fresh process) | Steps/run: 100 | Checkpoints: 50, 100

## Result: PASS

## Required comparisons

| Comparison | Run A | Run B | Result |
|---|---|---|---|
| Initial model state hash | `956495a9df9b2bb1820e7df13a9d50b6d765110eee86b057b9f4aa79cc99008b` | `956495a9df9b2bb1820e7df13a9d50b6d765110eee86b057b9f4aa79cc99008b` | PASS (equal) |
| Final model state hash | `a78c61a403a064557a6ba62f7f2ab7e9a73f848bff5cfa446ab36089aad02bbd` | `a78c61a403a064557a6ba62f7f2ab7e9a73f848bff5cfa446ab36089aad02bbd` | PASS (equal) |
| First 10 optimizer-step batch token hashes | (see run_result.json) | (see run_result.json) | PASS |
| First 20 microbatch hashes | (see run_result.json) | (see run_result.json) | PASS |
| Loss step 1 abs diff | 171.1375274658203 | 171.1375274658203 | diff=0.0 PASS (<=1e-5) |
| Loss step 10 abs diff | 151.32062530517578 | 151.32062530517578 | diff=0.0 PASS |
| Loss step 50 abs diff | 5.641204357147217 | 5.641204357147217 | diff=0.0 PASS |
| Loss step 100 abs diff | 2.838156223297119 | 2.838156223297119 | diff=0.0 PASS |
| Checkpoint hash step 50 | `0159434e9e7acd2754b8d469f8246e85293070b7b3e17bafe31461350c3579ee` | `0159434e9e7acd2754b8d469f8246e85293070b7b3e17bafe31461350c3579ee` | PASS |
| Checkpoint hash step 100 | `446d51eb77db6b9f96b6d89a389aecc9b3fb38510d8cc6c619adbd2bafaa159b` | `446d51eb77db6b9f96b6d89a389aecc9b3fb38510d8cc6c619adbd2bafaa159b` | PASS |
| Max param abs diff step 50 | - | - | 0.0 PASS (<=1e-6) |
| Max param abs diff step 100 | - | - | 0.0 PASS (<=1e-6) |
| Reload eval loss step 100 (run A) | orig=3.1731462478637695 reload=3.1731462478637695 | diff=0.0 | PASS (<=1e-4) |
| Reload eval loss step 100 (run B) | orig=3.1731462478637695 reload=3.1731462478637695 | diff=0.0 | PASS (<=1e-4) |
| NaN/Inf detected | False | False | PASS |
| Overflow detected | False | False | PASS |
| Environment identity | match=True | see ENVIRONMENT_IDENTITY.json | PASS |

## Notes

- Both runs used fresh Python processes (`gpu_env_rtf`), same seed 20261213, same deterministic env (`CUBLAS_WORKSPACE_CONFIG=:4096:8`, `PYTHONHASHSEED=0`, deterministic algorithms on, TF32 off).
- No tolerance relaxation was applied.
- This gate is narrow (char_reference, 1 seed, 100 steps). It does not establish determinism for other arms/seeds/hyperparameters.
- G (independent human verifier) remains outstanding. H/I remain deferred. This PASS does not authorize preregistration lock or full training campaign.
