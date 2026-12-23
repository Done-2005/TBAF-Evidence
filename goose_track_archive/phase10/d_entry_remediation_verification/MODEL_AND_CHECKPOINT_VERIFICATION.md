# Model and Checkpoint — Independent Verification (C-3)

**Task:** `D_REMEDIATION_INDEPENDENT_VERIFICATION_001`
**Scope:** C-3 — architecture, 4,245 parameters, config hash, checkpoint hashes, identity/provenance, missing optimizer/step/RNG state, resumability
**Method:** independent recomputation of the parameter layout, re-hash of config and checkpoints, and an independent reimplementation of the seed-42 LCG initializer to test whether the checkpoints are initial or post-training.
**Verdict for C-3:** **CONFIRMED**, plus one **defect in the remediation tool** (non-material to the numbers) and one **new, stronger** piece of evidence (checkpoints are demonstrably post-training).

---

## 1. Configuration identity

Path: `phase9/stage_d_completion/configs/model_benchmark_config.json`
SHA-256: `93f1f710dba5774fca4e9f8aca932c6b7c8c84c6e90b801f25d86042b3d620ac` (recomputed; matches the value recorded in `CAMPAIGN_CONFIG_V1.json.model.config_sha256` and the remediation's expected full hash).

Architecture, read from the config's **`training`** section (this is the actual location):

| Field | Value | Source |
|---|---|---|
| `vocab` | 37 | checkpoints / interchange (see §4); **not** a top-level config field |
| `seq` | 48 | `training.seq` |
| `d_model` | 16 | `training.d_model` |
| `n_heads` | 2 | `training.n_heads` |
| `d_ff` | 32 | `training.d_ff` |
| `block` | 1 | `training.block` |
| `dtype` | `f64` | `training.dtype` |
| `steps` | 300 | `training.steps` |
| `lr` | 0.03 | `training.lr` |
| `momentum` | 0.9 | `training.momentum` |
| `grad_clip` | 1.0 | `training.grad_clip` |

## 2. Parameter layout (independently recomputed)

The training source is `phase9/stage_d/logs/train_nrtf/train.goose`; the layout is the concatenation of flat `TFParams.buf` regions allocated in `tf_init_params` (`:684-730`) and the `TFConfig` at `:5125` (`vocab:37, seq:48, d_model:16, n_heads:2, d_ff:32`).

| Region | Count | Offset |
|---|---|---|
| `tok` embedding (37×16) | 592 | 0 |
| `pos` embedding (48×16) | 768 | 592 |
| `ln1g` | 16 | 1360 |
| `ln1b` | 16 | 1376 |
| `wq` (16×16) | 256 | 1392 |
| `bq` | 16 | 1648 |
| `wk` (16×16) | 256 | 1664 |
| `bk` | 16 | 1920 |
| `wv` (16×16) | 256 | 1936 |
| `bv` | 16 | 2192 |
| `wo` (16×16) | 256 | 2208 |
| `bo` | 16 | 2464 |
| `ln2g` | 16 | 2480 |
| `ln2b` | 16 | 2496 |
| `w1` (32×16) | 512 | 2512 |
| `b1` | 32 | 3024 |
| `w2` (16×32) | 512 | 3056 |
| `b2` | 16 | 3568 |
| `lnfg` | 16 | 3584 |
| `lnfb` | 16 | 3600 |
| `wvocab` (37×16) | 592 | 3616 |
| `bvocab` | 37 | 4208 |
| **Total** | **4,245** | |

`results/model.json` → `layout.n_params = 4245`, and `layout.runs = [["tok",592],["pos",768]]`. Summary equals `592 + 768 + 1×block + 629 head` as stated in the remediation, and the block/head decomposition matches.

## 3. Checkpoint identity

| Pipeline | Path | SHA-256 (recomputed) | Sidecar `*.sha256` | Match |
|---|---|---|---|---|
| NRTF | `phase9/stage_d/checkpoints/nrtf_ckpt.json` | `3abbcadbe406716ba475fb950fdf8937e486bd8cbe86a19f0f91af20e6499513` | same | yes |
| RTF | `phase9/stage_d/checkpoints/rtf_ckpt.json` | `352c24e6179214ad632f7256cef7232389fea2444cc096b89f2cdb8fc5486fa9` | same | yes |

Header fields (both files):

```
format   stage_d_flat_f64_v1
pipeline nrtf | rtf
vocab    37
seq      48
d_model  16
n_heads  2
d_ff     32
n        4245
params   [ ... 4245 f64 ... ]
generated 2026-12-04T06:08:27.785886+05:30 (nrtf) / .873525+05:30 (rtf)
```

`n == 4245` and `len(params) == 4245` for both. Keys are exactly `[format, pipeline, vocab, seq, d_model, n_heads, d_ff, n, params, generated]` — **no** optimizer, step, or RNG field.

## 4. New evidence — the checkpoints are post-training, not initialization

The remediation asserted this; I independently tested it. I reimplemented the exact seed-42 initializer from `train.goose:708-728`:

```
st = (st * 1103515245 + 12345) % 2147483648 ; if st<0 st=-st
u  = st / 2147483648.0
p[i] = (u*2.0-1.0) * 0.1
```

with seed+n per region (`seed+1..seed+9`), gammas set to 1.0, biases zero. Comparing the real checkpoints against this initializer:

| Region | NRTF moved / size | RTF moved / size |
|---|---|---|
| `tok` | 544 / 592 | 528 / 592 |
| `pos` | 176 / 768 | 528 / 768 |
| `wq`/`wk`/`wv`/`wo` | 256 each | 256 each |
| `wvocab` | 592 / 592 | 592 / 592 |
| `bvocab` | 37 / 37 | 37 / 37 |
| `b1` | 32 / 32 | 32 / 32 |
| **all biases except `bk`** | all moved | all moved |
| **`bk`** | **0 / 16** | **0 / 16** |
| **Total moved** | **3,589 / 4,245** | **3,925 / 4,245** |

Conclusion: the checkpoints are **not** the seed-42 initialization; they are the trained parameters. The unmoved `bk` is explained by mathematics, not by a bug: the key bias adds a constant per key row before softmax, and softmax is invariant to a per-row constant shift, so its gradient is identically zero and it stays at its initialized value (0). This corroborates the remediation's "post-training" claim with direct evidence it did not present.

## 5. Missing state and resumability

The checkpoint contains **only** flat model parameters. It does **not** contain:

- optimizer velocity/momentum buffer `v` (the second argument to `sgd_step_flat`, `train.goose:1008-1016`);
- the step counter `step` (loop `:5133-5151`);
- any RNG state (not needed — see below);
- data position (deterministic; `si = step % 251`).

`sgd_step_flat` (`:1008`):

```
vv = momentum * v.buf[i] + gg
v.buf[i] = vv
p.buf[i] = p.buf[i] - lr * vv
```

Resuming training therefore requires `p`, `v`, `step`, and the fixed data order. The current checkpoint supplies only `p`.

**Distinction that matters:**

| Capability | Possible with current checkpoints? |
|---|---|
| Reproducible **inference** (load 4,245 params, forward pass) | **Yes**, given the same program and inputs |
| Resumable **training** (continue at step k with identical trajectory) | **No** — missing `v` and `step` |

The remediation's "RNG state missing" framing is technically true but **not the binding gap**: there is no post-initialization randomness at all (no dropout, no shuffle, no `time()`/`now()`, no `rand`). The real gaps are the optimizer velocity and the step counter. I verified the absence of post-init RNG by scanning the source for `random`, `rand(`, `randi`, `dropout`, `shuffle`, `time(`, `now(`, `seed`; every hit is initialization or a comment (see `SEED_PATCH_VERIFICATION.md` §5).

## 6. Defect found in the remediation tool (non-material)

`phase10/d_entry_remediation_001/tools/model_identity_verification.py:67-72`:

```python
m = cfg.get("model", {})            # config has no "model" key
d_model = m.get("d_model", 16)      # -> default 16
...
vocab = cfg.get("vocab_size", 37)   # config has no top-level "vocab_size" -> default 37
```

The real config stores architecture under `training` and has no top-level `vocab_size`. So the tool did **not** read the architecture from the file; it silently used hard-coded defaults. The defaults happen to equal the true values, so `results/model_identity_result.json` is numerically correct, but it is **not** evidence that the tool verified the config's architecture — it is circular. My independent verifier reads `cfg["training"]` and takes `vocab=37` from the checkpoints. This defect should be fixed before the tool is reused; it does not change any conclusion in this verification.

## 7. Provenance

- Config `generated`/`phase` fields and `CAMPAIGN_CONFIG_V1.json.model.config_path` point to the same file and hash.
- Checkpoint `pipeline` fields (`nrtf` / `rtf`) and `format` (`stage_d_flat_f64_v1`) tie each checkpoint to a named pipeline.
- Checkpoint `generated` timestamps are ~1 minute after the interchange manifest (`2026-12-04T06:07:09`), consistent with "train then save".
- The generator that produced the corpus→program is **not preserved** (RF-007 / `040`), so end-to-end regeneration is not independently reproducible. This does not affect parameter identity, but it limits provenance.

## 8. Uncertainty

- I reimplemented the LCG from source; if the Goose runtime's integer arithmetic differed from the documented semantics (wrap/negative handling), my init could differ. But the comparison yields a coherent post-training pattern (all weights moved, `bk` exactly zero), which would be improbable under a wrong init. Confidence high.
- Exact floating-point equality was not required: "moved" is `abs(delta) > 1e-12`.
- No checkpoint was loaded into the Goose program (that would be inference); this is a static + arithmetic verification.

**Status:** C-3 `CONFIRMED`. Parameter count `CONFIRMED`, hashes `CONFIRMED`, post-training `CONFIRMED` (new evidence), non-resumable `CONFIRMED`, tool defect `DEFECT` (non-material).
