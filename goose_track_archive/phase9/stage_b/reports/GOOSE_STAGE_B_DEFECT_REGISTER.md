# GOOSE_STAGE_B_DEFECT_REGISTER

## STB-001 - tensor struct layout
- Date: 2026-12-03
- Repro: Define Tensor with resizable data not last
- Expected: Struct compiles
- Actual: Goose error: resizable field must be final
- Root cause: Goose language rule
- Severity: medium
- Fix: Moved data: f64[>..] to final field
- Regression test: stage_b tensor smoke/tests
- Evidence: `logs/probes/probe_struct_dyn.stderr.txt`

## STB-002 - tensor nested dynamic arrays
- Date: 2026-12-03
- Repro: Declare f64[>..][>..]
- Expected: Nested dynamic array
- Actual: Goose error: array elements may not be resizable
- Root cause: Goose type system restriction
- Severity: medium
- Fix: Used flat f64[>..] with explicit shape/strides
- Regression test: tensor tests
- Evidence: `logs/probes/probe_nested_dyn.stderr.txt`

## STB-003 - layernorm cache
- Date: 2026-12-03
- Repro: LNCache with xhat not final
- Expected: Compile
- Actual: Resizable field must be final
- Root cause: Goose struct rule
- Severity: low
- Fix: Reordered LNCache fields; made xhat last
- Regression test: grad_adv
- Evidence: `logs/tests_gradients2/grad_adv.stderr.txt`

## STB-004 - layernorm backward API
- Date: 2026-12-03
- Repro: Pass LNCache by value
- Expected: Implicit copy
- Actual: Goose error: not fixed-size and not copied implicitly
- Root cause: Resizable struct copy semantics
- Severity: low
- Fix: Changed cache param to LNCache&
- Regression test: grad_adv
- Evidence: `logs/tests_gradients2/grad_adv.stderr.txt`
