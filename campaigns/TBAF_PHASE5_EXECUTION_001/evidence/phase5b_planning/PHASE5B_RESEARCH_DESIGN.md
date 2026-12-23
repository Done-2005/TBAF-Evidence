# Phase 5B Research Design (Planning Only)

Generated: 2026-12-17 (planning pass)  
Status: **DRAFT — NO EXECUTION AUTHORIZED.**  
Scope: design/preregistration only. No training, no benchmarking, no dataset downloads, no checkpoint/config/result modifications, no publication, no git operations.

## 1. Background (verified)

Phase 5 is complete and preserved (30/30 runs, 3 arms × 2 datasets × 5 seeds). Final audit verdict: **`SCIENTIFICALLY_INVALID_FOR_COMPARATIVE_CLAIMS`** (execution-complete/hash-verified; not valid for superiority claims).

Phase 5 must remain permanently preserved as historical experimental evidence. This Phase 5B package does **not** modify, rerun, replace, or reinterpret any Phase 5 artifact.

## 2. Purpose

Design a validity-repaired, preregistered re-benchmark that can support only claims that survive explicit metric/initialization/dataset/statistical controls.

## 3. What Phase 5B is / is not

**Is:** a new, separately stored campaign (`phase5b_*` paths), design-first, preregistered, integrity-verified, with explicit validity gates.  
**Is not:** a rerun/mutation of Phase 5; authorization to train now; promotion of Factored RTF to a tokenizer product; a license to claim RTF BPB comparability without proof.

## 4. Recommended experimental design (proposal)

### Arms (minimum)
- **A0 BPE Baseline** — byte-level BPE; BPB measurable (same contract as Phase 5).
- **A1 Flat RTF** — published RTF 0.2.1 atom stream (`rtf.RTFTokenizer(kind='atoms')` identity preserved).
- **A2 Factored RTF — Experimental Model-Side Representation** — same atomization as A1; model-side factorization only (not a tokenizer product).

Optional ablations (owner/compute decision): A3 init-parity factored, A4 untied-value-head factored, A5 controlled type/role heads, A6 param-matched flat. See `FACTORED_RTF_ABLATION_DESIGN.md`.

### Datasets (recommendation)
- **Math:** GSM8K main (MIT), retain with verified provenance/split (train 6726 / val 747 / test 1319 UTF-8 JSONL as in Phase 5 manifests). Adequate size; stable in Phase 5.
- **Programming (primary):** replace MBPP-as-primary with a larger license-clear Python source-text corpus (candidate to verify first: BigCode The Stack v2/dedup Python subset with permissive-license allowlist; see `PROGRAMMING_DATASET_RECOMMENDATION.md`). Train target >=50 MB UTF-8 Python text after filtering (preferred >=200 MB), deterministic hash-based splits, train-only tokenizer fit.
- **MBPP sanitized (CC-BY-4.0):** retain as **diagnostic-only** stress/smoke set (120 train docs is too small for LM generalization claims; Phase 5 evidence).

### Core controls
- Explicit initialization protocol + tie/data_ptr assertions + pre-train init-stat logging (`INITIALIZATION_CONTROL_PROTOCOL.md`).
- Tokenizer fit on TRAIN ONLY; val/test isolated; test used only for final frozen-checkpoint evaluation.
- Validation-curve logging (JSONL per eval interval) and preregistered stopping/selection rule (`TRAINING_AND_GENERALIZATION_PROTOCOL.md`).
- Byte-comparability gate: RTF BPB **NOT COMPARABLE** unless a lossless original-byte likelihood mapping passes proof/tests (`BYTE_LEVEL_METRIC_FEASIBILITY.md`).
- Sample size target n=20 seeds/cell (or staged 10→20 per power rule; `STATISTICAL_POWER_ANALYSIS.md`).
- No test-set tuning; no silent reruns; failure taxonomy.

### Metrics (preregistered)
- **Valid/primary where applicable:** BPE BPB (BPE only), val/test NLL in declared unit, generalization-gap checks; BPE source round-trip by contract.
- **Descriptive (labeled):** tokenizer-stream BPT (cross-arm non-byte-comparable), tokens/byte, OOV (arm-specific proxy), structured atom round-trip, runtime/memory.
- **Forbidden unless separately proven:** RTF BPB; RTF source-text reconstruction; any superiority claim from MBPP overfit regime; any claim from n<20 treated as confirmatory.

## 5. Which Phase 5 problems this resolves (if executed as designed)

| Phase 5 problem (verified) | Phase 5B remedy |
|---|---|
| MBPP too small (120 train docs / 58,551 bytes) -> BPE catastrophic overfit; RTF arms gapped | Larger programming corpus + overfit threshold + early-stopping/validation protocol |
| Under-specified init (PyTorch defaults), tie ambiguity risk | Explicit init spec, one-time tied-init rule, data_ptr/tie assertions, init stats |
| No per-step validation curve | JSONL train/val logging every eval interval + saved curves |
| n=5 underpowered/descriptive | n=20 target (or staged) with primary endpoint + multiplicity rule |
| RTF BPB misuse risk | Hard gate: NOT COMPARABLE unless mapping proof passes |
| Cross-tokenizer BPT misread as byte quality | Reporting rules + forbidden-claim list |
| Figure source-data sidecar gaps (10 JSON empty/note-only) | Versioned traceability repair plan (no overwrite) |
| Factored confounds (init/tying/param/objective) | Ablation matrix + per-group param/init/objective logging |

## 6. Problems remaining unresolved / partially resolved

- RTF original-byte likelihood mapping may be infeasible under current contract (then BPB remains NOT COMPARABLE; no byte-level superiority claim). 
- “Equivalent initialization” across different architectures is partly normative; must be documented, not assumed identical.
- Large programming-corpus license/provenance/contamination verification is required before download/use.
- Compute budget may constrain n=20 × ablations on RTX 3050 6GB.
- External independent reproduction still requires a separate clean-environment rerun.
- GSM8K is stable but still only one math dataset; broad domain claims remain out of scope.

## 7. Expected compute and storage (rough planning estimates)

**Measured Phase 5 baseline (RTX 3050 6GB Laptop GPU, torch 2.10.0+cu130, 1000 steps):** BPE 168–193 s/run mean; Flat RTF 222–365 s/run; Factored RTF 342–439 s/run (dataset-dependent). Total 2.40 GPU-hours for 30 runs. Checkpoints ~20.1–20.2 MB each; 30 checkpoints = 605 MB; run artifacts ~605 MB.

| Scenario | Runs | GPU-hours (linear extrapolation) | Checkpoint storage |
|---|---:|---:|---:|
| Minimal: 3 arms × 2 datasets × 10 seeds | 60 | ~4.8 h | ~1.2 GB |
| Recommended: 3 arms × 2 datasets × 20 seeds | 120 | ~9.6 h | ~2.4 GB |
| + 2 ablation arms × 2 datasets × 20 seeds | 200 | ~16 h | ~4.0 GB |

Add 1.5–3× for larger programming dataset / more evals / early stopping overhead; add 1–3 GB for logs/JSONL/figures/manifests. **These are planning estimates, not measured Phase 5B values.**

## 8. Risks to scientific validity

- Programming dataset license/contamination/leakage errors (blocking if unresolved).
- Overfitting persists if corpus/budget still mismatched.
- Byte-comparability remains blocked (limits claim strength).
- Hardware nondeterminism (determinism mode may conflict with ops/perf).
- Selection bias if stopping rule not preregistered or test touched.
- Underpowered/over-interpreted small effects (esp. Factored vs Flat).
- Architecture-specific init/tying effects mistaken for representation effects.

## 9. Required owner approvals before execution

See `OPEN_OWNER_DECISIONS.md`. **No execution authorized** until owner resolves blocking decisions and final preregistration is approved.
