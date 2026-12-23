# Initialization Validity Report

Generated: 2026-12-17T09:39:33
Scope: read-only audit of completed Phase 5 campaign. No runs/checkpoints/configs modified or rerun.

## Evidence inspected
- Source: `TBAF_PHASE5_EXECUTION_001/scripts/run_phase5.py` (544 lines).
- All 30 `runs/<run_id>/config.json` (schema/values checked).
- All 30 checkpoints (`checkpoint.pt`) for tying/equality check; tensor stats sampled for:
  - `mbpp_sanitized__bpe_baseline__seed_20261221`
  - `mbpp_sanitized__factored_rtf__seed_20261221`
  - `gsm8k_main__factored_rtf__seed_20261221`
- Training logs sampled: `mbpp_sanitized__bpe_baseline__seed_20261221`, `gsm8k_main__bpe_baseline__seed_20261221`, `mbpp_sanitized__flat_rtf__seed_20261221`.
- Campaign runner: `scripts/run_campaign.py` (confirms same script/config invocation; no init flags).

## Code findings (exact)

### C-INIT-A: No explicit initialization routine
- `run_phase5.py:148-156` `CausalBlock.__init__`: defines LayerNorm/MHA/Linear/GELU/Linear only; no init calls.
- `run_phase5.py:157-173` `GPTSmall.__init__`: defines embeddings/blocks/layernorm/head/mask only; no init calls.
- `run_phase5.py:175-195` `FactoredGPTSmall.__init__`: same; no init calls.
- `run_phase5.py:197-208` `count_params`: counting only.
- `run_phase5.py:382-514` `train_one`: seeds, builds model, trains; no weight init.
- No `nn.init`, no `apply`, no custom `_init_weights` anywhere in `run_phase5.py`.

### C-INIT-B: Weight tying is by post-construction assignment
- `run_phase5.py:165-166` (BPE/Flat): `self.lm_head = nn.Linear(d_model, vocab_size, bias=False); self.lm_head.weight = self.tok_emb.weight`
- `run_phase5.py:185-187` (Factored): `self.value_head = nn.Linear(d_model, value_vocab, bias=False); self.value_head.weight = self.value_emb.weight`; `self.type_head` and `self.role_head` are separate `nn.Linear` heads (no tying).

### C-INIT-C: Seeding/determinism
- `run_phase5.py:22-27`: sets `random.seed`, `PYTHONHASHSEED`, `torch.manual_seed`, `torch.cuda.manual_seed_all`, `cudnn.deterministic=True`, `cudnn.benchmark=False`; wraps `torch.use_deterministic_algorithms(True)` in `try/except Exception: pass`.
- No TF/JAX; dataloader workers not set (default 0), shuffle=True for train.

### C-INIT-D: Config contains no init field
- `run_phase5.py:525-530` writes config: run/arm/dataset/seed/steps/eval/batch/grad_accum/lr schedule/weight_decay/betas/eps/run_dir only.

## Checkpoint evidence

### Tying/equality (all 30)
- BPE/Flat (20 runs): `tok_emb.weight` exists, `lm_head.weight` exists, values equal (`torch.equal` True) for all checked runs.
- Factored (10 runs): `value_emb.weight == value_head.weight` True for all; `type_head.weight` and `role_head.weight` exist separately; no type/role embedding tying.
- No tying/equality issues found across 30/30 checkpoints.

### Observed parameter distributions (sampled)
- BPE (`mbpp_sanitized__bpe_baseline__seed_20261221`): `tok_emb/lm_head` shape (2048,320), std 0.980249, mean -0.00085 (tied). `pos_emb` (256,320), std 0.975386.
- Factored MBPP (`...factored_rtf__seed_20261221`): `type_head` (6,256) std 0.079833; `role_head` (21,256) std 0.062421; `value_emb/value_head` (1288,256) std 0.981653 tied; `pos_emb` std 0.977747.
- Factored GSM8K (`gsm8k_main__factored_rtf__seed_20261221`): `type_head` (8,192) std 0.096804; `role_head` (26,192) std 0.073196; `value_emb/value_head` (15085,192) std 0.981395 tied.

### PyTorch default reference (local runtime)
- Fresh `nn.Embedding` default N(0,1)-like (observed sample std ~1.13).
- Fresh `nn.Linear` default Kaiming-uniform bound sqrt(1/fan_in) (observed within bound); bias uniform.

## Assessment

### F-INIT-001 â€” Under-specified initialization (PyTorch defaults) [HIGH]
- **What:** No explicit initialization scheme.
- **Evidence:** absence in code (`run_phase5.py:148-209,382-514`); observed embedding std ~N(0,1)-like; no config init field.
- **Impact:** All 30 runs. Reproducibility/interpretability limited; cannot claim a controlled modern LLM init recipe.
- **Affects comparability?** Partially. Same code path per arm, but arm architectures/shapes differ so default-init effects may interact differently.

### F-INIT-002 â€” Tied-weight behavior [HIGH (spec concern), not detected as corruption]
- **What:** lm_head/value_head tied by assignment to embedding weight.
- **Evidence:** code lines 166/185; all 30 checkpoints show exact equality.
- **Impact:** Replaced Linear init is discarded; tied weights follow embedding init. For Factored, type/role heads remain untied and keep default Linear init (different distribution family than embedding N(0,1)), while value head is tied. Structurally asymmetric but consistent across all 10 factored runs.
- **Affected:** All 30 (pattern differs by arm family as designed by code).

### F-INIT-003 â€” No residual/output scaling [MEDIUM]
- **What:** No GPT-style residual projection scaling / explicit std scheme.
- **Evidence:** no such code.
- **Impact:** All 30. Stability was acceptable in observed runs (no NaN/inf in logs/results), but training recipe is not strongly controlled.

### F-INIT-004 â€” Best-effort determinism [LOW/MEDIUM]
- **What:** deterministic algorithms attempted but exception swallowed.
- **Evidence:** `run_phase5.py:26-27`.
- **Impact:** Exact bitwise reproducibility not guaranteed; 5-seed empirical replication exists.

## Conclusion on the earlier concern
- **Tied embeddings/heads?** YES (BPE/Flat: tok/lm tied; Factored: value tied, type/role untied). Confirmed by code and all 30 checkpoints.
- **Tying initialization bug/corruption?** NOT DETECTED. No conflicting re-init after tying; equality holds.
- **Initialization control concern?** CONFIRMED. Initialization is under-specified (PyTorch defaults), with arm-structural asymmetry in Factored heads. This limits causal attribution of performance to representation alone.
- **Scope:** all 30 runs affected by the specification limitation; no run-specific corruption detected.
