# GOOSE_STAGE_C_CHECKPOINT_REPORT
- Generated: 2026-12-03T20:52:43.320687+05:30
- Format: `stage_c_flat_f64_v1` JSON, flat f64 params, config, n=3568.
- Saved by: Goose training emitted params to stdout; harness parsed and wrote `checkpoints/model_ckpt.json` (Goose file IO unavailable; STC-004).
- Reload: fresh Goose process loaded ckpt via generated loader and ran inference. `logs/infer_reload/infer.stdout.txt`
- Reload result: ok=true, pred_last=4, gen=[7, 8, 9]
- Deterministic reload verification: same process-loaded params produce expected greedy outputs on fixed inputs.

## Limitation
Checkpoint serialization crossed Goose->stdout->Python parser boundary due to runtime IO limitation; Goose performed training/inference, harness stored artifact. This is documented, not hidden.
