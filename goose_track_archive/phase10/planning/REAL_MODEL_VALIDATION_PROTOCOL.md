# Workstream D — Real-Model Training Validation Protocol (Planning Only)

## Status
**PLANNING ONLY. NOT AUTHORIZED FOR EXECUTION.**  
Requires separate explicit execution authorization after A-C evidence and blocker disposition.

## Purpose
Prepare a controlled validation protocol using the actual packaged RTF and NRTF tokenizers to determine whether observed model behavior differences are attributable to tokenizer, data, integration, training config, or model-performance limitations.

## Hard prerequisites before any execution
- Workstream A: VERIFIED package/provenance for both tokenizers.
- Workstream B: functional correctness evidence reviewed; known contract differences documented.
- Workstream C: reproducible benchmark evidence reviewed (or explicit waiver recorded).
- All unresolved campaign blockers in `RISK_AND_BLOCKER_REGISTER.md` dispositioned.
- Primary endpoint/estimand fixed and approved.
- Hardware/runtime/determinism policy fixed and recorded.
- RTF interchange authority approved for the exact artifact set.
- Semantic equivalence (historical vs regenerated interchange) resolved or explicitly scoped out.
- Separate explicit human authorization for training execution.

## Controlled comparison design

### Factors held constant (where appropriate)
- Same base corpus snapshot (hashed manifest), same split IDs/hashes.
- Same model architecture family/config (or explicitly justified minimal adaptation) and parameter budget.
- Same training budget (steps/epochs/tokens seen), optimizer, LR schedule, batch size, precision.
- Same evaluation procedure/cadence and primary/secondary metrics.
- Same hardware/runtime/container/venv policy and seed policy.
- Same logging/checkpoint schema.

### Factor under test
- Tokenizer package/encoding pipeline only (RTF vs NRTF), with explicit adapter contract.

### Run matrix (proposed; not authorized)
- 2 tokenizers x N seeds (N preregistered; 5-seed campaign remains separately blocked unless all campaign blockers resolved).
- Max 1 concurrent run.
- 1 infra-failure rerun max per cell; rerun not counted as independent seed.

## Causal attribution framework

Every anomaly is classified before interpretation:

| Category | Evidence required | Examples |
|---|---|---|
| Tokenizer defect | B/C failure, encoding mismatch, nondeterminism, contract violation | wrong token IDs, decode corruption, unstable output |
| Data preparation defect | manifest/hash/split mismatch, leakage, bad preprocessing | split overlap, wrong text normalization |
| Model integration defect | adapter mismatch, vocab/ID mapping error, shape/padding bug | OOB token IDs, shifted labels |
| Training configuration problem | config drift, seed/optimizer/schedule mismatch, runtime nondeterminism | different LR, missing determinism flag |
| Model-performance limitation | no defect found; metrics differ under controlled conditions | genuine quality/efficiency difference |

No model-quality conclusion is accepted unless tokenizer/data/integration/config defects are ruled out or bounded.

## Required artifacts per run (if ever authorized)
- Run manifest (config hash, seed, tokenizer hash/version, corpus manifest hash, code/adapter hash, env).
- Input split manifest and per-batch/tokenization audit sample.
- Training logs (loss/metrics/step/time/memory).
- Checkpoints with hashes.
- Eval outputs and primary-endpoint extraction.
- Determinism/repro notes.
- Failure/invalid-run report.

## Validity/invalid-run rules
Invalid if: provenance mismatch, wrong split/config/hash, missing required telemetry/checkpoint, nonzero critical exit, seed/control mismatch, or unlogged rerun. Invalid runs excluded from effect claims but retained.

## Analysis rules
- Primary endpoint must be pre-registered and approved (currently UNRESOLVED_BLOCKING).
- Small-N results reported as descriptive unless powered design approved.
- No causal claim from confounded runs.

## Execution authorization boundary
This protocol does **not** authorize execution. A separate explicit authorization record must name: approved config, endpoint, seeds, hardware, runtime, tokenizer artifacts, data manifests, stop criteria, and reviewer.

## Deliverables now
- This protocol.
- Blocker references in `RISK_AND_BLOCKER_REGISTER.md`.
- Authorization boundary in `EXECUTION_AUTHORIZATION_BOUNDARIES.md`.
