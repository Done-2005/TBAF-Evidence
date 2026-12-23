# GOOSE_STAGE_C_ATTENTION_AND_CAUSALITY_REPORT
- Generated: 2026-12-03T20:52:43.320687+05:30

## Tests
- Attn smoke: shape (4,8) ok. `logs/attn_smoke/attn_smoke.out.json`
- Causality: modified tokens after pos1; logits at pos0-1 maxdiff=0.0. CAUSAL_OK.
- Future attention weights: 0 nonzero. `future_nonzero=0`
- Row sum check: bad_rowsum=0.
- Evidence: `logs/causality/causality.stdout.txt`

## Result
Causal masking verified by output invariance and direct attention-weight inspection.
