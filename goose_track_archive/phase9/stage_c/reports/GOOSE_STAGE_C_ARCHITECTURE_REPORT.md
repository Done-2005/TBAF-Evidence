# GOOSE_STAGE_C_ARCHITECTURE_REPORT
- Generated: 2026-12-03T20:52:43.320687+05:30
- Status: ARCHITECTURE_VERIFIED (bounded tiny CPU model)

## Config
- vocab=32, seq=16 max, d_model=16, n_heads=2, d_k=8, d_ff=32, 1 block, f64
- Pre-LN decoder-only: tok+pos emb -> LN1 -> causal MHA -> residual -> LN2 -> FFN(ReLU) -> residual -> LNf -> linear vocab
- No bias in attention/FFN? biases present (bq,bk,bv,bo,b1,b2,bvocab) and ln beta; all trainable.
- Weight tying: NOT used (separate wvocab) - documented choice for simplicity.

## Implementation notes
- Goose resizable-field rule: all params/activations/caches use single flat `f64[>..]` buffer with offsets.
- Manual backward through full model; no autograd.
- Attention: explicit causal mask, future positions zeroed after softmax; scaling 1/sqrt(d_k).

## Evidence
- `logs/tf_smoke2/tf_smoke.out.json` forward ok, finite logits.
- `logs/causality/causality.out.json` CAUSAL_OK, future_nonzero=0, bad_rowsum=0.
