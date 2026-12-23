# Final Scientific Validity Audit â€” Phase 5

Generated: 2026-12-17T09:39:33
Audit type: read-only scientific validity and reproducibility audit.
Scope: `TBAF_PHASE5_EXECUTION_001` completed campaign (30 runs) + chart package.
No runs/checkpoints/configs/analysis/figures modified. No reruns. No publication.

## Executive verdict
**VERDICT: `SCIENTIFICALLY_INVALID_FOR_COMPARATIVE_CLAIMS`**

The campaign is execution-complete and internally traceable (30/30 runs, hashes/configs/splits/aggregates consistent). However, it is **not scientifically valid for model-performance superiority claims** between BPE, Flat RTF, and Factored RTF.

## Why this verdict

### Blocking issues
1. **MBPP BPE baseline is invalid (severe overfitting).** All 5 seeds: final train loss 0.046-0.055 nats/token vs test 36.70-39.73 (gap 36.66-39.68), BPT 52.95-57.31. Same BPE code generalizes on GSM8K (gap ~0), so this is a regime/dataset-fit failure, not just "bad luck".
2. **MBPP RTF arms also overfit** (gaps 4.0-5.7 nats/token), making MBPP a poor generalization benchmark for all arms.
3. **Cross-tokenizer metric comparability is not established.** RTF BPB is correctly marked NOT COMPARABLE (no original-byte likelihood mapping). BPT is tokenizer-stream dependent and cannot support byte-level superiority claims.
4. **Initialization is under-specified.** No explicit init scheme; PyTorch defaults; tied heads by assignment; Factored has mixed tied/untied head init distributions. This weakens causal attribution.
5. **Inference strength is weak.** n=5 seeds per cell; bootstrap CIs/Hedges g are descriptive only.
6. **Figure source-data traceability is incomplete.** 10/30 source-data JSON sidecars are empty/note-only.

### What is solid
- 30/30 run artifacts complete; config/log/result/checkpoint present.
- 30/30 checkpoint SHA-256 and size match records.
- 30/30 config identity/locked training knobs match.
- Test/val UTF-8 byte denominators match dataset manifests.
- No test leakage/model-selection-by-test found in code.
- Internal aggregate recomputation matches.
- RTF BPB / RTF source-text restrictions were preserved in code/results/figures.

## Workstream summaries

### A. Initialization validity
- Confirmed tying: BPE/Flat `lm_head.weight == tok_emb.weight`; Factored `value_head.weight == value_emb.weight` (all 30). No corruption detected.
- Confirmed under-specified init: no explicit init; PyTorch defaults; deterministic-algorithms try/except pass.
- Factored structural asymmetry: type/role heads untied (default Linear init) vs tied value embedding/head (embedding init).
- See `INITIALIZATION_VALIDITY_REPORT.md`.

### B. Training/evaluation validity
- No test leakage/selection detected.
- MBPP BPE invalid baseline; MBPP RTF arms overfit; GSM8K stable but limited.
- See `TRAINING_AND_GENERALIZATION_AUDIT.md`.

### C. Metric validity
- BPT/BPB/OOV/roundtrip/loss computations are traceable; RTF BPB and source reconstruction correctly restricted.
- BPT is tokenizer-stream dependent; Factored joint NLL/position is a different object.
- Small-n statistics are descriptive only.
- See `METRIC_VALIDITY_REPORT.md`.

### D. Figure/report validation
- Counts/manifests present (30 PNG/SVG/JSON/captions).
- 10 source-data JSONs empty/note-only (traceability defect).
- Key NOT COMPARABLE / NOT SUPPORTED labels appear in sampled figures.
- See `FIGURE_VALIDATION_REPORT.md`.

### E. Reproducibility/integrity
- Completeness/hash/config/split/internal-recompute: PASS.
- Environment pinning and determinism: PARTIAL.
- Independent third-party reproduction: NOT ACHIEVED.
- See `REPRODUCIBILITY_AUDIT.md`.

### F. Research claims
- No superiority claim is supported.
- Descriptive efficiency/stream-metric observations are limited.
- See `CLAIM_EVIDENCE_MATRIX.csv` and `REQUIRED_FOLLOWUP_EXPERIMENTS.md`.

## Final answers (required)

### 1) What we can safely publish
- The campaign execution record: 30-run matrix, configs, logs, result JSONs, checkpoint hashes, and integrity verification.
- Descriptive per-run metrics with explicit validity labels: BPE BPB (measured), RTF BPB NOT COMPARABLE, RTF source-text reconstruction NOT SUPPORTED, RTF structured atom reconstruction measured, OOV/tokens-per-byte as descriptive.
- The MBPP BPE overfitting failure as a negative/result-quality finding.
- GSM8K within-run/tokenizer-stream metrics as descriptive observations only (no byte-level superiority claim).
- The fact that Flat/Factored RTF share atomization but differ in model-side factorization.

### 2) What we cannot claim
- That RTF is superior to BPE on model quality/performance.
- That MBPP supports any tokenizer/model superiority conclusion.
- That RTF BPB is comparable to BPE BPB.
- That RTF source-text reconstruction is supported.
- That Factored RTF is a published tokenizer product.
- That lower BPT implies better byte-level LM quality across tokenizers.
- That results are independently reproducible or statistically robust.
- Any broad programming/mathematics superiority claim.

### 3) Which additional experiments are necessary
- P0: redesign MBPP/baseline regime; establish valid byte-comparable RTF metric or keep non-comparable; explicit initialization control; preregistered validation/selection protocol.
- P1: >=20 seeds or power justification; larger/additional datasets; per-step validation logging; tokenization parity audit; Factored-vs-Flat ablations.
- P2: fix empty figure source-data JSONs; clean-environment independent rerun; publish verified bundle.
(Details in `REQUIRED_FOLLOWUP_EXPERIMENTS.md`.)

### 4) Should the existing 30-run campaign remain permanently preserved as historical evidence?
**YES.** Preserve it permanently as historical/descriptive evidence. It is execution-complete, hash-verified, and scientifically informative (including the MBPP baseline failure). It must be labeled non-valid for comparative superiority claims.

### 5) Recommended next phase
**Phase 5B â€” Validity Repair & Controlled Re-benchmark (design only, then preregistered rerun).**
Do not publish comparative claims. First fix P0 validity blockers (baseline regime, metric comparability/labeling, initialization control, validation protocol), then run a preregistered campaign with adequate dataset size and statistical power.

## Audit artifacts
- `FINAL_SCIENTIFIC_VALIDITY_AUDIT.md`
- `INITIALIZATION_VALIDITY_REPORT.md`
- `TRAINING_AND_GENERALIZATION_AUDIT.md`
- `METRIC_VALIDITY_REPORT.md`
- `FIGURE_VALIDATION_REPORT.md`
- `REPRODUCIBILITY_AUDIT.md`
- `CLAIM_EVIDENCE_MATRIX.csv`
- `REQUIRED_FOLLOWUP_EXPERIMENTS.md`
- `AUDIT_MANIFEST.sha256`
