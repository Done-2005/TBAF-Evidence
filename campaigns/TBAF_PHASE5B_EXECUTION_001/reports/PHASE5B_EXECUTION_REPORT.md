# PHASE 5B Execution Report (Bounded, Delegated)

Generated: 2026-12-17T10:47:58
Status: IN PROGRESS (bounded matrix running). No unsupported claims.

## Owner authorization
Owner authorized Phase 5B and delegated technical decisions D1-D22 (2026-12-17). Decisions recorded as DELEGATED/EVIDENCE-DEFAULT/CONSTRAINT (not fabricated owner selections).

## What was completed
- Phase 5 preserved untouched (`TBAF_PHASE5_EXECUTION_001/`).
- Phase 5B workspace created: `TBAF_PHASE5B_EXECUTION_001/`.
- Delegated decision register + rationale + amendments 001-003: `decisions/`.
- Frozen preregistration: `preregistration/PHASE5B_PREREGISTRATION_FINAL.md` (manifest hashed).
- Datasets prepared with manifests:
  - GSM8K main (copied from verified Phase 5 prepared artifacts) `datasets_prepared/gsm8k/`
  - Python stdlib programming corpus (CPython 3.12.10 Lib) deterministic split 12000/1500/1500 `datasets_prepared/python_stdlib/`
  - MBPP diagnostic copied `datasets_prepared/mbpp/`
- NRTF N0/N1 completed (NON-CANONICAL): `evidence/nrtf_n0_n1/` (60 pytest pass, contract/fresh-process checks, OOV/roundtrip characterization). Gate register: G1/G4 unresolved => N3 blocked.
- Bounded execution running: 21 runs total (`configs/EXPERIMENT_MATRIX_FINAL.json` amendment_002). Smoke tests passed for A0/A1/N2.

## Bounded execution design (delegated, disclosed)
- A0 = UTF-8 byte-level baseline (valid BPB), due to in-session infeasibility of pure-Python BPE (no tokenizers/sentencepiece). Amendment 003.
- Core: A0/A1/A2 x (gsm8k_main, python_stdlib) x 3 seeds = 18 runs.
- N2: NON-CANONICAL NRTF prototype LM feasibility x gsm8k_main x 3 seeds = 3 runs.
- Train capped <=4000 docs/loop; eval <=1000 docs/split; metrics sampled <=1000 docs. Max steps 400 (GSM8K) / 600 (python_stdlib).
- Results are LIMITED POWER / DESCRIPTIVE. No confirmatory superiority claim.

## NRTF gate outcome
- G1 FAIL/UNRESOLVED, G4 FAIL/UNRESOLVED, others partial/pass-local-prototype (see `decisions/NRTF_ACCEPTANCE_GATE_REGISTER.md`).
- Therefore: NRTF comparative claims BLOCKED. N2 runs (if completed) are NON-CANONICAL FEASIBILITY ONLY.

## Comparability rules enforced
- RTF BPB: NOT COMPARABLE.
- NRTF BPB: NOT COMPARABLE.
- Tokenizer-stream BPT: descriptive only, not byte-comparable across tokenizers.
- RTF source-text reconstruction: NOT SUPPORTED (structured atom reconstruction reported separately).
- BPE/byte baseline: exact decode equality.

## Pending / next
- Wait for batch completion (`results/batch_runs.jsonl`).
- Run `scripts/finalize_phase5b.py` to aggregate + figures + manifest.
- Complete scientific/statistical audit and RTF/NRTF separated final reports.
- GitHub publication blocked (no gh/auth/remote). See `evidence/GITHUB_PUBLICATION_BLOCKER.md`.

## Artifacts
- Decisions: `decisions/`
- Prereg: `preregistration/`
- Scripts: `scripts/`
- Datasets/manifests: `datasets_prepared/`, `manifests/`
- Runs/checkpoints: `runs/`
- Raw batch log: `results/batch_runs.jsonl`
- NRTF N0/N1: `evidence/nrtf_n0_n1/`
- Status: `PHASE5B_EXECUTION_STATUS.md`
