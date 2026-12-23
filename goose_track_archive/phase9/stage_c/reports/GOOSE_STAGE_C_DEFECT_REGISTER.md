# GOOSE_STAGE_C_DEFECT_REGISTER

## STC-001 - TFParams struct
- Repro: TFParams with multiple Tensor fields
- Expected: compile
- Actual: resizable field must be final
- Root cause: Goose single-resizable-field rule
- Severity: medium
- Fix: Flattened all params into single f64[>..] buffer with offsets
- Regression: tf_smoke2 pass
- Evidence: `logs/tf_smoke/tf_smoke.out.json`

## STC-002 - AttnCache struct
- Repro: multiple f64[>..] fields
- Expected: compile
- Actual: resizable field must be final
- Root cause: Goose rule
- Severity: medium
- Fix: Flattened to single buf with offsets
- Regression: attn_smoke pass
- Evidence: `logs/attn_smoke/attn_smoke.out.json`

## STC-003 - tf_backward
- Repro: used d_ff variable name not in scope; added attn dx to g_x instead of g_ln1; incomplete LN1 backprop
- Expected: correct grads
- Actual: compile error / wrong grad routing
- Root cause: refactor errors during flat-buffer rewrite
- Severity: high
- Fix: used cfg.d_ff/dff consistently; routed dx_att to g_ln1 then LN1 backward to g_x; added embedding backprop
- Regression: grad_check ALL_GRAD_PASS
- Evidence: `logs/grad_check/grad_check.out.json`

## STC-004 - Goose IO
- Repro: attempt os_open/read_file
- Expected: file IO
- Actual: unknown function in Goose std
- Root cause: Goose stdlib limitation in this runtime
- Severity: low
- Fix: checkpoint emitted as stdout and parsed by Python harness; documented
- Regression: infer_reload pass
- Evidence: `logs/probes/probe_io*.stderr.txt`

