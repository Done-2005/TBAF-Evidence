# Parameter-Matched Configurations (DRAFT)

**Status:** DRAFT. NOT LOCKED. NO TRAINING.  
**Target:** 5,000,000 trainable parameters ±1% (4,950,000–5,050,000).

## Counting rule (must be applied per arm)
Trainable includes: token/factor embeddings, position embeddings, all transformer block weights/biases, LayerNorm affine+bias, projection layers (Factored RTF), LM head if untied (tied head counted as embedding weight shared).  
Non-trainable/buffers reported separately: causal mask buffer (`ctx*ctx`), etc.  
All factor embeddings and projections are INCLUDED (no exclusion).

## Reference formula (Phase4H architecture family)
For d_model=d, layers=L, ffn=f, ctx=256, heads=8, bias=True, ln_bias=True:
- token emb = vocab*d
- pos emb = 256*d
- LN = d + d
- MHA = 4*d*d + 4*d
- FC1 = d*f + f
- FC2 = f*d + d
- per-layer = 2*LN + MHA + FC1 + FC2
- final LN = d + d
- total trainable = token_emb + pos_emb + L*per_layer + final_LN
- causal mask buffer = 65536 (non-trainable)

## Tentative configurations (computed)

| Arm | Config (d_model,layers,heads,ffn,ctx) | Vocab assumption | Trainable | Embedding | Transformer+norm | Buffer | Delta vs 5M |
|---|---|---:|---:|---:|---:|---:|---:|
| A. BPE Baseline | (320,4,8,1024,256) | 2048 (BPE target) | 5,013,376 | 737,280 | 4,276,096 | 65,536 | +0.27% |
| B. Flat RTF | (224,8,8,768,256) | 2430 (RTF 0.2.1 sealed atom vocab) | 4,982,528 | 601,664 | 4,380,864 | 65,536 | -0.35% |
| B alt. Flat RTF | (192,7,8,1280,256) | 2430 | 5,009,984 | 515,712 | 4,494,272 | 65,536 | +0.20% |
| C. Factored RTF (experimental model-side) | TBD (depends on D1 + factor vocabs) | factor vocabs TBD | TBD | TBD | TBD | 65,536 | must be within ±1% |

## Factored RTF (Arm C) calculation template (Option S summation, recommended)

`trainable = (|V_type|*d + |V_role|*d + |V_value|*d) + (ctx*d) + L*per_layer(d,ffn) + 2*d`

Example arithmetic only (NOT measured vocab): d=224,L=8,ffn=768,ctx=256 => transformer+norm=4,380,864; if |V_type|=8,|V_role|=40,|V_value|=2400 then embeddings=(8+40+2400)*224=548,352 and pos=57,344; total=4,986,560 (-0.27%).

**Must be recalculated after:** (1) D1 combination rule approved, (2) dataset selected, (3) train-split atomization yields actual factor vocab sizes.

## Comparability note
Per-arm tuning changes depth/width tradeoff to satisfy 5M±1% under different vocab structures. This is a disclosed limitation; all other training controls remain as comparable as technically possible.

## Lock requirements
- exact per-arm config JSON
- exact parameter-count script output
- config SHA-256
- tokenizer/factor vocab sizes from declared train split
- no training before lock+approval
