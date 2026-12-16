# Phase 5 Model Parameter Plan (DRAFT)

**Training status:** TRAINING NOT AUTHORIZED. TRAINING NOT STARTED. NO EXPERIMENTAL RESULTS GENERATED.

## Target
- ~5,000,000 trainable parameters per model.
- Tolerance: **±1%** (4,950,000 to 5,050,000 trainable parameters).
- No silent reduction.

## Baseline measured reference (Phase4H, existing evidence; RTX 3050 6GB)
Architecture: causal decoder-only Transformer, d_model=256, layers=6, heads=8, ffn=1024, ctx=256, dropout=0, tied tok/LM head, LayerNorm affine+bias, linear bias.

| Arm (Phase4H) | Vocab | Trainable params | Embedding params | Transformer+norm params | Buffer (causal_mask, non-trainable) | Peak alloc MB | Peak reserved MB |
|---|---:|---:|---:|---:|---:|---:|---:|
| char_reference | 61 | 4,820,224 | 81,152 | 4,739,072 | 65,536 | 604.8 | 713.0 |
| bpe_reference | 2048 | 5,328,896 | 589,824 | 4,739,072 | 65,536 | 690.6 | 782.2 |
| rtf_published (Flat RTF identity) | 2430 | 5,426,688 | 687,616 | 4,739,072 | 65,536 | 711.9 | 815.8 |
| aww_candidate (not selected) | 3205 | 5,625,088 | 886,016 | 4,739,072 | 65,536 | 752.9 | 864.0 |

Observation: vocab drives embedding params; fixed backbone gives 4.82M–5.63M. Therefore per-arm tuning is required.

## Candidate 5M±1% configurations (computed draft; must be re-locked after dataset/tokenizer-fit vocab sizes are known)

Formula (trainable): `tok_emb(vocab*d) + pos_emb(ctx*d) + n_layers*(2*LN + MHA + FC1 + FC2) + LN_f` (tied LM head = no extra). Buffer `ctx*ctx` non-trainable.

| Arm | Example config (d, layers, ffn, ctx=256,h=8) | Vocab assumption | Trainable | Embedding | Transformer | Within ±1% |
|---|---|---:|---:|---:|---:|---:|
| BPE Baseline | (320,4,1024,256) | 2048 | 5,013,376 | 737,280 | 4,276,096 | +0.27% |
| Flat RTF | (224,8,768,256) | 2430 | 4,982,528 | 601,664 | 4,380,864 | -0.35% |
| Flat RTF (alt) | (192,7,1280,256) | 2430 | 5,009,984 | 515,712 | 4,494,272 | +0.20% |

## Factored RTF — Experimental Model-Side Representation (parameter accounting)

For the same underlying RTF atom stream, factorized input embeddings are proposed:
- `E_type(|V_type|, d_type)` + `E_role(|V_role|, d_role)` + `E_value(|V_value|, d_value)` (or equivalent factor decomposition).
- Combination:
  - **Option S (sum, preferred initial):** `d_type=d_role=d_value=d_model`; `x = E_type + E_role + E_value (+ pos)`. Minimal extra params (small factor vocabs only).
  - **Option P (concat+projection):** `x = W_proj([E_type;E_role;E_value]) + b`; projection params counted.

**All factor embeddings and projections MUST be included in trainable parameter count.**

Draft accounting rule:
- `trainable = factor_type_emb + factor_role_emb + factor_value_emb + projection_params(if any) + pos_emb + transformer + norms (+ biases)`.
- Non-embedding/transformer/projection/buffer counts reported separately.
- Final exact numbers depend on actual factor vocab sizes extracted from Flat RTF atomization on the selected dataset.

## Required reporting fields (per model/run)
- trainable parameters
- non-trainable parameters
- registered buffers (name/shape/count)
- embedding parameters (and per-factor breakdown for Factored RTF)
- projection parameters
- transformer parameters
- total checkpoint/state_dict parameter count
- architecture config + hash
- vocab/factor-vocab sizes
- context length
- checkpoint size

## Blocking item
Final 5M±1% configs cannot be locked until (a) datasets selected, (b) tokenizer/factor vocab sizes measured on declared train splits, (c) Factored RTF combination rule approved.
