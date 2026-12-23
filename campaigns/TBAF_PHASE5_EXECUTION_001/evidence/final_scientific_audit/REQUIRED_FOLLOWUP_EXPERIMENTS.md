# Required Follow-up Experiments

Generated: 2026-12-17T09:39:33
Scope: required actions to resolve audit-blocking validity gaps. No experiments executed.

## P0 â€” Must do before any comparative superiority claim

1. **Fix MBPP baseline regime (or replace dataset/task)**
   - Problem: MBPP BPE severely overfit (train ~0.05, test ~36-40 nats/token; 5/5 seeds). RTF arms also show large gaps.
   - Action: use a sufficiently large programming dataset/split or adjust training budget with a preregistered protocol (steps, early-stop rule, model size) that yields non-collapsed generalization for all arms. Re-run BPE/Flat/Factored under identical selection rules.

2. **Define/validate byte-comparable metric for RTF or keep BPB non-comparable**
   - Problem: RTF BPB is NOT COMPARABLE; BPT is tokenizer-stream dependent.
   - Action: either (a) formally prove and implement a lossless original-byte likelihood mapping for RTF atom streams, with tests, or (b) restrict reporting to within-tokenizer BPT and explicit non-comparability.

3. **Control initialization explicitly**
   - Problem: PyTorch defaults only; mixed tied/untied head init asymmetry in Factored.
   - Action: preregister init scheme (e.g. GPT-style normal std, residual scaling), implement explicitly, log init stats, and confirm equivalent treatment across arms.

4. **Pre-register model-selection / stopping rules**
   - Problem: fixed 1000 steps; no val curve logging. For small datasets this allows memorization.
   - Action: define validation protocol (or justify fixed-budget) before runs; log val loss at intervals.

## P1 â€” Needed for scientific credibility

5. **Scale seed count / power**
   - n=5 is too small for stable Hedges g / bootstrap inference. Use >=20 seeds or justify power.

6. **Add datasets and controls**
   - Only MBPP+GSM8K. Add larger programming/math corpora and a bytes/character baseline where appropriate.

7. **Log per-step (or frequent) validation curves**
   - Save train/val loss history per eval interval in machine-readable form.

8. **Tokenization parity audit**
   - Report EOS handling, sequence truncation/chunking effects, context-length utilization, and OOV denominator semantics per arm.

9. **Factored-vs-Flat ablation controls**
   - Same atomization confirmed; still need controls for parameter allocation, head-tying policy, and init distribution differences.

## P2 â€” Reproducibility / packaging

10. **Fix figure source-data gaps**
   - Regenerate sidecar JSON for Fig09/10/11/12/18a/18b/19a/19b/20a/20b with actual plotted values (without changing existing figure images unless versioned).

11. **Independent rerun**
   - External/clean-environment rerun of at least a subset with pinned container/image and full environment manifest.

12. **Publish reproducibility bundle (after audit fixes)**
   - Code, configs, manifests, hashes, logs, aggregate scripts, and download-verified checkpoints.

## Decision rule
Do not claim model superiority until P0 items 1-4 are resolved or explicitly scoped out with non-superiority wording.
