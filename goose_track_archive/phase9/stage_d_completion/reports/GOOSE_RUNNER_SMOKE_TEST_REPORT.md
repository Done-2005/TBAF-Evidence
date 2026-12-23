# GOOSE_RUNNER_SMOKE_TEST_REPORT
Generated: 2026-12-04T07:55:22.752853+05:30

## Scope
Readiness gate validation only. This is **not** the full 5-seed-per-tokenizer campaign.

## Static inspection / compile
- `tools/suite3_goose_smoke.py` Python compile: PASS (`py_compile` exit 0).
- Identified and fixed smoke-runner defect: initial draft used undefined `grad_global_max`; smoke runner uses `grad_l2` + `clip_grad_flat` return value for clipping telemetry. Original draft issue recorded as BDC-005.
- Goose execution model: generated `.goose` source contains embedded token data, model source snapshot assembly, manual forward/loss/backward/optimizer/training loop, and checkpoint emission. Python orchestrates generation, subprocess execution, stdout parsing, and artifact capture only; Python does not train model.

## Controlled smoke runs
Config: Stage C-family, vocab from dataset (37), seq 48, d_model 16, heads 2, d_ff 32, f64, SGD+momentum lr 0.03 momentum 0.9 clip 1.0, seed 42, **20 steps** (smoke only), batch 1 deterministic cycling.

| Pipeline | Train RC | Test loss | Test acc | CKPT n | CKPT sha256 | Infer RC | Fresh-process infer markers |
|---|---:|---:|---:|---:|---|---:|---|
| nrtf_cleanroom | 0 | 2.976816835719379 | 0.1513859275053305 | 4245 | `fe1e6ff5ebb79583fa04738e70c994a783e25bd64e1bb460d261f10d3caaf84d` | 0 | ['ok=true', 'pred=34', 'gen.0=34', 'gen.1=34', 'gen.2=34', 'gen.3=34', 'GEN_DONE'] |
| rtf_frozen_canonical | 0 | 1.9954849966659671 | 0.5017135023989033 | 4245 | `c2379daafa7c3f9c6e54f2821fe46de9e59b4e30f4263d3c2ee4eb26455e939e` | 0 | ['ok=true', 'pred=13', 'gen.0=13', 'gen.1=12', 'gen.2=13', 'gen.3=12', 'GEN_DONE'] |

## Validations
- Training stdout parsed: init/final train/val/test metrics present; history present; no FAIL_STEP.
- Checkpoint: `CKPT_BEGIN/END` present, `ckpt.n=4245` for both; checkpoint JSON extracted.
- Fresh-process reload inference: separate Goose process ran generated infer scripts with embedded checkpoint params; `ok=true`, prediction and generation tokens emitted, `GEN_DONE` present.
- Seed/config recorded in run dirs: `logs/goose/smoke/<pipeline>/result.json`.

## Caveats
- Smoke run is 20 steps only; not a training-quality or multi-seed benchmark.
- Goose stdout/stderr are harness-captured artifacts; Goose file I/O limitation remains (STD-002).
- Full 5-seed x 2 pipelines x 300 steps campaign not launched.

## Verdict
**PASS (smoke/readiness only)**. Runner is minimally viable for controlled runs; full campaign remains blocked pending suite hardening and explicit go-ahead.
