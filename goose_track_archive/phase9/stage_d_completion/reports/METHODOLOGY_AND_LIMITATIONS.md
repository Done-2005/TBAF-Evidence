# METHODOLOGY_AND_LIMITATIONS (Phase C draft)
- Generated: 2026-12-04T07:38:50.611972+05:30
- Status: draft; updated as suites execute.

## Methodology
- Preserve Stage D evidence; all new outputs go to `evidence/phase9/stage_d_completion/`.
- Verify protected hashes before and after benchmark completion.
- Use actual installed tokenizer wheels in isolated existing Stage D venvs. No package modification/rebuild.
- Suite 1/2: Python harness may call tokenizers and measure. Timing uses warmup+repeated measured runs; cold/warm separated where possible.
- Suite 3: Goose performs model forward/loss/backward/optimizer/training/eval/inference. Python only orchestrates, parses, aggregates, and visualizes. No PyTorch/TensorFlow/JAX/NumPy ML training.
- Comparability: token-level cross-tokenizer metrics reported separately; normalized bpb/bpc only if mathematically valid.

## Known limitations / constraints
- Synthetic corpus only; not representative natural language. No approved external NL/domain-shift dataset available; no external download without approval.
- Goose file I/O limitation requires harness-mediated interchange/checkpoint persistence.
- RTF CanonicalTokenizer semantics differ from NRTF; raw-text roundtrip not equivalent.
- `psutil` unavailable in host Python; peak RSS/CPU isolation may be unavailable.
- Stage D was single-seed; completion target is >=5 independent seeds per tokenizer if compute feasible.
