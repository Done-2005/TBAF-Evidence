# GOOSE_STAGE_C_INFERENCE_REPORT
- Generated: 2026-12-03T20:52:43.320687+05:30
- Inference: separate Goose run `logs/infer_reload/` loaded checkpoint and executed greedy decode.
- Fixed input [2,4,5,6,4,5,6] (mode2 cycle) => pred_last=4 (expected 4)
- Greedy generation from [3,7,8,9] (mode3 cycle), 3 steps => [7, 8, 9] (expected [7,8,9])
- All outputs from trained checkpoint params; no hardcoded predictions.

## Evidence
- `inference/inference_result.json`, `logs/infer_reload/infer.stdout.txt`
