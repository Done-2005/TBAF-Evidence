# Training and Generalization Protocol (Phase 5B Planning)

Generated: 2026-12-17 (planning pass)  
Status: **PLANNING ONLY. No execution.**

## 1. Problems to fix (from Phase 5 audit, verified)

- MBPP regime caused severe overfitting (BPE catastrophic: train 0.046–0.055 vs test 36.7–39.7 nats/token; RTF arms also gapped).
- Fixed 1000 steps, no validation-based selection/stopping.
- No per-step validation curve logging (only step 1/100/…/1000 train loss points).
- Initialization under-specified.
- n=5 seeds small.

## 2. Dataset/split rules

- Train/val/test disjoint, deterministic, manifest-hashed.
- Tokenizer/BPE fit on TRAIN ONLY.
- Val used only for scheduled eval / preregistered selection.
- Test touched only for final evaluation after model/checkpoint selection is frozen.
- Publish/record split manifests, byte counts, hashes, and construction script hash.

## 3. Training budget modes (owner decision)

- **Mode A — Fixed-budget (fair comparison):** same max optimizer steps/tokens/epochs for all arms. Acceptable only when evidence shows no memorization regime.
- **Mode B — Validation-based early stopping (RECOMMENDED for programming):** eval val every N steps; stop when val loss fails to improve for P evals (patience) or at hard max steps; select best-val checkpoint by preregistered rule. Prevents the MBPP-style collapse-to-memorization outcome from being mistaken for a model comparison.
- **Mode C — Fixed-budget + mandatory overfit reporting:** fixed steps but run is labeled INVALID for superiority if overfit threshold breached.

Recommendation: Mode B for the new programming dataset; Mode A or B for GSM8K with monitoring (GSM8K was stable in Phase 5). Owner decides.

## 4. Validation/logging

- Log train loss every step (or every K steps, K preregistered) to `train.jsonl`.
- Evaluate val loss every fixed interval (e.g., 50/100 steps) and at end; log to `eval.jsonl`.
- Save curve fields: step, train_loss, val_loss, val_bpt (labeled), lr, tokens_seen, examples_seen, grad_norm (if available), wall_time_s.
- Save best-val checkpoint metadata (step, val_loss, hash) separately from last checkpoint.
- Never select by test metric.

## 5. Overfitting detection / invalidation

- Compute train-val and train-test gaps.
- **OVERFIT_WARNING:** val loss rises for >=P consecutive evals while train loss falls.
- **INVALID_FOR_SUPERIORITY:** preregistered threshold breached (owner sets; e.g., test-train gap > 1.0 nat/token and train loss < 50% of initial, or other justified threshold). Phase 5 MBPP BPE would be INVALID under any reasonable threshold.
- Do not hide flagged runs; report all.

## 6. Fairness across arms

**Must be identical (unless explicitly justified):** dataset splits, seed policy, context length, effective batch tokens, optimizer family, betas, weight decay, eps, LR schedule form, warmup ratio, grad clip, eval schedule, stopping rule, precision policy, hardware class, max wall-clock policy.

**May differ with documentation:** vocab sizes (tokenizer-dependent) and resulting embedding parameter counts; model width/depth only if preregistered parameter-matching rule requires it (recorded); factored structural heads (accounted in params).

## 7. Anti-leakage / anti-p-hacking

- No test-based checkpoint selection.
- No hyperparameter tuning on test.
- Any tuning uses validation only and is fully logged.
- No silent rerun of “bad” seeds; rerun only for infra failure with logged cause and same config/seed.
- No post-hoc metric switching for primary claim.

## 8. Failure/retry policy

- **Infra failure** (OOM, process killed, disk full, power loss): record, fix infra, rerun same config/seed; mark retry with reason.
- **Model/metric failure** (NaN/divergence): record as failed; do not silently replace; include in report.
- All attempts logged in run ledger.

## 9. Hardware/runtime capture

Record: GPU model/VRAM/driver, torch/CUDA/cuDNN, OS/Python, peak allocated/reserved memory, wall time, tokens/sec, GPU-hours, determinism mode. RTX 3050 6GB (6 GB VRAM) constrains batch/context; use grad accumulation to keep effective batch comparable.

## 10. Required run artifacts

Per run: `config.json`, `train.jsonl`, `eval.jsonl`, `result.json`, `best_checkpoint.pt` (if Mode B), `last_checkpoint.pt`, `hash_manifest.sha256`, `env.json`, `init_stats.json`, `log.txt`, `run_ledger.json`.

## 11. Owner decisions

- Mode A/B/C per dataset.
- Max steps, eval interval, patience P, overfit threshold.
- Effective batch size / context length.
- Whether to allow parameter-matching width/depth differences (as Phase 5 did for GSM8K RTF).
- Checkpoint retention policy (all vs best+last).
