# LIMITATIONS_AND_INTERPRETATION

## Mandatory caveats (non-negotiable)

### F-001 — Parameter count accounting
`n_params` reported in campaign records/figures is the **trainable parameter count** (`sum(p.numel() for p in model.parameters())`). The saved checkpoint `state_dict` also contains a persistent non-parameter `causal_mask` buffer of shape `[256,256]` (65,536 elements). Therefore state-dict element total = trainable n_params + 65,536 for every run. This is an accounting/name ambiguity only; architecture/config/results are unchanged. All parameter-count displays must label "trainable parameters" and disclose the buffer.

### F-004 — Bits-per-token is tokenizer-stream-dependent
Validation/test bits-per-token is computed on each arm's own tokenizer token stream (different vocabularies/tokenizations/window token counts). It is **not** source-text-normalized. Do **not** interpret cross-tokenizer bits/token differences as equivalent source-text compression, source-text likelihood, or universal tokenizer superiority. B3/B4/B5/B9/T11 carry this caveat.

### F-005 — Determinism scope is narrow
The determinism result is limited to `char_reference`, seed `20261213`, two independent fresh processes, 100 steps (Phase 4E). Do **not** claim all four arms or all campaign runs passed an equivalent determinism test.

## Other limitations
- **n=3 seeds per arm** (20261213, 20261214, 20261215). Small sample; aggregates are descriptive (mean/pop std), not inferential.
- **Single-domain corpus** (TinyShakespeare-derived experiment subset / bounded TBAF corpus as locked). No multilingual/domain-general claim.
- **Descriptive-only campaign.** No statistical significance tests, no superiority/winner claims.
- **No universal tokenizer-quality claims.**
- **Training loss is stream-dependent.** Final/trajectory loss is on each arm's own tokenized training stream.
- **B1 sparse only.** Full per-step loss trace not available in preserved run records; B1 uses 28 recorded sample points per run.
- **No new experiments/benchmarks.** This package uses existing verified evidence only.

## Interpretation rule
Report observed measurements and bounded differences only within the preregistered methodology. Carry all caveats into any paper/report figure caption or table note.
