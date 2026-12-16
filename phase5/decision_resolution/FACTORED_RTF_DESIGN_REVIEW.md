# Factored RTF Design Review (DRAFT)

**Status:** DRAFT — technical review only. NOT an approved/locked design.  
**TRAINING/INFERENCE/BENCHMARKS: NOT STARTED. NO RESULTS.**

## Identity boundary (non-negotiable)
- **Arm B — Flat RTF:** existing published RTF 0.2.1, `rtf.RTFTokenizer(kind='atoms')`, flat `[T,R,V]` atom-ID stream, one vocab/one embedding space, wheel SHA-256 `143e77ba1f5c1991e39afd3abf900a04b0bfae8d311f1cd80b5152d33cc79945`.
- **Arm C — Factored RTF — Experimental Model-Side Representation:** uses the same underlying RTF atomization/atom records as Arm B. Not an existing released tokenizer/product. No canonical RTF code change.

## Proposed factorization
For each atom record produced by Flat RTF atomization, derive factor IDs deterministically:
- `t_id`: Type/Tag factor (`T:PYTHON`, `T:JAVA`, `T:MATH`, `T:TOOL_CALL`, `T:ENGLISH` per domains; final list extracted from actual atomization).
- `r_id`: Role factor (e.g., `R:CONDITIONAL_LOGIC`, `R:FUNCTION_NAME`, `R:WORD`, etc.; ~32+ concepts observed in domains; final list extracted from selected train split).
- `v_id`: Value factor (value symbol, e.g. `V:if`, `V:x`, literals/names; data-dependent fitted vocabulary component).

**Required identity check before lock:** for identical input, Flat RTF atom record sequence and Factored RTF underlying atom record sequence must be identical (canonical serialized comparison). Factored arm may only change model-side representation.

## Combination options

| Option | Formula | Pros | Cons | Parameter impact |
|---|---|---|---|---|
| **S: Summation (recommended initial)** | `x = E_t(t_id)+E_r(r_id)+E_v(v_id)+E_pos(p)`, `d_t=d_r=d_v=d_model` | Simple, auditable, minimal params, standard | Less expressive than learned projection | Adds factor embedding tables only; no projection matrix |
| P: Concat+projection | `x = W_proj([E_t;E_r;E_v])+b+E_pos(p)` | Can learn cross-factor interactions | More params/knobs; harder 5M match | Adds `W_proj` (3*d_factor*d_model)+bias |
| H: Hadamard/gated | gated multiplicative mix | expressive | complex/unstable for small budget | extra gate parameters |

## Handling rules (to lock)
- **Missing/optional factor:** explicit `<none>` factor ID per factor space (never silent drop; never implicit zero without record).
- **Unknown factor:** explicit `<unk>` per factor space; counted in OOV/unknown reporting.
- **Padding:** `<pad>` per factor space (or shared convention) with masked loss.
- **Special symbols:** `<bos>/<eos>` deterministic and identical across config; represented consistently in all factor streams.
- **Deterministic encoding/decoding:** factor extraction is deterministic parse of atom symbol prefix (`T:*`/`R:*`/`V:*`/`N:*` as applicable). Reconstruction reassembles factors -> atom record; structured atom reconstruction evaluated separately.

## Parameter accounting (all trainable)
Option S:
- `P_type = |V_type| * d_model`
- `P_role = |V_role| * d_model`
- `P_value = |V_value| * d_model`
- `P_pos = ctx * d_model`
- `P_transformer = layers*(2*LN + MHA + FC1 + FC2) + LN_f`
- `P_total = P_type + P_role + P_value + P_pos + P_transformer` (tied LM head)

Option P adds `P_proj = (d_t+d_r+d_v)*d_model + d_model`.

All factor embeddings and projections MUST be inside 5M±1% trainable budget. No exclusion.

## Worked arithmetic example (illustrative only; not measured vocab)
`d_model=224, ctx=256, layers=8, ffn=768, heads=8` => transformer+norm = 4,380,864.  
If factor vocabs were `|V_type|=8`, `|V_role|=40`, `|V_value|=2400`: factor embeddings = (8+40+2400)*224 = 548,352; pos = 57,344; total = 4,986,560 (-0.27%, within ±1%). **Illustrative only** — real factor vocab sizes must be measured on selected train split.

## Recommendation
- Recommend **Option S (summation)** for initial preregistration candidate.
- Rationale: minimal, auditable, preserves identity, easy parameter accounting, lowest 6GB risk.
- Owner must approve option and require factor-vocab extraction + final parameter count before lock.
