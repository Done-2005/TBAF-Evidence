# Factored RTF Ablation Design (Phase 5B Planning)

Generated: 2026-12-17 (planning pass)  
Status: **PLANNING ONLY. No execution.**

## 1. Current status (verified)

Factored RTF is an experimental **model-side** representation. It is **NOT** a published tokenizer/product (Phase 5 contract; audit preserved).

Phase 5 implementation (`run_phase5.py`): uses same atomization as Flat RTF (`RTFTokenizer(kind='atoms')`); factors atoms into (type, role, value); embeds with three embedding tables + position; sums; predicts type/role/value heads; value head tied to value embedding; type/role heads untied. Joint NLL = CE(type)+CE(role)+CE(value) per position.

## 2. Confounds in Phase 5

- Parameter allocation differs (separate embedding/head structure; vocab sizes differ by dataset).
- Initialization asymmetry (value tied to N(0,1)-like embedding default; type/role heads untied Kaiming-uniform-like default).
- Vocab composition differs (factored splits into type/role/value vocabs).
- Objective/denominator differs (joint 3-head NLL vs single-head NLL; same positions but different prediction object).
- Model width/depth adjusted for ~5M param budget.
- RTF BPT/byte comparability constraints already apply.

## 3. Ablation matrix (proposed)

| ID | Arm | Purpose |
|---|---|---|
| A0 | BPE baseline | Byte-level baseline (where valid) |
| A1 | Flat RTF | Published RTF atom stream, single embedding/head |
| A2 | Factored RTF (current design) | Existing design under explicit logging |
| A3 | Factored RTF + explicit init parity | Same structure as A2, Phase 5B explicit init protocol |
| A4 | Factored RTF + untied value head (optional) | Isolate value-tying effect |
| A5 | Factored RTF + controlled type/role head policy (optional) | Isolate head-tying/init asymmetry |
| A6 | Flat RTF param-matched control (optional) | Control parameter budget |

**Priority:** A0–A2 minimum (with A2 run under A3-style init control). A4/A5 only if A2/A3 signal justifies.

## 4. Controls

- Same atomization source and atom records for A1–A5 (`RTFTokenizer(kind='atoms')`).
- Same train/val/test, seed policy, optimizer, budget/stopping rule, eval schedule.
- Log per-group parameter counts: embeddings (tok/type/role/value/pos), heads, transformer blocks, total trainable/non-embedding.
- Log init stats per group and tie assertions.
- Report objective components separately: total joint NLL and CE(type), CE(role), CE(value).
- Keep Factored labeled experimental model-side.

## 5. Decision rule

- No “Factored RTF is better” claim unless preregistered primary metric/endpoint supports it under valid regime, with adequate power, and confounds controlled.
- If A3 differs materially from A2, initialization was a confound.
- If Factored improves tokenizer-stream BPT but no byte-comparable metric is valid, claim only the stream metric (descriptive, non-byte-comparable).

## 6. Owner decisions

- Which ablation arms are in scope (compute budget).
- Include A4/A5 or not.
- Primary endpoint for factorization claim.
- Whether to keep value-head tying in main factored arm.
