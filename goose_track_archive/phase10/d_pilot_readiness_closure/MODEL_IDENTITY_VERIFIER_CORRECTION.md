# Model Identity Verifier Correction

**Task:** `D_PILOT_READINESS_CLOSURE_001`
**Defect source:** `phase10/d_entry_remediation_001/tools/model_identity_verification.py:67-72`
**Status:** defect **confirmed and corrected in an additive v2 tool**; original remediation artifact left unchanged.

---

## 1. The defect

The remediation verifier did this:

```python
# phase10/d_entry_remediation_001/tools/model_identity_verification.py:66-72
m = cfg.get("model", {})            # config has no "model" key
d_model = m.get("d_model", 16)      # -> default 16
n_heads = m.get("n_heads", 2)       # -> default 2
d_ff = m.get("d_ff", 32)            # -> default 32
seq = m.get("seq", 48)              # -> default 48
vocab = cfg.get("vocab_size", 37)   # config has no top-level "vocab_size" -> default 37
```

The actual config (`phase9/stage_d_completion/configs/model_benchmark_config.json`, SHA-256 `93f1f710…`) stores architecture under **`training`** and has **no** `model` key and **no** top-level `vocab_size`:

```json
{
  "seed_set": [42, 43, 44, 45, 46],
  "training": {
    "steps": 300, "batch": "1 sequence/step deterministic cycling",
    "optimizer": "sgd_momentum", "lr": 0.03, "momentum": 0.9, "grad_clip": 1.0,
    "d_model": 16, "n_heads": 2, "d_ff": 32, "seq": 48, "block": 1, "dtype": "f64"
  }
}
```

So the verifier never read the config's architecture. It silently used constants. The constants happened to equal the true values, which is why the original output (`4245`, `93f1f710…`, `3abbcadb…`, `352c24e6…`) was numerically correct. Correct numbers from a circular check are not verification.

**Impact:** non-material to the remediation's numerical conclusions, but material to the claim that the tool *verified* the configuration. The error class is dangerous: any future config drift in `training` would be invisible.

## 2. Actual configuration schema (verified)

| Identity field | Config location | Source used by v2 |
|---|---|---|
| `d_model` | `training.d_model` | config (required) |
| `n_heads` | `training.n_heads` | config (required) |
| `d_ff` | `training.d_ff` | config (required) |
| `seq` | `training.seq` | config (required) |
| `block` | `training.block` | config (required; must be `1`) |
| `dtype` | `training.dtype` | config (required; must be `f64`) |
| `steps` | `training.steps` | config (required) |
| `optimizer`, `lr`, `momentum`, `grad_clip`, `batch` | `training.*` | config (required) |
| `vocab` | **not in the config at all** | checkpoint header; both pipelines must agree (37) |

Vocabulary is genuinely absent from `model_benchmark_config.json`. The only on-disk source of truth for this model is the checkpoint header (`nrtf_ckpt.json`, `rtf_ckpt.json`). Pretending the config supplies it would be another silent substitution; v2 therefore requires the checkpoint field and cross-checks the two pipelines.

## 3. Corrections implemented (v2)

File: `phase10/d_pilot_readiness_closure/tools/model_identity_verification_v2.py`
SHA-256: `43ac049c08ab00759ed31a77b941664adf2901fc0a1185c9917b367bc56b50dc`

1. **Correct mapping:** architecture is read only from `cfg["training"]`.
2. **Fail closed:** missing fields, wrong types (including `bool` masquerading as `int`), out-of-range values, `block != 1`, `dtype != "f64"`, and `d_model % n_heads != 0` are errors.
3. **Legacy keys rejected:** if `model` or a top-level `vocab_size` is present, v2 records an error rather than choosing one.
4. **Vocab from checkpoints:** required positive integer; must be identical across `nrtf` and `rtf`; mismatch is an error.
5. **Checkpoint integrity:** every required header field is required; `format` and `pipeline` must match; `n == len(params) == layout.total`; sidecar must exist and match.
6. **Config pinned:** the config SHA-256 must equal `93f1f710…` unless an explicit `--expected-config-sha` is supplied; an unpinned config is refused.
7. **No silent defaults anywhere.** `errors` is emitted and exit code is `2` on any failure.

## 4. Negative tests

File: `tools/test_model_identity_verification_v2.py`
Command: `py -3 tools/test_model_identity_verification_v2.py`
Result: **20 tests, all OK** (log: `results/model_identity_v2_tests.log`).

| # | Test | Expected |
|---|---|---|
| 1 | positive real config | accepted, 16/2/32/48/1/f64 |
| 2 | missing `training` object | rejected |
| 3 | missing `training.d_model` | rejected |
| 4 | `d_model="16"` (string) | rejected |
| 5 | `n_heads=True` (bool) | rejected |
| 6 | `block=2` | rejected |
| 7 | `dtype="f32"` | rejected |
| 8 | `d_model=15, n_heads=2` | rejected (indivisible) |
| 9 | legacy `model` / `vocab_size` keys | rejected |
| 10 | layout total for real arch | exactly 4245 |
| 11 | positive checkpoint | accepted |
| 12 | checkpoint missing `vocab` | rejected |
| 13 | checkpoint `n` mismatch | rejected |
| 14 | `len(params) != n` | rejected |
| 15 | hash/sidecar mismatch | rejected |
| 16 | checkpoint `d_model` disagrees with config | rejected |
| 17 | wrong `pipeline` name | rejected |
| 18 | end-to-end real artifacts | rc 0, total 4245, both n 4245, hashes match |
| 19 | unpinned config hash | rc 2, rejected |
| 20 | mutated `training.d_model=999` | rc 2, rejected |

## 5. Before / after reproduction

Files: `tools/model_identity_before_after.py`, `results/model_identity_before_after.json`, `results/before_v1_*.json`, `results/after_v2_*.json`.

Tool hashes:

| Tool | SHA-256 |
|---|---|
| v1 (original, unchanged) | `4ce38e001ed7c7abcad1c90d430a0939b7d52803a375122c7de7d33d75c12bc4` |
| v2 (corrected) | `43ac049c08ab00759ed31a77b941664adf2901fc0a1185c9917b367bc56b50dc` |

### Case A — real pinned config

```
py -3 tools/model_identity_verification_v2.py \
  --stage-d phase9/stage_d \
  --config phase9/stage_d_completion/configs/model_benchmark_config.json \
  --out results/after_v2_real_config.json
```

| | v1 | v2 |
|---|---|---|
| exit code | 0 | 0 |
| `all_checks_pass` | true | true |
| architecture reported | 16 / 2 / 32 / 48 / vocab 37 | 16 / 2 / 32 / 48 / 1 / vocab 37 |
| parameter total | **4245** | **4245** |
| config SHA | `93f1f710…` | `93f1f710…` |
| checkpoints | `3abbcadb…`, `352c24e6…` | `3abbcadb…`, `352c24e6…` |

Both reproduce the recorded 4,245 parameters. v2 does so from `training` plus the checkpoint vocab, not from constants.

### Case B — mutated config (`training.d_model=999`), checkpoints untouched

This is the discriminating case the v1 defect cannot see.

| | v1 | v2 |
|---|---|---|
| config read | `d_model` reported as **16** (silent default) | reads **999**, then rejects |
| parameter total | **4245** (unchanged default layout) | not computed; error |
| exit code | 1 (only because the pinned SHA no longer matches) | 2 |
| error | none about architecture | `d_model=999 is not divisible by n_heads=2` |

The v1 exit code of 1 in this case is a **hash-guard** failure, not detection of the architecture change: its reported architecture and layout remain the hard-coded defaults. This is exactly the silent-substitution behaviour that was reported as a defect.

## 6. Result

- Corrected verifier reproduces the existing **4,245**-parameter result using actual configuration data (`training`) plus the checkpoint vocabulary.
- 20/20 negative/positive tests pass.
- The original remediation tool is **not modified**; the correction is additive (new v2 + tests + before/after evidence), preserving the remediation package as historical record.
- No model architecture, training configuration, checkpoint, dataset, or tokenizer was changed.

## 7. Residual limitations

- The corrected verifier still cannot prove the *source code* implements this layout; that is established separately by reading `tf_init_params` (`train.goose:684-730`) and by the post-training checkpoint analysis in `d_entry_remediation_verification/MODEL_AND_CHECKPOINT_VERIFICATION.md`.
- If future configs add an explicit `vocab`/`vocab_size` under `training`, v2 should be extended to cross-check it against the checkpoints. Today the checkpoint is the only source.
