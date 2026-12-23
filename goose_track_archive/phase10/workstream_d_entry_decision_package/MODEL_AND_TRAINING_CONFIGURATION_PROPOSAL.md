# Model and Training Configuration Proposal (D-REQ-006)

**Date:** 2026-12-12
**Status:** TEMPLATE/PROPOSAL — OWNER INPUT REQUIRED — NOT FIXED

## Constraint
No model identity or training configuration may be invented. D gate requires exact model name/version/artifact/hash and full training config fixed in a separate explicit D execution authorization.

## What existing evidence provides

- Tokenizers (verified): RTF 0.2.2rc1 wheel `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64`; NRTF cleanroom 0.1.0 wheel `ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17` (Workstream A).
- Runtime (captured, partial): Python 3.12.10, torch 2.13.0+cu130, RTX 3050 6GB Laptop GPU (6144 MiB), 15.7 GB RAM, Windows 11 26300 (C closure runtime freeze record).
- No D-ready model artifact/config found in inspected phase10 evidence.

## Required fields (owner must fill/fix)

| Field | Value (owner) |
|---|---|
| Model family/name | UNSET |
| Exact version/revision | UNSET |
| Artifact source/path/URL | UNSET |
| Artifact hash (SHA-256) | UNSET |
| Parameter count / architecture | UNSET |
| Tokenizer integration mode (RTF/NRTF adapter contract) | UNSET |
| Context length | UNSET |
| Batch size (global/micro/grad accum) | UNSET |
| Optimizer | UNSET |
| Learning rate / schedule / warmup | UNSET |
| Weight decay / dropout / other reg | UNSET |
| Precision (fp32/fp16/bf16) | UNSET |
| Max steps/epochs/tokens seen | UNSET |
| Eval cadence / eval split | UNSET |
| Checkpoint policy | UNSET |
| Loss function | UNSET (recommend cross-entropy for Option A) |
| Random seed handling | UNSET (see D-REQ-010 proposal) |
| Determinism controls | UNSET (see runtime/determinism proposal) |
| Stop criteria / max wall time | UNSET |
| Compute budget / max runtime per run | UNSET |

## Practical constraints (evidence)

- 6GB VRAM / 16GB RAM laptop: large-model training is constrained; small model or very small fine-tune only. Owner must ensure selected model/config fits hardware.
- torch 2.13.0+cu130 is installed in current Python env (C closure capture) — relevant if GPU PyTorch training is intended.

## Owner decision required

Provide exact model identity + hash and full config, or explicitly state "no D execution candidate selected" (which keeps D blocked).
