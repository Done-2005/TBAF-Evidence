# Model Configuration Verification

**Task:** `D_ENTRY_REMEDIATION_AND_TRAINING_READINESS_001`
**Date:** 2026-12-12
**Method:** Independent recomputation from the Goose source layout + recorded config + checkpoint sidecars. Read-only. No training.
**Artifact:** `results/model_identity_result.json` (from `tools/model_identity_verification.py`, exit 0).

---

## 1. Configuration identity

| Field | Value |
|---|---|
| File | `phase9/stage_d_completion/configs/model_benchmark_config.json` |
| Recomputed SHA-256 | `93f1f710dba5774fca4e9f8aca932c6b7c8c84c6e90b801f25d86042b3d620ac` |
| Expected | `93f1f710…b3d620ac` (matches the D-chain record) |
| Match | **YES** |

## 2. Architecture (as recorded and as implemented in the Goose source)

| Parameter | Value |
|---|---|
| Layers / blocks | 1 |
| d_model | 16 |
| n_heads | 2 |
| d_ff | 32 |
| max seq len | 48 |
| vocab | 37 |
| dtype | f64 |
| Norm | pre-LN |
| Activation | ReLU |
| Positional | learned (seq × d_model) |

These match `tf_init_params` / forward definitions in `logs/train_{nrtf,rtf}/train.goose`.

## 3. Parameter budget (recomputed from source layout)

| Component | Shape | Params |
|---|---|---|
| tok_embedding | 37 × 16 | 592 |
| pos_embedding | 48 × 16 | 768 |
| ln1 gamma/beta | 2 × 16 | 32 |
| Wq + bq | 16×16 + 16 | 272 |
| Wk + bk | 16×16 + 16 | 272 |
| Wv + bv | 16×16 + 16 | 272 |
| Wo + bo | 16×16 + 16 | 272 |
| ln2 gamma/beta | 2 × 16 | 32 |
| W1 + b1 | 16×32 + 32 | 544 |
| W2 + b2 | 32×16 + 16 | 528 |
| lnf gamma/beta | 2 × 16 | 32 |
| Wvocab + bvocab | 37×16 + 37 | 629 |
| **Total** | | **4,245** |

Both checkpoints declare `n=4245` and carry a `params` vector of length 4245. **Match.**

## 4. Checkpoint integrity

| Pipeline | File | Recomputed SHA-256 | Recorded | Match | n | Vector len |
|---|---|---|---|---|---|---|
| NRTF | `checkpoints/nrtf_ckpt.json` | `3abbcadbe406716ba475fb950fdf8937e486bd8cbe86a19f0f91af20e6499513` | same | YES | 4245 | 4245 |
| RTF | `checkpoints/rtf_ckpt.json` | `352c24e6179214ad632f7256cef7232389fea2444cc096b89f2cdb8fc5486fa9` | same | YES | 4245 | 4245 |

Declared arch in both checkpoints: vocab 37, seq 48, d_model 16, n_heads 2, d_ff 32 — consistent with §2.

## 5. Checkpoint contents and provenance

Keys present in both checkpoints: `format, pipeline, vocab, seq, d_model, n_heads, d_ff, n, params, generated`.

| Runtime state | Present? |
|---|---|
| Model parameters | YES (`params`) |
| Optimizer momentum `v[]` | **NO** |
| Step counter / global step | **NO** |
| RNG state | **NO** |
| **Resumable** | **NO** |

The checkpoints are **post-training** artifacts (weights have moved from the deterministic seed-42 initialization; the recorded init is a seeded LCG). They are final weights, not initial weights. A failed run cannot resume; recovery is defined as deterministic restart from seed (RCA-5).

## 6. Optimizer / training configuration (from source)

| Item | Value | Source |
|---|---|---|
| Optimizer | SGD + momentum | `train.goose` |
| lr | 0.03 | `train.goose` |
| momentum | 0.9 | `train.goose` |
| weight decay | 0.0 | `train.goose` |
| grad clip | 1.0 | `clip_grad_flat(g, 1.0)` |
| steps | 300 | `train.goose` |
| batch | 1 sequence/step | loop `si = step % train_n` |
| shuffling | none (fixed order) | loop |
| loss | mean cross-entropy over valid targets (`nloss`) | `tf_backward` |
| padding / mask | none (true length) | `tf_backward` |

## 7. Seed interface state

| Pipeline | Hardcoded seed 42 | Uses `os.args()` | Original source SHA-256 |
|---|---|---|---|
| NRTF | YES (`:5126`) | NO | `3e82f126a7af2351db82aad4343e57a5c31912f02a31e9ac5dd5e8748765dca3` |
| RTF | YES (`:11471`) | NO | `d2760c5dd71633205a7c8042987b6758b828207b709beb3bb86a0b57d4b262ce` |

A seed-parameterized copy is provided and typechecked (`patched/*.seedparam.goose`, `goose check` exit 0) but is **not accepted** until independently reviewed and its seed-42 runtime equivalence confirmed by an authorized run.

## 8. Verdict

Model configuration and checkpoint identity are **verified as actually run**: 4,245 parameters, config hash `93f1f710…`, both checkpoint hashes match, both `n=4245`. The model is identified. Two configuration-level gaps remain and are recorded as findings, not failures of this verification:

- Seed 42 hardcoded, no argv interface (`RF-004`).
- Checkpoints not resumable (`RF-005`).

No configuration, architecture, dataset, or checkpoint was modified by this task.
