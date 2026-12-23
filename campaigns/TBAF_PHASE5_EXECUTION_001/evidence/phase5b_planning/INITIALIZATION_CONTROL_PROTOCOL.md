# Initialization Control Protocol (Phase 5B Planning)

Generated: 2026-12-17 (planning pass)  
Status: **PLANNING ONLY. No code changes/execution.**

## 1. Phase 5 finding (verified)

Sources: `TBAF_PHASE5_EXECUTION_001/scripts/run_phase5.py`, all 30 checkpoints, Phase 5 audit.

- BPE/Flat (`run_phase5.py:165-166`): `self.lm_head = nn.Linear(d_model, vocab_size, bias=False); self.lm_head.weight = self.tok_emb.weight` (tied).
- Factored (`:185-187`): `self.value_head = nn.Linear(d_model, value_vocab, bias=False); self.value_head.weight = self.value_emb.weight` (tied). `type_head` and `role_head` are independent `nn.Linear` heads (untied).
- No explicit init calls anywhere in `run_phase5.py`; PyTorch defaults apply (`Embedding` default normal-like init; `Linear` Kaiming-uniform weight / uniform bias by default). Observed sampled embeddings std ~0.98–0.99; untied Factored type/role heads small Kaiming-uniform range.
- Determinism: seeds/cudnn set (`:22-25`), but `torch.use_deterministic_algorithms(True)` wrapped in `try/except Exception: pass` (`:26-27`).
- All 30 checkpoints: intended tied pairs were equal (`torch.equal` true). **No tying corruption/double-init-after-tie bug detected.**
- Risk: under-specified init and structural asymmetry (Factored untied type/role heads vs tied value head) limit causal attribution.

## 2. Design principles

1. **Explicit over implicit:** every parameter group gets an explicit init rule.
2. **Tied means one tensor:** tied weights are initialized exactly once and shared; never reinitialized after tying.
3. **Equivalent treatment, not identical numbers:** same distribution family/variance policy per role where architectures match; document deliberate differences where architectures differ.
4. **Reproducible + auditable:** seed-controlled, logged, checkpoint-verifiable.
5. **No Phase 5 code mutation:** Phase 5B uses a new script/module.

## 3. Proposed initialization protocol (engineering proposal — owner confirms)

### 3.1 Global settings
- `init_seed = run_seed` (or separately recorded `init_seed`; owner decision).
- Set: `random.seed`, `PYTHONHASHSEED`, `numpy` (if used), `torch.manual_seed`, `torch.cuda.manual_seed_all`.
- Set `cudnn.deterministic=True`, `cudnn.benchmark=False`.
- Call `torch.use_deterministic_algorithms(True)` and **fail loudly** if an unsupported op is encountered (do not silently pass), except an explicit, logged allowlist approved in preregistration.
- Record torch/CUDA/cuDNN/GPU/driver versions and determinism status in `env.json`.

### 3.2 Parameter-group rules (proposed default: GPT-2-style)

| Group | Rule | Notes |
|---|---|---|
| Token/value embedding (tied head source) | `Normal(mean=0, std=0.02)` | initialize once |
| Position embedding | `Normal(0, 0.02)` | |
| Type embedding (Factored) | `Normal(0, 0.02)` | same family; small vocab |
| Role embedding (Factored) | `Normal(0, 0.02)` | same family; small vocab |
| Untied LM/type/role heads (if any) | `Normal(0, 0.02)`, bias none/zero | only if untied |
| Linear projections (QKV/out/MLP) | `Normal(0, 0.02)` | base |
| Residual output projections (`attn.out_proj`, `mlp.fc2`) | `Normal(0, 0.02 / sqrt(2*n_layers))` | GPT-2 residual scaling |
| LayerNorm weight/bias | ones / zeros | |
| Other biases (if any) | zeros | |

**Owner decision:** confirm std (`0.02` vs `1/sqrt(d_model)` family) and residual scaling formula.

### 3.3 Tying rules (critical)

- **BPE/Flat:** construct `tok_emb`; construct `lm_head` with no bias; set `lm_head.weight = tok_emb.weight` (or make same Parameter) **before** init. During init, initialize `tok_emb.weight` once; **skip** `lm_head.weight` because it is the same object.
- **Factored:** tie `value_head.weight = value_emb.weight` only. `type_head` and `role_head` remain untied unless an ablation explicitly changes this (owner decision).
- **Guards (required):**
  - `assert model.lm_head.weight.data_ptr() == model.tok_emb.weight.data_ptr()` (BPE/Flat)
  - `assert model.value_head.weight.data_ptr() == model.value_emb.weight.data_ptr()` (Factored)
  - `assert model.type_head.weight.data_ptr() != model.value_emb.weight.data_ptr()` etc. for untied heads
  - Assert before training, after init, and after checkpoint reload.

### 3.4 Architecture-specific equivalence

- Same-shape/role components use same rule.
- Different-shape components (factored type/role vocabs much smaller) use same distribution family but cannot be identical tensors; this is an architectural difference, not an init bug.
- Cross-arm comparability is controlled by same init policy + same seed policy + same optimizer/schedule budget + logged per-parameter-group stats (mean/std/min/max/L2/norm/numel).
- Do **not** claim identical numerical initialization across different architectures; claim explicit, preregistered, equivalent treatment.

### 3.5 Verification procedure (must run per run)

1. **Pre-train snapshot:** log parameter-group stats and SHA-256 of serialized state_dict (or per-tensor hashes).
2. **Tie assertion:** assert expected tied pairs share `data_ptr`; assert untied heads do not.
3. **Post-init recheck:** after init returns, re-assert ties and confirm tied tensor was not touched by a second init pass.
4. **Post-first-optimizer-step check (recommended):** tied tensors remain identical/equal.
5. **Checkpoint check:** save/reload; verify tied pairs equal and `data_ptr` equivalence where applicable in-memory.
6. **Fail on violation:** any assertion failure = run INVALID (not warning).

## 4. Acceptance criteria

- Init function is explicit and unit-tested (tie identity, no double-init, deterministic given seed).
- Every run logs init stats and tie assertions.
- No silent `try/except pass` around determinism.
- Deviations are recorded as failures.

## 5. Open items (owner)

- Exact std/residual scaling values.
- Whether type/role heads receive any tying/projection-sharing in ablations.
- Determinism policy on RTX 3050 when an op is non-deterministic (fail vs allowlisted fallback, with disclosure).
